---
bump: minor
---
An app's own pictures in place of symbols: a trophy cup drawn as the app's picture in every component that takes a symbol.

### Added
- `DesignKitSymbols.images`: a host hook, `[name: bundle]`. A name in it draws the app's asset of that name, in its own colours, wherever a symbol is asked for: `Image(symbol:)`, `UIImage.symbol(_:)`, `Icon`, and every component's `systemImage:` (`MetaItem.label`, `TimelineMarker`, `Badge`, `SearchablePickerOption`, `AchievementProgressRow`). Set it in `App.init()` and in each extension that shows one.

### Migration
- Nothing changes until an app sets it. To draw a picture of its own where a component takes a symbol: `DesignKitSymbols.images["trophy.gold"] = .main`, then pass `"trophy.gold"` as the symbol.
