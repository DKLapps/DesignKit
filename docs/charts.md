# Charts

Swift Charts patterns for `LineChart` / `BarChart` (multi-series), the `OrbChart` breakdown chart, and mini-charts.

> **Source.** Tenra's `docs/domains/charts.md` (Tenra `74a12c5`). Everything here ships in
> DesignKit: `OrbChart` + `DonutSlice`, `MiniDonut`, the progress family (`ProportionBar`,
> `LinearProgressBar`, `ProgressRing`, `AmountComparisonBar`), the Mini*/Hero* visuals,
> `HeroChartEffects`, `ChartZoomControls`, and since 0.5.0 the trend family — `LineChart`,
> `BarChart`, `ChartSwitcher`, `HeroSparkline`, `Sparkline`, `ChartSelectionBanner` — over a
> generic `ChartPoint` model (see **Trend charts** below). Tenra keeps adapters only
> (`PeriodDataPoint: ChartPoint`, `PeriodChartSeries` → `ChartSeries`).
>
> DesignKit difference: `DonutSlice.from(_:)` / `from(_:baseColor:)` are Tenra adapters over
> DesignKit's generic `DonutSlice.foldingSlivers(_:)` / `opacityStepped(_:baseColor:)`.

## Trend charts: `ChartPoint` + `ChartSeries` *(0.5.0)*

The chart family is generic over the point type:

```swift
// 1. A point: one bucket on the X axis. Only chartLabel is required.
extension MonthStats: ChartPoint {
    var chartLabel: String { key }          // unique category, also the selection key
    var chartAxisLabel: String { short }     // "JAN" under the tick
    var chartTitle: String { full }          // "January 2025" in the banner
    var chartDate: Date? { start }           // first future bucket gets the "Today" marker
}
// …or ChartValuePoint(label:axisLabel:title:date:values:) for plain data.

// 2. A series: how to read and colour a value.
let spending = ChartSeries<MonthStats>(id: "spending", name: "Expenses",
                                       coloring: .solid(AppColors.Status.negative)) { $0.expenses }
let net = ChartSeries<MonthStats>(id: "net", name: "Net",
                                  coloring: .signed(positive: AppColors.Status.positive, negative: AppColors.Status.negative),
                                  baseline: .signed) { $0.net }

// 3. A chart.
ChartSwitcher(dataPoints: months, series: [income, spending], valueFormat: .currency("KZT"))
LineChart(dataPoints: months, series: net)
HeroSparkline(dataPoints: months, series: spending, projectedValue: forecast, markExtremes: true)
Sparkline(dataPoints: months, series: net, height: 24)        // Canvas, for cards/feeds
```

| Piece | Meaning |
|---|---|
| `ChartColoring.solid(c)` | one colour for line, area, points, bars |
| `ChartColoring.signed(positive:negative:)` | colour by sign; the line gradient switches exactly at y = 0; dashed zero rule |
| `ChartBaseline.zero` / `.signed` | Y from 0, or allowed below 0 |
| `ChartValueFormat` | banner + VoiceOver: `.compact` ("75K"), `.currency("KZT")` (`FormattedAmountText`), `.custom { "\($0) km" }`. The Y axis is always compact. |
| `todayText`, `emptyTitle`, `emptyMessage` | texts; defaults are the keys `chart.today`, `chart.empty.title`, `chart.empty.message` |

Several series: `LineChart` overlays them (no fill under the lines), `BarChart` groups them
(`position(by:)`), the banner lists each value under the series' name with a dot (the chart's
legend), VoiceOver reads `name: value` per series.

### Colours for data *(8.27.0)*

A chart's colour does one job, and the job picks the token (`AppColors.Data`):

| Job | What it shows | Token |
|---|---|---|
| Categorical | which series | `categorical(_ index:)`: the eight `series` colours in a fixed order |
| Sequential | how much | `sequential(_ color:step:of:)`: one colour from faint to full (five steps by default) |
| Status | good or bad | `AppColors.Status.*`, with an icon or a label, never a series colour |
| None | "Other", the rest of a total, a target line | `neutral` (the tertiary grey) |

```swift
let series = teams.enumerated().map { index, team in
    ChartSeries<Week>(id: team.id, name: team.name, coloring: .solid(AppColors.Data.categorical(index))) { $0[team.id] }
}
Rectangle().fill(AppColors.Data.sequential(AppColors.accent, step: bucket))   // 0 faintest … 4
```

| Slot | Light | Dark |
|---|---|---|
| 0 blue | `#3B82F6` | `#3B82F6` |
| 1 orange | `#EA580C` | `#EA580C` |
| 2 pink | `#EC4899` | `#EC4899` |
| 3 yellow | `#A16207` | `#CA8A04` |
| 4 cyan | `#0891B2` | `#0891B2` |
| 5 green | `#15803D` | `#16A34A` |
| 6 violet | `#8B5CF6` | `#8B5CF6` |
| 7 rose | `#F43F5E` | `#F43F5E` |

The rules:

1. **Series take the slots in order, never cycled.** A ninth series is `neutral`
   (`categorical(8)`): fold the smallest into "Other" rather than give a hue nobody can tell from
   the first. More than eight is a different chart (small multiples, a top five and the rest).
2. **The colour follows the series, not its rank.** Give a series its index once (its position in
   the full list); a filter that hides some series must not repaint the ones left.
3. **Lines and bars take up to eight, a scatter three.** In a line, a stack or grouped bars only
   neighbours touch, and every pair of neighbours stays apart. In a scatter any two can, and
   only the first three are apart from each other (slots 2 and 7, pink and rose, are close).
