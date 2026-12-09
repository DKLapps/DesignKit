---
bump: minor
---
The Phosphor catalog moves out of DesignSupport into a product of its own, `DesignKitPhosphor`, so only the targets that turn Phosphor on carry its 21 MB. An app and each of its extensions that keep Apple's symbols are about 21 MB smaller again.

### Added

- The `DesignKitPhosphor` library product: the Phosphor symbol catalog, resources only. A target that sets `DesignKitTheme.symbols = .phosphor` links it; `DesignKitSymbols` finds it by name, so no code imports it.
- `DesignKitSymbols.isCatalogLinked` says whether the target links the catalog.

### Changed

- The `DesignKit` product no longer carries the Phosphor catalog: an app and each extension that links only `DesignKit` are about 21 MB smaller than with 8.29.0.
- Under `.phosphor`, a target that does not link `DesignKitPhosphor` draws Apple's symbols (a debug build logs it once). `DesignKitSymbols.bundle` is the catalog's bundle when it is linked and `Bundle.main` otherwise.

### Migration

An app that turns Phosphor on adds the `DesignKitPhosphor` product, from the same package reference, to its app target and to each extension that sets `DesignKitTheme.symbols = .phosphor` (widgets, a Live Activity):

```yaml
# XcodeGen
dependencies:
  - package: DesignKit
    product: DesignKit
  - package: DesignKit
    product: DesignKitPhosphor
```

In an Xcode project: the target's General tab, Frameworks, Libraries, and Embedded Content, add `DesignKitPhosphor`. An app that keeps Apple's symbols changes nothing.

### Gallery and tooling

- The Gallery links `DesignKitPhosphor`; CI's size step reports the catalog's bundle and fails if DesignSupport carries an asset catalog again.
- `scripts/build_symbols.py` writes the catalog to `Sources/DesignKitPhosphor/Resources/Symbols.xcassets`.
