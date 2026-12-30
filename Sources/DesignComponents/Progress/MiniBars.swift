//
//  MiniBars.swift
//  DesignKit
//
//  Canvas row of small bars for insight feed cards (8.3.0): a value per weekday, per hour or
//  per month, one bar in colour (the busiest day, today) and the others muted. Tenra's
//  "By day" card: the weekday that spends the most. The grammar of MiniBarPair: muted grey =
//  context, the tinted bar = the signal, rounded tops on a hairline baseline.
//
//  Optional labels under the bars (a weekday's initial): the coloured bar's in its colour, dark
//  enough to read (`AppColors.readable`).
//  Decorative for VoiceOver: the card's text says what the bars show.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A row of small bars with one in colour, for a card's 120×60 pt slot.
///
/// ```swift
/// MiniBars(values: spentByWeekday, highlighted: busiest, color: AppColors.accent,
///          labels: Calendar.current.veryShortWeekdaySymbols)
/// ```
public struct MiniBars: View {
    let values: [Double]
    let highlighted: Int?
    let color: Color
    let labels: [String]?
    let height: CGFloat
    let barWidth: CGFloat

    /// Bars shorter than this read as "missing": a zero value stays visible.
    private static let minBarHeight: CGFloat = 3
    static let gap: CGFloat = 4
    static let maxBarWidth: CGFloat = 14

    /// Wide bars stand further apart: a date fits under each.
    private var gap: CGFloat { max(Self.gap, barWidth / 4) }

    /// - Parameters:
    ///   - values: one bar each, in order (negative values draw as zero).
    ///   - highlighted: the bar in `color`; `nil`: the tallest.
    ///   - labels: one under each bar (a weekday's initial), or none.
    ///   - barWidth: the widest a bar gets; wide ones (44 pt) with a date under each make a small
    ///     chart of a few values.
    public init(
        values: [Double],
        highlighted: Int? = nil,
        color: Color = AppColors.accent,
        labels: [String]? = nil,
        height: CGFloat = 60,
        barWidth: CGFloat = 14
    ) {
        self.values = values
        self.highlighted = highlighted
        self.color = color
        self.labels = labels
        self.height = height
        self.barWidth = barWidth
    }

    private var highlightedIndex: Int? {
        highlighted ?? values.indices.max { values[$0] < values[$1] }
    }

    public var body: some View {
        let accent = highlightedIndex
        Canvas { context, size in
            guard !values.isEmpty else { return }
            let count = CGFloat(values.count)
            let barWidth = min(self.barWidth, (size.width - gap * (count - 1)) / count)
            let rowWidth = barWidth * count + gap * (count - 1)
            let startX = (size.width - rowWidth) / 2

            // The labels' row, measured at the person's text size.
            let resolvedLabels: [GraphicsContext.ResolvedText]? = labels.map { labels in
                values.indices.map { i in
                    let isAccent = i == accent
                    return context.resolve(
                        Text(labels.indices.contains(i) ? labels[i] : "")
                            .font(AppTypography.caption2)
                            .fontWeight(isAccent ? .semibold : .regular)
                            .foregroundStyle(isAccent ? AppColors.readable(color) : AppColors.Text.secondary)
                    )
                }
            }
            let labelHeight = resolvedLabels?.map { $0.measure(in: size).height }.max() ?? 0
            let baselineY = size.height - 1 - (labelHeight > 0 ? labelHeight + 2 : 0)
            let plotHeight = max(baselineY - 2, 1)
            let maxValue = max(values.max() ?? 0, .leastNonzeroMagnitude)

            var baseline = Path()
            baseline.move(to: CGPoint(x: startX - 3, y: baselineY))
            baseline.addLine(to: CGPoint(x: startX + rowWidth + 3, y: baselineY))
            context.stroke(baseline, with: .color(AppColors.Text.secondary.opacity(0.2)), style: StrokeStyle(lineWidth: 1))

            let radius = barWidth > Self.maxBarWidth ? min(AppRadius.md, barWidth / 4) : min(MiniBarPair.cornerRadius, barWidth / 2)
            for i in values.indices {
                let x = startX + CGFloat(i) * (barWidth + gap)
                let h = max(Self.minBarHeight, plotHeight * CGFloat(max(values[i], 0) / maxValue))
                let bar = Path(
                    roundedRect: CGRect(x: x, y: baselineY - h, width: barWidth, height: h),
                    cornerRadii: RectangleCornerRadii(topLeading: radius, bottomLeading: 0, bottomTrailing: 0, topTrailing: radius)
                )
                context.fill(bar, with: .color(i == accent ? color : AppColors.Text.secondary.opacity(0.35)))
                if let resolvedLabels {
                    context.draw(resolvedLabels[i], at: CGPoint(x: x + barWidth / 2, y: size.height), anchor: .bottom)
                }
            }
        }
        .frame(height: height)
        // Seven initials share 120 pt: past Large they run into each other. Decorative (the
        // card's text says it), so they stop growing there.
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityHidden(true)
    }
}

// MARK: - Skeleton

/// Placeholder of a `MiniBars`: `count` bars of a few heights on the baseline, centred.
public struct MiniBarsSkeleton: View {
    let count: Int
    let height: CGFloat

    public init(count: Int = 7, height: CGFloat = 60) {
        self.count = count
        self.height = height
    }

    private static let shares: [CGFloat] = [0.55, 0.8, 0.45, 0.7, 1, 0.6, 0.85]

    public var body: some View {
        HStack(alignment: .bottom, spacing: MiniBars.gap) {
            ForEach(0..<count, id: \.self) { i in
                UnevenRoundedRectangle(
                    topLeadingRadius: MiniBarPair.cornerRadius,
                    topTrailingRadius: MiniBarPair.cornerRadius
                )
                .fill(Skeleton.fill)
                .frame(maxWidth: MiniBars.maxBarWidth)
                .frame(height: (height - 3) * Self.shares[i % Self.shares.count])
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .frame(height: height)
        .shimmer()
        .skeletonLoadingLabel()
    }
}
