//
//  ProgressCardsScreen.swift
//  DesignKit Gallery
//
//  Cards about progress and numbers: limits, targets, payoffs, scores, metrics, stats, streaks,
//  ring tiles.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct ProgressCardsScreen: View {
    static let title = "Cards: Progress & Stats"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        LimitProgressCardPage()
        TargetProgressCardPage()
        PayoffProgressCardPage()
        ScoreCardPage()
        ScoreGaugeCardPage()
        MetricCardPage()
        InsightsStatCardPage()
        StatTilePage()
        StatsStripPage()
        StreakCardPage()
        ProgressRingTilePage()
        ProgressRingTileGridPage()
    }
}

private struct LimitProgressCardPage: View {
    @State private var spent = 185_000.0
    @State private var showsCaption = true
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "LimitProgressCard",
            summary: "Progress towards a limit: icon, name, spent of limit, a bar that turns red once over.",
            since: "1.1.0",
            apps: [.tenra],
            canvas: .fill,
            anatomy: [
                "Icon: a 44 pt circle, the symbol in `color:` on a pale disc of it (`iconSource:`)",
                "Title: what the limit is for (`title:`)",
                "Percentage: on the trailing edge, red over the limit; passed in, not worked out (`percentage:`)",
                "Bar: filled in `color:` to the percentage, the overshoot red past the limit (`isOverLimit:`)",
                "Spent of limit: both amounts, formatted by the component (`spent:`, `limit:`, `currency:`)",
                "Caption, optional: on the trailing edge under the bar, such as “9 days left” (`caption:`)",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                LimitProgressCardSkeleton()
            } else {
                LimitProgressCard(iconSource: .sfSymbol("fork.knife"), title: "Food", color: .orange,
                                  spent: spent, limit: 250_000, currency: "KZT",
                                  percentage: spent / 250_000 * 100,
                                  caption: showsCaption ? "9 days left" : nil)
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Spent of 250 000", value: $spent, in: 0...400_000, step: 1_000)
            ToggleControl("Caption", isOn: $showsCaption)
        }
    }

    /// The card (or its skeleton) as the controls set it; the colour is the category's own.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("LimitProgressCardSkeleton")
        }
        let caption: SwiftCode.Argument? = showsCaption ? SwiftCode.Argument.text("caption", "9 days left") : nil
        return SwiftCode.call("LimitProgressCard", [
            .labeled("iconSource", ".sfSymbol(" + SwiftCode.string("fork.knife") + ")"),
            .text("title", "Food"),
            .labeled("color", "category.color"),
            .labeled("spent", SwiftCode.number(spent)),
            .labeled("limit", SwiftCode.number(250_000)),
            .text("currency", "KZT"),
            .labeled("percentage", SwiftCode.number(spent / 250_000 * 100)),
            caption,
        ])
    }

    /// A budget from the first day of the month to past its limit.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("New month") {
                spent = 0; showsCaption = true; state = .content
            },
            SpecimenCase("On track") {
                spent = 185_000; showsCaption = true; state = .content
            },
            SpecimenCase("Almost spent") {
                spent = 245_000; showsCaption = true; state = .content
            },
            SpecimenCase("Over the limit") {
                spent = 320_000; showsCaption = false; state = .content
            },
        ]
    }
}

private struct TargetProgressCardPage: View {
    @State private var progress = 0.5
    @State private var isMuted = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "TargetProgressCard",
            summary: "A metric against its target: current and target values, progress, an explanation and advice; muted when it does not count.",
            since: "1.2.0",
            apps: [.tenra],
            canvas: .fill,
            anatomy: [
                "Header: a symbol in `color:`, the title and a grey capsule on the right (`systemImage:`, `title:`, `badge:`)",
                "Summary, optional: a grey line under the header, such as “Score 50 of 100” (`summary:`)",
                "Values: current large, target on the trailing edge, each under its label (`currentValue:`, `targetValue:`)",
                "Bar: the share reached, 0 to 1; red under a third, amber under two thirds, then green (`progress:`)",
                "Explanation, optional: what the metric means, in grey (`explanation:`)",
                "Recommendation, optional: a `RecommendationBox` in `color:` (`recommendation:`)",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                TargetProgressCardSkeleton()
            } else {
                TargetProgressCard(
                    systemImage: "banknote.fill",
                    color: AppColors.Status.positive,
                    title: "Savings rate",
                    badge: "Weight 30%",
                    summary: "Score \(Int(progress * 100)) of 100",
                    currentLabel: "Current", currentValue: "\((progress * 20).formatted(.number.precision(.fractionLength(1))))%",
                    targetLabel: "Target", targetValue: "20% or more",
                    progress: progress,
                    explanation: "The share of income left after expenses.",
                    recommendation: "Cut expenses by about 60 000 ₸ a month to reach 20%.",
                    isMuted: isMuted
                )
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Progress", value: $progress, in: 0...1, step: 0.05) { "\(Int($0 * 100))%" }
            ToggleControl("Muted", isOn: $isMuted)
        }
    }

    /// The card (or its skeleton) as the controls set it, the defaults left out.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("TargetProgressCardSkeleton")
        }
        let score = Int(progress * 100)
        let rate = (progress * 20).formatted(.number.precision(.fractionLength(1)))
        return SwiftCode.call("TargetProgressCard", [
            .text("systemImage", "banknote.fill"),
            .labeled("color", "AppColors.Status.positive"),
            .text("title", "Savings rate"),
            .text("badge", "Weight 30%"),
            .text("summary", "Score " + String(score) + " of 100"),
            .text("currentLabel", "Current"),
            .text("currentValue", rate + "%"),
            .text("targetLabel", "Target"),
            .text("targetValue", "20% or more"),
            .labeled("progress", SwiftCode.number(progress)),
            .text("explanation", "The share of income left after expenses."),
            .text("recommendation", "Cut expenses by about 60 000 ₸ a month to reach 20%."),
            .flag("isMuted", isMuted),
        ])
    }

    /// A metric far from its target, halfway, on it, and one that does not count.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Off track") {
                progress = 0.2; isMuted = false; state = .content
            },
            SpecimenCase("Halfway") {
                progress = 0.5; isMuted = false; state = .content
            },
            SpecimenCase("On target") {
                progress = 1; isMuted = false; state = .content
            },
            SpecimenCase("Not counted") {
                progress = 0.5; isMuted = true; state = .content
            },
        ]
    }
}

