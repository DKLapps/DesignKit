//
//  ChartsScreen.swift
//  DesignKit Gallery
//
//  Charts: trends over time (line, bar, switcher, sparklines), the breakdown orb, the
//  selection banner and zoom.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct ChartsScreen: View {
    static let title = "Charts"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        HeroValueChartPage()
        ElevationProfilePage()
        SpendPaceChartPage()
        OverlayLineChartPage()
        ChartSwitcherPage()
        LineChartPage()
        BarChartPage()
        HeroSparklinePage()
        SparklinePage()
        CalendarHeatmapPage()
        OrbChartPage()
        ChartSelectionBannerPage()
        ChartZoomControlsPage()
    }
}

/// The extras a trend chart page can switch on (8.3.0).
private struct TrendExtras {
    var forecast = true
    var lastYear = false
    var average = false
    var limit = false
    var records = false
    var followsScroll = false

    var expenses: ChartSeries<ChartValuePoint> {
        .keyed("expenses", name: "Expenses", coloring: .solid(AppColors.Status.negative), better: .lower,
               projectedKey: forecast ? "expensesForecast" : nil, comparisonKey: lastYear ? "expensesLastYear" : nil)
    }

    var income: ChartSeries<ChartValuePoint> {
        .keyed("income", name: "Income", coloring: .solid(AppColors.Status.positive), better: .higher,
               projectedKey: forecast ? "incomeForecast" : nil, comparisonKey: lastYear ? "incomeLastYear" : nil)
    }

    var distance: ChartSeries<ChartValuePoint> {
        .keyed("km", name: "Distance", coloring: .solid(AppColors.accent), better: .higher,
               projectedKey: forecast ? "kmForecast" : nil, comparisonKey: lastYear ? "kmLastYear" : nil)
    }

    func referenceLines(limit value: Double) -> [ChartReferenceLine] {
        var lines: [ChartReferenceLine] = []
        if average { lines.append(.average(label: "Average")) }
        if limit { lines.append(.value(value, label: "Limit", aboveColor: AppColors.Status.warning)) }
        return lines
    }

    var key: String { "\(forecast)\(lastYear)\(average)\(limit)\(records)\(followsScroll)" }
}

/// The code of the extras (8.22.3): the series and the reference lines as the switches set them.
extension TrendExtras {
    /// `let name = ChartSeries<ChartValuePoint>.keyed(…)`, with the forecast and a year ago as switched on.
    func seriesCode(_ variable: String, id: String, name: String, color: String, better: String) -> String {
        let projected: SwiftCode.Argument? = forecast ? .text("projectedKey", id + "Forecast") : nil
        let comparison: SwiftCode.Argument? = lastYear ? .text("comparisonKey", id + "LastYear") : nil
        let coloring: String = ".solid(" + color + ")"
        let keyed = SwiftCode.call("ChartSeries<ChartValuePoint>.keyed", [
            .positional(SwiftCode.string(id)),
            .text("name", name),
            .labeled("coloring", coloring),
            .labeled("better", better),
            projected,
            comparison,
        ])
        return "let " + variable + " = " + keyed
    }

    /// The income and the expenses series, a declaration each.
    var incomeAndExpensesCode: String {
        let income = seriesCode("income", id: "income", name: "Income", color: "AppColors.Status.positive",
                                better: ".higher")
        let expenses = seriesCode("expenses", id: "expenses", name: "Expenses",
                                  color: "AppColors.Status.negative", better: ".lower")
        return income + "\n" + expenses
    }

    /// `referenceLines: [.average(), .value(…)]`; nil when neither line is on.
    func referenceLinesArgument(limit value: Double) -> SwiftCode.Argument? {
        var lines: [String] = []
        if average {
            lines.append(".average()")
        }
        if limit {
            let line: String = ".value(" + SwiftCode.number(value)
                + ", label: \"Limit\", aboveColor: AppColors.Status.warning)"
            lines.append(line)
        }
        return lines.isEmpty ? nil : .labeled("referenceLines", SwiftCode.array(lines))
    }
}

/// The switches for `TrendExtras`.
private struct TrendExtrasControls: View {
    @Binding var extras: TrendExtras
    var limitLabel = "Limit line (bars past it orange)"

    var body: some View {
        ToggleControl("Forecast for this month", isOn: $extras.forecast)
        ToggleControl("A year ago", isOn: $extras.lastYear)
        ToggleControl("Average line", isOn: $extras.average)
        ToggleControl(limitLabel, isOn: $extras.limit)
        ToggleControl("Records (highest, lowest)", isOn: $extras.records)
        ToggleControl("Selection follows the scroll", isOn: $extras.followsScroll)
    }
}

private struct SpendPaceChartPage: View {
    /// Days of the period gone, today included.
    @State private var day = 12
    /// How fast the money goes, against the even pace (1 = even).
    @State private var speed = 0.85
    @State private var limit = 800_000.0
    @State private var state: SpecimenState = .content

    private static let days = 31

    /// A running total with the ups and downs of real days: a big shop on some, nothing on others.
    private var spent: [Double] {
        let even = limit / Double(Self.days)
        let swings: [Double] = [1.6, 0.4, 0.9, 0, 2.1, 0.7, 1.1, 0.3, 1.4, 0.8, 0, 1.9, 0.6, 1.2, 0.5, 1.0,
                                1.7, 0.2, 0.9, 1.3, 0, 1.5, 0.8, 1.1, 0.6, 1.4, 0.4, 1.0, 1.2, 0.7, 0.9]
        var total = 0.0
        return (0..<day).map { index in
            total += even * speed * swings[index % swings.count]
            return total.rounded()
        }
    }

    var body: some View {
        ComponentPage(
            name: "SpendPaceChart",
            summary: "A budget's pace: what is left to spend, a line of what was left each day falling from the limit, and a dashed even pace from the limit to zero. Above the dashed line the period is on track.",
            since: "9.17.0",
            apps: [.tenra],
            notes: [
                "spent: is the running total at the end of each day so far, today last; days: is the period's length.",
                "The line is the accent while on track, amber when the money goes faster than the even pace, red over the limit.",
                "Under it: how much is left for each day to come, and how many days.",
                "SpendPace is the arithmetic on its own (remaining, perDay, status) for the app's own copy.",
            ],
            dos: [
                "Give it a budget with a period: a month, a week, a trip.",
                "Open the categories or the transactions from it.",
            ],
            donts: [
                "Don't use it for a balance that goes up and down: that is a HeroValueChart.",
                "Don't give it a day's spending instead of the running total.",
            ],
            anatomy: [
                "Title, optional: the period or the budget (`title:`)",
                "Amount: left to spend, or over by, in big type",
                "Limit: “of 800 000 ₸” (`limit:`)",
                "Chart: the dashed even pace, the line of what was left, today's dot (`spent:`, `days:`)",
                "Footer: left a day and days left",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                SpendPaceChartSkeleton()
            } else {
                SpendPaceChart(spent: spent, limit: limit, days: Self.days, currency: "KZT", title: "December")
                    .id("\(day)-\(speed)-\(limit)")
            }
        } controls: {
            StateControl(state: $state)
            StepperControl("Day", value: $day, in: 1...Self.days)
            SliderControl("Pace", value: $speed, in: 0.4...1.6, step: 0.05)
            SliderControl("Limit", value: $limit, in: 100_000...2_000_000, step: 50_000)
        }
    }

