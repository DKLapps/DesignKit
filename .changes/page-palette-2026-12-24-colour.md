---
bump: minor
---
A whole page in a picture's colour, as an album's page in Apple Music: the page, the accent and the text by the picture, with the contrast counted.

### Added

- `PagePalette`: the page a picture makes (`page`, `accent`, `onAccent`, `isDark`, `colorScheme`, `isPictureTopLight`). A light picture makes a light page in light mode and a dark one in dark mode; a dark picture a dark page in both. Main text is at least 7:1, the accent and the label on it 4.5:1, secondary text 4.5:1 on a dark page and 3:1 on a light one.
- `PagePalette.make(from:colorScheme:)` for a `CGImage`; `.load(key:url:colorScheme:)` and `.cached(key:colorScheme:)` for a photo shown by key, through `DesignKitPhotoLoader`, the answer kept; `reads(_:)` tells whether a cut-out title logo reads on the page.
- `.pagePalette(_:)` draws a screen with it: `DSButton`, filter chips, `ChipPicker`, `LinearProgressBar`, `SectionHeader`, an accent `Icon`, `.surfaceBackground`, frosted cards, the tab bar. Nil changes nothing. `EnvironmentValues.pagePalette` reads it.
- `.accentOnPage`: a shape style, the palette's accent on such a page and `AppColors.Text.action` elsewhere.
- `DesignKitTheme.secondaryText = .readable`: `AppColors.Text.secondary` a step darker in light mode, 4.5:1 on the page and on a card, where the system's grey is 3.4:1. The default, `.system`, draws as before.

### Changed

- `.heroBackground(picture:)` under `.pagePalette(_:)` flows into the page's colour instead of black, its text white or black by the page, and the bar's items go by the picture's top. Without a palette it is drawn as before.

### Fixed

- `LiveSessionBar`: the clock keeps to one line, and at the accessibility text sizes the detail gives it its room.

### Gallery and tooling

- Effects has a page for `.pagePalette`, with dark, light and warm pictures and the page as a screen.
