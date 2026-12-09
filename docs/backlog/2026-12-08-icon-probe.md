---
status: blocked
type: research
priority: 2
size: m
created: 2026-12-08
updated: 2026-12-09
needs-owner: "look at the Phosphor Probe page in the Gallery (TestFlight 8.25.0, build 161) and choose: Phosphor, another set, or stay on SF Symbols"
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
- the Gallery's Foundations → Phosphor Probe page shows them next to Apple's: weights and scales,
  in text, rows, a real tab bar, a menu, a toolbar and the symbol effects;
- a Gallery build with the page is in TestFlight and the owner has looked at it;
- the snapshot `phosphorNextToApple` is recorded, and the comparison page shows Apple's symbols
  from `appleSymbolSheets`.

Notes: the first, second and fourth conditions are met: the probe's Gallery is in TestFlight as
8.25.0 (161), and the comparison page shows Apple's symbols next to the four sets. The branch is
a probe and is not merged as it is; what the owner decides goes into the plan's phase 1. Findings
are in the plan ("Как подключать").