    private var code: String {
        if state == .loading {
            return SwiftCode.call("SpendPaceChartSkeleton")
        }
        return SwiftCode.call("SpendPaceChart", [
            .labeled("spent", "runningTotals"),
            .labeled("limit", SwiftCode.number(limit)),
            .labeled("days", "\(Self.days)"),
            .text("currency", "KZT"),
            .text("title", "December"),
        ])
    }

    /// Early in the month, too fast, over the limit, the last day.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Calm start") {
                day = 5; speed = 0.7; limit = 800_000; state = .content
            },
            SpecimenCase("Too fast") {
                day = 14; speed = 1.3; limit = 800_000; state = .content
            },
            SpecimenCase("Over the limit") {
                day = 26; speed = 1.6; limit = 600_000; state = .content
            },
            SpecimenCase("Last day") {
                day = 31; speed = 0.9; limit = 800_000; state = .content
            },
        ]
    }
}

private struct OverlayLineChartPage: View {
    private enum Example: Hashable { case month, payday }

    @State private var example: Example = .month
    /// Today in the month, or the days until payday.
    @State private var day = 12
    /// This month's pace against the last one's, or how much is spent a day.
    @State private var pace = 0.8
    @State private var showsProjection = true
    @State private var isInteractive = true
    @State private var selection: Double?
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "OverlayLineChart",
            summary: "A line over the one it is read against: this month over the last one day by day, or the money left until payday over “if nothing changes”. Press and drag to read any day.",
            since: "9.34.0",
            apps: [.tenra],
            notes: [
                "Points are in X order; two points of one x make a vertical step, and a mark names it.",
                "Press and hold, then drag: a ruler and a dot on each line follow the finger, each whole position ticks and goes to selection:, and it is nil again when the finger lifts. A swipe still scrolls the page.",
                "The thin line stands at the last point, unless the axis names another place as current (today at the start of the way to payday).",
                "Values may go below zero: the fill always runs to zero. The colour is the app's: red below zero is its call.",
                "A label that would run into today's is left out; at accessibility text sizes only the first, the current and the last stay.",
            ],
            dos: [
                "Write the values beside the chart from selection:, today's when it is nil.",
                "Pass accessibilityValue: the day with both values, and hide the amounts in it when the app hides them.",
                "On a pushed screen add .backSwipeFromEdge(), so a drag to the right does not go back.",
            ],
            donts: [
                "Don't use it for periods to compare one by one: that is LineChart or BarChart.",
                "Don't mark every step: name the two or three that matter.",
            ],
            anatomy: [
                "Line: the values so far, a soft fill to zero, a ringed dot on the last one (`points:`)",
                "Comparison: a grey line, solid for what happened, dashed for what would (`comparison:`, `comparisonStyle:`)",
                "Projected end: a dotted way to a hollow ring (`projectedEnd:`)",
                "Marks: small texts beside the steps (`marks:`)",
                "Axis: labels under the plot, today's in the chart's colour (`axis:`)",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                OverlayLineChartSkeleton()
            } else {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text(reading)
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.Text.secondary)
                    chart
                }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Example", selection: $example, options: [("This month", .month), ("Payday", .payday)])
            StepperControl(example == .month ? "Today" : "Days left", value: $day, in: 5...31)
            SliderControl("Pace", value: $pace, in: 0.4...1.6, step: 0.1)
            if example == .month {
                ToggleControl("Projected end", isOn: $showsProjection)
            }
            ToggleControl("Read under a finger", isOn: $isInteractive)
        }
        .onChange(of: example) { selection = nil }
    }

    @ViewBuilder private var chart: some View {
        switch example {
        case .month:
            OverlayLineChart(
                points: OverlayLineSamples.month(days: day, pace: pace),
                comparison: OverlayLineSamples.month(days: 31, pace: 1),
                projectedEnd: showsProjection ? OverlayLineSamples.projectedEnd(day: day, pace: pace) : nil,
                length: 1...31,
                axis: OverlayLineSamples.monthAxis(today: day),
                selection: isInteractive ? $selection : nil,
                accessibilityLabel: "Spending this month",
                accessibilityValue: { monthText($0) }
            )
        case .payday:
            let points = OverlayLineSamples.payday(days: day, pace: pace)
            OverlayLineChart(
                points: points,
                comparison: OverlayLineSamples.unchanged(days: day),
                length: 0...Double(day),
                color: (points.last?.y ?? 0) < 0 ? AppColors.Status.negative : AppColors.Status.positive,
                comparisonStyle: .dashed,
                axis: [.init(x: 0, text: "today", isCurrent: true), .init(x: Double(day), text: "payday")],
                marks: OverlayLineSamples.paydayMarks(days: day, pace: pace),
                showsZero: true,
                selection: isInteractive ? $selection : nil,
                accessibilityLabel: "Money left until payday",
                accessibilityValue: { paydayText($0) }
            )
        }
    }

    private var reading: String {
        switch example {
        case .month: monthText(selection ?? Double(day))
        case .payday: paydayText(selection ?? Double(day))
        }
    }

    private func monthText(_ x: Double) -> String {
        let before = OverlayLineSamples.value(at: x, in: OverlayLineSamples.month(days: 31, pace: 1))
        guard x <= Double(day) else { return "Day \(Int(x)): last month \(before)" }
        return "Day \(Int(x)): \(OverlayLineSamples.value(at: x, in: OverlayLineSamples.month(days: day, pace: pace))), last month \(before)"
    }

    private func paydayText(_ x: Double) -> String {
        "In \(Int(x)) days: \(OverlayLineSamples.value(at: x, in: OverlayLineSamples.payday(days: day, pace: pace))) left"
    }

    /// The chart as the controls set it; the points and the texts are the app's.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("OverlayLineChartSkeleton")
        }
        let isMonth = example == .month
        return SwiftCode.call("OverlayLineChart", [
            .labeled("points", isMonth ? "thisMonth" : "moneyLeft"),
            .labeled("comparison", isMonth ? "lastMonth" : "ifNothingChanges"),
            isMonth && showsProjection ? .labeled("projectedEnd", "forecast") : nil,
            .labeled("length", isMonth ? "1...31" : "0...\(day)"),
            isMonth ? nil : .labeled("color", "isShort ? AppColors.Status.negative : AppColors.Status.positive"),
            isMonth ? nil : .labeled("comparisonStyle", ".dashed"),
            .labeled("axis", "labels"),
            isMonth ? nil : .labeled("marks", "payments"),
            .flag("showsZero", !isMonth),
            isInteractive ? .labeled("selection", "$day") : nil,
            .text("accessibilityLabel", isMonth ? "Spending this month" : "Money left until payday"),
            .labeled("accessibilityValue", "{ spokenText(day: $0) }"),
        ])
    }

    /// A calm month, one above the last, its last day; the way to payday and a short one.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("This month") { show(.month, day: 12, pace: 0.8) },
            SpecimenCase("Above last month") { show(.month, day: 20, pace: 1.4) },
            SpecimenCase("Last day") { show(.month, day: 31, pace: 0.9) },
            SpecimenCase("Until payday") { show(.payday, day: 14, pace: 0.6) },
            SpecimenCase("Not enough") { show(.payday, day: 21, pace: 1.5) },
        ]
    }

    private func show(_ example: Example, day: Int, pace: Double) {
        self.example = example
        self.day = day
        self.pace = pace
        selection = nil
        state = .content
    }
}

