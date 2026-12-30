---
bump: minor
---
A line chart over the line it is read against: this month over the last one day by day, or the money left until payday.

### Added

- `OverlayLineChart(points:comparison:projectedEnd:length:…)`: a line with a soft fill to zero over a grey comparison, solid or dashed, a dotted way to a projected end, vertical steps with small texts beside them (`marks:`), a thin line at zero and labels under the plot. Values may be negative.
- With `selection:` it is read under a finger (press and hold, then drag, so the page still scrolls) and by VoiceOver: the nearest whole position, a tick on each, back to the last point when the finger lifts.
- `OverlayLineChartSkeleton(height:showsAxis:)` and `OverlayLineChartMetrics.height`.
- `MiniBars(barWidth:)`: a few values as a small chart, with a date under each wide bar.

### Changed

- `MiniBars`: the labels under the bars read at 4.5:1, the coloured one's in `AppColors.readable(color)`.

### Gallery and tooling

- Charts has a page for `OverlayLineChart`: a month and the way to payday, with cases from life.