private struct PayoffProgressCardPage: View {
    @State private var progress = 0.6
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "PayoffProgressCard",
            summary: "A loan or instalment being paid off: remaining of total, the bar, the next date; “repaid” at the end.",
            since: "1.2.0",
            apps: [.tenra],
            canvas: .fill,
            anatomy: [
                "Header: a 44 pt icon, the name and a grey subtitle (`iconSource:`, `title:`, `subtitle:`)",
                "Accessory, optional: on the header's trailing edge, a type or status badge (`accessory:`)",
                "Amounts: what is left on the leading edge, the total on the trailing (`remaining:`, `total:`)",
                "Bar: the share already paid, 0 to 1, passed in, not worked out from the amounts (`progress:`)",
                "Footer: the next date and what is left, or a check and a caption once repaid (`phase:`)",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                PayoffProgressCardSkeleton()
            } else {
                PayoffProgressCard(
                    iconSource: .sfSymbol("car.fill"), title: "Car loan", subtitle: "Halyk Bank",
                    remaining: 3_000_000 * (1 - progress), total: 3_000_000, currency: "KZT", progress: progress,
                    phase: progress >= 1
                        ? .done(caption: "Closed 15 Jun 2026")
                        : .inProgress(nextDate: "12 Nov 2026", remainingCaption: "18 left")
                ) {
                    Badge(progress >= 1 ? "Paid off" : "Credit",
                              color: progress >= 1 ? GallerySamples.incomeColor : AppColors.Text.primary)
                }
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Paid", value: $progress, in: 0...1, step: 0.05) { "\(Int($0 * 100))%" }
        }
    }

    /// The card (or its skeleton) as the controls set it; `incomeColor` is the app's own.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("PayoffProgressCardSkeleton")
        }
        let isDone = progress >= 1
        let phase = isDone
            ? SwiftCode.call(".done", [.text("caption", "Closed 15 Jun 2026")])
            : SwiftCode.call(".inProgress", [.text("nextDate", "12 Nov 2026"), .text("remainingCaption", "18 left")])
        let badge = SwiftCode.call("Badge", [
            .text(isDone ? "Paid off" : "Credit"),
            .labeled("color", isDone ? "incomeColor" : "AppColors.Text.primary"),
        ])
        return SwiftCode.call("PayoffProgressCard", [
            .labeled("iconSource", ".sfSymbol(" + SwiftCode.string("car.fill") + ")"),
            .text("title", "Car loan"),
            .text("subtitle", "Halyk Bank"),
            .labeled("remaining", SwiftCode.number((3_000_000 * (1 - progress)).rounded())),
            .labeled("total", SwiftCode.number(3_000_000)),
            .text("currency", "KZT"),
            .labeled("progress", SwiftCode.number(progress)),
            .labeled("phase", phase),
        ], trailing: badge)
    }

    /// A loan from its first payment to the last.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Just started") { progress = 0.05; state = .content },
            SpecimenCase("Halfway") { progress = 0.5; state = .content },
            SpecimenCase("Almost done") { progress = 0.95; state = .content },
            SpecimenCase("Paid off") { progress = 1; state = .content },
        ]
    }
}

private struct ScoreCardPage: View {
    @State private var score = 72.0
    @State private var decodes = false
    @State private var state: SpecimenState = .content

    private var grade: (String, Color) {
        score >= 70 ? ("Good", AppColors.Status.positive) : score >= 40 ? ("Fair", AppColors.Status.warning) : ("Needs attention", AppColors.Status.negative)
    }

    var body: some View {
        ComponentPage(
            name: "ScoreCard",
            summary: "A score in a feed: grade and value with a mini gauge.",
            since: "1.2.0",
            apps: [.tenra],
            canvas: .fill,
            notes: ["decodesScore (2.7.0): the score decodes itself as it appears and when it changes. Leave it off in a lazy feed."],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                ScoreCardSkeleton()
            } else {
                ScoreCard(title: "Health score", grade: grade.0, score: Int(score), color: grade.1, decodesScore: decodes)
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Score", value: $score, in: 0...100, step: 1)
            ToggleControl("Decodes score", isOn: $decodes)
        }
    }

