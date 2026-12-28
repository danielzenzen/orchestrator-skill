# orchestrator-skill

Starting ten coding agents is easy. Keeping them useful is the work.

This skill turns one agent into the **orchestrator** of a project. It plans the work, starts other agents in their own
git worktrees, checks what they return, lands it one change at a time and remembers what was learned. You decide what
gets built and approve what can't be undone.

It works with Claude Code, opencode, nodeterm and any agent that reads
skills. It grew out of building [Zaungast](https://zaungast.app), a sports finder, mostly with parallel agents on one
computer.

## What goes wrong with parallel agents, and what this does about it

| Problem | Answer |
|---|---|
| Agents overwrite each other | One worktree and one branch per lane, no shared files |
| Every branch is green, main is broken | A merge queue that rebases and tests before it pushes |
| A hung agent looks like a busy one | A watchdog script, run on a schedule, shows how long each lane has been idle |
| Status messages fill the orchestrator's context | Reports go to files, a message handler condenses the rest |
| Agents forget everything | A project wiki, read before the work and extended after it |
| You get asked the same thing twice | A decision log that is searched before every question |
| The expensive model does everything | Strong models plan and review, smaller ones build |
| An agent deletes or publishes something | The skill tells agents to hold such work until a human says yes (see Limits) |

## Install

Claude Code:

```bash
claude plugin marketplace add danielzenzen/orchestrator-skill
claude plugin install orchestrator@orchestrator-skill
```

opencode:

```bash
git clone https://github.com/danielzenzen/orchestrator-skill.git ~/.local/share/orchestrator-skill
mkdir -p ~/.config/opencode/skills
ln -s ~/.local/share/orchestrator-skill/skills/orchestrator ~/.config/opencode/skills/orchestrator
```

Other agents: link `skills/orchestrator/` into their skills folder, for example `~/.agents/skills/`.

## Start

Tell your agent:

> Be the orchestrator for this project.

It creates what is missing: `orchestrator.config.yml` (goal, models, limits), `docs/decisions.md`,
`docs/next-session.md` and `wiki/`. Fill in the goal first. Everything else follows from it.

Start with two or three lanes. Memory usually runs out before ideas do.

## The two scripts

They need bash and git 2.31 or newer. The queue also needs `flock` and `timeout` (on macOS: `brew install flock
coreutils`). You can use them without the
skill.

Run them from inside your own repository:

```bash
S=~/.local/share/orchestrator-skill/skills/orchestrator/scripts
bash $S/land.sh npm test   # in a lane's worktree: queue, rebase, test, push to main
bash $S/lanes.sh 45        # which worktrees have not changed for 45 minutes?
```

`land.sh` pushes to `main`. If a push to main deploys your project, landing is a release.

Tests: `bash tests/scripts_test.sh`

## What is inside

```
skills/orchestrator/
  SKILL.md       the loop, the tiers, the red flags
  references/    parallel lanes, briefs, decisions, wiki, models, guardrails, harnesses
  scripts/       merge queue and watchdog
  templates/     brief, config, decision log, snippet for CLAUDE.md or AGENTS.md
```

## Limits

- Rules in a prompt can be ignored. Put real gates where agents have no rights: branch protection, required reviewers,
  deploy approvals.
- The watchdog sees file changes, not thoughts. Idle means "look", not "kill".
- Parallel agents use tokens quickly. Set the budget ceiling in the config.

## Goes well with

[superpowers](https://github.com/obra/superpowers) for the way of working (spec, plan, tests first, review) and
[ponytail](https://github.com/DietrichGebert/ponytail) for writing only what is needed. The project wiki follows Andrej
Karpathy's idea of a wiki that is written by LLMs. All of them are optional.

## License

[MIT](LICENSE)