/// Data for the overlay chart: a month's running total and the money left until payday.
enum OverlayLineSamples {
    /// The running total of `days` days of real shopping, `pace` times the last month's.
    static func month(days: Int, pace: Double) -> [OverlayLineChart.Point] {
        let swings: [Double] = [1.6, 0.4, 0.9, 0, 2.1, 0.7, 1.1, 0.3, 1.4, 0.8, 0, 1.9, 0.6, 1.2, 0.5, 1.0,
                                1.7, 0.2, 0.9, 1.3, 0, 1.5, 0.8, 1.1, 0.6, 1.4, 0.4, 1.0, 1.2, 0.7, 0.9]
        var total = 0.0
        return (1...max(days, 1)).map { day in
            total += 14_000 * pace * swings[(day - 1) % swings.count]
            return OverlayLineChart.Point(x: Double(day), y: total.rounded())
        }
    }

    static func projectedEnd(day: Int, pace: Double) -> OverlayLineChart.Point? {
        guard let total = month(days: day, pace: pace).last?.y, day < 31 else { return nil }
        return OverlayLineChart.Point(x: 31, y: (total / Double(day) * 31).rounded())
    }

    static func monthAxis(today: Int) -> [OverlayLineChart.AxisLabel] {
        let days = [1, 8, 16, 24, 31].filter { $0 != today }
        var labels = days.map { OverlayLineChart.AxisLabel(x: Double($0), text: "\($0)") }
        labels.append(OverlayLineChart.AxisLabel(x: Double(today), text: "today", isCurrent: true))
        return labels
    }

    private static let start = 240_000.0
    /// What goes out on the way: a share of the way, an amount, its name.
    private static let payments: [(share: Double, amount: Double, name: String)] = [(0.3, 90_000, "rent"), (0.65, 25_000, "internet")]

    /// What is left each day: a little less a day, and a step down where a payment goes out.
    static func payday(days: Int, pace: Double) -> [OverlayLineChart.Point] {
        var left = start
        var points = [OverlayLineChart.Point(x: 0, y: left)]
        for day in 1...max(days, 1) {
            left -= 9_000 * pace
            points.append(.init(x: Double(day), y: left))
            for payment in payments where paymentDay(payment.share, days: days) == day {
                left -= payment.amount
                points.append(.init(x: Double(day), y: left))
            }
        }
        return points
    }

    /// "If nothing changes": the same payments at the usual pace, as one straight way.
    static func unchanged(days: Int) -> [OverlayLineChart.Point] {
        let spent = 11_000 * Double(days) + payments.map(\.amount).reduce(0, +)
        return [.init(x: 0, y: start), .init(x: Double(days), y: start - spent)]
    }

    static func paydayMarks(days: Int, pace: Double) -> [OverlayLineChart.Mark] {
        let points = payday(days: days, pace: pace)
        return payments.compactMap { payment in
            let x = Double(paymentDay(payment.share, days: days))
            guard let after = points.last(where: { $0.x == x })?.y else { return nil }
            return OverlayLineChart.Mark(x: x, y: after + payment.amount / 2, text: payment.name)
        }
    }

    static func value(at x: Double, in points: [OverlayLineChart.Point]) -> String {
        let value = points.last(where: { $0.x <= x })?.y ?? 0
        return Formatting.formatCurrency(value, currency: "KZT")
    }

    private static func paymentDay(_ share: Double, days: Int) -> Int {
        max(1, Int((Double(days) * share).rounded()))
    }
}

