---
bump: minor
---
DesignKit carries the Phosphor icon set as custom symbols, and an app turns every symbol it draws to Phosphor with one line. Names stay Apple's in code and data; the default stays Apple's symbols, so nothing changes until an app opts in.

### Added

- `DesignKitTheme.symbols` (`SymbolSet`: `.apple` by default, or `.phosphor`), set once next to the accent, and in each extension's entry point (widgets, a Live Activity). Under `.phosphor` every symbol DesignKit draws by name, in `Icon`, its rows, buttons, headers and every other component, is Phosphor's pair for that name, or Apple's symbol where Phosphor has none.
- `Image(symbol:)`, `UIImage.symbol(_:withConfiguration:)`, and `symbol:` in place of `systemImage:` on `Label`, `Button`, `Menu`, `Toggle`, `Tab` and `ContentUnavailableView`: the app's own symbols in its set. `Image(symbol:in:)` draws one set whatever the app's is.
- `DesignKitSymbols.resolve(_:in:)` says what draws a name (`.system` or `.custom`), `DesignKitSymbols.names` lists every name the table knows, and `DesignKitSymbols.bundle` holds the catalog.
- The catalog: 372 Phosphor icons (2.1.1, MIT), each as an outline and a filled symbol set (`ph.<name>`, `ph.<name>.fill`) in every weight and scale, for the 546 symbol names DesignKit, the Gallery, Tenra, Dalada and Platina draw. `.symbolVariant(.fill)` finds the filled set. Symbols animated by layer (`wifi`, `waveform`, `speaker.wave.*`, the radio waves) and the shapes Phosphor lacks (some currency signs, Apple devices) stay Apple's.

### Changed

- An app is about 21 MB larger once installed, and so is each extension that links DesignKit (widgets, a Live Activity): DesignSupport now carries the Phosphor catalog, whatever `DesignKitTheme.symbols` is.

### Migration

An app opts in with one line, and moves its own `systemImage:` calls with the rewrite (a warning in the lint lists the ones left):

```swift
// App.init(), and each extension's entry point
DesignKitTheme.symbols = .phosphor
```

```bash
python3 <DesignKit>/scripts/migrate.py --rules symbols --source <the app's Swift folders> --apply
```

It rewrites `Image(systemName:)` to `Image(symbol:)`, `UIImage(systemName:)` to `UIImage.symbol(_:)` and `systemImage:` to `symbol:` on the system's controls. Siri and App Shortcuts (`systemImageName:`) keep Apple's symbols.

### Gallery and tooling

- The canvas's bar switches the icons between Apple and Phosphor, as it switches the text size; Foundations → Icons shows both sets through the same API, and its new Every symbol page lists each name with its pair, searchable by either name.
- `scripts/build_symbols.py` writes the catalog and its table (`DesignKitSymbols+Table.swift`) from `Icons/phosphor/symbols.json`, imports the SVG sources from the npm package (`--import`) and lists symbol names in an app's code that the table lacks (`--unmapped`). CI checks that the generated files are current and warns about names without a pair in the three apps.
- `designkit_lint.py` warns about `Image(systemName:)`, `UIImage(systemName:)` and `systemImage:` on the system's controls (`system-symbol`, a warning, not an error), and `migrate.py --rules symbols` runs a set of rewrites without a version.
- Snapshot tests: `componentsInPhosphor` (a row, a button, a stat, a header and a tile in Phosphor, light, dark and large text) and `fillVariantFindsTheFillSet`.