    /// The card (or its skeleton) as the controls set it, the defaults left out.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("ScoreCardSkeleton")
        }
        let color = score >= 70 ? "AppColors.Status.positive" : score >= 40 ? "AppColors.Status.warning" : "AppColors.Status.negative"
        return SwiftCode.call("ScoreCard", [
            .text("title", "Health score"),
            .text("grade", grade.0),
            .labeled("score", String(Int(score))),
            .labeled("color", color),
            .flag("decodesScore", decodes),
        ])
    }

    /// Scores from perfect to one that needs attention.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Perfect") { score = 100; state = .content },
            SpecimenCase("Good") { score = 72; state = .content },
            SpecimenCase("Fair") { score = 55; state = .content },
            SpecimenCase("Needs attention") { score = 18; state = .content },
        ]
    }
}

private struct ScoreGaugeCardPage: View {
    @State private var score = 72.0
    @State private var hasData = true
    @State private var decodes = false
    @State private var style: ScoreGaugeCard.Style = .card
    @State private var tone: HeroHalfGauge.Tone = .onColor
    @State private var showsMaximum = false
    @State private var showsTrend = false
    @State private var valueKind: ScoreValueKind = .score
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ScoreGaugeCard",
            summary: "A score as a hero half-gauge with zones; “not enough data” without a score. .hero is the top of a screen, edge to edge.",
            since: "1.2.0",
            apps: [.tenra],
            canvas: style == .hero ? .bleed : .fill,
            notes: [
                "decodesScore (2.7.0): the score decodes itself as it appears and when it changes.",
                ".hero (4.2.0): no card and no .screenPadding(); on colour its gradient starts at the screen's top edge, deep with white text in dark mode, pale with black text in light mode (4.5.1). A long score shrinks to stay inside the arc (4.5.1). “Open as a screen” shows it there.",
                "value:fractionDigits:unit: (4.3.0) shows a rate, “12.4%”, on a scale of maxScore; Trend(direction:change:caption:) a change in the score's own units, “+5”.",
                "amount:currency:maxValue:norm: (4.5.0) shows an amount in the app's format, hidden with the app's amounts, with a reference (an average, a budget) notched on the arc.",
            ],
            styles: ["card", "hero"],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                ScoreGaugeCardSkeleton(style: style)
            } else {
                switch valueKind {
                case .score:
                    ScoreGaugeSample(score: score, hasData: hasData, decodes: decodes, style: style, tone: tone,
                                     showsMaximum: showsMaximum, showsTrend: showsTrend)
                case .rate:
                    SavingsRateSample(rate: score * 0.4, hasData: hasData, decodes: decodes, style: style, tone: tone,
                                      showsTrend: showsTrend)
                case .amount:
                    // Up to 2 000 000 ₸: a long amount shrinks inside the arc (4.5.1).
                    LargeExpenseSample(amount: score * 20_000, hasData: hasData, style: style, tone: tone)
                }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Style", selection: $style, options: [("Card", .card), ("Hero", .hero)])
            if style == .hero {
                ChoiceControl("Tone", selection: $tone, options: [("On colour", .onColor), ("On surface", .onSurface)])
            }
            ChoiceControl("Value", selection: $valueKind, options: [("Score", .score), ("Rate", .rate), ("Amount", .amount)])
            SliderControl("Score", value: $score, in: 0...100, step: 1)
            ToggleControl("Has data", isOn: $hasData)
            ToggleControl("Shows /100", isOn: $showsMaximum)
            ToggleControl("Trend", isOn: $showsTrend)
            ToggleControl("Decodes score", isOn: $decodes)
            NavigationLink {
                ScoreHeroScreen(score: score, tone: tone)
            } label: {
                Label("Open as a screen", systemImage: "iphone")
                    .font(AppTypography.bodySmall.weight(.medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .tint(AppColors.accent)
        }
    }

    /// The card (or its skeleton) as the controls set it: a score, a rate or an amount, the
    /// defaults left out.
    private var code: String {
        let styleArgument = SwiftCode.Argument.option("style", ".\(style)", default: ".card")
        if state == .loading {
            return SwiftCode.call("ScoreGaugeCardSkeleton", [styleArgument])
        }
        // The tone matters on the hero only.
        let toneArgument = style == .hero ? SwiftCode.Argument.option("tone", ".\(tone)", default: ".onColor") : nil
        switch valueKind {
        case .score:
            let grade = hasData ? (score >= 70 ? "Good" : score >= 40 ? "Fair" : "Low") : "Not enough data"
            return SwiftCode.call("ScoreGaugeCard", [
                .labeled("score", hasData ? String(Int(score)) : "nil"),
                .labeled("zoneTicks", "[40, 70]"),
                .text("grade", grade),
                .labeled("color", gradeColor(score, good: 70, fair: 40)),
                .text("subtitle", hasData ? "You're on track" : "Add a month of income to see your score"),
                .flag("decodesScore", decodes),
                styleArgument,
                toneArgument,
                .flag("showsMaximum", showsMaximum),
                trendArgument(direction: ".up", change: "+5"),
            ])
        case .rate:
            let rate = score * 0.4
            let grade = hasData ? (rate >= 20 ? "On target" : rate >= 10 ? "Below target" : "Low") : "Not enough data"
            return SwiftCode.call("ScoreGaugeCard", [
                .labeled("value", hasData ? SwiftCode.number(rate) : "nil"),
                .text("unit", "%"),
                .labeled("maxScore", "40"),
                .labeled("zoneTicks", "[10, 20]"),
                .text("grade", grade),
                .labeled("color", gradeColor(rate, good: 20, fair: 10)),
                .text("subtitle", "Target: 20% of income"),
                .flag("decodesScore", decodes),
                styleArgument,
                toneArgument,
                trendArgument(direction: ".down", change: "−1.6 pp"),
            ])
        case .amount:
            let amount = score * 20_000
            let usual = 30_700.0
            let ratio = (amount / usual).formatted(.number.precision(.fractionLength(1)))
            let color = !hasData ? "AppColors.Text.secondary"
                : amount / usual >= 8 ? "AppColors.Status.negative" : "AppColors.Status.warning"
            return SwiftCode.call("ScoreGaugeCard", [
                .labeled("amount", hasData ? SwiftCode.number(amount) : "nil"),
                .text("currency", "KZT"),
                .labeled("maxValue", SwiftCode.number((max(amount, usual) * 1.15).rounded())),
                .labeled("norm", SwiftCode.number(usual)),
                .text("grade", hasData ? ratio + "× the usual" : "Not enough data"),
                .labeled("color", color),
                .text("subtitle", "Furniture, 3 Oct"),
                styleArgument,
                toneArgument,
            ])
        }
    }

    /// The grade's colour as Swift writes it: positive from `good`, warning from `fair`.
    private func gradeColor(_ value: Double, good: Double, fair: Double) -> String {
        guard hasData else { return "AppColors.Text.secondary" }
        return value >= good ? "AppColors.Status.positive" : value >= fair ? "AppColors.Status.warning" : "AppColors.Status.negative"
    }

    /// `trend:` with the Trend control on, in the value's own units.
    private func trendArgument(direction: String, change: String) -> SwiftCode.Argument? {
        guard showsTrend else { return nil }
        return .labeled("trend", SwiftCode.call(".init", [
            .labeled("direction", direction),
            .text("change", change),
            .text("caption", "since last month"),
        ]))
    }

    /// A health score, one without data, a savings rate and a large expense.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Good score") {
                valueKind = .score; score = 86; hasData = true; showsMaximum = true; showsTrend = true
                state = .content
            },
            SpecimenCase("No data") {
                valueKind = .score; score = 0; hasData = false; showsMaximum = false; showsTrend = false
                state = .content
            },
            SpecimenCase("Savings rate") {
                valueKind = .rate; score = 45; hasData = true; showsMaximum = false; showsTrend = true
                state = .content
            },
            SpecimenCase("Large expense") {
                valueKind = .amount; score = 60; hasData = true; showsMaximum = false; showsTrend = false
                state = .content
            },
        ]
    }
}

