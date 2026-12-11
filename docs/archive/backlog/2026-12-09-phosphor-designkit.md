---
status: done
type: feature
priority: 2
size: l
created: 2026-12-09
updated: 2026-12-09
plan: archive/plans/2026-12-09-phosphor-rollout.md
pr: 141
---
# Phosphor icons in DesignKit: the catalog, the symbol set switch, the components

Why: the owner chose Phosphor for every app (2026-12-09,
[decisions/2026-12-09-phosphor-icons.md](../../decisions/2026-12-09-phosphor-icons.md)). The icons
live in DesignKit; an app switches them on with one line, and the names it passes stay Apple's.

Done when:
- every symbol name in DesignKit's, the Gallery's and the three apps' code has a Phosphor pair
  or an explicit `null` in `Icons/phosphor/symbols.json`, and `build_symbols.py --check` runs on CI;
- the catalog is in `DesignSupport`'s resources and `DesignKitTheme.symbols = .phosphor` makes
  every component draw Phosphor, with Apple's symbol where there is no pair;
- `Image(symbol:)`, `UIImage.symbol` and the `symbol:` labels exist, the lint warns about
  `systemName:` and `systemImage:` given to the system, and `migrate.py --rules symbols` rewrites
  an app's calls;
- the Gallery switches the set on the canvas and lists every pair on Foundations → Icons;
- the release is out (a minor version) and its Gallery build is in TestFlight.

Notes: tasks 1 to 6 of the plan. The apps (tasks 7 to 9) are tasks in their own repositories;
the icon picker waits for [2026-12-09-phosphor-picker](../../backlog/2026-12-09-phosphor-picker.md).
