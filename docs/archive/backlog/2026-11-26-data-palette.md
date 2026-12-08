---
status: done
type: feature
priority: 3
size: m
created: 2026-11-26
updated: 2026-12-08
branch: claude/focused-noether-pwdn1m
---
# A data palette: AppColors.Data for several series

Benchmark round 4 (Astryx), candidate 13 in [benchmark.md](../../benchmark.md). Astryx has 10 categorical series colours in a fixed order, 9 sequential scales of 5 steps and a neutral for axes. Here the caller passed a series colour (`ChartColoring`), `CalendarHeatmap` took five opacities of one colour, and the eight `AppColors.Data.series` colours failed the colour-blindness check (pink and teal ran together under deuteranopia). Proposed: `AppColors.Data` (`categorical(_:)`, `sequential(_:step:)`, `neutral`).

Done: `categorical(_:)` (the eight series in a fixed order that passes the categorical checks light and dark, a ninth is `neutral`), `sequential(_:step:of:)` (`CalendarHeatmap` draws with it, unchanged), `neutral` (`OrbChart`'s "Other", unchanged); the values pinned by `DataColorsTests`, the rules in docs/charts.md, "Colours for data".