/// The score card with the Gallery's grades: Good from 70, Fair from 40, Low below.
private struct ScoreGaugeSample: View {
    let score: Double
    var hasData = true
    var decodes = false
    var style: ScoreGaugeCard.Style = .card
    var tone: HeroHalfGauge.Tone = .onColor
    var showsMaximum = false
    var showsTrend = false

    var body: some View {
        ScoreGaugeCard(score: hasData ? Int(score) : nil, zoneTicks: [40, 70],
                       grade: hasData ? (score >= 70 ? "Good" : score >= 40 ? "Fair" : "Low") : "Not enough data",
                       color: hasData ? (score >= 70 ? AppColors.Status.positive : score >= 40 ? AppColors.Status.warning : AppColors.Status.negative)
                           : AppColors.Text.secondary,
                       subtitle: hasData ? "You're on track" : "Add a month of income to see your score",
                       decodesScore: decodes,
                       style: style,
                       tone: tone,
                       showsMaximum: showsMaximum,
                       trend: showsTrend ? .init(direction: .up, change: "+5", caption: "since last month") : nil)
    }
}

/// A rate on the score card (4.3.0): "12.4%" on a 0–40% scale with the 10% and 20% marks.
private struct SavingsRateSample: View {
    let rate: Double
    var hasData = true
    var decodes = false
    var style: ScoreGaugeCard.Style = .card
    var tone: HeroHalfGauge.Tone = .onColor
    var showsTrend = false

    var body: some View {
        ScoreGaugeCard(value: hasData ? rate : nil, fractionDigits: 1, unit: "%", maxScore: 40, zoneTicks: [10, 20],
                       grade: hasData ? (rate >= 20 ? "On target" : rate >= 10 ? "Below target" : "Low") : "Not enough data",
                       color: hasData ? (rate >= 20 ? AppColors.Status.positive : rate >= 10 ? AppColors.Status.warning : AppColors.Status.negative)
                           : AppColors.Text.secondary,
                       subtitle: "Target: 20% of income",
                       decodesScore: decodes,
                       style: style,
                       tone: tone,
                       trend: showsTrend ? .init(direction: .down, change: "−1.6 pp", caption: "since last month") : nil)
    }
}

/// What the Value control shows.
private enum ScoreValueKind: Hashable {
    case score, rate, amount
}

/// An amount on the card (4.5.0): a large expense against the usual one, notched on the arc.
private struct LargeExpenseSample: View {
    let amount: Double
    var hasData = true
    var style: ScoreGaugeCard.Style = .card
    var tone: HeroHalfGauge.Tone = .onColor

    private let usual = 30_700.0

    var body: some View {
        ScoreGaugeCard(amount: hasData ? amount : nil, currency: "KZT", maxValue: max(amount, usual) * 1.15, norm: usual,
                       grade: hasData ? "\((amount / usual).formatted(.number.precision(.fractionLength(1))))× the usual" : "Not enough data",
                       color: hasData ? (amount / usual >= 8 ? AppColors.Status.negative : AppColors.Status.warning) : AppColors.Text.secondary,
                       subtitle: "Furniture, 3 Oct",
                       style: style,
                       tone: tone)
    }
}

