---
bump: minor
---
Larger type on an iPad and a Mac, and the assistant's tab in line with the others in a sidebar.

### Added
- `.largeScreenTypeSize()`: one step of Dynamic Type more on a page regular in both directions (an iPad), two on a Mac running the iPad app, which draws it at 77 %. Every `AppTypography` style grows with it; a phone, a narrow split and Slide Over keep the person's size. Apply it once, on the app's `TabView`. `LargeScreenTypeSize` holds the steps.
- `CreatureGlyph.symbol`: the glyph as a custom symbol (`designkit.creature` in DesignComponents' resources), sized and tinted like Apple's symbols.

### Changed
- `CreatureTabLabel` shows `CreatureGlyph.symbol` in place of a 26 pt template image. In the sidebar of an iPad or a Mac its icon and title now line up with the other tabs; in a tab bar the glyph is sized like the symbols beside it.

### Gallery and tooling
- `scripts/build_creature_symbol.py` writes the symbol from `CreatureGlyphMetrics`; CI's symbol catalog step checks it is up to date.
