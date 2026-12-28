# Decision log

The owner's time is the scarcest thing in the project. A decision is asked once and then lives in
`docs/decisions.md`. The orchestrator reads it before every question and before every brief that touches the area.

## Entry format

Newest on top inside its section (sections by area: data, product, website, app, operations, legal, …).

```markdown
| 2026-03-14 | **Exports are CSV, not Excel.** Customers import them into their own tools, and Excel files broke on
large accounts. (Owner: "nobody opens these by hand") | a1b2c3d |
```

- Date, the decision in bold, the reason in one or two sentences, quote of the owner if they gave one, commit.
- Mark own rulings: "Ruling (orchestrator)". The owner may overturn them; then add a new entry, do not edit.
- Overruled entries stay, marked "superseded by <date>".

## What counts as the owner's decision

Ask: taste and brand, money and plans, legal risk, anything sent to outsiders, irreversible deletions, priorities
between goals, exceptions to hard rules.

Decide yourself (and log): order of work, which worker and tier, technical approach inside a spec, how to fix a bug,
when to restart, which gap comes first.

## Before asking

1. Search `decisions.md`, specs and the wiki for the topic.
2. If it is there, follow it. If it is close but not exact, rule by analogy and log the ruling.
3. If you must ask: one question, the options with your recommendation, what changes with each answer.
