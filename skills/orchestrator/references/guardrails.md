# Guardrails

Adapt the list per project; keep the spirit. Hard rules go into the project's `CLAUDE.md` so every worker sees them.

## Secrets and servers
- Never open, print or commit secret files (`.env`, keys). Filter command output for secrets.
- Server access only for what a logged decision allows (e.g. one read-only health command).

## Other people's systems
- Never bypass access controls: robots.txt, 401/403, logins, bot checks, rate limits.
- Terms of use, imprints or TDM notices that forbid automated use count like a block. Read them before the first
  fetch, in full and in their language.
- Every block found goes into a register in the same step, with reason and evidence, so it can be handled later
  (a request letter, a replacement source). What is not registered is forgotten.
- Be polite per host: pauses, identifiable user agent, only what is needed.

## Outward and irreversible actions
- Mail, posts, payments, sign-ups, publishing under the owner's name: prepare drafts, the owner acts.
- Deleting data: confirm scope first, prefer reversible steps, log it.
- Restarting services: check what long runs would be lost.

## Truth
- Anti-goal of the product stated in `CLAUDE.md` (e.g. "a wrong date shown to users"). Code checks what a model
  produced; the model only copies.
- Never claim done without verification. Report failures with their output.

## Budget
- Use the weekly allowance up to the ceiling in the config; keep the reserve for urgent fixes.

## Docs travel with the change
- Every commit that changes behaviour, commands, settings, schema or sources brings its docs (decisions, wiki,
  READMEs) in the same commit, or a docs commit directly after.
