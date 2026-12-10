---
bump: minor
---
A card inside a grey card no longer merges with it, and the toolbar's "More" button draws its three dots again under Phosphor.

### Changed

- Under `SurfaceStyle.fill`, a `cardStyle()` card that lies inside another card (a `StatsStrip`, a card in a `FormSection`) draws an opaque `systemGray5`, a step darker than its parent in light mode and a step lighter in dark, instead of the same grey; `.surfaceBackground` on it is that grey, so knockouts match (a `MonthCalendar` or a chart's selection banner inside a card). Glass cards are unchanged.

### Fixed

- `ellipsis` keeps Apple's symbol under `.phosphor`: Phosphor's `dots-three` drew a few points wide as a `Menu` label in a toolbar. `ellipsis.circle` keeps its Phosphor pair.