private struct ChartSwitcherPage: View {
    @State private var initial: ChartStyle = .line
    @State private var inProgress = true
    @State private var extras = TrendExtras()
    /// The options menu: the person's choice, kept in `@AppStorage` by an app.
    @State private var usesMenu = true
    @State private var shown = ChartDisplayOptions.standard
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ChartSwitcher",
            summary: "A LineChart and a BarChart of the same data with a switch between them; zoom and tap a point.",
            since: "0.5.0",
            apps: [.tenra],
            canvas: .bleed,
            notes: [
                "Opens on the current period, selected and in the middle of the window (8.3.0).",
                "The selected period stays when you switch; zoom re-centres on it.",
                "Press and drag across periods: the banner sums them up.",
                "Under .chartDisplayOptions($options) a menu by the zoom turns the average, records, forecast, a year ago and the ruler on and off for every chart of the app (8.3.0).",
            ],
            code: code,
            cases: cases
        ) {
            Group {
                switch state {
                case .loading:
                    ChartSwitcherSkeleton(style: initial, series: 2)
                case .empty:
                    ChartSwitcher(dataPoints: [], series: [GallerySamples.income, GallerySamples.expenses],
                                  valueFormat: .currency("KZT"), todayText: "Today", initialStyle: initial)
                default:
                    if usesMenu {
                        // The menu decides: the series offer their forecast and a year ago.
                        let offered = TrendExtras(forecast: true, lastYear: true, limit: extras.limit)
                        ChartSwitcher(dataPoints: GallerySamples.monthSeries(24, inProgress: inProgress),
                                      series: [offered.income, offered.expenses],
                                      valueFormat: .currency("KZT"), todayText: "Today", initialStyle: initial,
                                      referenceLines: offered.referenceLines(limit: 560_000))
                            .id("\(initial)\(inProgress)\(extras.limit)")
                    } else {
                        ChartSwitcher(dataPoints: GallerySamples.monthSeries(24, inProgress: inProgress),
                                      series: [extras.income, extras.expenses],
                                      valueFormat: .currency("KZT"), todayText: "Today", initialStyle: initial,
                                      referenceLines: extras.referenceLines(limit: 560_000),
                                      marksExtremes: extras.records, followsScroll: extras.followsScroll)
                            .id("\(initial)\(inProgress)\(extras.key)")
                    }
                }
            }
            .modifier(GalleryChartOptions(options: usesMenu ? $shown : nil))
        } controls: {
            StateControl(state: $state, states: [.content, .loading, .empty])
            ChoiceControl("Starts as", selection: $initial, options: [("Line", .line), ("Bar", .bar)])
            ToggleControl("This month in progress", isOn: $inProgress)
            ToggleControl("Options menu (.chartDisplayOptions)", isOn: $usesMenu)
            if usesMenu {
                ToggleControl("Limit line (bars past it orange)", isOn: $extras.limit)
            } else {
                TrendExtrasControls(extras: $extras)
            }
        }
    }

    /// The series and the switcher as the controls set them, the defaults left out; `months` is
    /// the app's `[ChartValuePoint]`, `chartOptions` its `@AppStorage` of `ChartDisplayOptions`.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("ChartSwitcherSkeleton", [
                .option("style", ".\(initial)", default: ".line"),
                .number("series", 2, default: 1),
            ])
        }
        // With the menu the series offer their forecast and a year ago, and the person picks.
        let offered = usesMenu ? TrendExtras(forecast: true, lastYear: true, limit: extras.limit) : extras
        let records: SwiftCode.Argument? = usesMenu ? nil : .flag("marksExtremes", extras.records)
        let followsScroll: SwiftCode.Argument? = usesMenu ? nil : .flag("followsScroll", extras.followsScroll)
        let chart = SwiftCode.call("ChartSwitcher", [
            .labeled("dataPoints", "months"),
            .labeled("series", "[income, expenses]"),
            .labeled("valueFormat", ".currency(\"KZT\")"),
            .option("initialStyle", ".\(initial)", default: ".line"),
            offered.referenceLinesArgument(limit: 560_000),
            records,
            followsScroll,
        ])
        let switcher = usesMenu
            ? SwiftCode.modifier(chart, "chartDisplayOptions", [.positional("$chartOptions")])
            : chart
        return offered.incomeAndExpensesCode + "\n" + switcher
    }

    /// Insights as an app opens them, and a new account.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Options menu") {
                initial = .line; inProgress = true; usesMenu = true; shown = .standard
                extras = TrendExtras(); state = .content
            },
            SpecimenCase("Bars with records") {
                initial = .bar; inProgress = true; usesMenu = false
                extras = TrendExtras(average: true, records: true); state = .content
            },
            SpecimenCase("Month closed") {
                initial = .line; inProgress = false; usesMenu = false
                extras = TrendExtras(forecast: false, lastYear: true); state = .content
            },
            SpecimenCase("No data") {
                initial = .line; inProgress = true; usesMenu = true; shown = .standard
                extras = TrendExtras(); state = .empty
            },
        ]
    }
}

/// `.chartDisplayOptions(_:)` when the page shows the menu.
private struct GalleryChartOptions: ViewModifier {
    let options: Binding<ChartDisplayOptions>?

    func body(content: Content) -> some View {
        if let options {
            content.chartDisplayOptions(options)
        } else {
            content
        }
    }
}

private struct LineChartPage: View {
    @State private var signed = false
    @State private var inProgress = true
    @State private var count = 24.0
    @State private var extras = TrendExtras(average: true, records: true)
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "LineChart",
            summary: "A trend over time; a signed series is green above zero and red below with a dashed zero rule.",
            since: "0.5.0",
            apps: [.tenra],
            canvas: .bleed,
            notes: [
                "Opens on the current period, selected and in the middle of the window; the banner always shows the selected period and its change from the one before (8.3.0).",
                "A period that is not over (ChartPoint.chartIsPartial) ends the line in dashes and reads “so far”; with a forecast (ChartSeries.projected) a dotted rise goes to it.",
                "Press and drag across periods: the banner sums them up. In dark mode the line glows.",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                LineChartSkeleton(series: signed ? 1 : 2)
            } else if state == .empty {
                LineChart(dataPoints: [], series: GallerySamples.netFlow, todayText: "Today")
            } else {
                LineChart(dataPoints: GallerySamples.monthSeries(Int(count), inProgress: inProgress),
                          series: signed ? [GallerySamples.netFlow] : [extras.income, extras.expenses],
                          valueFormat: .currency("KZT"), todayText: "Today",
                          referenceLines: extras.referenceLines(limit: 600_000),
                          marksExtremes: extras.records, followsScroll: extras.followsScroll)
                    .id("\(signed)\(inProgress)\(extras.key)")
            }
        } controls: {
            StateControl(state: $state, states: [.content, .loading, .empty])
            ToggleControl("Signed series (net)", isOn: $signed)
            ToggleControl("This month in progress", isOn: $inProgress)
            SliderControl("Months", value: $count, in: 4...120, step: 1)
            TrendExtrasControls(extras: $extras, limitLabel: "Limit line")
        }
    }

    /// The series and the chart as the controls set them, the defaults left out; `months` is the
    /// app's `[ChartValuePoint]`.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("LineChartSkeleton", [.number("series", signed ? 1 : 2, default: 1)])
        }
        let records: SwiftCode.Argument? = .flag("marksExtremes", extras.records)
        let followsScroll: SwiftCode.Argument? = .flag("followsScroll", extras.followsScroll)
        if signed {
            let net = SwiftCode.call("ChartSeries<ChartValuePoint>", [
                .text("id", "net"),
                .text("name", "Net"),
                .labeled("coloring", ".signed(positive: AppColors.Status.positive, negative: AppColors.Status.negative)"),
                .labeled("baseline", ".signed"),
            ], trailing: "$0[\"income\"] - $0[\"expenses\"]")
            let chart = SwiftCode.call("LineChart", [
                .labeled("dataPoints", "months"),
                .labeled("series", "net"),
                .labeled("valueFormat", ".currency(\"KZT\")"),
                extras.referenceLinesArgument(limit: 600_000),
                records,
                followsScroll,
            ])
            return "let net = " + net + "\n" + chart
        }
        let chart = SwiftCode.call("LineChart", [
            .labeled("dataPoints", "months"),
            .labeled("series", "[income, expenses]"),
            .labeled("valueFormat", ".currency(\"KZT\")"),
            extras.referenceLinesArgument(limit: 600_000),
            records,
            followsScroll,
        ])
        return extras.incomeAndExpensesCode + "\n" + chart
    }

    /// Histories from a new account to ten years, and the net of each month.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Two years") {
                signed = false; inProgress = true; count = 24
                extras = TrendExtras(average: true, records: true); state = .content
            },
            SpecimenCase("Net flow") {
                signed = true; inProgress = true; count = 12
                extras = TrendExtras(average: true); state = .content
            },
            SpecimenCase("Ten years") {
                signed = false; inProgress = false; count = 120
                extras = TrendExtras(forecast: false, followsScroll: true); state = .content
            },
            SpecimenCase("No data") {
                signed = false; inProgress = true; count = 24
                extras = TrendExtras(average: true, records: true); state = .empty
            },
        ]
    }
}

