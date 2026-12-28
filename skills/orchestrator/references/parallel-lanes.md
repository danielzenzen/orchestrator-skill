# Parallel lanes

A **lane** is one worker with one brief in its own git worktree and branch. Read this page when more than one lane
runs. Scripts are in `scripts/`; run them with `bash`, from inside the repository.

## Before starting a lane

1. **Memory first.** Check free memory (`free -h`, macOS: `memory_pressure`). `max_parallel` is a ceiling, not a
   target: with less than about 2 GB free, start nothing. If it happens twice, lower
   `max_parallel` and log it. When memory is short, close landed lanes first; a reviewer or message handler gets the
   next free slot before a new brief does. More lanes than `max_parallel`: let them finish, start none.
2. **No shared files.** Two lanes that need the same file run one after the other. Wiki lines are the exception:
   lanes only append, and a conflict there keeps both sides.
3. **Own worktree:** `git worktree add ../<repo>-<id> -b <id>`.

## Landing: one at a time

Green on its own branch says nothing about green together. No lane pushes to main by itself. You review the result, then run
the queue from that lane's worktree. It rebases, runs the check on the rebased result and pushes exactly that:

```bash
bash <skill>/scripts/land.sh <targeted check command>
```

| Exit | Meaning | Do |
|---|---|---|
| 0 | Landed | Close the lane |
| 1 | Check or push failed | Back to the lane, with the output |
| 2 | Not ready: uncommitted work, merge commits, unfinished rebase | The lane tidies up |
| 3 | Conflict with main | The lane resolves it, then lands again |
| 4 | Queue blocked | Find the process that holds the lock |

- **Does a push to main deploy?** Find out before the first landing and write it into `decisions.md`. If it does,
  every landing is a release: at night only what a logged decision allows, and the check you pass to the queue is the
  full suite, not the targeted tests.
- Several lanes finished: smallest overlap first, risky ones last.
- Your own commits (decisions, status) go through the queue too.
- After the round run the full suite once. Red: find the commit with `git bisect`, revert it, reopen its brief.

## Finished, but waiting for the owner

Some work is done and still must not land: deploy workflows, dropped columns, deleted data, money, anything outsiders
see. That is its own state, **held**.

1. Split it: what is safe lands now, the rest stays on its branch.
2. Have a fresh strong-tier worker review the held part.
3. List it in `next-session.md` under "Waiting for the owner": the question, your recommendation, how to undo it.
4. Carry on with other work. If your harness asks a human before it closes or messages a worker, that also waits:
   list it and go on. Wake the owner only for damage that grows while they sleep.

A sentence in a prompt does not stop an agent. Where the host allows it, back the gate with branch protection,
required reviewers or a deploy approval that no agent holds the rights for.

## Messages: keep your context for judging

- Workers write long results to `work/reports/<id>.md` in the **main checkout**, not in their worktree. Put the
  absolute path in the brief and `work/reports/` in `.gitignore`. The message is one line: `<id> done | blocked | question: …`
- From about ten lanes on, put a small-tier **message handler** in between. It reads everything and passes on only
  questions, blockers, broken promises and finished lanes. It decides nothing.
- A lane that changes something others rely on (an interface, a schema, a format) names the lanes it affects. You or
  the handler tell them.
- At about 60 % context, write state to `next-session.md`: lanes, landing order, held items, open questions. Then
  compact or hand over. At 80 % it is already late.

## Watchdog: hung looks like busy

`bash <skill>/scripts/lanes.sh 45` lists every worktree with the minutes since its last change and exits 1 if one is
idle. Put it on a schedule. **Idle is a reason to look, not a verdict:** a lane that reads or tests changes no files.

1. Look at the worker's output and processes. A long test is fine.
2. It waits for a prompt, or repeats itself: replace it now.
3. Unclear: one message, ten minutes. No answer: replace it.
4. Before replacing, stop it and save its work: `git status`, add its files by name (no secrets), commit as "wip". Then give the new worker the brief and that
   branch.

## Gaps found on the way: write a todo, don't wander off

A worker that finds something outside its brief writes it down (title, place, why it matters) in its report and goes
on. You turn it into a brief for a later round, or drop it with a reason.

If it already changed files that belong to another lane: take that commit out of its branch, keep it on a branch of
its own, and let the lane that owns the files decide. If the commit mixes both, the worker splits it first.

## Closing a lane

Landed → "Learned" lines are in the wiki → `git worktree remove <path>` → branch deleted → session closed → next brief
from the queue, after the memory check.
