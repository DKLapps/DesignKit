---
bump: minor
---
A chart's colours by the job they do, and a way out for what leaves the screen.

### Added

- `AppColors.Data.categorical(_ index:)`: the colour of a chart's series `index`, the eight `series` colours in a fixed order, never cycled; a ninth series and on is `neutral`, to fold into "Other".
- `AppColors.Data.sequential(_ color:step:of:)`: step `step` of one colour from faint to full (five steps by default), for an amount: a heatmap's days, ordered buckets. `CalendarHeatmap` draws its days with it, as before.
- `AppColors.Data.neutral`: the grey of what is no series ("Other", the rest of a total), the colour `OrbChart` already gives "Other".
- `AppAnimation.exit` and `MotionBudget.exit`: leaving the screen in 0.2 s, accelerating, without a bounce. `AnyTransition.quickExit(_:)` (`.transition(.quickExit(.riseIn))`) brings a view in on the caller's spring and takes it out on the exit curve.

### Changed

- `AppColors.Data.series` takes a new order and new steps, each with its own dark value: blue, orange, pink, yellow, cyan, green, violet, rose. Neighbours stay apart with colour blindness (the old order ran pink into teal under deuteranopia), and each stands 3:1 off a white, grey or dark card. No app uses it yet.

### Gallery and tooling

- Colours shows the chart colours (the eight series, the neutral, a sequential scale) with a snapshot; Motion plays `exit` beside the springs and `.quickExit(_:)` with `.popIn` and `.riseIn`.
- docs/charts.md, "Colours for data": which token for which job and the rules (order, no cycling, three in a scatter); docs/motion.md, "Leaving".