private struct BarChartPage: View {
    private enum Data: Hashable { case distance, incomeAndSpending, categories }

    @State private var count = 24.0
    @State private var data: Data = .distance
    @State private var inProgress = true
    @State private var extras = TrendExtras(lastYear: true, limit: true)
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "BarChart",
            summary: "Bars per period, one or several series side by side or stacked.",
            since: "0.5.0",
            apps: [.tenra, .platina],
            canvas: .bleed,
            notes: [
                "Opens on the current period, selected and in the middle of the window; its bars are in full colour, the others step back (8.3.0).",
                "The bars rise from zero as the chart appears; a period that is not over fades towards the top, under a pale bar up to its forecast; a pale wider bar shows a year ago.",
                "layout: .stacked puts the series on top of each other; the banner leads with the total.",
            ],
            styles: ["grouped", "stacked"],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                BarChartSkeleton(bars: min(Int(count), 12), series: data == .distance ? 1 : 2)
            } else if state == .empty {
                BarChart(dataPoints: [], series: GallerySamples.distance, todayText: "Today")
            } else {
                switch data {
                case .distance:
                    BarChart(dataPoints: GallerySamples.monthSeries(Int(count), inProgress: inProgress),
                             series: extras.distance,
                             valueFormat: .custom({ "\($0.formatted(.number.precision(.fractionLength(0)))) km" }),
                             todayText: "Today",
                             referenceLines: extras.referenceLines(limit: 55),
                             marksExtremes: extras.records, followsScroll: extras.followsScroll)
                        .id("one\(inProgress)\(extras.key)")
                case .incomeAndSpending:
                    BarChart(dataPoints: GallerySamples.monthSeries(Int(count), inProgress: inProgress),
                             series: [extras.income, extras.expenses],
                             valueFormat: .currency("KZT"), todayText: "Today",
                             referenceLines: extras.referenceLines(limit: 560_000),
                             marksExtremes: extras.records, followsScroll: extras.followsScroll)
                        .id("two\(inProgress)\(extras.key)")
                case .categories:
                    BarChart(dataPoints: GallerySamples.monthSeries(Int(count), inProgress: inProgress),
                             series: GallerySamples.categories,
                             valueFormat: .currency("KZT"), todayText: "Today",
                             layout: .stacked,
                             referenceLines: extras.referenceLines(limit: 560_000),
                             followsScroll: extras.followsScroll)
                        .id("stacked\(inProgress)\(extras.key)")
                }
            }
        } controls: {
            StateControl(state: $state, states: [.content, .loading, .empty])
            ChoiceControl("Data", selection: $data, options: [
                ("Distance", .distance), ("Income and spending", .incomeAndSpending), ("Spending by category (stacked)", .categories),
            ])
            ToggleControl("This month in progress", isOn: $inProgress)
            SliderControl("Months", value: $count, in: 4...120, step: 1)
            TrendExtrasControls(extras: $extras)
        }
    }

    /// The series and the chart as the controls set them, the defaults left out; `months` is
    /// the app's `[ChartValuePoint]` and `categories` its series of a part each.
    private var code: String {
        var lines: [String] = []
        if extras.average {
            lines.append(".average()")
        }
        if extras.limit {
            let limit = SwiftCode.number(data == .distance ? 55 : 560_000)
            lines.append(".value(" + limit + ", label: \"Limit\", aboveColor: AppColors.Status.warning)")
        }
        let referenceLines: SwiftCode.Argument? = lines.isEmpty
            ? nil : .labeled("referenceLines", SwiftCode.array(lines))
        let marksExtremes: SwiftCode.Argument? = .flag("marksExtremes", extras.records)
        let followsScroll: SwiftCode.Argument? = .flag("followsScroll", extras.followsScroll)
        switch data {
        case .distance:
            let series = seriesCode("distance", id: "km", name: "Distance", color: "AppColors.accent",
                                    better: ".higher")
            let kilometres = ".custom({ \"\\($0.formatted(.number.precision(.fractionLength(0)))) km\" })"
            let chart = SwiftCode.call("BarChart", [
                .labeled("dataPoints", "months"),
                .labeled("series", "distance"),
                .labeled("valueFormat", kilometres),
                referenceLines,
                marksExtremes,
                followsScroll,
            ])
            return series + "\n" + chart
        case .incomeAndSpending:
            let income = seriesCode("income", id: "income", name: "Income", color: "AppColors.Status.positive",
                                    better: ".higher")
            let expenses = seriesCode("expenses", id: "expenses", name: "Expenses",
                                      color: "AppColors.Status.negative", better: ".lower")
            let chart = SwiftCode.call("BarChart", [
                .labeled("dataPoints", "months"),
                .labeled("series", "[income, expenses]"),
                .labeled("valueFormat", ".currency(\"KZT\")"),
                referenceLines,
                marksExtremes,
                followsScroll,
            ])
            return income + "\n" + expenses + "\n" + chart
        case .categories:
            return SwiftCode.call("BarChart", [
                .labeled("dataPoints", "months"),
                .labeled("series", "categories"),
                .labeled("valueFormat", ".currency(\"KZT\")"),
                .labeled("layout", ".stacked"),
                referenceLines,
                followsScroll,
            ])
        }
    }

    /// `let name = ChartSeries<ChartValuePoint>.keyed(…)`, with the forecast and a year ago as switched on.
    private func seriesCode(_ variable: String, id: String, name: String, color: String, better: String) -> String {
        let forecast: SwiftCode.Argument? = extras.forecast ? .text("projectedKey", id + "Forecast") : nil
        let lastYear: SwiftCode.Argument? = extras.lastYear ? .text("comparisonKey", id + "LastYear") : nil
        let keyed = SwiftCode.call("ChartSeries<ChartValuePoint>.keyed", [
            .positional(SwiftCode.string(id)),
            .text("name", name),
            .labeled("coloring", ".solid(\(color))"),
            .labeled("better", better),
            forecast,
            lastYear,
        ])
        return "let \(variable) = \(keyed)"
    }

    /// Histories from a new account to ten years.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Two years") {
                data = .distance; count = 24; inProgress = true
                extras = TrendExtras(lastYear: true, limit: true); state = .content
            },
            SpecimenCase("New account") {
                data = .distance; count = 4; inProgress = true
                extras = TrendExtras(forecast: false); state = .content
            },
            SpecimenCase("Ten years") {
                data = .incomeAndSpending; count = 120; inProgress = true
                extras = TrendExtras(average: true, records: true); state = .content
            },
            SpecimenCase("Month closed") {
                data = .incomeAndSpending; count = 12; inProgress = false
                extras = TrendExtras(forecast: false, lastYear: true, limit: true); state = .content
            },
            SpecimenCase("By category") {
                data = .categories; count = 12; inProgress = true
                extras = TrendExtras(limit: true); state = .content
            },
        ]
    }
}

