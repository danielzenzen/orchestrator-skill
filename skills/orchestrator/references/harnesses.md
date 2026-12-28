# Harnesses

The skill names **actions**, not tools. This page maps each action to the harness you run in. Check what your
harness offers at the start of a session (list your tools / skills) and use the closest match. If an action has no
match, say so to the owner once and use the fallback.

## Actions the orchestrator needs

| Action | Meaning |
|---|---|
| **spawn worker** | Start a separate agent on a brief, with a chosen model tier, optionally in its own git worktree |
| **message worker** | Send a follow-up or an answer to a running worker |
| **read worker** | See a worker's progress, output or final report |
| **wait for worker** | Get told when a worker is done or needs input, instead of polling |
| **close worker** | End a finished worker and clean up its worktree |
| **short check** | A quick subagent whose answer you need in the same turn |
| **schedule** | Wake yourself later or on a cron (night rounds, check-ins) |
| **browser** | Open and check a web page or local preview |
| **notify owner** | Push a message to the owner's phone or desktop |

## nodeterm (canvas of terminal and agent nodes)

nodeterm installs its own skill `manage-nodeterm-canvas` into every consented agent (Claude Code, Codex, Gemini,
opencode, Copilot, Grok). Read it first; it lists the exact flags. Verbs go through its `nodeterm.sh` shim.

| Action | nodeterm |
|---|---|
| spawn worker | `open-agent` (any CLI agent, model via its flags), `open-claude`, `spawn-team` for several at once, `open-worktree` for a branch; use `--dry-run` first |
| message worker | agent messaging (`write`, `send`/`reply`; `write` asks the human) |
| read worker | Context Link: draw or `link` an edge, then `read` the linked node (transcript, summary or terminal tail); `board`, `list` for the overview |
| wait for worker | status hooks (`waiting`, `wait`): RUNNING / NEEDS YOU badges, unread mark when it goes idle |
| close worker | `close` (asks the human), `close-worktree` |
| short check | the agent's own subagents (shown as cards linked to the parent node) |
| schedule | `/schedule`, `/cron` cards (survive restarts); `/loop` dies with the session |
| browser | `open-browser` / web node |
| notify owner | OS notifications, mobile push, keep-awake while agents work |

Strength: the owner sees every worker and every link on the canvas. Keep the board tidy: one group per round,
`rename` nodes to the brief id (`r12-b`), `arrange` after spawning.

## opencode

| Action | opencode |
|---|---|
| spawn worker | a subagent via the task tool (agents defined in `opencode.json` / `.opencode/agents/` with their own `model`), or a new `opencode run` process in a worktree; inside nodeterm use nodeterm's verbs |
| message / read / wait | subagent result returns to you; for long workers use nodeterm or separate `opencode` sessions and their session files |
| model tiers | map `strong/medium/small` to agents with different `model:` (any provider or router) |
| schedule | system cron or a `/schedule` card in nodeterm |
| browser | a browser MCP server (e.g. Playwright) |

Skills: put this skill in `~/.config/opencode/skills/orchestrator/` (opencode also reads `~/.claude/skills/`).

## Claude Code (CLI, desktop app)

| Action | Claude Code |
|---|---|
| spawn worker | desktop app: start a session (own worktree, model); CLI: `Agent` tool with a model, or `claude -p` in a worktree |
| message / read / wait | desktop: message the session, completion notes arrive by themselves; CLI: subagent result |
| close worker | desktop: archive the session; clean worktrees |
| schedule | scheduled tasks / cron tools, wakeups |
| browser | built-in browser pane or Chrome extension |
| notify owner | push notification tool, Remote Control |

## Fallback (plain terminal, no agent control)

Write each brief to `work/queue/<id>.md`, ask the owner once to start workers on them (one line per worker,
with model and worktree), and have workers write their report to `work/reports/<id>.md`. Check those files instead
of messages.
