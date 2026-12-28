#!/usr/bin/env bash
# Merge queue for lanes that share one repository: rebase, check, push, one lane at a time.
# Run it inside a lane's worktree:  bash land.sh <check command...>     e.g.  bash land.sh npm test
#
# The check runs AFTER the rebase. Two lanes can each be green on their own branch and still break main together.
# Exit: 0 landed, 1 check or push failed, 2 wrong use, 3 rebase conflict, 4 queue timeout.
# Settings: LAND_BRANCH (default main), LAND_REMOTE (origin), LAND_TIMEOUT (seconds to wait in the queue, 3600),
#           LAND_CHECK_TIMEOUT (seconds the check may take, 1800; needs `timeout`, on macOS from coreutils).
# Files ignored by git are visible to the check but never land. Needs git 2.31 or newer.
set -uo pipefail

branch=${LAND_BRANCH:-main}
remote=${LAND_REMOTE:-origin}
wait_max=${LAND_TIMEOUT:-3600}
check_max=${LAND_CHECK_TIMEOUT:-1800}
say() { echo "land: $*" >&2; }

ready() {
  local d
  for d in rebase-merge rebase-apply MERGE_HEAD CHERRY_PICK_HEAD; do
    [ ! -e "$(git rev-parse --git-path "$d")" ] || { say "a rebase, merge or cherry-pick is unfinished here"; exit 2; }
  done
  [ -z "$(git status --porcelain --untracked-files=normal)" ] || { say "commit your work first, the worktree is not clean"; exit 2; }
}

[ $# -gt 0 ] || { say "no check command given, nothing lands unchecked"; exit 2; }
command -v flock >/dev/null || { say "flock is missing (macOS: brew install flock)"; exit 2; }
common=$(git rev-parse --path-format=absolute --git-common-dir) || exit 2
ready

# All worktrees of a repository share this directory, so they share the lock.
# 9>&- below: a process that a hook or the check leaves behind must not keep holding the queue.
exec 9>"$common/land.lock"
say "waiting for the queue"
flock -w "$wait_max" 9 || { say "still blocked after ${wait_max}s, see who holds $common/land.lock"; exit 4; }
ready  # the lane may have changed while it waited

git fetch -q "$remote" "$branch" 9>&- || { say "fetch failed"; exit 1; }
base=$(git rev-parse FETCH_HEAD)
# A rebase would silently drop what exists only in a merge commit.
[ -z "$(git rev-list --merges "$base..HEAD")" ] || { say "this lane has merge commits, rebase it on $branch instead"; exit 2; }
if ! git rebase -q "$base" >&2 9>&-; then
  code=1; [ -z "$(git ls-files -u)" ] || code=3
  git rebase --abort 9>&-
  [ $code = 3 ] && say "conflict with $branch, resolve it in this lane and run again" || say "rebase failed, see above"
  exit $code
fi
sha=$(git rev-parse HEAD)

say "checking the rebased result: $*"
limit=$(command -v timeout || command -v gtimeout) || { limit=; say "no timeout command, a hung check would block the queue"; }
${limit:+"$limit" "$check_max"} "$@" 9>&- </dev/null || { say "check failed or took over ${check_max}s, nothing was pushed"; exit 1; }

# Push exactly what was checked.
[ "$(git rev-parse HEAD)" = "$sha" ] && git diff --quiet HEAD || { say "the check changed the code, nothing was pushed"; exit 1; }
git push -q "$remote" "$sha:refs/heads/$branch" 9>&- || { say "push rejected, nothing landed"; exit 1; }
say "landed $(git rev-parse --short "$sha") on $branch"