/// `ScoreGaugeCard(style: .hero)` where it lives: the top of a screen under an inline navigation
/// bar, edge to edge, and glass cards that rise over the bottom of its gradient.
private struct ScoreHeroScreen: View {
    let score: Double
    let tone: HeroHalfGauge.Tone

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                ScoreGaugeSample(score: score, style: .hero, tone: tone, showsMaximum: true, showsTrend: true)
                VStack(spacing: AppSpacing.lg) {
                    TargetProgressSampleCard(title: "Savings rate", current: 0.18, target: 0.2)
                    TargetProgressSampleCard(title: "Emergency fund", current: 2.4, target: 3)
                }
                .screenPadding()
                // The cards rise over the fading end of the gradient.
                .padding(.top, -AppSpacing.xxl)
            }
            .padding(.bottom, AppSpacing.lg)
        }
        // The colour reaches the top of the screen under the bar (4.5.0).
        .heroScrollEdge()
        .navigationTitle("Financial health")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// A plain glass card with a title and a bar, for the hero screen sample.
private struct TargetProgressSampleCard: View {
    let title: String
    let current: Double
    let target: Double

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text(title)
                .font(AppTypography.bodyEmphasis)
                .foregroundStyle(AppColors.Text.primary)
            LinearProgressBar(value: min(current / target, 1), color: AppColors.Status.positive)
            Text(verbatim: "\(current.formatted(.number.precision(.fractionLength(0...2)))) of \(target.formatted(.number.precision(.fractionLength(0...2))))")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.Text.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardContentPadding()
        .cardStyle()
    }
}

private struct MetricCardPage: View {
    @State private var placement: MetricCardChartPlacement? = .trailing
    @State private var showsTrend = true
    @State private var state: SpecimenState = .content

    private let slices: [DonutSlice] = GallerySamples.slices

    var body: some View {
        ComponentPage(
            name: "MetricCard",
            summary: "A figure with its trend badge and a chart: on the trailing edge, full width under it, or none.",
            since: "1.5.0",
            apps: [.tenra],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            if state == .loading {
                MetricCardSkeleton(chartPlacement: placement)
            } else {
                switch placement {
                case .bottom:
                    MetricCard(title: "Spending", subtitle: "Less than last month",
                               value: .amount(280_000, currency: "KZT"),
                               trend: showsTrend ? .init(direction: .down, changePercent: -12.5, color: AppColors.Status.positive) : nil,
                               chartPlacement: .bottom) {
                        HeroBarPair(previous: 320_000, current: 280_000, color: AppColors.accent, currency: "KZT")
                    }
                case .trailing:
                    MetricCard(title: "Top category", subtitle: "Food took 42% of spending",
                               value: .amount(185_000, currency: "KZT"),
                               trend: showsTrend ? .init(direction: .up, changePercent: 12.4, color: AppColors.Status.negative) : nil) {
                        MiniDonut(slices: slices)
                    }
                case nil:
                    MetricCard(title: "Savings rate", subtitle: "You kept a fifth of your income",
                               value: .text("21"), unit: "%",
                               trend: showsTrend ? .init(direction: .up, changePercent: 3.2) : nil)
                }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Chart", selection: $placement, options: [("Trailing", .trailing), ("Bottom", .bottom), ("None", nil)])
            ToggleControl("Trend badge", isOn: $showsTrend)
        }
    }

    /// The card (or its skeleton) as the controls set it; `slices` is the app's data.
    private var code: String {
        if state == .loading {
            let placementCode = placement.map { ".\($0)" } ?? "nil"
            return SwiftCode.call("MetricCardSkeleton", [.option("chartPlacement", placementCode, default: ".trailing")])
        }
        switch placement {
        case .bottom:
            return SwiftCode.call("MetricCard", [
                .text("title", "Spending"),
                .text("subtitle", "Less than last month"),
                .labeled("value", amountCode(280_000)),
                trendArgument(".down", percent: -12.5, color: "AppColors.Status.positive"),
                .labeled("chartPlacement", ".bottom"),
            ], trailing: SwiftCode.call("HeroBarPair", [
                .labeled("previous", SwiftCode.number(320_000)),
                .labeled("current", SwiftCode.number(280_000)),
                .labeled("color", "AppColors.accent"),
                .text("currency", "KZT"),
            ]))
        case .trailing:
            return SwiftCode.call("MetricCard", [
                .text("title", "Top category"),
                .text("subtitle", "Food took 42% of spending"),
                .labeled("value", amountCode(185_000)),
                trendArgument(".up", percent: 12.4, color: "AppColors.Status.negative"),
            ], trailing: "MiniDonut(slices: slices)")
        case nil:
            return SwiftCode.call("MetricCard", [
                .text("title", "Savings rate"),
                .text("subtitle", "You kept a fifth of your income"),
                .labeled("value", ".text(" + SwiftCode.string("21") + ")"),
                .text("unit", "%"),
                trendArgument(".up", percent: 3.2, color: nil),
            ])
        }
    }

    /// A value's amount as Swift writes it: `.amount(280_000, currency: "KZT")`.
    private func amountCode(_ amount: Double) -> String {
        ".amount(" + SwiftCode.number(amount) + ", currency: " + SwiftCode.string("KZT") + ")"
    }

    /// `trend:` with the badge on; `color` overrides the direction's own.
    private func trendArgument(_ direction: String, percent: Double, color: String?) -> SwiftCode.Argument? {
        guard showsTrend else { return nil }
        return .labeled("trend", SwiftCode.call(".init", [
            .labeled("direction", direction),
            .labeled("changePercent", SwiftCode.number(percent)),
            color.map { SwiftCode.Argument.labeled("color", $0) },
        ]))
    }

    /// Spending under a bar pair, the top category by a donut, a rate alone.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Spending down") { placement = .bottom; showsTrend = true; state = .content },
            SpecimenCase("Top category") { placement = .trailing; showsTrend = true; state = .content },
            SpecimenCase("Savings rate") { placement = nil; showsTrend = false; state = .content },
        ]
    }
}

