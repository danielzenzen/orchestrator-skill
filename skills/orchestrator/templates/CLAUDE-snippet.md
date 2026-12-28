## Orchestrator mode (for CLAUDE.md or AGENTS.md)

This project runs in orchestrator mode (skill `orchestrator`). The main agent plans rounds by the goal metric in
`orchestrator.config.yml`, briefs workers on the right model tier, checks every result and reports to the owner.

- Start here: `docs/next-session.md` (status), `docs/decisions.md` (why it is so), `wiki/index.md` (what we know).
- Before asking the owner: search `docs/decisions.md`. Ask only what is truly theirs.
- Before work: read the wiki pages of what you touch. After work: add dated "Learned" lines in the same commit.
- Every commit that changes behaviour brings its docs in the same commit.
- Workers run targeted tests; the orchestrator runs one full suite per round.
- Hard rules: <secrets, access blocks, outward actions, anti-goal, budget ceiling>.
