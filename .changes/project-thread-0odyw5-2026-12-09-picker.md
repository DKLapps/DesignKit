---
bump: minor
---
The icon picker speaks Phosphor: under `DesignKitTheme.symbols = .phosphor` it offers only the symbols with a Phosphor pair, one per Phosphor icon, with the same groups and search in eleven languages. Under Apple's symbols nothing changes.

### Added

- `IconCatalog.offeredGroups(in:)` and `IconCatalog.offeredFrequentlyUsed(in:)`: the groups and the "Frequently Used" row a symbol set offers, the app's `DesignKitTheme.symbols` by default. Under `.phosphor` the first symbol of each Phosphor icon in catalog order keeps it, about 350 of the 551.
- `IconCatalog.search(_:groupTitles:in:)` returns only the symbols the set offers; the set is the app's by default, so a call without it follows the app.
- A Phosphor pair for 149 more symbol names, every name of the picker's catalog now has a row in `Icons/phosphor/symbols.json` (41 stay Apple's, `null`). The catalog grows by 107 icons, to 479.

### Changed

- `IconPicker` under `.phosphor` shows the symbols the set offers and skips a group left empty. A symbol a person picked before that the set leaves out still draws, as Apple's symbol. A target that does not link `DesignKitPhosphor` draws every symbol as Apple's, so its picker offers the whole catalog.
- Under `.phosphor`, the 149 newly paired names draw as Phosphor wherever DesignKit draws them. The compiled symbol catalog grows with the 107 new icons, from about 21 MB to about 27 MB (`Assets.car` of `DesignKitPhosphor`, only in the targets that link that product).

### Migration

Nothing to change: `IconPicker` follows `DesignKitTheme.symbols`. An app that builds its own picker from `IconCatalog` moves to the set-aware calls:

```swift
// before
IconCatalog.groups, IconCatalog.frequentlyUsed
// after
IconCatalog.offeredGroups(), IconCatalog.offeredFrequentlyUsed()
```
