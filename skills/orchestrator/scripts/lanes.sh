#!/usr/bin/env bash
# Watchdog view: every worktree of this repository, and how long ago a file or commit last changed in it.
#   bash lanes.sh [idle minutes, default 45]
# Exit 1 if a lane is IDLE, so a scheduled check can react. IDLE is a reason to look, not proof that a lane hangs:
# a lane that reads or runs a long test changes no files.
set -uo pipefail

limit=${1:-45}
case $limit in ''|*[!0-9]*) echo "lanes: minutes must be a number" >&2; exit 2 ;; esac
now=$(date +%s)
idle=0
mtimes() { xargs -0 stat -c %Y 2>/dev/null || true; }
stat -c %Y / >/dev/null 2>&1 || mtimes() { xargs -0 stat -f %m 2>/dev/null || true; }

git rev-parse --git-dir >/dev/null || exit 2
printf '%-6s %8s %6s  %-28s %s\n' STATE MINUTES FILES BRANCH WORKTREE
first=1
while IFS= read -r line; do
  case $line in worktree\ *) dir=${line#worktree } ;; *) continue ;; esac
  # The first entry is the main checkout, not a lane.
  if [ $first = 1 ]; then first=0; continue; fi
  [ -d "$dir" ] || { printf '%-6s %8s %6s  %-28s %s\n' GONE - - - "$dir"; continue; }
  last=$( { git -C "$dir" log -1 --format=%ct
            # logs/HEAD: when this worktree was created or last committed, however old its base commit is.
            (cd "$dir" && { git ls-files -z -m -o --exclude-standard; git diff --cached --name-only -z
                             printf '%s\0' "$(git rev-parse --git-path logs/HEAD)"; } | mtimes); } | sort -n | tail -1)
  files=$(git -C "$dir" status --porcelain | wc -l | tr -d ' ')
  minutes=$(( (now - last) / 60 ))
  state=ok
  if [ "$minutes" -ge "$limit" ]; then state=IDLE; idle=1; fi
  printf '%-6s %8s %6s  %-28s %s\n' "$state" "$minutes" "$files" "$(git -C "$dir" branch --show-current)" "$dir"
done < <(git worktree list --porcelain)
exit $idle
