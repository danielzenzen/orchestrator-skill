# Project wiki

A small, linked, LLM-maintained wiki (in the spirit of Karpathy's "LLM wiki"): every worker reads the pages of what it
touches before work and writes what it learned after work, in the same commit. Knowledge then survives sessions,
compaction and model changes.

## Layout

```
wiki/
  README.md      rules (this file, adapted)
  index.md       list of all pages, one line each
  <kind>/<slug>.md   one page per entity: platforms, customers, modules, countries, data sources …
  topics/<slug>.md   cross-cutting themes: a rule set, an ongoing effort, a recurring problem
```

## Page shape

```markdown
# <Name>
<!-- facts:start --> generated facts from registers, never edited by hand <!-- facts:end -->

## Summary
Two to five lines: what it is, why it matters to the project.

## Learned
- 2026-03-14: <what was found, with evidence link>. <consequence>.

## Open
- <what is not known or not done yet, and who would settle it>
```

## Rules

- Registers (CSV/YAML of entities) are the source of truth; generated blocks come from them via a script, and a check
  in CI keeps pages and registers in step.
- "Learned" entries are dated and specific; replace wrong ones, mark superseded ones. No change logs.
- "Open" holds research state and gaps. Issues are for product work, not for research status.
- Every brief lists the wiki pages to read first and asks for the "Learned" lines as part of done.
