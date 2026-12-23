# Package layout

What is in each folder of the repository, which module may import which, and the hooks through which
an app gives DesignKit what it cannot know. Where a component goes among the groups:
[gallery-structure.md](../gallery-structure.md).

```
Sources/
├── DesignTokens/      leaf — colors, spacing, radius, icon sizes, layout (a large screen's
│                      column, 8.13.0; its side column, 8.15.0), typography (Inter), animation,
│                      modifiers, surfaces (SurfaceStyle: glass or a grey fill, 8.12.0), button
│                      styles, AmbientMotionGate, DesignKitTheme, fonts
├── DesignSupport/     → DesignTokens — icons (IconSource/IconStyle/Icon; DesignKitSymbols and
│                      its table of Phosphor pairs, 8.29.0), formatting, haptics,
│                      DominantColorExtractor, host hooks
├── DesignKitPhosphor/ no dependencies — the Phosphor symbol catalog (Resources/Symbols.xcassets,
│                      ~21 MB compiled), its own product so only a target that turns Phosphor
│                      on carries it; DesignKitSymbols finds its bundle by name
└── DesignComponents/  → DesignTokens + DesignSupport — by what a component does (1.13.0,
                       docs/gallery-structure.md): Actions, TextInput, Selection, Amounts,
                       Rows, Cards, Charts, Progress, Feedback, Navigation, Media, Content,
                       Sheets, Effects
Gallery/               showcase app (xcodegen; the .xcodeproj is not in git): Foundations and
                       17 component sections by what a component does (docs/gallery-structure.md);
                       every public component has a ComponentPage — header, preview canvas
                       (light/dark; on the page, in a card or on colour, 8.21.0), controls for
                       its parameters and states (Loading = its skeleton), usage notes;
                       Patterns, whole screens made of the components (8.17.4); the home screen
                       searches the pages and picks an app's preset (accent and surfaces,
                       8.21.0); the canvas switches the app, text size, direction and width, and
                       a page shows its parameters (docs/components.json), the code of its
                       configuration and cases (8.22.3; every page since 8.27.0); iPhone, iPad and
                       Mac; an Updates screen reads CHANGELOG.md; ships to TestFlight
                       (docs/testflight.md)
Gallery/SnapshotTests/ snapshot tests hosted in the Gallery app; references in __Snapshots__
scripts/               snapshot-tests.sh (CI and local runs of the snapshot tests); for the apps
                       (8.9.0): designkit_lint.py (their design and section-rows lint, run from
                       the pinned version), migrate.py + migrations/ (rewrites and TODOs for a
                       major), sync_agents_block.py (docs/agents.md into an app's CLAUDE.md),
                       designkit_strings.py (DesignKit's string keys an app's catalogue lacks)
                       build_symbols.py: Icons/phosphor → DesignKitPhosphor's custom symbols and
                       their table (8.29.0; --import, --unmapped, --check)
                       build_pilot_icons.py: Icons/pilot → the Gallery's own-style pilot
                       symbols (docs/plans/2026-12-11-icon-style-pilot.md)
Icons/                 the icon set's sources: phosphor/ (SVGs by weight, symbols.json = the Apple
                       name → its Phosphor icon or null, LICENSE); build_symbols.py writes them
                       into DesignKitPhosphor (docs/design-system.md, "Symbol sets");
                       pilot/source/ (DesignKit's own icons as centre lines, with fill and
                       tint roles, a pilot)
.github/scripts/       ci_changes.py (CI's What to build job: whether a run needs the macOS
                       jobs), changelog.py (CI's Changelog job, release notes),
                       gallery_coverage.py (CI fails a page without code, 8.27.0), gallery_badges.py (CI's
                       Gallery badges job: each page's `apps:` against Tenra's, Dalada's and
                       Platina's code),
                       components_reference.py (docs/components.md + .json; the release bot
                       writes them), release.py (release notes, the branch check, the release
                       bot; docs/releasing.md)
.changes/              release notes of the PRs not released yet, one file each (docs/releasing.md)
Shaders/               Metal sources (Ripple, EdgeGlow, Grain, Holographic, Dissolve) + build.sh;
                       CI compiles them into the .metallib files in Sources/DesignComponents/
                       Resources/Shaders (.github/workflows/shaders.yml), so apps need no Metal
                       Toolchain (docs/motion.md §6)
Tests/                 swift-testing unit tests (formatting, ExpressionEvaluator, calculator
                       model, contrast, calendars, chart windows, search, shaders, surfaces, …)
                       — run by CI on an iOS Simulator
docs/                  design-system.md, components.md (+ .json, generated), agents.md, charts.md,
                       motion.md, gotchas.md, localization-keys.md, snapshots.md, testflight.md,
                       gallery-structure.md, adoption.md, benchmark.md, migration-X.0.md,
                       domains/ (the apps, this layout); the whole index: docs/README.md
CHANGELOG.md           every release, newest first: what it added and changed, how to move an
                       app to it (the GitHub Release notes and the Gallery's Updates screen)
```

Dependencies only point down the list. One product, `DesignKit`, exports the three layered
modules; consumers `import DesignTokens` / `DesignSupport` / `DesignComponents` as needed. A
second product, `DesignKitPhosphor`, is the icon catalog, linked only by the targets that set
`DesignKitTheme.symbols = .phosphor`.

## Host hooks

Set once in `App.init()`: `DesignKitTheme.accent`, `DesignKitTheme.surface` (8.12.0,
`.glass` or a grey `.fill`), `DesignKitTheme.symbols` (8.29.0, `.phosphor` by default since 9.0.0 or `.apple`; in each
extension's entry point too, each such target linking the `DesignKitPhosphor` product), `DesignKitFonts.registerIfNeeded()`,
`DesignKitLogoLoader.loader`, `DesignKitPhotoLoader.loader` / `.cached` (3.1.0, `RemotePhoto`),
`DesignKitIconPhotos.save` / `.isPhoto` (8.5.0, `IconPicker`'s Photo tab),
`DesignKitCurrencyConverter.convert` / `.convertSync`, `DesignKitLogoCatalog` (the icon picker's
brands). Add a new hook (same shape:
a `public static var` closure/value in `DesignSupport` or `DesignTokens`, documented default)
rather than importing an app type.
