---
bump: minor
---
Larger text on a Mac running the iPad app: `.largeScreenTypeSize()`'s Dynamic Type steps did not reach the text there.

### Added
- `DesignKitTheme.macTextScale`: how much larger every `AppTypography` style is on a Mac running the iPad app or a Mac Catalyst app, `1` by default. `1.25` gives an 18 pt body about 17 pt on the Mac's screen, which draws the app at 77 %. A phone and an iPad never read it.
- `AppTypography.scaled(_:)`: a style's size in points on this device.

### Changed
- `LargeScreenTypeSize.macSteps` is `0`: on a Mac the size comes from `DesignKitTheme.macTextScale`. An iPad keeps its step.
- The `AppTypography` styles are computed properties, so a scale set in `App.init()` reaches them whenever they are first read. Their sizes on a phone and an iPad are as they were.

### Migration
- An app that wants larger text on a Mac sets the scale next to its accent:

```swift
init() {
    DesignKitTheme.accent = .teal
    DesignKitTheme.macTextScale = 1.25
}
```
