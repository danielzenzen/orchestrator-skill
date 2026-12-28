# Model tiers

Three roles, freely mapped to models in `orchestrator.config.yml`:

```yaml
models:
  strong: claude-opus-5-6      # thinks: orchestration, specs, plans, review, risky work
  medium: claude-sonnet-5-6    # creative: design, copy, multilingual reading, prototypes
  small:  claude-haiku-5-5     # executes: written plans, mechanical edits, fixed-rubric checks
```

Any provider works (an inference router, OpenRouter, a local model for `small`); the skill only needs the three
names. How to pass the model when spawning depends on the harness (`references/harnesses.md`): an agent's `model:`
in opencode, the model flag of `open-agent` in nodeterm, the model parameter of a session or subagent in Claude Code.

## Routing table

| Work | Tier | Why |
|---|---|---|
| Plan the round, judge results, rulings | strong | Mistakes here multiply |
| Spec and plan for a feature | strong | The plan carries the design for the small model |
| Executing a plan task by task | small | The plan already decided everything |
| UI, copy, illustrations, naming | medium | Needs taste, not deep reasoning |
| Reading legal pages, docs, sources in many languages | medium | Breadth and languages; a fixed verdict rubric |
| Message handler for many lanes | small | Sorts and condenses, decides nothing |
| Review of a finished branch | strong (fresh context) | Independent read, not anchored on the author |
| Data deletion, migrations, security, money | strong | Irreversible |
| Bulk checks with a fixed yes/no rubric | small | Cheap and parallel; spot-check its output |

## Rules

- Always pass the tier explicitly when starting a worker.
- A small model gets a plan, not a goal. If the plan leaves a decision open, it stops and asks the orchestrator.
- Two failures on one tier → escalate one tier, and note why in the round report.
- Prefer visible workers for long work (sessions, nodeterm nodes: the owner can open and steer them); subagents
  only for short checks whose result you need in the same turn.
