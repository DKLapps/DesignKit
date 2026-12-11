---
status: done
type: chore
priority: 2
size: m
created: 2026-12-09
updated: 2026-12-09
plan: archive/plans/2026-12-09-phosphor-rollout.md
branch: claude/project-thread-pj71zj
pr: 143
---
# The Phosphor catalog only in the targets that turn it on

Why: since 8.29.0 the Phosphor catalog (`Sources/DesignSupport/Resources/Symbols.xcassets`, 744
symbol sets, about 21 MB compiled in `Assets.car`) ships inside DesignSupport's resource bundle.
Every app and every extension that links the `DesignKit` product carries its own copy, whether
or not it sets `DesignKitTheme.symbols = .phosphor`. Today no app sets it, so Tenra, Dalada and
Platina, and each of their widgets, are about 21 MB heavier for nothing.

Done when:
- the catalog lives in its own target and library product, `DesignKitPhosphor` (resources only,
  no API an app has to call), and `DesignSupport` has no resources; the `DesignKit` product no
  longer carries the catalog;
- `DesignKitSymbols` finds the catalog's bundle by name (`DesignKit_DesignKitPhosphor.bundle`,
  in the places `Bundle.module` looks, as `DesignKitSymbolsTests`' `Fixtures` does): found,
  `.phosphor` draws Phosphor as in 8.29.0; not found, `resolve` returns `.system(name)` for
  every name, so a symbol never draws blank, and a debug build logs once that `.phosphor` is set
  without the product;
- `DesignKitSymbols.bundle` keeps its type and stays public (minor release); a new
  `DesignKitSymbols.isCatalogLinked` says whether the catalog was found;
- the Gallery, `DesignSupportTests` and the snapshot tests link `DesignKitPhosphor`; every
  existing test and snapshot passes unchanged;
- CI's size step reports the catalog's bundle, and an app built with the `DesignKit` product
  alone carries no `Assets.car` from DesignKit (the step checks the DesignSupport bundle has
  none);
- the release note (`bump: minor`) says under `### Changed` that the catalog moved and under
  `### Migration` that an app turning Phosphor on adds the `DesignKitPhosphor` product to the
  app target and to each extension that sets `DesignKitTheme.symbols`; `docs/design-system.md`
  ("The catalog"), `docs/agents.md`, `CLAUDE.md` (Package Layout, host hooks) and step 3 of
  tasks 7 to 9 in the rollout plan say the same.

Notes:
- Why a product and not a package trait: SwiftPM traits switch code and dependencies, not a
  target's resources, and an Xcode project or XcodeGen reference picks products per target,
  which is exactly the per-extension choice needed.
- Why look the bundle up by name: DesignSupport cannot import a target above it, and an app
  should not need a second line next to `DesignKitTheme.symbols`. An explicit hook
  (`DesignKitSymbols.catalog = DesignKitPhosphor.bundle`) is the fallback if the lookup proves
  unreliable on device.
- Safe as a minor now: no app sets `.phosphor` yet (tasks 7 to 9 have not started). Do this
  before Platina, the first app to opt in.
- What stays 21 MB: an app that turns Phosphor on still carries the catalog, and so does each
  of its extensions that links the product. Two later levers, each its own task if wanted:
  drawing fewer variants per set (Semibold to Black are the same bold path four times; the S
  and L scales repeat M), checked with `reducedSetsDrawLikeFullTemplates`; or a dynamic
  `DesignKitPhosphor` framework that the app and its extensions share, so the catalog ships
  once per app.
