---
status: done
type: research
priority: 2
size: m
created: 2026-12-08
updated: 2026-12-09
branch: claude/icon-probe
plan: archive/plans/2026-12-08-icon-set-design.md
pr: 139
---
# Icon set probe: 20 Phosphor icons as custom symbols

Why: the owner wants another icon set in place of SF Symbols in every app (2026-12-08). Before the
pipeline and the API, the owner judges Phosphor on a phone: its weights next to Inter, in a tab
bar, menus, rows, at large text, with the symbol effects.

Done when:
- the 20 icons of `Icons/phosphor/symbols.json` are custom symbols in the Gallery's asset catalog,
  written by `scripts/build_symbols.py`, and the Gallery builds on CI;
- the Gallery's Foundations → Icons page shows them next to Apple's: weights and scales,
  in text, rows, a real tab bar, a menu, a toolbar and the symbol effects;
- a Gallery build with the page is in TestFlight and the owner has looked at it;
- the snapshot `phosphorNextToApple` is recorded, and the comparison page shows Apple's symbols
  from `appleSymbolSheets`.

Notes: done. The owner looked at Gallery 8.27.0 (166) on a phone and chose Phosphor
(2026-12-09, [decisions/2026-12-09-phosphor-icons.md](../../decisions/2026-12-09-phosphor-icons.md)).
The page stays in the Gallery as Foundations → Icons, with the sources in `Icons/phosphor` and
`scripts/build_symbols.py`; the comparison page's Apple sheets stay on the `claude/icon-probe`
branch. Next: [plans/2026-12-09-phosphor-rollout.md](../plans/2026-12-09-phosphor-rollout.md).
