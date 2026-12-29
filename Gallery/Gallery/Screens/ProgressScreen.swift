//
//  ProgressScreen.swift
//  DesignKit Gallery
//
//  Progress and gauges: bars, rings, proportions, half-gauges, milestones, bar pairs — mini for
//  cards and hero for detail screens.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct ProgressScreen: View {
    static let title = "Progress & Gauges"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        LinearProgressBarPage()
        ProgressRingPage()
        ProportionBarPage()
        AmountComparisonBarPage()
        MiniDonutPage()
        ProportionBarsPage()
        HalfGaugePage()
        MilestoneGaugePage()
        BarPairPage()
        MiniBarsPage()
    }
}

private struct LinearProgressBarPage: View {
    @State private var value = 0.72
    @State private var height = 8.0
    @State private var projected = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "LinearProgressBar",
            summary: "A bar of progress; over 100% it turns red. A projection shows where the period will end.",
            apps: [.tenra, .dalada, .platina],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            if state == .loading {
                LinearProgressBarSkeleton(height: height)
            } else {
                LinearProgressBar(percentage: value * 100, isOverBudget: value > 1, color: AppColors.accent,
                                  height: height, projectedPercentage: projected ? min(value * 130, 150) : nil)
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Progress", value: $value, in: 0...1.5, step: 0.01) { "\(Int($0 * 100))%" }
            SliderControl("Height", value: $height, in: 4...16, step: 1)
            ToggleControl("Projection", isOn: $projected)
        }
    }

    /// The bar as the controls set it, the defaults left out; percentages rounded as the slider shows them.
    private var code: String {
        let projection: SwiftCode.Argument? = projected
            ? .number("projectedPercentage", (min(value * 130, 150) * 10).rounded() / 10) : nil
        return SwiftCode.call("LinearProgressBar", [
            .number("percentage", (value * 100).rounded()),
            .labeled("isOverBudget", value > 1 ? "true" : "false"),
            .labeled("color", "AppColors.accent"),
            .number("height", height, default: 8),
            projection,
        ])
    }

    /// A budget from untouched to over its limit.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Zero") {
                value = 0; height = 8; projected = false; state = .content
            },
            SpecimenCase("Complete") {
                value = 1; height = 8; projected = false; state = .content
            },
            SpecimenCase("Over the limit") {
                value = 1.35; height = 8; projected = false; state = .content
            },
            SpecimenCase("Heading over") {
                value = 0.85; height = 8; projected = true; state = .content
            },
            SpecimenCase("Thin track") {
                value = 0.4; height = 4; projected = false; state = .content
            },
        ]
    }
}

private struct ProgressRingPage: View {
    @State private var progress = 0.45
    @State private var lineWidth = 5.0
    @State private var showsTrack = true
    @State private var celebrates = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ProgressRing",
            summary: "A ring of progress around something (a category coin); red once over.",
            apps: [.tenra, .platina],
            notes: [
                "celebratesCompletion (2.3.0): a goal ring, green at any fill (2.3.1). Reaching 100 % draws a checkmark in, the ring glows once and the success haptic plays. Off for budgets.",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                ProgressRingSkeleton(size: AppIconSize.Tile.xxl, lineWidth: lineWidth)
            } else {
                ProgressRing(progress: progress, size: AppIconSize.Tile.xxl, lineWidth: lineWidth,
                             isOverBudget: !celebrates && progress > 1, showsTrack: showsTrack,
                             celebratesCompletion: celebrates)
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Progress", value: $progress, in: 0...1.5, step: 0.01) { "\(Int($0 * 100))%" }
            SliderControl("Line width", value: $lineWidth, in: 2...10, step: 1)
            ToggleControl("Track", isOn: $showsTrack)
            ToggleControl("Celebrates completion (goal)", isOn: $celebrates)
        }
    }

    /// The ring as the controls set it, the defaults left out.
    private var code: String {
        SwiftCode.call("ProgressRing", [
            .number("progress", (progress * 100).rounded() / 100),
            .labeled("size", "AppIconSize.Tile.xxl"),
            .number("lineWidth", lineWidth, default: 3),
            .flag("isOverBudget", !celebrates && progress > 1),
            .flag("showsTrack", showsTrack),
            .flag("celebratesCompletion", celebrates),
        ])
    }

    /// Budgets and goals around a category coin.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Not started") {
                progress = 0; lineWidth = 5; showsTrack = true; celebrates = false; state = .content
            },
            SpecimenCase("Almost spent") {
                progress = 0.92; lineWidth = 5; showsTrack = true; celebrates = false; state = .content
            },
            SpecimenCase("Over budget") {
                progress = 1.32; lineWidth = 5; showsTrack = true; celebrates = false; state = .content
            },
            SpecimenCase("Goal reached") {
                progress = 1; lineWidth = 5; showsTrack = true; celebrates = true; state = .content
            },
            SpecimenCase("Category coin") {
                progress = 0.64; lineWidth = 3; showsTrack = false; celebrates = false; state = .content
            },
        ]
    }
}

