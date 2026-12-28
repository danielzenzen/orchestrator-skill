# Brief: <round>-<letter>: <short title>

**Tier:** strong | medium | small   **Plan:** <path, required for small>

## Goal
<one sentence> — moves <goal metric> because <why>.

## Read first
- `docs/decisions.md` sections: <…>
- Wiki: `wiki/<kind>/<slug>.md`, `wiki/topics/<slug>.md`
- Spec/plan: <paths>

## Scope
- Do: <files, area>
- Don't: <out of scope, files owned by other workers>

## Hard rules for this work
- <access rules, secrets, no outward actions, targeted tests only, …>
- Something outside this brief needs work? Write it under "Found on the way" and leave it alone.
- Simplicity: write only what is needed, reuse what exists, keep validation and error handling.

## Done
- [ ] <checkable result 1, with numbers>
- [ ] Targeted tests: `<command>` green
- [ ] Wiki "Learned (<date>)" lines on the touched pages, same commit
- [ ] Docs travel with the change; pushed to <own branch>, never to main

## Report
In `<main checkout>/work/reports/<id>.md`: what changed, numbers, what is not done, any shortcut you took.

**Found on the way:** <gap, place, why it matters> or "nothing"

Then one message: `<id> done | blocked | question: …`