private struct CalendarHeatmapPage: View {
    private enum Tint: Hashable { case spending, distance }

    @State private var weeks = 26.0
    @State private var tint: Tint = .spending
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "CalendarHeatmap",
            summary: "Days as small squares, a week per column, tinted by their value; tap a day for its amount.",
            since: "8.3.0",
            apps: [.tenra, .platina],
            canvas: .fill,
            notes: [
                "Five steps from an empty grey square to the full colour, by the quartiles of the days with a value.",
                "Opens on today at the trailing end; days after today are not drawn.",
            ],
            code: code,
            cases: cases
        ) {
            switch state {
            case .loading:
                CalendarHeatmapSkeleton(weeks: Int(weeks))
            case .empty:
                CalendarHeatmap(values: [:])
            default:
                CalendarHeatmap(
                    values: GallerySamples.spendingByDay(),
                    weeks: Int(weeks),
                    color: tint == .spending ? AppColors.Status.negative : AppColors.accent,
                    valueFormat: .currency("KZT")
                )
            }
        } controls: {
            StateControl(state: $state, states: [.content, .loading, .empty])
            SliderControl("Weeks", value: $weeks, in: 4...53, step: 1)
            ChoiceControl("Colour", selection: $tint, options: [("Spending", .spending), ("Accent", .distance)])
        }
    }

    /// The heatmap as the controls set it, the defaults left out; `spendingByDay` is the app's
    /// `[Date: Double]`, a day each.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("CalendarHeatmapSkeleton", [.number("weeks", weeks, default: 16)])
        }
        let color = tint == .spending ? "AppColors.Status.negative" : "AppColors.accent"
        return SwiftCode.call("CalendarHeatmap", [
            .labeled("values", "spendingByDay"),
            .number("weeks", weeks, default: 26),
            .option("color", color, default: "AppColors.accent"),
            .labeled("valueFormat", ".currency(\"KZT\")"),
        ])
    }

    /// Spending over a month, half a year and a year, and a new account.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Half a year") {
                weeks = 26; tint = .spending; state = .content
            },
            SpecimenCase("Whole year") {
                weeks = 53; tint = .spending; state = .content
            },
            SpecimenCase("This month") {
                weeks = 5; tint = .distance; state = .content
            },
            SpecimenCase("Nothing yet") {
                weeks = 26; tint = .spending; state = .empty
            },
        ]
    }
}

/// A balance over four periods for `HeroValueChart`'s page: a walk upwards with dips, the same
/// every run.
private enum HeroValueSamples {
    static let periods = ["1M", "3M", "1Y", "All"]

    static func points(for period: String) -> [ChartValuePoint] {
        let count: Int
        let step: Calendar.Component
        switch period {
        case "1M": count = 30; step = .day
        case "3M": count = 13; step = .weekOfYear
        case "1Y": count = 12; step = .month
        default: count = 36; step = .month
        }
        let calendar = Calendar.current
        let now = Date()
        let style: Date.FormatStyle = step == .month
            ? .dateTime.month(.wide).year() : .dateTime.day().month(.wide)
        return (0..<count).map { index in
            // A fixed wobble: rises overall, with a dip a third of the way.
            let t = Double(index) / Double(max(count - 1, 1))
            let value = 4_200_000 + 1_600_000 * t + 260_000 * sin(t * 9.0) - (t > 0.3 && t < 0.45 ? 340_000 : 0)
            let date = calendar.date(byAdding: step, value: index - count + 1, to: now) ?? now
            return ChartValuePoint(label: "\(period)-\(index)", title: date.formatted(style),
                                   date: date, values: ["balance": value])
        }
    }

    static let balance = ChartSeries<ChartValuePoint>.keyed(
        "balance", name: "Balance", coloring: .solid(AppColors.accent))
    static let spending = ChartSeries<ChartValuePoint>.keyed(
        "balance", name: "Spending", coloring: .signed(positive: AppColors.Status.positive, negative: AppColors.Status.negative),
        better: .lower)
}

private struct HeroValueChartPage: View {
    @State private var period = "1Y"
    @State private var showsPeriods = true
    @State private var signed = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "HeroValueChart",
            summary: "A screen's hero value over its full-width line: press and drag to read any point, pick a period below.",
            since: "9.5.0",
            apps: [.platina],
            canvas: .bleed,
            notes: [
                "Press and hold the line, then drag: the value rolls to the point under the finger, each point ticks, the line after it dims.",
                "A new period morphs the line from the old one. Under Reduce Motion the line changes at once.",
            ],
            dos: [
                "Put it at the top of a screen whose one number matters most: a balance, net worth, a trophy count.",
                "Swap dataPoints when the period changes; keep the series.",
            ],
            donts: [
                "Don't put it in a card or a list row: it bleeds to the screen's edges. Use Sparkline there.",
                "Don't use it for several series: LineChart compares them.",
            ],
            anatomy: [
                "Title: what the value is.",
                "Value: the shown point's, rolling as it changes.",
                "Change: from the period's first point, coloured by whether it is good news; the point's date while scrubbing.",
                "Line: edge to edge, a fill under it, a pulsing dot on the last point.",
                "Periods: a row of capsules; the picked one slides.",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                HeroValueChartSkeleton(showsPeriods: showsPeriods)
            } else {
                HeroValueChart(
                    dataPoints: HeroValueSamples.points(for: showsPeriods ? period : "1Y"),
                    series: signed ? HeroValueSamples.spending : HeroValueSamples.balance,
                    title: signed ? "Spending" : "Net worth",
                    valueFormat: .currency("KZT"),
                    periods: showsPeriods ? HeroValueSamples.periods : [],
                    period: $period
                )
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Periods", isOn: $showsPeriods)
            ToggleControl("Less is better", isOn: $signed)
        }
    }

    /// The chart as the controls set it; `points` and `balance` are the app's.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("HeroValueChartSkeleton", [.flag("showsPeriods", showsPeriods, default: true)])
        }
        return SwiftCode.call("HeroValueChart", [
            .labeled("dataPoints", "points"),
            .labeled("series", signed ? "spending" : "balance"),
            .text("title", signed ? "Spending" : "Net worth"),
            .labeled("valueFormat", ".currency(\"KZT\")"),
            showsPeriods ? .labeled("periods", SwiftCode.array(HeroValueSamples.periods.map(SwiftCode.string))) : nil,
            showsPeriods ? .labeled("period", "$period") : nil,
        ])
    }

    /// A home screen's net worth, a month of spending, a value with no picker.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Net worth") { period = "1Y"; showsPeriods = true; signed = false; state = .content },
            SpecimenCase("Spending") { period = "1M"; showsPeriods = true; signed = true; state = .content },
            SpecimenCase("No periods") { showsPeriods = false; signed = false; state = .content },
        ]
    }
}