private struct ProportionBarPage: View {
    @State private var ratio = 0.65
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ProportionBar",
            summary: "One bar split in two: a share and the rest.",
            apps: [.tenra],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            if state == .loading {
                ProportionBarSkeleton()
            } else {
                ProportionBar(ratio: ratio, leftColor: GallerySamples.incomeColor, rightColor: SurfaceStyle.glass.containerStrong)
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Share", value: $ratio, in: 0...1, step: 0.01) { "\(Int($0 * 100))%" }
        }
    }

    /// The bar as the controls set it, the defaults left out; `incomeColor` is the app's money
    /// colour, `surface` its `@Environment(\.surfaceStyle)`.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("ProportionBarSkeleton")
        }
        return SwiftCode.call("ProportionBar", [
            .number("ratio", (ratio * 100).rounded() / 100),
            .labeled("leftColor", "incomeColor"),
            .labeled("rightColor", "surface.containerStrong"),
        ])
    }

    /// A share from none to all of it.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("None") {
                ratio = 0; state = .content
            },
            SpecimenCase("Half") {
                ratio = 0.5; state = .content
            },
            SpecimenCase("Almost all") {
                ratio = 0.97; state = .content
            },
            SpecimenCase("All") {
                ratio = 1; state = .content
            },
        ]
    }
}

private struct AmountComparisonBarPage: View {
    @State private var expenses = 921_300.0
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "AmountComparisonBar",
            summary: "Expenses against income as two bars with their amounts.",
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            if state == .loading {
                AmountComparisonBarSkeleton()
            } else {
                AmountComparisonBar(expenseAmount: expenses, incomeAmount: 640_000, currency: "KZT")
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Expenses (income 640 000)", value: $expenses, in: 0...1_200_000, step: 1_000)
        }
    }

    /// The bars as the controls set them, the expenses rounded to the slider's step.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("AmountComparisonBarSkeleton")
        }
        return SwiftCode.call("AmountComparisonBar", [
            .number("expenseAmount", (expenses / 1_000).rounded() * 1_000),
            .number("incomeAmount", 640_000),
            .text("currency", "KZT"),
        ])
    }

    /// A month from no spending to spending far past the income.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("No spending") {
                expenses = 0; state = .content
            },
            SpecimenCase("Under income") {
                expenses = 412_000; state = .content
            },
            SpecimenCase("Even") {
                expenses = 640_000; state = .content
            },
            SpecimenCase("Over income") {
                expenses = 1_150_000; state = .content
            },
        ]
    }
}

private struct MiniDonutPage: View {
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "MiniDonut",
            summary: "A compact breakdown ring for a card's trailing edge.",
            apps: [.tenra],
            code: code
        ) {
            if state == .loading {
                MiniDonutSkeleton()
            } else {
                MiniDonut(slices: GallerySamples.slices)
                    .frame(width: 80, height: 80)
            }
        } controls: {
            StateControl(state: $state)
        }
    }

    /// The ring, or its skeleton while loading; `slices` is the app's `[DonutSlice]`.
    private var code: String {
        state == .loading
            ? SwiftCode.call("MiniDonutSkeleton")
            : SwiftCode.call("MiniDonut", [.labeled("slices", "slices")])
    }
}

