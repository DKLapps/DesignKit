---
status: done
type: chore
priority: 3
size: m
created: 2026-12-11
updated: 2026-12-11
branch: claude/project-thread-xxu51g
pr: 152
plan: archive/plans/2026-12-09-phosphor-rollout.md
---
# Phosphor leftovers from the 8.29.0 review

Why: the final review of 8.29.0 deferred a few small things. All of them were still open in
`main` on 2026-12-11, after 8.30.0 to 8.32.0, as a probe through the lint and
`migrate.py --rules symbols` showed. None of them breaks an app today: no app uses the forms
below. But 9.0.0 makes `system-symbol` an error and runs the `symbols` rewrites by default
(docs/archive/backlog/2026-12-11-phosphor-default.md), so the gaps would then stop or break a build.

Done when:
- `designkit_lint.py`'s `system-symbol` rule sees `systemImage:` in `Picker`, `ControlGroup` and
  `MenuBarExtra`, and `SwiftUI.Image(systemName:)` with its module prefix;
- `migrate.py --rules symbols` leaves a call that DesignKit has no `symbol:` overload for as it is,
  with a TODO, instead of writing code that does not compile: `Tab(…, role:)`,
  `Menu(…) primaryAction:`, `Toggle(…, sources:)`, `Image(systemName:variableValue:)` and
  `UIImage(systemName:compatibleWith:)` (or DesignKit gains those overloads); tests in
  `scripts/test_migrate.py` and `scripts/test_designkit_lint.py` cover every form;
- `PhotoStrip`'s remove button keeps its two layers under `.phosphor` (a white circle with the
  cross cut out over the photo): the palette `xmark.circle.fill` loses its second layer in the
  Phosphor glyph today;
- the Gallery's `IconsScreen` draws its own two symbols (the search field's `magnifyingglass` and
  the sheet's Close `xmark`) through `Icon` or `Image(symbol:)`, not `Image(systemName:)`;
- regenerating the catalog (`build_symbols.py`) no longer adds about 8 MB to the git history each
  time, or docs/design-system.md ("Symbol sets") says how to keep a regeneration rare and whole.

Notes: found in the final review of 8.29.0 (plan docs/archive/plans/2026-12-09-phosphor-rollout.md). The
lint's pattern is in `scripts/designkit_lint.py` (`system-symbol`), the rewrites in
`scripts/migrations/symbols.json`, the overloads in `Sources/DesignSupport/SymbolLabels.swift` and
`Image+Symbol.swift`.
