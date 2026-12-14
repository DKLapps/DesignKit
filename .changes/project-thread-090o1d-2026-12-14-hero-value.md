---
bump: minor
---
The first piece of the wow plan: a screen's hero value that lives under the finger.

### Added
- `HeroValueChart(dataPoints:series:title:valueFormat:periods:period:)`: a big value over its full-width line. Press and hold, then drag: the value rolls to the point under the finger, each point ticks, the line after the finger dims. A period picker under it morphs the line to the new period. `HeroValueChartSkeleton(showsPeriods:)` is its placeholder.

### Gallery and tooling
- Charts: a `HeroValueChart` page with periods, a series where less is better and its skeleton; snapshot tests in light, dark and large text.
- docs/plans/2026-12-14-wow-ui.md: the nine directions of the wow plan and their three waves, with a task for each wave.