4. **Text is never in a series colour.** Values, labels and the legend are text colours; a dot or
   a line beside them carries the series (the selection banner does this).
5. **Sequential is one colour, faint to full.** The steps are the colour's opacity over the card,
   so the faintest stays nearest the card in both themes; nothing at all is
   `Background.containerStrong`, not step 0 (`CalendarHeatmap` draws its days so).

**How the series was chosen.** Steps of DesignKit's own hues, the order picked by search against
the categorical checks of the data-visualisation method (OKLab, the Machado 2009 colour-blindness
simulation): every colour inside the lightness band (OKLCH L 0.43 to 0.78 light, 0.48 to 0.70
dark) with chroma at least 0.10; neighbours at least ΔE 14 apart under protanopia and
deuteranopia (8 is the target) and 16 with full colour vision (15); the first three as far apart
as all pairs; each at least 3:1 off a white and a grey card in light mode and off a dark and a
raised dark card in dark mode. Dark mode takes its own steps of the same hues (yellow and green a
step lighter). `DataColorsTests` pins the values: a change is a decision, re-run the checks first.

### How the trend charts behave *(8.3.0, the owner's audit)*

`LineChart` and `BarChart` share one frame, `TrendChartFrame` (internal): the cache, the
selection, the window, the banner, the axes, the Audio Graph and the motion. Each chart draws
only its marks from a `TrendChartContext`.

- **The current period is selected.** It is the last point that does not start after now (the
  last point when the points have no dates). The banner above the plot always shows the
  selected period; a tap picks another, and a touch that lifts does not clear it (Swift Charts
  reports nil again; the frame keeps the last period it reported). The selected bars are in full
  colour, the others at `ChartMetrics.dimmedOpacity`; the line has a ruler, a halo and a ringed
  dot there.