private struct ElevationProfilePage: View {
    @State private var route: ElevationSamples.Route = .ridge
    @State private var reading: ElevationProfile.Sample?
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ElevationProfile",
            summary: "A route's height along its length, each stretch coloured by how steep it is; press and drag to read any point.",
            since: "9.7.0",
            notes: [
                "Stretches steeper than 8% turn amber, steeper than 15% red, whichever way they go.",
                "Press and hold, then drag: a ruler follows the finger with the height and the distance, each point ticks, onScrub tells the screen which point is under it (to move a dot on the map).",
                "Heights and distances follow the person's region: metres and kilometres, or feet and miles.",
            ],
            dos: [
                "Put it under a route's map, in the route's sheet, and move a dot on the map from onScrub.",
                "Pass the route's points in metres from its start.",
            ],
            donts: [
                "Don't use it for a value over time: that is LineChart or HeroValueChart.",
            ],
            anatomy: [
                "Plot: the route's outline, each stretch filled by its steepness.",
                "Heights: the highest and the lowest point at the side.",
                "Distances: the start and the whole length under it.",
                "Ruler: while dragging, a line, a dot and the point's height and distance.",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                ElevationProfileSkeleton()
            } else {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    ElevationProfile(ElevationSamples.points(route)) { reading = $0 }
                    Text(reading.map { "onScrub: \(ElevationProfile.defaultDistance($0.distance)), \(ElevationProfile.defaultElevation($0.elevation))" } ?? "onScrub: nil")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.Text.secondary)
                }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Route", selection: $route, options: ElevationSamples.Route.allCases.map { ($0.title, $0) })
        }
    }

    /// The profile as the controls set it; `route` is the app's points.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("ElevationProfileSkeleton")
        }
        return SwiftCode.call("ElevationProfile", [
            .positional("route.samples"),
        ], trailing: "mapDot = $0")
    }

    /// A mountain day, a flat walk by a river, a steep ascent to a pass.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Ridge walk") { route = .ridge; state = .content },
            SpecimenCase("River path") { route = .river; state = .content },
            SpecimenCase("To the pass") { route = .pass; state = .content },
        ]
    }
}

/// Routes for the elevation profile: heights in metres every 250 m.
enum ElevationSamples {
    enum Route: String, CaseIterable, Hashable {
        case ridge, river, pass

        var title: String {
            switch self {
            case .ridge: "Ridge"
            case .river: "River"
            case .pass: "Pass"
            }
        }
    }

    static func points(_ route: Route) -> [ElevationProfile.Sample] {
        let heights: [Double]
        switch route {
        case .ridge:
            heights = [1240, 1262, 1290, 1335, 1392, 1440, 1468, 1475, 1470, 1452, 1460, 1488, 1530, 1584, 1622, 1640, 1631, 1598, 1550, 1500, 1462, 1430, 1405, 1380, 1352, 1330, 1310, 1290, 1270, 1255]
        case .river:
            heights = [612, 610, 611, 609, 606, 605, 607, 604, 601, 600, 602, 598, 596, 597, 594, 592, 593, 590, 588, 589]
        case .pass:
            heights = [2150, 2172, 2201, 2240, 2276, 2318, 2366, 2410, 2462, 2510, 2552, 2590, 2622, 2648, 2668, 2680, 2676, 2660, 2632, 2600]
        }
        return heights.enumerated().map { ElevationProfile.Sample(distance: Double($0.offset) * 250, elevation: $0.element) }
    }
}

private struct HeroSparklinePage: View {
    @State private var projects = true
    @State private var marksExtremes = true
    @State private var onColor = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "HeroSparkline",
            summary: "A detail screen's hero trend: a dashed projection tail, min and max markers, tap for a value.",
            since: "0.5.0",
            apps: [.tenra],
            canvas: .bleed,
            notes: ["Inside .heroBackground (4.5.0): a white line over a white fade, white points, translucent white axes."],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                HeroSparklineSkeleton()
            } else {
                HeroSparkline(
                    dataPoints: Array(GallerySamples.months.suffix(8)),
                    series: GallerySamples.distance,
                    projectedValue: projects ? 64 : nil,
                    markExtremes: marksExtremes,
                    valueFormat: .custom({ "\($0.formatted(.number.precision(.fractionLength(0...1)))) km" })
                )
                .id("\(projects)\(marksExtremes)\(onColor)")
                .galleryHeroBackground(onColor, color: AppColors.accent)
            }
        } controls: {
            StateControl(state: $state)
            HeroBackgroundControl(onColor: $onColor)
            ToggleControl("Projection", isOn: $projects)
            ToggleControl("Min and max", isOn: $marksExtremes)
        }
    }

    /// The sparkline as the controls set it, the defaults left out; `months` and `distance` are
    /// the app's points and series.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("HeroSparklineSkeleton")
        }
        let kilometres = ".custom({ \"\\($0.formatted(.number.precision(.fractionLength(0...1)))) km\" })"
        let projection: SwiftCode.Argument? = projects ? .number("projectedValue", 64) : nil
        let sparkline = SwiftCode.call("HeroSparkline", [
            .labeled("dataPoints", "months"),
            .labeled("series", "distance"),
            projection,
            .flag("markExtremes", marksExtremes),
            .labeled("valueFormat", kilometres),
        ])
        return onColor ? SwiftCode.modifier(sparkline, "heroBackground", [.positional("AppColors.accent")]) : sparkline
    }

    /// A detail screen's trend on the page and on colour, and a plain one.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("With forecast") {
                projects = true; marksExtremes = true; onColor = false; state = .content
            },
            SpecimenCase("On colour") {
                projects = true; marksExtremes = true; onColor = true; state = .content
            },
            SpecimenCase("Plain line") {
                projects = false; marksExtremes = false; onColor = false; state = .content
            },
        ]
    }
}