private struct InsightsStatCardPage: View {
    @State private var showsChange = true
    @State private var showsFooter = true
    @State private var state: SpecimenState = .content
    /// The two totals, which the cases change.
    @State private var income = 640_000.0
    @State private var expenses = 921_300.0

    var body: some View {
        ComponentPage(
            name: "InsightsStatCard",
            summary: "A total in the insights grid with a change badge and a footer slot.",
            apps: [.tenra],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AppSpacing.md) {
                if state == .loading {
                    InsightsStatCardSkeleton()
                    InsightsStatCardSkeleton()
                } else {
                    InsightsStatCard(title: "Income", amount: income, currency: "KZT",
                                     color: GallerySamples.incomeColor, previous: showsChange ? 580_000 : nil, upIsGood: true)
                    InsightsStatCard(title: "Expenses", amount: expenses, currency: "KZT",
                                     color: AppColors.Text.primary, previous: showsChange ? 870_000 : nil, upIsGood: false) {
                        if showsFooter {
                            ProportionBar(ratio: 0.7, leftColor: AppColors.Status.negative, rightColor: SurfaceStyle.glass.containerStrong, height: 6)
                                .padding(.top, AppSpacing.xxs)
                        }
                    }
                }
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Change badge", isOn: $showsChange)
            ToggleControl("Footer", isOn: $showsFooter)
        }
    }

    /// The two cards (or a skeleton) as the controls set them; `incomeColor` is the app's own,
    /// `surface` the `\.surfaceStyle` of the environment.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("InsightsStatCardSkeleton")
        }
        let incomePrevious: SwiftCode.Argument? = showsChange
            ? SwiftCode.Argument.labeled("previous", SwiftCode.number(580_000)) : nil
        let expensesPrevious: SwiftCode.Argument? = showsChange
            ? SwiftCode.Argument.labeled("previous", SwiftCode.number(870_000)) : nil
        let incomeCard = SwiftCode.call("InsightsStatCard", [
            .text("title", "Income"),
            .labeled("amount", SwiftCode.number(income)),
            .text("currency", "KZT"),
            .labeled("color", "incomeColor"),
            incomePrevious,
        ])
        let footer = SwiftCode.modifier(
            SwiftCode.call("ProportionBar", [
                .labeled("ratio", "0.7"),
                .labeled("leftColor", "AppColors.Status.negative"),
                .labeled("rightColor", "surface.containerStrong"),
                .labeled("height", "6"),
            ]),
            "padding", [.positional(".top"), .positional("AppSpacing.xxs")]
        )
        let expensesCard = SwiftCode.call("InsightsStatCard", [
            .text("title", "Expenses"),
            .labeled("amount", SwiftCode.number(expenses)),
            .text("currency", "KZT"),
            expensesPrevious,
            .labeled("upIsGood", "false"),
        ], trailing: showsFooter ? footer : nil)
        return incomeCard + "\n" + expensesCard
    }

    /// A usual month, the first one, a bonus, and a month with nothing.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Usual month") {
                income = 640_000; expenses = 921_300; showsChange = true; showsFooter = true; state = .content
            },
            SpecimenCase("First month") {
                income = 640_000; expenses = 921_300; showsChange = false; showsFooter = true; state = .content
            },
            SpecimenCase("Bonus month") {
                income = 12_500_000; expenses = 921_300; showsChange = true; showsFooter = true; state = .content
            },
            SpecimenCase("Nothing yet") {
                income = 0; expenses = 0; showsChange = false; showsFooter = false; state = .content
            },
        ]
    }
}

private struct StatTilePage: View {
    @State private var showsIcon = true
    @State private var accent = false
    @State private var state: SpecimenState = .content
    /// The two figures, which the cases change.
    @State private var distance = "12.4 km"
    @State private var catches = "7"

    var body: some View {
        ComponentPage(
            name: "StatTile",
            summary: "One figure with its caption and an optional symbol: a trip's distance, a profile's count.",
            since: "0.4.0",
            apps: [.dalada],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            HStack(spacing: AppSpacing.md) {
                if state == .loading {
                    StatTileSkeleton()
                    StatTileSkeleton()
                } else {
                    StatTile(title: "Distance", value: distance, systemImage: showsIcon ? "point.topleft.down.to.point.bottomright.curvepath" : nil,
                             valueColor: accent ? AppColors.accent : AppColors.Text.primary)
                    StatTile(title: "Catches", value: catches, systemImage: showsIcon ? "fish" : nil,
                             valueColor: accent ? AppColors.accent : AppColors.Text.primary)
                }
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Icon", isOn: $showsIcon)
            ToggleControl("Accent value", isOn: $accent)
        }
    }

    /// The two tiles (or a skeleton) as the controls set them, the defaults left out.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("StatTileSkeleton")
        }
        return tileCode("Distance", distance, symbol: "point.topleft.down.to.point.bottomright.curvepath")
            + "\n" + tileCode("Catches", catches, symbol: "fish")
    }

    /// One tile as Swift writes it.
    private func tileCode(_ title: String, _ value: String, symbol: String) -> String {
        let systemImage: SwiftCode.Argument? = showsIcon ? SwiftCode.Argument.text("systemImage", symbol) : nil
        return SwiftCode.call("StatTile", [
            .text("title", title),
            .text("value", value),
            systemImage,
            .option("valueColor", accent ? "AppColors.accent" : "AppColors.Text.primary", default: "AppColors.Text.primary"),
        ])
    }

    /// A day out, a long expedition, the first trip.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Day trip") {
                distance = "12.4 km"; catches = "7"; state = .content
            },
            SpecimenCase("Expedition") {
                distance = "1,284.5 km"; catches = "312"; state = .content
            },
            SpecimenCase("First trip") {
                distance = "0 km"; catches = "0"; state = .content
            },
        ]
    }
}