private struct ProportionBarsPage: View {
    @State private var hero = true
    @State private var onColor = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "Mini/HeroProportionBar",
            summary: "A breakdown as a stacked bar: mini for cards, hero with a tappable legend for detail screens.",
            apps: [.tenra],
            canvas: hero && onColor ? .bleed : .fill,
            notes: ["Hero inside .heroBackground (4.5.0): the segments in white, a step fainter after the largest; the legend in white."],
            code: code,
            cases: cases
        ) {
            if hero {
                if state == .loading {
                    HeroProportionBarSkeleton(segments: 4)
                } else {
                    HeroProportionBar(segments: GallerySamples.slices, currency: "KZT")
                        .galleryHeroBackground(onColor, color: AppColors.accent)
                }
            } else if state == .loading {
                MiniProportionBarSkeleton()
            } else {
                MiniProportionBar(segments: GallerySamples.slices)
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Size", selection: $hero, options: [("Hero", true), ("Mini", false)])
            if hero {
                HeroBackgroundControl(onColor: $onColor)
            }
        }
    }

    /// The bar as the controls set it; `slices` is the app's `[DonutSlice]`.
    private var code: String {
        if !hero {
            return state == .loading
                ? SwiftCode.call("MiniProportionBarSkeleton")
                : SwiftCode.call("MiniProportionBar", [.labeled("segments", "slices")])
        }
        if state == .loading {
            return SwiftCode.call("HeroProportionBarSkeleton")
        }
        let bar = SwiftCode.call("HeroProportionBar", [.labeled("segments", "slices"), .text("currency", "KZT")])
        return onColor ? SwiftCode.modifier(bar, "heroBackground", [.positional("AppColors.accent")]) : bar
    }

    /// Spending by category on a detail screen, on colour and in a card.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Detail screen") {
                hero = true; onColor = false; state = .content
            },
            SpecimenCase("On colour") {
                hero = true; onColor = true; state = .content
            },
            SpecimenCase("Card") {
                hero = false; onColor = false; state = .content
            },
        ]
    }
}

private struct HalfGaugePage: View {
    @State private var value = 0.62
    @State private var norm = true
    @State private var hero = true
    @State private var style: HeroHalfGauge.Style = .standard
    @State private var tone: HeroHalfGauge.Tone = .onSurface
    @State private var span = 130.0
    @State private var state: SpecimenState = .content

    private var bleeds: Bool { hero && style == .bleed }

    var body: some View {
        ComponentPage(
            name: "Mini/HeroHalfGauge",
            summary: "A value on a half-circle with an optional norm marker and zone ticks; .bleed runs a wider circle out past both edges with a knob on the value.",
            apps: [.tenra],
            canvas: bleeds || (hero && tone == .onColor) ? .bleed : .standard,
            notes: [
                ".bleed (4.2.0) takes the width it is offered: put it edge to edge, without .screenPadding(). Zones and the norm become notches.",
                "tone: .onColor draws a white arc for a coloured background, as ScoreGaugeCard(style: .hero) does. Without tone it follows .heroBackground (4.5.0).",
            ],
            styles: ["standard", "bleed"],
            code: code,
            cases: cases
        ) {
            if hero {
                if state == .loading {
                    HeroHalfGaugeSkeleton(style: style, diameter: 220, span: span)
                } else {
                    HeroHalfGauge(value: value, norm: norm ? 0.5 : nil, maxValue: 1, zoneTicks: [0.3, 0.7],
                                  color: AppColors.Status.positive, style: style, tone: tone, span: span, diameter: 220,
                                  lineWidth: bleeds ? 28 : 20)
                        .id("\(value)\(norm)\(style)\(tone)\(span)")
                        .galleryHeroBackground(tone == .onColor)
                }
            } else if state == .loading {
                MiniHalfGaugeSkeleton()
            } else {
                MiniHalfGauge(value: value, norm: norm ? 0.5 : nil, maxValue: 1, color: AppColors.Status.positive)
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Size", selection: $hero, options: [("Hero", true), ("Mini", false)])
            if hero {
                ChoiceControl("Style", selection: $style, options: [("Standard", .standard), ("Bleed", .bleed)])
                ChoiceControl("Tone", selection: $tone, options: [("On surface", .onSurface), ("On colour", .onColor)])
                if style == .bleed {
                    SliderControl("Span", value: $span, in: 90...170, step: 5)
                }
            }
            SliderControl("Value", value: $value, in: 0...1, step: 0.01)
            ToggleControl("Norm marker", isOn: $norm)
        }
    }

    /// The gauge as the controls set it, the defaults left out; on colour it follows
    /// `.heroBackground`, so it needs no `tone:`.
    private var code: String {
        let rounded = (value * 100).rounded() / 100
        let normMarker: SwiftCode.Argument? = norm ? .number("norm", 0.5) : nil
        if !hero {
            if state == .loading {
                return SwiftCode.call("MiniHalfGaugeSkeleton")
            }
            return SwiftCode.call("MiniHalfGauge", [
                .number("value", rounded),
                normMarker,
                .number("maxValue", 1),
                .labeled("color", "AppColors.Status.positive"),
            ])
        }
        let spanArgument: SwiftCode.Argument? = style == .bleed ? .number("span", span, default: 130) : nil
        if state == .loading {
            return SwiftCode.call("HeroHalfGaugeSkeleton", [
                .option("style", style == .bleed ? ".bleed" : ".standard", default: ".standard"),
                .number("diameter", 220, default: 240),
                spanArgument,
            ])
        }
        let gauge = SwiftCode.call("HeroHalfGauge", [
            .number("value", rounded),
            normMarker,
            .number("maxValue", 1),
            .labeled("zoneTicks", "[0.3, 0.7]"),
            .labeled("color", "AppColors.Status.positive"),
            .option("style", style == .bleed ? ".bleed" : ".standard", default: ".standard"),
            spanArgument,
            .number("diameter", 220, default: 240),
            .number("lineWidth", style == .bleed ? 28 : 20, default: 20),
        ])
        return tone == .onColor
            ? SwiftCode.modifier(gauge, "heroBackground", [.positional("AppColors.Status.positive")])
            : gauge
    }

    /// A score low, above its norm, edge to edge on colour, and in a card.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Low") {
                value = 0.18; norm = true; hero = true; style = .standard; tone = .onSurface; span = 130
                state = .content
            },
            SpecimenCase("Above the norm") {
                value = 0.82; norm = true; hero = true; style = .standard; tone = .onSurface; span = 130
                state = .content
            },
            SpecimenCase("Bleed on colour") {
                value = 0.62; norm = true; hero = true; style = .bleed; tone = .onColor; span = 130
                state = .content
            },
            SpecimenCase("Card") {
                value = 0.45; norm = false; hero = false; style = .standard; tone = .onSurface; span = 130
                state = .content
            },
        ]
    }
}

