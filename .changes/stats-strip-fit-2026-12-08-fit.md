---
bump: minor
---
Counters and facts that keep their size: a `StatsStrip` moves to two columns where it used to shrink a number, and a `MetaLine` moves a fact to the next line where it used to break it mid-word. A `StatsStrip` can also carry what its counters sum up, such as a progress bar, in the same card. A picture hero fades into the page, and a chart on a card keeps to the card's padding.

### Added

- `StatsStrip(items:header:)`: a header over the counters, in the same card, as wide as the card and leading: a progress bar, a line of totals. `StatsStrip(items: counters) { LinearProgressBar(value: 0.64) }`.

### Changed

- `StatsStrip`: the numbers keep one size. While each number fits its column at full size the counters stand side by side as before; once one does not, they take two columns, the last alone and centred under an odd count, where the wide number shrank (down to 60%) beside its neighbours. A number shrinks only where even half the card is too narrow for it. The numbers of a row line up, and so do their captions. In Platina "53 h 50 min" shrank beside "15%"; a trophy's "Ultra Rare" beside "Gold" now takes two columns on a narrow phone.
- `StatsStrip` under VoiceOver: a counter is read from its number ("42, days outdoors"), or from its caption when it has an `info:` tip, which follows it as a button of its own, as before.
- `MetaLine`: facts that do not fit on one line go on as few lines as they fit, each whole: a fact moves to the next line with the ones after it, and a line starts without a dot. They squeezed into one line and broke mid-word ("Sil-ver", "9.2% of / players"). Only a fact wider than the line wraps. With `.lineLimit(1)` on the line it stays one line, as before.
- `.heroBackground(picture:)`: the hero's foot fades into the page. Under its content the hero keeps 64 pt (`HeroPictureMetrics.fade`) where the blurred picture fades into the page, eased at both ends; it ended on the page with an edge. Nothing lies on the foot, so the hero is 64 pt taller and needs no bottom padding of its own.
- `LineChart`, `BarChart` and `ChartSwitcher` on a card keep to the card's padding: their banner, their controls and the plot's axis lose their own inset from the screen's edge there, so the banner's title and the axis line up with the rest of the card, as a `CalendarHeatmap`'s do. In Platina's profile the bar chart's title stood twice as far in as the heatmap's below it. On the page they are as before.

### Gallery and tooling

- `.heroBackground(picture:)`'s page: a note on the foot.
- `StatsStrip`'s page: a header toggle, the case "A long number", and do and don't on short numbers.
- Snapshot tests `statsStripTwoColumns`, `statsStripWithHeader` and `metaLineWraps`; unit tests for when the counters take two columns (`StatsStripLayoutTests`) and for the order of a `MetaLine`'s ways onto lines (`MetaLineWrapsTests`).
