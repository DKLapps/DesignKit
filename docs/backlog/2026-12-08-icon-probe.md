---
status: blocked
type: research
priority: 2
size: m
created: 2026-12-08
updated: 2026-12-09
needs-owner: "look at Foundations → Icons in the Gallery on TestFlight and choose: Phosphor, another set, or stay on SF Symbols"
branch: claude/icon-probe
plan: plans/2026-12-08-icon-set-design.md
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

Notes: the first, second and fourth conditions are met. The page stays in the Gallery as
Foundations → Icons (the owner, 2026-12-09), with the sources in `Icons/phosphor` and
`scripts/build_symbols.py` on main; the comparison page's Apple sheets stay on the
`claude/icon-probe` branch. What the owner decides goes into the plan's phase 1. Findings are in
the plan ("Как подключать").