private struct SparklinePage: View {
    @State private var signed = false
    @State private var projects = false
    @State private var height = 60.0
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "Sparkline",
            summary: "A tiny trend for cards and feeds, drawn on a Canvas.",
            since: "0.5.0",
            apps: [.tenra],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            if state == .loading {
                SparklineSkeleton(height: height)
            } else if projects {
                Sparkline(values: [12, 18, 15, 22, 27], coloring: .solid(AppColors.Status.warning),
                          height: height, projectedValue: 34)
            } else {
                Sparkline(dataPoints: GallerySamples.months,
                          series: signed ? GallerySamples.netFlow : GallerySamples.distance)
                    .frame(height: height)
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Signed series", isOn: $signed)
            ToggleControl("Forecast", isOn: $projects)
            SliderControl("Height", value: $height, in: 32...120, step: 4)
        }
    }

    /// The sparkline as the controls set it, the defaults left out; `months` is the app's
    /// `[ChartValuePoint]`, `net` and `distance` its series.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("SparklineSkeleton", [.number("height", height, default: 60)])
        }
        if projects {
            return SwiftCode.call("Sparkline", [
                .labeled("values", "[12, 18, 15, 22, 27]"),
                .labeled("coloring", ".solid(AppColors.Status.warning)"),
                .number("height", height, default: 60),
                .number("projectedValue", 34),
            ])
        }
        return SwiftCode.call("Sparkline", [
            .labeled("dataPoints", "months"),
            .labeled("series", signed ? "net" : "distance"),
            .number("height", height, default: 60),
        ])
    }

    /// A card's trend, the net of each month, a forecast and a feed's thin line.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Distance") {
                signed = false; projects = false; height = 60; state = .content
            },
            SpecimenCase("Net flow") {
                signed = true; projects = false; height = 60; state = .content
            },
            SpecimenCase("With forecast") {
                signed = false; projects = true; height = 60; state = .content
            },
            SpecimenCase("Feed row") {
                signed = false; projects = false; height = 32; state = .content
            },
        ]
    }
}

private struct OrbChartPage: View {
    @State private var size = 240.0
    @State private var labels = true
    @State private var byName = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "OrbChart",
            summary: "A breakdown as a glass orb with thin perimeter arcs and centred labels.",
            apps: [.tenra],
            notes: ["DonutSlice.foldingSlivers merges shares under 5% into “Other”."],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                OrbChartSkeleton(size: size)
            } else {
                OrbChart(slices: GallerySamples.slices, size: size, showLabels: labels,
                         labelStyle: byName ? .name : .percent)
                    .frame(height: size + 40)
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Size", value: $size, in: 160...300, step: 10)
            ToggleControl("Labels", isOn: $labels)
            ToggleControl("Names instead of %", isOn: $byName)
        }
    }

    /// The orb as the controls set it, the defaults left out; `slices` is the app's `[DonutSlice]`.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("OrbChartSkeleton", [.number("size", size, default: 280)])
        }
        return SwiftCode.call("OrbChart", [
            .labeled("slices", "slices"),
            .number("size", size, default: 280),
            .flag("showLabels", labels, default: true),
            .option("labelStyle", byName ? ".name" : ".percent", default: ".percent"),
        ])
    }

    /// Spending by category as shares and by name, and a small orb without labels.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Shares") {
                size = 240; labels = true; byName = false; state = .content
            },
            SpecimenCase("Category names") {
                size = 280; labels = true; byName = true; state = .content
            },
            SpecimenCase("Compact") {
                size = 160; labels = false; byName = false; state = .content
            },
        ]
    }
}

private struct ChartSelectionBannerPage: View {
    @State private var twoValues = true
    @State private var inProgress = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ChartSelectionBanner",
            summary: "The selected period: its title and one or more values; with several series it names each.",
            since: "0.5.0",
            canvas: .fill,
            notes: ["A note after the title in the secondary colour, “so far” for a period that is not over (8.3.0)."],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                ChartSelectionBannerSkeleton(values: twoValues ? 2 : 1)
            } else if twoValues {
                ChartSelectionBanner(title: "January 2026", note: inProgress ? "so far" : nil, entries: [
                    .init(value: 480_000, color: AppColors.Status.positive, label: "Income"),
                    .init(value: 275_000, color: AppColors.Status.negative, label: "Expenses"),
                ], format: .currency("KZT"))
            } else {
                ChartSelectionBanner(title: "Week 12", note: inProgress ? "so far" : nil, entries: [
                    .init(value: 42.5, color: AppColors.accent, showsDot: false),
                ], format: .custom({ "\($0.formatted()) km" }))
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Two values", isOn: $twoValues)
            ToggleControl("In progress", isOn: $inProgress)
        }
    }

    /// The banner as the controls set it, the defaults left out.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("ChartSelectionBannerSkeleton", [.number("values", twoValues ? 2 : 1, default: 1)])
        }
        let note: SwiftCode.Argument? = inProgress ? .text("note", "so far") : nil
        if twoValues {
            let entries = SwiftCode.array([
                ".init(value: 480_000, color: AppColors.Status.positive, label: \"Income\")",
                ".init(value: 275_000, color: AppColors.Status.negative, label: \"Expenses\")",
            ])
            return SwiftCode.call("ChartSelectionBanner", [
                .text("title", "January 2026"),
                note,
                .labeled("entries", entries),
                .labeled("format", ".currency(\"KZT\")"),
            ])
        }
        return SwiftCode.call("ChartSelectionBanner", [
            .text("title", "Week 12"),
            note,
            .labeled("entries", "[.init(value: 42.5, color: AppColors.accent, showsDot: false)]"),
            .labeled("format", ".custom({ \"\\($0.formatted()) km\" })"),
        ])
    }

    /// A closed month of two series, this month so far, and one value.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Closed month") {
                twoValues = true; inProgress = false; state = .content
            },
            SpecimenCase("So far") {
                twoValues = true; inProgress = true; state = .content
            },
            SpecimenCase("One value") {
                twoValues = false; inProgress = false; state = .content
            },
        ]
    }
}

private struct ChartZoomControlsPage: View {
    @State private var zoom: CGFloat = 1

    var body: some View {
        ComponentPage(
            name: "ChartZoomControls",
            summary: "Glass − and + to zoom a chart's time axis within a range.",
            code: code
        ) {
            VStack(spacing: AppSpacing.sm) {
                ChartZoomControls(zoomScale: $zoom, range: 1...4)
                Text("zoom \(zoom, specifier: "%.1f")×")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.secondary)
            }
        }
    }

    /// The controls over the chart's zoom; `zoomScale` is the chart's `@State`, handed to its
    /// `zoomScale:` too.
    private var code: String {
        SwiftCode.call("ChartZoomControls", [
            .labeled("zoomScale", "$zoomScale"),
            .labeled("range", "1...4"),
        ])
    }
}

#Preview { NavigationStack { ChartsScreen() } }