private struct MilestoneGaugePage: View {
    @State private var value = 4.2
    @State private var hero = true
    @State private var onColor = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "Mini/HeroMilestoneGauge",
            summary: "Progress towards a target on a segmented scale.",
            apps: [.tenra],
            canvas: hero && onColor ? .bleed : .fill,
            notes: ["Hero inside .heroBackground (4.5.0): white segments on translucent white, a white target."],
            code: code,
            cases: cases
        ) {
            if hero {
                if state == .loading {
                    HeroMilestoneGaugeSkeleton()
                } else {
                    HeroMilestoneGauge(value: value, target: 6, maxValue: 12, color: AppColors.accent)
                        .id("\(value)\(onColor)")
                        .galleryHeroBackground(onColor, color: AppColors.accent)
                }
            } else if state == .loading {
                MiniMilestoneGaugeSkeleton()
            } else {
                MiniMilestoneGauge(value: value, target: 6, maxValue: 12, color: AppColors.accent)
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Size", selection: $hero, options: [("Hero", true), ("Mini", false)])
            if hero {
                HeroBackgroundControl(onColor: $onColor)
            }
            SliderControl("Value (target 6 of 12)", value: $value, in: 0...12, step: 0.1)
        }
    }

    /// The gauge as the controls set it, the value rounded to the slider's step.
    private var code: String {
        let rounded = (value * 10).rounded() / 10
        let arguments: [SwiftCode.Argument?] = [
            .number("value", rounded),
            .number("target", 6),
            .number("maxValue", 12),
            .labeled("color", "AppColors.accent"),
        ]
        if !hero {
            return state == .loading
                ? SwiftCode.call("MiniMilestoneGaugeSkeleton")
                : SwiftCode.call("MiniMilestoneGauge", arguments)
        }
        if state == .loading {
            return SwiftCode.call("HeroMilestoneGaugeSkeleton")
        }
        let gauge = SwiftCode.call("HeroMilestoneGauge", arguments)
        return onColor ? SwiftCode.modifier(gauge, "heroBackground", [.positional("AppColors.accent")]) : gauge
    }

    /// A goal of 6 on a scale of 12: not started, reached, past it, and in a card.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Not started") {
                value = 0; hero = true; onColor = false; state = .content
            },
            SpecimenCase("Target reached") {
                value = 6; hero = true; onColor = false; state = .content
            },
            SpecimenCase("Past the target") {
                value = 8.4; hero = true; onColor = true; state = .content
            },
            SpecimenCase("Card") {
                value = 4.2; hero = false; onColor = false; state = .content
            },
        ]
    }
}