private struct StatsStripPage: View {
    @State private var count = 4
    @State private var state: SpecimenState = .content
    @State private var explainsFirst = false
    @State private var showsHeader = false
    /// The five counters' values, which the cases change.
    @State private var values = ["42", "17", "384", "9", "5"]

    private var all: [StatsStrip.Item] {
        [
            .init(
                value: values[0], title: "days outdoors",
                info: explainsFirst ? "Days with a trip or a walk of at least an hour, since your first trip." : nil,
                infoTitle: "Days outdoors"
            ),
            .init(value: values[1], title: "trips"),
            .init(value: values[2], title: "km"), .init(value: values[3], title: "catches"),
            .init(value: values[4], title: "places"),
        ]
    }

    var body: some View {
        ComponentPage(
            name: "StatsStrip",
            summary: "Counters side by side in a card; two columns when a number does not fit, and at accessibility text sizes.",
            since: "1.12.0",
            apps: [.tenra, .dalada, .platina],
            canvas: .fill,
            notes: [
                "The numbers keep one size (8.24.0): side by side while each fits its column, in two columns once one does not, the last alone and centred under an odd count. They shrink only where even half the card is too narrow.",
                "info: (8.19.0) puts an InfoTip after a counter's caption: how the number is counted, where it comes from. infoTitle: is its heading, the counter's full name when the caption is only a unit.",
                "A header over the counters, in the same card (8.24.0): StatsStrip(items:) { LinearProgressBar(value:) }, what they sum up.",
            ],
            dos: [
                "Keep the numbers short: \"54 h\" rather than \"53 h 50 min\", \"Yesterday\" rather than a date and a time.",
            ],
            donts: [
                "Don't shrink a number to keep a row: the strip moves to two columns by itself.",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                StatsStripSkeleton(count: count)
            } else if showsHeader {
                StatsStrip(items: Array(all.prefix(count))) {
                    LinearProgressBar(value: 0.64)
                }
            } else {
                StatsStrip(items: Array(all.prefix(count)))
            }
        } controls: {
            StateControl(state: $state)
            StepperControl("Counters", value: $count, in: 2...5)
            ToggleControl("Explain the first (info:)", isOn: $explainsFirst)
            ToggleControl("Header (a progress bar)", isOn: $showsHeader)
        }
    }

    /// The strip as the controls set it, the defaults left out.
    private var code: String {
        let items = all.prefix(count).map { item -> String in
            let info: SwiftCode.Argument? = item.info.map { SwiftCode.Argument.text("info", $0) }
            let infoTitle: SwiftCode.Argument? = item.info == nil
                ? nil : item.infoTitle.map { SwiftCode.Argument.text("infoTitle", $0) }
            return SwiftCode.call(".init", [.text("value", item.value), .text("title", item.title), info, infoTitle])
        }
        return SwiftCode.call(
            "StatsStrip", [.labeled("items", SwiftCode.array(items))],
            trailing: showsHeader ? "LinearProgressBar(value: 0.64)" : nil
        )
    }

    /// A profile's counters, from the first day to years of trips.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("New account") {
                values = ["0", "0", "0", "0", "0"]; count = 4; explainsFirst = false; state = .content
            },
            SpecimenCase("Season") {
                values = ["42", "17", "384", "9", "5"]; count = 4; explainsFirst = false; state = .content
            },
            SpecimenCase("Huge numbers") {
                values = ["1,284", "312", "12,480", "2,045", "96"]; count = 5; explainsFirst = false; state = .content
            },
            SpecimenCase("A long number") {
                values = ["42", "1,284 h 40 min", "384", "9", "5"]; count = 4; explainsFirst = false; state = .content
            },
            SpecimenCase("Explained") {
                values = ["42", "17", "384", "9", "5"]; count = 3; explainsFirst = true; state = .content
            },
        ]
    }
}

private struct StreakCardPage: View {
    @State private var isActive = true
    @State private var state: SpecimenState = .content
    /// The running streak and the best one, which the cases change.
    @State private var weeks = 3
    @State private var best = 5

