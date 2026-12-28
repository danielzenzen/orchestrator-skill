#!/usr/bin/env bash
# Runs land.sh and lanes.sh against a throwaway repository:  bash tests/scripts_test.sh
set -uo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)/skills/orchestrator/scripts
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
fails=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1 (expected $2, got $3)"; fails=1; fi; }
land() { (cd "$tmp/$1" && shift && bash "$here/land.sh" "$@") >/dev/null 2>&1; echo $?; }
on_main() { git -C "$tmp/repo" fetch -q; git -C "$tmp/repo" ls-tree --name-only origin/main | grep -c "$1"; }

git init -q --bare -b main "$tmp/remote"
git clone -q "$tmp/remote" "$tmp/repo" 2>/dev/null
cd "$tmp/repo" && git checkout -q -b main 2>/dev/null
echo base > shared; git add .; git commit -qm base; git push -q origin main
lane() { git worktree add -q "$tmp/$1" -b "$1" main; echo "$3" > "$tmp/$1/$2"; git -C "$tmp/$1" add .; git -C "$tmp/$1" commit -qm "$1"; }

lane a a.txt a; lane b b.txt b; lane c c.txt c
(land a sleep 1 > "$tmp/ra") & (land b sleep 1 > "$tmp/rb") & (land c sleep 1 > "$tmp/rc") & wait
check "three lanes landing at once all succeed" "0 0 0" "$(cat "$tmp/ra" "$tmp/rb" "$tmp/rc" | xargs)"
check "all three changes are on main" 3 "$(on_main '^[abc].txt')"

lane red red.txt x
check "a failing check is refused" 1 "$(land red false)"
check "and does not reach main" 0 "$(on_main red.txt)"

# Green alone, broken together: only a check after the rebase catches it.
lane one one.flag x; lane two two.flag x
both='[ ! -e one.flag ] || [ ! -e two.flag ]'
check "first of a conflicting pair lands" 0 "$(land one sh -c "$both")"
check "second is caught after the rebase" 1 "$(land two sh -c "$both")"

lane x1 shared left; lane x2 shared right
land x1 true >/dev/null
check "a rebase conflict is reported" 3 "$(land x2 true)"
check "and leaves the lane clean" "" "$(git -C "$tmp/x2" status --porcelain)"
check "no check command is refused" 2 "$(land x2)"
echo dirty > "$tmp/red/new"; check "uncommitted work is refused" 2 "$(land red true)"; rm "$tmp/red/new"

lane bg bg.txt x
check "a check may leave a process behind" 0 "$(land bg sh -c 'sleep 5 >/dev/null 2>&1 &')"
lane after after.txt x
check "and the queue is still free" 0 "$(LAND_TIMEOUT=2 land after true)"

lane own own.txt x
check "a check that commits is refused" 1 "$(land own git commit -q --allow-empty -m sneaky)"
git -C "$tmp/own" reset -q --hard HEAD~1
check "a check that edits code is refused" 1 "$(land own sh -c 'echo y > own.txt')"
check "and none of it reaches main" 0 "$(on_main own.txt)"
git -C "$tmp/own" checkout -q .
check "a hung check gives the queue back" 1 "$(LAND_CHECK_TIMEOUT=1 land own sleep 20)"
git -C "$tmp/own" config status.showUntrackedFiles no; echo n > "$tmp/own/new"
check "hidden untracked files are still found" 2 "$(land own true)"
git -C "$tmp/own" config --unset status.showUntrackedFiles; rm "$tmp/own/new"

lane mrg mrg.txt x; lane side side.txt x
git -C "$tmp/mrg" merge -q --no-ff -m merge side
check "merge commits are refused" 2 "$(land mrg true)"

lane reb shared mine
git -C "$tmp/reb" rebase -q origin/main >/dev/null 2>&1
git -C "$tmp/reb" checkout -q --theirs shared; git -C "$tmp/reb" add shared; git -C "$tmp/reb" commit -qm mid
mid=$(git -C "$tmp/reb" rev-parse HEAD)
check "an unfinished rebase is refused" 2 "$(land reb true)"
check "and left as it was" "$mid" "$(git -C "$tmp/reb" rev-parse HEAD)"

bash "$here/lanes.sh" 45 >/dev/null; check "fresh lanes are not idle" 0 $?
GIT_COMMITTER_DATE='2020-01-01T00:00:00' git -C "$tmp/a" commit -q --amend --no-edit
touch -t 202001010000 "$(git -C "$tmp/a" rev-parse --path-format=absolute --git-path logs/HEAD)"
out=$(bash "$here/lanes.sh" 45); check "an old lane makes the watchdog exit 1" 1 $?
check "and only that lane is marked" 1 "$(grep -c '^IDLE' <<< "$out")"
echo wip > "$tmp/a/wip file"; bash "$here/lanes.sh" 45 >/dev/null; check "uncommitted work counts as activity" 0 $?
git -C "$tmp/a" add .; bash "$here/lanes.sh" 45 >/dev/null; check "staged work counts too" 0 $?
GIT_COMMITTER_DATE='2020-01-01T00:00:00' git -C "$tmp/repo" commit -q --allow-empty -m old
git worktree add -q "$tmp/young" -b young main; bash "$here/lanes.sh" 45 >/dev/null
check "a new lane on an old commit is not idle" 0 $?
bash "$here/lanes.sh" soon >/dev/null 2>&1; check "a limit that is no number is refused" 2 $?
exit $fails