private struct BarPairPage: View {
    @State private var current = 280_000.0
    @State private var projection = false
    @State private var hero = true
    @State private var onColor = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "Mini/HeroBarPair",
            summary: "The previous period against the current one; a projection is dashed.",
            apps: [.tenra],
            canvas: hero && onColor ? .bleed : .standard,
            notes: ["Hero inside .heroBackground (4.5.0): a white bar, a translucent white one before it."],
            code: code,
            cases: cases
        ) {
            if hero {
                if state == .loading {
                    HeroBarPairSkeleton()
                } else {
                    HeroBarPair(previous: 320_000, current: current, color: AppColors.accent,
                                isProjection: projection, currency: "KZT")
                        .id("\(current)\(projection)\(onColor)")
                        .galleryHeroBackground(onColor, color: AppColors.Status.warning)
                }
            } else if state == .loading {
                MiniBarPairSkeleton()
            } else {
                MiniBarPair(previous: 320_000, current: current, color: AppColors.accent, isProjection: projection)
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Size", selection: $hero, options: [("Hero", true), ("Mini", false)])
            if hero {
                HeroBackgroundControl(onColor: $onColor)
            }
            SliderControl("Current (previous 320 000)", value: $current, in: 0...500_000, step: 1_000)
            ToggleControl("Projection", isOn: $projection)
        }
    }

    /// The pair as the controls set it, the defaults left out; the current amount rounded to the
    /// slider's step.
    private var code: String {
        let rounded = (current / 1_000).rounded() * 1_000
        if !hero {
            if state == .loading {
                return SwiftCode.call("MiniBarPairSkeleton")
            }
            return SwiftCode.call("MiniBarPair", [
                .number("previous", 320_000),
                .number("current", rounded),
                .labeled("color", "AppColors.accent"),
                .flag("isProjection", projection),
            ])
        }
        if state == .loading {
            return SwiftCode.call("HeroBarPairSkeleton")
        }
        let pair = SwiftCode.call("HeroBarPair", [
            .number("previous", 320_000),
            .number("current", rounded),
            .labeled("color", "AppColors.accent"),
            .flag("isProjection", projection),
            .text("currency", "KZT"),
        ])
        return onColor ? SwiftCode.modifier(pair, "heroBackground", [.positional("AppColors.Status.warning")]) : pair
    }

    /// This month's spending against the last one: less, more, a forecast and nothing yet.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Spent less") {
                current = 240_000; projection = false; hero = true; onColor = false; state = .content
            },
            SpecimenCase("Spent more") {
                current = 452_000; projection = false; hero = true; onColor = false; state = .content
            },
            SpecimenCase("Forecast") {
                current = 380_000; projection = true; hero = true; onColor = true; state = .content
            },
            SpecimenCase("Zero") {
                current = 0; projection = false; hero = true; onColor = false; state = .content
            },
        ]
    }
}

private struct MiniBarsPage: View {
    @State private var labels = true
    @State private var pickTallest = true
    @State private var state: SpecimenState = .content

    /// Spending by weekday, Monday first: Saturday is the busiest.
    private let values: [Double] = [18_000, 12_500, 15_000, 14_000, 22_000, 31_000, 9_500]

    var body: some View {
        ComponentPage(
            name: "MiniBars",
            summary: "A row of small bars, one in colour: the busiest weekday, today, a peak hour.",
            since: "8.3.0",
            apps: [.tenra, .platina],
            notes: [
                "For a card's 120×60 pt slot; the tallest bar takes the colour unless highlighted: names another.",
                "Labels under the bars (a weekday's initial): the coloured bar's in its colour.",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                MiniBarsSkeleton()
                    .frame(width: 120)
            } else {
                MiniBars(
                    values: values,
                    highlighted: pickTallest ? nil : 2,
                    color: AppColors.accent,
                    labels: labels ? ["M", "T", "W", "T", "F", "S", "S"] : nil
                )
                .frame(width: 120)
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Labels", isOn: $labels)
            ChoiceControl("In colour", selection: $pickTallest, options: [("The tallest", true), ("Wednesday", false)])
        }
    }

    /// The bars as the controls set them, the defaults left out; `weekdayTotals` is the app's
    /// `[Double]`, Monday first.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("MiniBarsSkeleton")
        }
        let highlighted: SwiftCode.Argument? = pickTallest ? nil : .number("highlighted", 2)
        let initials = SwiftCode.array(["M", "T", "W", "T", "F", "S", "S"].map { SwiftCode.string($0) })
        let weekdays: SwiftCode.Argument? = labels ? .labeled("labels", initials) : nil
        return SwiftCode.call("MiniBars", [
            .labeled("values", "weekdayTotals"),
            highlighted,
            weekdays,
        ])
    }

    /// The busiest weekday, today in colour, and bars without labels.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Busiest day") {
                labels = true; pickTallest = true; state = .content
            },
            SpecimenCase("Today") {
                labels = true; pickTallest = false; state = .content
            },
            SpecimenCase("No labels") {
                labels = false; pickTallest = true; state = .content
            },
        ]
    }
}

#Preview { NavigationStack { ProgressScreen() } }