- **The window is centred on it.** `ChartWindow` puts the selected period in the middle of the
  `visiblePoints / zoom` categories on screen; near the end it adds empty categories after the
  last point (labels with an invisible prefix, no axis text, never selectable), so the latest
  period does not sit against the screen's edge. A series that fits the window is shown whole,
  without padding. The window is set by `chartScrollPosition(initialX:)` when a chart is made,
  so taps move the selection, not the window; a new chart (new periods, another zoom: the
  chart's `.id`) is centred on the selected period again.
- **A period that is not over** (`ChartPoint.chartIsPartial`): its bar fades towards its end,
  the line's stretch into it is dashed (a series of its own, `ChartPartialSeries`) with no fill
  under it (the fill is a monotone curve, the stretch a straight dash: a fill under it bulged
  past the dash), the banner adds "so far" (`chart.partial`). Only the unfinished periods at the end of the series turn the
  line dashed.
- **Motion.** The chart fades in (no scale); the line is traced in (`.chartDrawIn`, 0.7 s, its
  mask taken away once drawn), the bars rise from zero (a data change inside one
  `withAnimation`, which Swift Charts interpolates: no mask, no per-frame work). New values
  under the same periods move the marks (`.animation(chartUpdateAnimation, value: cache.key)`);
  new periods or a zoom cross-fade to a new chart. `ChartSwitcher` turns the entrance off once
  the style changed (`chartPlaysEntrance`), and keeps the selection in its own state.
- **Data read once.** `ChartPointCache` is keyed by a hash of the points (their `Hashable`,
  values included when synthesized) and the series ids, and holds every series' values, the
  titles, the VoiceOver texts, the current and unfinished periods. A tap or a scroll never calls
  a series' value closure. Before 8.3.0 the key was the count and the first and last labels: new
  values under the same labels kept the old Y domain, and the new peak was clipped.
- **What the charts add** *(8.3.0, the owner's list)*:
  - `ChartSeries(better:)`: the banner's change ("↗ +12.4%", from the period before, from the
    forecast while a period is not over, none from a period at or below zero) reads green the
    better way and red the other; the series' best finished period is a record (a sparkling
    "Record" pill, `cache.recordIndex`, at least three finished periods).
  - `ChartSeries(projected:)`: the forecast of an unfinished period. A pale bar up to it behind
    the bar so far; a dotted `RuleMark` from the value to a hollow ring on the line; "Forecast"
    in the banner. Read for unfinished points only (`cache.projected`).
  - `ChartSeries(comparison:)`: the same period a cycle before. A pale wider bar behind each bar
    (`BarMark(stacking: .unstacked)` on both, so they overlay instead of stacking), a thin pale
    dashed line (a series of its own, `ChartComparisonSeries`); "A year ago" in the banner.
  - `ChartReferenceLine`: a dashed `RuleMark(y:)`; its pill is drawn by `chartOverlay` at
    `proxy.position(forY:)` at the plot's leading edge (`proxy.plotContainerFrame`, the visible
    plot: in a chart that scrolls, `plotFrame` is the whole scrolled plot), over the older
    periods rather than the current one, so it stays put while the plot scrolls under it; pills
    of lines closer than a pill's height stack. `.average()` is the series' average over finished
    periods (`cache.finishedAverage`). Bars past a line with `aboveColor` take that colour.
  - `marksExtremes`: dots on the highest and lowest finished period (`cache.maxIndex`,
    `minIndex`), above a bar's end (`PointMark.offset(y:)`).
  - A picked stretch: `chartXSelection(range:)` next to `chartXSelection(value:)` (both, or one
    overrides the other). Long press and drag; the bounds map to indices through
    `labelToIndex` (a `String` range is ordered by the alphabet, not by the axis). The banner
    sums it up by `ChartSeries.rangeSummary` until the next tap; bars outside it step back.
  - `followsScroll`: both ends padded with empty categories so every point can reach the
    middle, and an odd window (12 → 11) so its middle is a period's centre, not the gap between
    two; `chartScrollTargetBehavior(ChartPeriodSnap)` brings the scroll to rest on whole
    periods (the plot's width over the window). `chartScrollPosition(x:)` takes a binding whose
    getter returns what Swift Charts last set and whose setter works out the middle period.
    ⚠️ Nothing the chart reads may change while it scrolls: the first version made the middle
    period the selection, every new period redrew the chart, the redraw set the scroll
    position again and the chart shook under the finger, while the selected dot stayed behind.
    Now `ChartFollowState` (`@Observable`) holds the middle period, and only the banner
    (`ChartFollowedBanner`) reads it; the leading label and the window are
    `@ObservationIgnored`. The period under the ruler is selected on the chart, as a finger
    selects one *(8.4.0, the owner's call)*: the ring in its halo on each series' value, the bar
    in full colour among bars stepped back (glowing in dark mode), the axis label in semibold,
    the ruler in the series' colour (`followedRulerWidth`). The selection is
    `ChartFollowState.restingIndex`, which follows the middle period only once the scroll has
    been still for `followRestDelay` (`restAfterScroll()`, 450 ms, past the snap): the redraw
    then finds the scroll at rest on a whole period, where the binding's leading label is
    exactly the scroll position, so nothing moves. Meanwhile the marks scroll with the chart.
    8.4.0 drew them over the plot at the ruler (`ChartFollowedMarks`) instead: they rode with
    the ruler, off the line and off the bar while the chart moved (the owner's second check,
    8.4.1). **8.5.0: the scroll's exact offset is the truth.** The chart's scroll view is a
    SwiftUI `HostingScrollView` (measured on the simulator), so `onScrollGeometryChange` gives its
    offset and content width: `ChartWindow.place(of:)` turns them into the point under the ruler
    (`round(offset / period)` with the leading padding, a period being the content over the
    categories: 955 pt over 34, a hair off the plot's 309 pt over 11) and the leading category
    (the one the edge is in, half a point of slack). The banner follows that point,
    `onScrollPhaseChange(.idle)` (or `followRestDelay` without phases, a tap's scroll) moves the
    selection. ⚠️ The binding's setter stores that leading category, never Swift Charts'
    report: at rest the edge sits exactly between two categories, Swift Charts reports the one
    before, and SwiftUI re-applies a binding whose value differs from the offset (the probe: an
    offset set by hand went back to the binding's label). Storing the report made a redraw at
    rest slide the chart back a period (builds 64 and 65); 8.4.2's settle on the snap's target
    fixed the banner but not the slide. A programmatic `setContentOffset` runs the snap but
    never calls the binding's setter. Pinned by `ChartWindowPlaceTests`. A picked stretch keeps the accent
    ruler. A tap brings its period to the ruler
    (a bump of `scrollRequest`, so the getter is read again); a zoom opens on the followed
    period (`followedLabel`).
  - `ChartDisplayOptions` + `.chartDisplayOptions(_:)`: the person's extras in the environment
    as a binding (an app keeps it in `@AppStorage`). `TrendChartOptions.applying` puts it over
    the chart's parameters: the `.average()` lines go and one per series comes back when
    `.average` is on; `marksExtremes`, `followsScroll`, `showsForecast` and `showsComparison`
    follow it. `ChartSwitcher` shows `ChartOptionsMenu` by its zoom (`Toggle`s in a `Menu` that
    stays open). Hidden forecasts and comparisons leave the Y domain too
    (`cache.forecastRange`, `cache.comparisonRange` apart from `yMin`/`yMax`).
  - `BarChartLayout.stacked`: `BarMark` without `position(by:)` stacks the series; the Y axis
    spans `cache.stackedMax` / `stackedMin`; the banner leads with the total.
  - Dark mode: `shadow(color:radius:)` on the line marks and the selected bars, a shadow on the
    selected dot.
  - New periods play the entrance again: the bars' `risenKey` is the labels' hash, and
    `ChartDrawInModifier(replayKey:)` draws the line in again when it changes.
- **`MiniBars`** *(8.3.0)*: a feed card's row of bars in a `Canvas` (MiniBarPair's grammar: muted
  grey bars, one in colour, rounded tops on a hairline baseline), optional labels under them
  resolved once per draw with `context.resolve`. Decorative for VoiceOver.
- **`CalendarHeatmap`** *(8.3.0)*: days in a `Canvas` (a week per column, Monday or Sunday first by
  the calendar), five steps by the quartiles of the days with a value, a horizontal scroll view
  that opens on today (`defaultScrollAnchor(.trailing)`), a tap picks the day under it. Not Swift
  Charts: a few hundred cells as marks would be a heavy chart for a grid. The grid sits
  `HeatmapMetrics.ringRoom` inside the Canvas on every side *(8.4.0)*: a Canvas clips what it
  draws to its bounds, and the selected day's ring, drawn outside its square, was cut on the
  first and last columns and the bottom row while the room was padding outside the Canvas.
- **VoiceOver.** One element per value: the period's title (with the series' name when there are
  several) and the value in the chart's format; fills, rules and halos are hidden. The Audio
  Graph (`ChartAudioGraph`) reads the same titles and values.

Tenra's insight series map onto this: spending / avg-daily → `.solid(destructive)`, income →
`.solid(success)`, cash flow → `.signed(success, destructive)` + `.signed`, wealth →
`.solid(accent)` + `.signed`, line width 2.5.

### The hero value under the finger *(9.5.0)*

`HeroValueChart(dataPoints:series:title:valueFormat:periods:period:)` is a screen's one number
over its line, edge to edge, like the best finance apps' home screens.

- **Scrub.** Press and hold the line (0.12 s, so a swipe still scrolls), then drag: the value
  rolls to the point under the finger (`FormattedAmountText` for `.currency`, `numericText`
  otherwise), each new point plays `HapticCue.select`, a ruler follows, the line and fill after
  the finger dim to 30 %, the change reads from the period's first point to that point and the
  point's `chartTitle` shows beside it. Letting go returns to the last point.
- **Periods.** `periods:` titles in a row of capsules under the line; the picked one slides
  (`matchedGeometryEffect`). The app swaps `dataPoints` when `period` changes. The line is
  resampled to 96 points (`HeroValueChartGeometry.samples`), so any period's line morphs into
  any other's with `AppAnimation.chartUpdateAnimation`.
- **Colour.** A `.solid` series keeps its colour; a `.signed` one takes the colour of the change,
  green when it is good news (`ChartSeries.better`).
- **Drawn with paths**, not Swift Charts, so the scrub keeps the display's rate. The last point
  pulses; under Reduce Motion it does not and the line changes at once.
- **VoiceOver.** One adjustable element: swipe up and down to step through the points, each read
  as its title and value.

### A route's height *(9.7.0)*

`ElevationProfile(_:distanceText:elevationText:onScrub:)` is a route's height along its length,
for a trip's or a hike's sheet under its map.

- **Grades.** Each stretch between two points is filled by its steepness, whichever way it goes:
  under 8 % `Status.positive`, under 15 % `Status.warning`, steeper `Status.negative`
  (`ElevationProfileMetrics.steepGrade`, `.verySteepGrade`). Neighbouring stretches of one grade
  join (`ElevationProfileGeometry.stretches`).
- **Scale.** The highest and the lowest point at the side, the start and the length under it;
  a flat route still gets 20 m of height so a few metres don't look like a mountain. Defaults
  read metres and kilometres or feet and miles by the region (`Measurement`).
- **Scrub.** Press and hold (0.12 s), then drag: a ruler and a dot follow, a capsule reads the
  point's height and distance, each point plays `HapticCue.select`, and `onScrub` gives the
  screen the point (to move a dot on the map), `nil` on letting go.
- **VoiceOver.** One adjustable element of 20 steps along the route, each read as its distance
  and height.

### A line over another *(9.34.0)*

`OverlayLineChart(points:comparison:projectedEnd:length:…)` draws one line over the one it is read
against, with paths (`OverlayLineGeometry` is the arithmetic).

- **Scale.** X is `length:`; the height spans every line, the projected end, the marks and always
  zero, so income minus spending goes below it. The fill runs to zero from both sides.
- **Scrub.** Press and hold (0.12 s), then drag, as `HeroValueChart` and `ElevationProfile` do: a
  swipe that starts on the chart still scrolls the page. The nearest whole position where any
  line is goes to `selection:`, each one plays `HapticCue.select`, a ruler stands there with a dot
  on each line (a hollow one on the projected way), and `selection` is nil again when the finger
  lifts or the system takes the touch away (gesture state, not `onEnded`, which a cancelled gesture
  never calls). On a pushed screen add `.backSwipeFromEdge()`.
- **Labels.** Centred on their place, moved inside at the plot's ends. The current one always
  stays, then the first and the last, then the rest where they fit; at accessibility sizes only
  those three.
- **Marks.** Beside the step, right of it when there is room, inside the plot, clear of the lines'
  ends and of each other, off the line where it can be.
- **Motion.** The line is traced in once (`chartAppearAnimation`); new values under the same number
  of points move it (`chartUpdateAnimation`), another number cross-fades. None of it under Reduce
  Motion or `.designKitMotion(false)`.
- **VoiceOver.** One element, adjustable with `selection:`: the app's text for the last point, and
  for each position a swipe up or down moves to.

## 2026-07 charts refactor — rename map

Feature-bound names replaced with reusable ones (old → new; grep for the new name):

| Old | New |
|---|---|
| `SpendingOrbChart` | `OrbChart` (renders income breakdowns too) |
| `PeriodLineChart` + `IncomeExpenseLineChart` | `LineChart` (multi-series; income/expense = `series: [.income, .spending]`) |
| `PeriodBarChart` + `IncomeExpenseBarChart` | `BarChart` (multi-series, grouped via `position(by:)`) |
| `PeriodChartSwitcher` / `IncomeExpenseChartSwitcher` / `PeriodTrendChartSwitcher` | `ChartSwitcher` |
| `PeriodLineChartSeries` | `PeriodChartSeries` (kept the Period prefix — bound to `PeriodDataPoint`) |
| `BudgetProgressBar` | `LinearProgressBar` (also renders health scores) |
| `BudgetProgressCircle` | `ProgressRing` |
| `ExpenseIncomeProgressBar` | `AmountComparisonBar` (now built on `ProportionBar`) |

`ChartZoomControls` extracted to its own file (also hosts the shared `ChartStyle` bar/line enum). `ChartDisplayMode` deleted (dead code).

### Multi-series period charts (the 4→2 merge)

`LineChart` and `BarChart` take `series: [ChartSeries<Point>]` (single-series convenience inits exist; Tenra maps its `PeriodChartSeries` onto them in its adapters). The income/expense overlay is NOT a separate chart: it is `[income, spending]`, two series.

- Marks always pass `series: .value("Type", series.id)` + `stacking: .unstacked` (line) / `position(by:)` when grouped (bar).
- The banner is generic: one `ChartSelectionBanner.Entry` per series (with its name since 8.3.0), so any combination of series works.
- Selection halos: multi-series skips zero-valued points (halo at the baseline reads as noise; before 8.3.0 it skipped negative ones too); single-series always highlights.
- A series is one value: `ChartSeries(id:name:coloring:baseline:lineWidth:better:rangeSummary:value:projected:comparison:)` carries everything a chart reads; nothing else switches on it.

`ChartSwitcher` (segmented bar/line picker + `ChartZoomControls`; zoom and, since 8.3.0, the selected period live here, passed down as bindings) wraps the pair everywhere: InsightsSummaryDetailView (`[.income, .spending]`, default `.bar`), InsightDetailView periodTrend details (single series, default `.line`). Charts no longer own a zoom toolbar — standalone use gets `.constant(1.0)`. The length of a period (week, month) is the app's global granularity, not the chart's: zoom only changes how many periods fit on screen.

### Y-domain headroom (peak clipping)

⚠️ Both full-size charts pad the Y domain by **~6% of the span** (and below the floor when the domain goes negative) — without it the peak `PointMark`/bar top sits exactly on the plot edge and renders clipped. Keep the headroom when touching `fullYDomain`.

⚠️ **Gradient styles must use the UNPADDED envelope, not the padded domain.** `lineStyle`/`areaStyle` gradients resolve against the mark's own bounds (the raw data envelope) — computing the cashFlow `zeroRatio` from the padded `fullYDomain` shifts the green→red transition above the true zero line (renders as a red band over y=0 when negatives exist). `LineChart.fullChart` passes `styleEnvelope = min(yMin,0)...max(yMax,1)` to the style builders and the padded `domain` only to `chartYScale`.

### Progress components & entrance animation

`ProportionBar` (base two-segment primitive), `LinearProgressBar` (percentage + overshoot), `ProgressRing`, `AmountComparisonBar` (ProportionBar + amount labels) all share the sweep-from-zero entrance pattern: `@State` display value + `onAppear`/`onChange` + Reduce Motion → `.linear(duration: 0)`.

⚠️ **`animatesOnAppear: false` in lazy containers** (`AmountRow`'s limit ring, `ProgressRingTile`, the `MetricCard` feed) — `onAppear` re-fires each time a lazy row re-materialises during scroll, replaying the sweep. Detail screens and one-off cards keep the default `true`.

**`ProgressRing` color model** — a static full-circle "trajectory" `AngularGradient` (green ≤45% → warning by 80% → destructive at 100%; over-budget = warning→red) revealed by the animated `trim`. The tip color tracks the fill level continuously with zero interpolation code — do NOT reintroduce threshold-snapped solid colors; gradient stops are progress fractions and must NOT be tied to the animated display value (stops aren't animatable).

**`ProgressRing` trim-start inset** — round stroke caps protrude half a lineWidth beyond the trimmed path, so a trim starting at 0 bleeds counter-clockwise past 12 o'clock and paints the green start cap over the red arc tip at ~100% (2026-07 bug). The trim start is inset by `(lineWidth / 2) / (π × size)` (clamped to `end / 2` so tiny progress still renders) — do NOT "simplify" it back to `.trim(from: 0, ...)`.

## Native Scroll Pattern

Use **native `chartScrollableAxes`** instead of wrapping `Chart{}` in `ScrollView`:

```swift
.chartScrollableAxes(.horizontal)
.chartXVisibleDomain(length: visibleCount)
.chartScrollPosition(x: $binding)  // OR .chartScrollPosition(initialX: ...)
```

Better per-frame than `ScrollView { Chart }` with `defaultScrollAnchor`.

## Bleed-to-Edge Scrollable Charts

Scrollable charts must be **bleed-to-edge** — without `.screenPadding()` on parent, otherwise plot area is clipped and the first point sticks to the screen edge. Apply padding to header/list neighbours, NOT to the chart itself.

On a card *(8.24.0)* (`cardStyle()`, padded as a card is) `LineChart`, `BarChart` and `ChartSwitcher` keep to the card's padding: on the page their banner, their controls and the plot's axis stand `AppSpacing.lg` in from the screen's edge (`chartPageInset`), on a card that inset is the card's own, so the banner's title and the axis line up with the rest of the card, as `CalendarHeatmap`'s do. Before, the two insets added up: a bar chart's title stood twice as far in as a heatmap's on the next card.

## Gesture Conflicts

### MagnifyGesture vs NavigationStack swipe-back

⚠️ **`MagnifyGesture` conflicts with NavigationStack swipe-back** — on detail pages, do NOT use pinch zoom. Replace with `+/-` buttons.

If `MagnifyGesture` is unavoidable, attach `.simultaneousGesture(...)` so native chart gestures (selection) aren't intercepted.

### Horizontal paging vs swipe-back

⚠️ **For swipeable horizontal paging inside a pushed detail, use `TabView(.page(indexDisplayMode:))`, NOT a custom horizontal `DragGesture`.** A `DragGesture` fights the NavigationStack edge swipe-to-go-back (the user gets inconsistent paging vs. dismiss). TabView paging consumes content-area horizontal swipes; edge-back still works from the screen edge. Precedent: `PagedCategoryBreakdownView` in `InsightDetailView.swift`.

### Adding a series

A new series is a `ChartSeries` value (id, name, colouring, baseline, value closure) — no
switches to touch. In Tenra, a new `PeriodChartSeries` case needs one more arm in its
`chart` mapping (exhaustive switch, compiler-checked).

### Custom tap selection blocks scroll

⚠️ **Custom tap selection blocks scroll on `chartScrollableAxes` charts**: `chartOverlay { Color.clear.contentShape(...) ... }` absorbs touches at SwiftUI hit-testing layer, before gesture arbitration — `simultaneousGesture` / `onTapGesture(coordinateSpace:)` don't help.

For tap selection on scrollable charts use **only** `chartXSelection(value:)`.

## Chart Selection

### value + range simultaneously

`chartXSelection(value:)` + `chartXSelection(range:)` together — **value=tap, range=long-press-drag**, no conflict.

⚠️ **Both bindings must be set simultaneously**, otherwise one overrides the other.

### `chartScrollPosition(x:)` requires non-optional `Plottable`

For `String?` wrap via `Binding<String>` with fallback to initial label.

### Setter race during range-selection

⚠️ Apple calls `chartScrollPosition.setter` during `chartXSelection(range:)` drag → if scroll position controls dynamic Y → bars jump.

**Solution**: block setter and **freeze dynamic Y** while `selectedRange != nil`.

## Multi-Series AreaMark

`AreaMark` **stacks by default** — for overlay (income vs expense) you need `series:` PLUS `stacking: .unstacked` together.

Without `series:`, two areas merge into one zigzag-series between x-points.

## Axis Labels

### Which labels show *(8.3.0)*

```swift
let labels = ChartAxisLabels(cache: cache, anchorIndex: cache.currentIndex, selectedIndex: selected,
                             visibleCount: window.visibleCount, alignsTrailingEdge: …,
                             chartWidth: chartWidth, yDomain: domain, fontSize: axisFontSize)
Chart { … }.chartCategoryXAxis(labelMap: cache.axisLabels, labels: labels)
```

Until 8.3.0 the X axis used `AxisValueLabel(collisionResolution: .greedy(minimumSpacing: 6))`:
Swift Charts dropped every label that collided with another or overflowed the chart's edge, so
the gaps were uneven and a period (often the last one) had no date under it at all; the owner
found it on a device. Now `ChartAxisLabels` measures the widest label (Inter `caption2` at the
person's text size, once per dataset) against the width of a category (the chart's width, from
`onGeometryChange`, less the Y axis' labels, divided by the categories on screen), draws every
`step`-th label counted from the current period (so it always has its label), always draws the
selected period's label in semibold (a neighbour closer than a step gives way), and passes the
labels to `AxisMarks(values:)` with `collisionResolution: .disabled`, so none is dropped. On a
chart whose last point sits at its trailing edge, a last label wider than its category is
anchored `.topTrailing` (it ends at its tick) instead of being cut by the chart's frame.

8.4.0, after the owner's check on a device: that last label reaches a whole label's width back
from its tick, so a neighbour needs `1.5 × label + gap` of room, not a step (the current month
ran into the one before); `HeroSparkline`'s projection arrow is labelled only when it clears the
last label (`appending(_:width:)`); and the axis writes text only for the labels it chose and
never an empty category's key (`ChartAxisLabels.text(for:in:)`): a scrolling chart showed a
label under every category, the padding after the current period as "chart-padding-…".

### Initial position: the selected period in the middle *(8.3.0)*

```swift
let window = ChartWindow(labels: cache.labels, centerIndex: selected, zoomScale: zoomScale)
Chart { … }
    .chartXScale(domain: window.categories)          // labels + empty ones after the last
    .chartXVisibleDomain(length: window.visibleCount)
    .chartScrollPosition(initialX: window.leadingLabel)
```

Until 8.3.0 the window opened on the last `visibleCount` points, so the latest period sat
against the screen's right edge. `chartXVisibleDomain(length: N)` for category axis shows N
categories regardless of frame width — no `GeometryReader` needed; derive `visibleCount` from
`zoomScale` only.

### `chartScrollPosition(initialX:)` is stable

For one-shot trailing-anchor when no other re-anchor sources exist (static yDomain, no `chartScrollPosition(x: $binding)`).

The `x: $binding` form re-anchors viewport on body re-eval — caused "x-axis flips on tap" bug.

## Category X-axis Order

⚠️ **First-occurrence across marks in declaration order.**

Lock via `chartXScale(domain: dataPoints.map { $0.label })` AND put conditional/selection marks AFTER `ForEach(dataPoints)`. A selection `RuleMark` declared first silently reorders the axis (tap-flips-date bug).

## Conditional Styling

`AnyShapeStyle` for conditional gradient/color on `LineMark.foregroundStyle()` — allows switching between solid and `LinearGradient` without overload conflicts.

## Selection Banner Anti-Jump

`LineChart` and `BarChart` always show their banner (8.3.0), so nothing comes and goes and the
plot never moves. `HeroSparkline`'s banner still comes and goes: it sits in a fixed slot
(`chartBannerSlotStyle`) with an opacity transition, 64 pt at the default text size and scaled
with Dynamic Type (`@ScaledMetric`; a fixed 56 pt before, less than the banner itself).

## Reusable Components

### ChartZoomControls

`ChartZoomControls(zoomScale: $zoomScale, range:)` — `+/-` buttons with step ×1.5, own file `Charts/ChartZoomControls.swift` (also hosts `ChartStyle`). Used in `ChartSwitcher` (picker left, zoom right in HStack). The owner keeps the magnifiers (8.3.0 audit): the dates follow the app's global granularity.

### Chart support (internal)

The trend charts share `Charts/ChartSupport.swift` and `Charts/TrendChartFrame.swift`:

- `ChartPointCache` — keyed by a hash of the points and the series ids: labels, titles, every series' values and VoiceOver texts, label→index, label→axis label, yMin/yMax, today label, the current period, the unfinished ones
- `rebuildChartCacheIfNeeded(_:points:series:format:)` — one O(N) pass per data change, the only place the value closures run
- `ChartWindow` — the window centred on a period, with empty categories after the last point
- `TrendChartFrame` — the frame of `LineChart` and `BarChart` (selection, window, banner, axes, Audio Graph, motion)
- `.chartCategoryXAxis(labelMap:)` / `.chartCompactYAxis()` (about four values, a dashed grid)
- `.chartXLabelSelectionWithFeedback($selectedValueLabel)` (HeroSparkline; haptic via `HapticManager.selection()`)
- `.chartBannerSlotStyle(animationKey:)` (HeroSparkline's banner that comes and goes)
- `.chartSelectionAnnouncement(_:)` + `chartAnnouncementText(...)`, `chartBannerEntries(...)`, `ChartAudioGraph`
- `ChartMetrics` — the sizes, opacities and dashes in one place

A new chart in DesignKit plugs into these — don't reimplement inline.

### Body-time cache priming

`let _ = rebuildCacheIfNeeded()` at the top of `body` runs synchronously before any cache-reading getter.

⚠️ **`.onAppear` fires AFTER the first body-eval** — cold cache returns defaults on the first frame.

### ChartSelectionBanner

`ChartSelectionBanner(title:note:entries:format:)`: one `Entry(value:color:showsDot:label:)` per
value (dotted and named when a chart has several series, 8.3.0). Capitalises the title's first character; `note` follows it in the secondary
colour ("so far"); `format` as in the charts. Values roll from one period to the next
(`numericText`). `ChartSelectionBannerSkeleton(values:)` is its placeholder.

## Compact Mode

⚠️ **No compact mode** on `BarChart` / `LineChart` / `ChartSwitcher`.

For insight-feed compact charts use **Canvas-based** `MiniSparkline` / `MiniDonut` (~50× cheaper to instantiate than Apple Charts).

**Insight mini-visuals & `Insight.cardVisual`** (2026-07 visual refresh): generators set a purpose-built `InsightCardVisual` (`barPair` / `halfGauge` / `ring` / `donut` / `budgetBars` / `milestoneGauge`) with ready-to-draw values; `InsightsCardView.miniChart` renders it and falls back to the legacy detailData-derived chart when nil. `cardVisual` is part of `Insight ==` (value-based equality gotcha). Shared visual grammar: **solid fill = fact, translucent/dashed = forecast (`barPair(isProjection:)`, `LinearProgressBar(projectedPercentage:)`), muted gray = comparison base, tick = norm/target marker (limit tick = destructive)**. All minis are **centered in their 120pt card slot** (2026-07 UX pass — MiniBarPair used to right-align). `MiniBarPair` — pairwise was/now metrics (MoM, YoY, price increase, subscription growth, spending forecast). `MiniHalfGauge` — value vs norm tick on a RELATIVE scale `max(value × 1.15, norm × 2)` (spike, large tx, savings rate vs 20%, budget headroom spent-vs-budget) **plus an absolute mode** (`maxValue:`, no tick — the health score card, mini sibling of HeroHalfGauge's absolute mode); it is NOT a % -of-limit ring — that's `ProgressRing` (absolute scale, now with optional `showsTrack`; the `.ring` cardVisual case is currently unused by generators — budget headroom moved to `.halfGauge` because a ring next to the wealth donut read as a second donut). `budgetBars` — up to 3 thin `LinearProgressBar`s (overspend shows top-3 offenders; projectedOverspend passes `projectedPercentage` → forecast mode: scale `max(projected, 110)`, translucent projection segment, destructive limit tick at 100%). `MiniMilestoneGauge` — discrete segmented scale with target tick (emergency fund months, 3 of 6). `.sparkline(points:series:projectedValue:markExtremes:)` — MiniSparkline with generator-shaped points (NO card-side tail slice): dashed projection tail + hollow endpoint (projectedBalance), min/max extreme dots over FULL history (period records), custom per-category points (categoryTrend — points MUST carry real axis labels; HeroSparkline plots them on a category x-axis where empty labels collapse into one category). `MiniProportionBar` (`.proportionBar([DonutSlice])`) — stacked composition bar (recurring total: top-3 + other); flat bar, not a second donut, so adjacent feed cards stay visually distinct. All Canvas-based (no Apple Charts in feed cards), text-free (localization-free, `accessibilityHidden` — card text carries semantics).

**Hero visuals & the wow toolkit** (2026-07 visual refresh, detail screens): `InsightDetailView.heroChartSection` renders a full-size hero from the SAME `cardVisual` payload the feed mini draws — **every mini has a DEDICATED hero component, never the Mini\* view scaled up**: `HeroHalfGauge` (also the health-score hero, absolute 0–100 mode with `zoneTicks`; tap replays the sweep), `HeroBarPair` (tap a bar → its amount in a `Tooltip` above it, 2.0.0), `HeroMilestoneGauge` (tap replays the fill wave), `HeroSparkline` (real Swift Charts view — tap selection + `ChartSelectionBanner` like LineChart, plus dashed projection tail to a synthetic "→" category and min/max extreme PointMarks; non-scrollable, needs `currency`), `HeroProportionBar` (animated stacked bar + tappable legend rows: color dot / name / share % / amount — the legend is what makes the composition readable; labels/amounts are data-driven, no localization keys). All heroes take **`entranceDelay`** — `InsightDetailView` passes 0.5s so entrance animations start AFTER the zoom `navigationTransition` settles (animating during the transition made the hero visibly jump the moment the push completed; do not set it back to 0). Shared effects live in [HeroChartEffects.swift](../Sources/DesignComponents/Progress/HeroChartEffects.swift): `chartGlow()` (colour-matched blurred self-copy underlay — OrbChart's orbShadow generalised; static blur, follows trim/shape animations for free), `materialize(delay:)` (spring pop + sharpen-out-of-blur, Reduce-Motion aware), `glassBar(cornerRadius:)` (iOS 26 Liquid Glass, no-op fallback). Layer discipline: data = thin crisp elements, wow = soft underlays; NEVER animate a blur radius per-frame. **`HeroHalfGauge(style: .bleed)`** *(4.2.0)*: a circle wider than the view, of which only the top `span` degrees (130 by default) show, so the arc runs out past both edges and is cut there; the view takes the width it is offered (put it edge to edge, without `.screenPadding()`) and its height follows from that width (`BleedGaugeGeometry`: radius = width / (2·sin(span/2)), capped at a 560 pt arc on wide screens). 0 and the maximum sit just inside the edges so the knob (a white disc a little wider than the stroke, the colour inside, a soft shadow) always shows whole; the sweep moves the knob along the arc. Zones and the norm are thin notches cut through the track and the arc (`destinationOut`, so the background shows through). Drawn in one `Canvas` (one layer, so a glass card cannot blend it). `tone: .onColor` draws a white arc and a translucent white track for a coloured background (no glow); `.onSurface` keeps the arc's colour and glow. `ScoreGaugeCard(style: .hero)` is built on it. **On colour** *(4.5.0)*: inside `.heroBackground(color)` in dark mode (design-system.md, "Hero background"; in light mode it is a pale tint and the heroes draw as on the page, 4.5.1) every hero reads `\.heroTone == .onColor` and draws in white: `HeroHalfGauge` (without an explicit `tone:`), `HeroBarPair` (a white bar, the earlier one translucent white), `HeroSparkline` (a white line over a white fade, white points, translucent white axes via `chartCategoryXAxis(labelMap:tone:)` / `chartCompactYAxis(tone:)`), `HeroMilestoneGauge` (white segments on translucent white, a white target), `HeroProportionBar` (segments in white a step fainter after the largest, the legend in white). `ChartSelectionBanner` keeps its glass card, which reads on colour; `HeroSparkline` writes its value there in the text's colour, in dark mode and on the pale tint of light mode (`\.heroOnPale`) *(8.4.0: a green value on a green hero could not be read)*. Gauge/bar heroes stay text-free (header/formula card carries numbers); HeroSparkline's banner and HeroProportionBar's legend surface data-driven values only. `ring`/`budgetBars`/`donut` payloads deliberately have NO hero (their details already render full-size sections).

**`MiniSparkline` shows the recent tail, not the full series** (2026-07): `InsightsCardView.sparklineTail` slices `.periodTrend` points to the last 12 weeks / 12 months / 8 quarters before passing them in — the full all-time series at 120×60pt renders as noise, and one historical outlier flattens recent dynamics (y-domain follows the visible slice). The DETAIL view still receives the full series (insights.md contract — don't move the slice into the generators). The sparkline also draws a "you are here" dot on the last point (plot rect inset by `endDotRadius`) and, for `.cashFlow` with negatives in range, a dashed zero baseline.

(`ChartDisplayMode` was dead code and deleted in the 2026-07 charts refactor.)

## Breakdown Chart (OrbChart)

⚠️ **`DonutChart` is gone** (retired from Tenra 2026-07, removed from DesignKit in 1.0) — [`OrbChart`](../Sources/DesignComponents/Charts/OrbChart.swift) is the full-size category/subcategory breakdown chart (a blended glass "orb" + thin perimeter arcs + centred `%` labels). `DonutSlice` and its slice-shaping helpers (`foldingSlivers` — merge <5% into "Other", drop a <3% tail; `opacityStepped`) live in that file now, NOT a `DonutChart.swift`. `MiniDonut` still backs compact feed charts.
- **Params**: `showLabels`, `centerIcon` (white glyph in the sphere centre) + `showsCenterIcon`, `size`, `animatesOnAppear`.
- **Motion highlight**: `CMMotionManager` device-motion drives the specular glint. No Info.plist usage string needed (only pedometer/activity require one); Simulator `isDeviceMotionAvailable == false` → static no-op; neutral pose captured on first reading. 30 Hz updates isolated in a child view so only it invalidates.
- **Staggered entrance**: one `@State` flip + per-layer `.animation(anim.delay(i·step), value: entered)` — see the SwiftUI note in [gotchas.md](gotchas.md).

## Mini-Charts in Scroll Feeds

⚠️ **Mini-charts in scroll feeds → Canvas, not `Chart{}`**: Apple Charts per-card instantiation hitches `LazyVStack` section materialization at ~5ms per chart.

For compact sparklines/donuts inside cards, use `Canvas`-based components:
- [MiniDonut.swift](../Sources/DesignComponents/Progress/MiniDonut.swift)
- [Sparkline.swift](../Sources/DesignComponents/Charts/Sparkline.swift) (Tenra's former MiniSparkline)

## Performance Anti-Patterns

### Animation on hot paths

⚠️ **`.animation(value:)` on scroll/zoom-dependent state = hot-path catastrophe**: every scroll event triggers spring → animation accumulation → lag. Apple Charts already smoothly interpolate — no spring needed on top.

### `String(localized:)` in body

⚠️ **`String(localized:)` in hot-path body of chart = anti-pattern**: each scroll frame recreates the localized string. Cache in `@State` / `static let` outside `body` or use stable string keys for `position(by:)`.

### Heavy work per render

Anything per point (a value closure, `chartTitle` with a `DateFormatter`, a `Dictionary` build,
an amount's text) goes into `ChartPointCache`, built once per data change; otherwise a tap or a
zoom redoes it for every point. Tenra's average-daily series computes calendar days in its value
closure: before 8.3.0 every tap ran it three times per point (area, line, point marks).
