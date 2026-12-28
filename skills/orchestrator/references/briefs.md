# Briefs and workers

## A good brief

- **Goal** in one sentence, and why it matters to the goal metric.
- **Scope**: files or area, what is explicitly out of scope.
- **Read first**: wiki pages, specs, decisions that apply.
- **Hard rules** that apply to this work (access blocks, secrets, no outward actions, no full test suite).
- **Done** = a checkable state: tests named, output file, numbers, pushed commit, wiki "Learned" lines.
- **Report**: one closing summary, no progress chatter; admit shortcuts.
- **Tier** and, for small models, the plan file.

Template: `templates/brief.md`.

## Running workers

- Parallel limit from the config (machines run out of RAM before they run out of ideas; 8 is a common ceiling).
  Heavy test suites run in a few shared slots.
- Writers never share files. Read-only workers may share a checkout.
- One full test suite per round, at the end, by the orchestrator. Workers run targeted tests only.
- Workers push only their own branch. Main is reached through the queue (`parallel-lanes.md`).
- Finished and landed → close, clean the worktree, start the next queued brief when memory allows.
- Before reusing a worker for a new task: write its state to a file, then reset it.
- Stuck: check, save, replace, in that order (`parallel-lanes.md`, Watchdog).
- Night: queue enough rounds to last until morning; scheduled check-ins watch long runs and restart failed services
  when that is allowed by a decision.

## Checking what comes back

1. Read the report as a claim.
2. Look at the diff or output file; count what was promised.
3. Ask directly when the method matters: "Did you read every page in full, or only keyword hits?"
4. Verify the live effect where there is one (deployed page, API answer, published data).
5. Only then tell the owner it is done.