    var body: some View {
        ComponentPage(
            name: "StreakCard",
            summary: "A streak: a flame while it runs (grey once it stopped), what to do next, the best result.",
            since: "1.12.0",
            apps: [.dalada, .platina],
            canvas: .fill,
            anatomy: [
                "Symbol: 24 pt, in the accent while the streak runs, grey once it has stopped (`systemImage:`, `isActive:`)",
                "Title: what the streak is, such as “3 weeks in a row” (`title:`)",
                "Subtitle: what to do next to keep it, in grey (`subtitle:`)",
                "Best: on the trailing edge, the value over its caption (`value:`, `valueCaption:`)",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                StreakCardSkeleton()
            } else {
                StreakCard(systemImage: "flame.fill", isActive: isActive,
                           title: isActive ? "\(weeks) weeks in a row" : "No streak",
                           subtitle: isActive ? "Head out by Sunday to keep it" : "One trip this week starts it",
                           value: "\(best)", valueCaption: "best")
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Running", isOn: $isActive)
        }
    }

    /// The card as the controls set it.
    private var code: String {
        let title = isActive ? "\(weeks) weeks in a row" : "No streak"
        let subtitle = isActive ? "Head out by Sunday to keep it" : "One trip this week starts it"
        return SwiftCode.call("StreakCard", [
            .text("systemImage", "flame.fill"),
            .labeled("isActive", isActive ? "true" : "false"),
            .text("title", title),
            .text("subtitle", subtitle),
            .text("value", String(best)),
            .text("valueCaption", "best"),
        ])
    }

    /// Streaks from none to years.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Running") {
                isActive = true; weeks = 3; best = 5; state = .content
            },
            SpecimenCase("New record") {
                isActive = true; weeks = 12; best = 12; state = .content
            },
            SpecimenCase("Three years") {
                isActive = true; weeks = 156; best = 156; state = .content
            },
            SpecimenCase("Stopped") {
                isActive = false; weeks = 0; best = 8; state = .content
            },
            SpecimenCase("Never started") {
                isActive = false; weeks = 0; best = 0; state = .content
            },
        ]
    }
}

private struct ProgressRingTilePage: View {
    @State private var spent = 185_000.0
    @State private var hasLimit = true
    @State private var isSelected = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ProgressRingTile",
            summary: "A category coin inside its budget ring, with the title under it.",
            since: "1.5.0",
            apps: [.tenra],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                ProgressRingTileSkeleton()
            } else {
                ProgressRingTile(title: "Food", systemImage: "fork.knife", color: .orange,
                                 progress: hasLimit ? LimitProgress(spent: spent, limit: 250_000) : nil,
                                 isSelected: isSelected) { isSelected.toggle() }
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Spent of 250 000", value: $spent, in: 0...400_000, step: 1_000)
            ToggleControl("Has a limit", isOn: $hasLimit)
            ToggleControl("Selected", isOn: $isSelected)
        }
    }

    /// The tile (or its skeleton) as the controls set it; `category` is the app's model.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("ProgressRingTileSkeleton")
        }
        let progress: SwiftCode.Argument? = hasLimit
            ? SwiftCode.Argument.labeled("progress", SwiftCode.call("LimitProgress", [
                .labeled("spent", SwiftCode.number(spent)),
                .labeled("limit", SwiftCode.number(250_000)),
            ]))
            : nil
        return SwiftCode.call("ProgressRingTile", [
            .text("title", "Food"),
            .text("systemImage", "fork.knife"),
            .labeled("color", "category.color"),
            progress,
            .flag("isSelected", isSelected),
        ], trailing: "select(category)")
    }

    /// A category without a budget, half spent, over it, picked.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("No limit") {
                hasLimit = false; spent = 185_000; isSelected = false; state = .content
            },
            SpecimenCase("Half spent") {
                hasLimit = true; spent = 125_000; isSelected = false; state = .content
            },
            SpecimenCase("Over the limit") {
                hasLimit = true; spent = 320_000; isSelected = false; state = .content
            },
            SpecimenCase("Selected") {
                hasLimit = true; spent = 185_000; isSelected = true; state = .content
            },
        ]
    }
}

private struct ProgressRingTileGridPage: View {
    @State private var columns = 0
    @State private var state: SpecimenState = .content
    /// How many categories the grid shows, which the cases change.
    @State private var count = 4

    var body: some View {
        ComponentPage(
            name: "ProgressRingTileGrid",
            summary: "Ring tiles in a grid with each amount (and limit) under it: Tenra's categories.",
            since: "1.10.0",
            apps: [.tenra],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            if state == .loading {
                ProgressRingTileGridSkeleton(count: count, columns: columns == 0 ? nil : columns)
            } else {
                ProgressRingTileGrid(items: Array(GallerySamples.tileItems.prefix(count)), currency: "KZT",
                                     columns: columns == 0 ? nil : columns) { _ in }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Columns", selection: $columns, options: [("Adaptive", 0), ("3", 3), ("4", 4)])
        }
    }

    /// The grid (or its skeleton) as the controls set it; `tiles` are the app's items.
    private var code: String {
        let columnsArgument: SwiftCode.Argument? = columns == 0
            ? nil : SwiftCode.Argument.labeled("columns", String(columns))
        if state == .loading {
            return SwiftCode.call("ProgressRingTileGridSkeleton", [
                .number("count", Double(count), default: 8),
                columnsArgument,
            ])
        }
        return SwiftCode.call("ProgressRingTileGrid", [
            .labeled("items", "tiles"),
            .text("currency", "KZT"),
            columnsArgument,
        ], trailing: "tile in open(tile.id)")
    }

    /// A month's categories, a single one, three to a row.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Four categories") { count = 4; columns = 0; state = .content },
            SpecimenCase("One category") { count = 1; columns = 0; state = .content },
            SpecimenCase("Three a row") { count = 4; columns = 3; state = .content },
        ]
    }
}

#Preview { NavigationStack { ProgressCardsScreen() } }
