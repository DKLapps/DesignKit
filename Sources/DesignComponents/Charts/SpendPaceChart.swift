//
//  SpendPaceChart.swift
//  DesignKit
//
//  How a budget is going (9.17.0): what is left to spend in big type, a line of what was left
//  each day falling from the limit towards zero, and a dashed line of the even pace from the
//  limit on the first day to zero on the last. Above the dashed line the period is on track,
//  below it the money goes too fast. Under them: how much a day is left and how many days.
//  The budget's period and its spending by day come from the app.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// The arithmetic of a budget's pace: what is left, what the even pace would leave, how much
/// a day remains.
public struct SpendPace: Hashable, Sendable {
    /// How the spending compares with the even pace.
    public enum Status: Hashable, Sendable {
        /// As much left as the even pace leaves, or more.
        case onTrack
        /// Less left than the even pace leaves: the money goes too fast.
        case tooFast
        /// More spent than the limit.
        case over
    }

    /// The total spent by the end of each day so far, the first day first.
    public let spent: [Double]
    public let limit: Double
    /// Days in the period.
    public let days: Int

    /// - Parameters:
    ///   - spent: The running total at the end of each day so far (today last); empty before
    ///     the first day.
    ///   - limit: The budget for the whole period.
    ///   - days: The period's length in days (30 for a month of 30 days).
    public init(spent: [Double], limit: Double, days: Int) {
        self.days = max(1, days)
        self.spent = Array(spent.prefix(self.days))
        self.limit = max(0, limit)
    }

    /// Days gone, today included.
    public var daysElapsed: Int { spent.count }
    /// Days still to come after today.
    public var daysLeft: Int { max(0, days - daysElapsed) }
    /// Spent so far.
    public var total: Double { spent.last ?? 0 }
    /// Left to spend; negative when the limit is passed.
    public var remaining: Double { limit - total }

    /// What the even pace leaves at the end of `day` (0 = before the first day).
    public func idealRemaining(afterDay day: Int) -> Double {
        limit * (1 - Double(min(max(day, 0), days)) / Double(days))
    }

    /// Left for each day still to come (for today when it is the last day); zero once over.
    public var perDay: Double {
        max(0, remaining) / Double(max(1, daysLeft))
    }

    public var status: Status {
        if remaining < 0 { return .over }
        // A cent of rounding is not "too fast".
        return remaining + 0.005 >= idealRemaining(afterDay: daysElapsed) ? .onTrack : .tooFast
    }

    /// What was left at the start and at the end of each day so far: `daysElapsed + 1` values.
    public var remainingByDay: [Double] {
        [limit] + spent.map { limit - $0 }
    }

    /// The values the chart's height spans: from the lowest of zero and what was left, to the
    /// limit (or what was left, when it was more).
    var valueRange: ClosedRange<Double> {
        let values = remainingByDay
        let low = min(0, values.min() ?? 0)
        let high = max(limit, values.max() ?? limit)
        return high > low ? low...high : low...(low + 1)
    }
}

/// "800 left / a line falling from the limit / 24 a day · 28 days left": a budget's pace.
///
/// ```swift
/// SpendPaceChart(spent: runningTotals, limit: 800_000, days: 31, currency: "KZT",
///                title: "December")
/// ```
public struct SpendPaceChart: View {
    let pace: SpendPace
    let currency: String
    let title: String?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @Environment(\.amountsHidden) private var amountsHidden
    @State private var drawn: CGFloat = 0

    /// - Parameters:
    ///   - spent: The running total at the end of each day so far, today last.
    ///   - limit: The budget for the whole period.
    ///   - days: The period's length in days.
    ///   - title: A line above the amount: the period or the budget's name.
    public init(spent: [Double], limit: Double, days: Int, currency: String, title: String? = nil) {
        self.pace = SpendPace(spent: spent, limit: limit, days: days)
        self.currency = currency
        self.title = title
    }

    private var allowsMotion: Bool { !reduceMotion && designKitMotion }

    /// Left a day without the cents once they no longer matter, rounded down: never more than is left.
    private var perDay: Double {
        pace.perDay >= SpendPaceMetrics.wholeAmounts ? pace.perDay.rounded(.down) : pace.perDay
    }

    private var lineColor: Color {
        switch pace.status {
        case .onTrack: DesignKitTheme.accent
        case .tooFast: AppColors.Status.warning
        case .over: AppColors.Status.negative
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            header
            chart
                .frame(height: SpendPaceMetrics.chartHeight)
            footer
        }
        .padding(AppSpacing.lg)
        .cardStyle()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .onAppear {
            guard drawn == 0 else { return }
            if allowsMotion {
                withAnimation(AppAnimation.chartAppearAnimation) { drawn = 1 }
            } else {
                drawn = 1
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
            if let title {
                Text(title)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.secondary)
            }
            HStack(alignment: .firstTextBaseline, spacing: AppSpacing.sm) {
                FormattedAmountText(amount: pace.status == .over ? -pace.remaining : pace.remaining,
                                    currency: currency, fontSize: AppTypography.h1,
                                    color: pace.status == .over ? AppColors.Text.negative : AppColors.Text.primary)
                Text(pace.status == .over ? Self.overText : Self.leftText)
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.Text.secondary)
            }
            HStack(spacing: AppSpacing.xs) {
                Text(Self.ofLimitText)
                FormattedAmountText(amount: pace.limit, currency: currency, fontSize: AppTypography.caption,
                                    fontWeight: .regular, color: AppColors.Text.secondary)
            }
            .font(AppTypography.caption)
            .foregroundStyle(AppColors.Text.secondary)
        }
    }

    private var chart: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let range = pace.valueRange
            let zeroY = SpendPaceGeometry.y(0, in: range, height: size.height)
            ZStack(alignment: .topLeading) {
                // Zero.
                Path { path in
                    path.move(to: CGPoint(x: 0, y: zeroY))
                    path.addLine(to: CGPoint(x: size.width, y: zeroY))
                }
                .stroke(AppColors.Border.normal, lineWidth: 1)

                // The even pace.
                SpendPaceLine(points: SpendPaceGeometry.idealPoints(pace, size: size))
                    .stroke(AppColors.Text.tertiary,
                            style: StrokeStyle(lineWidth: SpendPaceMetrics.idealWidth, lineCap: .round,
                                               dash: SpendPaceMetrics.dash))

                // What was left: area, line, today.
                let points = SpendPaceGeometry.points(pace, size: size)
                SpendPaceArea(points: points, baseline: zeroY)
                    .fill(LinearGradient(colors: [lineColor.opacity(0.25), lineColor.opacity(0)],
                                         startPoint: .top, endPoint: .bottom))
                    .opacity(Double(drawn))
                SpendPaceLine(points: points)
                    .trim(from: 0, to: drawn)
                    .stroke(lineColor, style: StrokeStyle(lineWidth: SpendPaceMetrics.lineWidth,
                                                          lineCap: .round, lineJoin: .round))
                if let today = points.last {
                    Circle()
                        .fill(lineColor)
                        .overlay(Circle().strokeBorder(AppColors.Background.page, lineWidth: 2))
                        .frame(width: SpendPaceMetrics.dot, height: SpendPaceMetrics.dot)
                        .position(today)
                        .opacity(Double(drawn))
                }
            }
        }
        .accessibilityHidden(true)
    }

    private var footer: some View {
        HStack(spacing: AppSpacing.sm) {
            Circle()
                .fill(lineColor)
                .frame(width: SpendPaceMetrics.statusDot, height: SpendPaceMetrics.statusDot)
            if pace.status == .over {
                Text(Self.overLimitText)
            } else {
                HStack(spacing: AppSpacing.xs) {
                    FormattedAmountText(amount: perDay, currency: currency, fontSize: AppTypography.caption,
                                        color: AppColors.Text.primary)
                    Text(Self.perDayText)
                }
            }
            Spacer(minLength: AppSpacing.sm)
            Text(Self.daysLeftText(pace.daysLeft))
        }
        .font(AppTypography.caption)
        .foregroundStyle(AppColors.Text.secondary)
    }

    /// An amount for VoiceOver: hidden when the amounts on the screen are.
    private func spoken(_ amount: Double) -> String {
        amountsHidden ? Formatting.hiddenAmount(currency: currency) : Formatting.formatCurrency(amount, currency: currency)
    }

    private var accessibilityText: String {
        let remaining = spoken(abs(pace.remaining))
        let limit = spoken(pace.limit)
        var parts = [title, "\(remaining) \(pace.status == .over ? Self.overText : Self.leftText)",
                     "\(Self.ofLimitText) \(limit)"].compactMap { $0 }
        switch pace.status {
        case .onTrack: parts.append(Self.onTrackText)
        case .tooFast: parts.append(Self.tooFastText)
        case .over: parts.append(Self.overLimitText)
        }
        if pace.status != .over {
            parts.append("\(spoken(perDay)) \(Self.perDayText)")
        }
        parts.append(Self.daysLeftText(pace.daysLeft))
        return parts.joined(separator: ", ")
    }

    static var leftText: String { String(localized: "spendPace.left", defaultValue: "left") }
    static var overText: String { String(localized: "spendPace.over", defaultValue: "over") }
    static var ofLimitText: String { String(localized: "spendPace.ofLimit", defaultValue: "of") }
    static var perDayText: String { String(localized: "spendPace.perDay", defaultValue: "a day") }
    static func daysLeftText(_ days: Int) -> String {
        String(localized: "spendPace.daysLeft", defaultValue: "\(days) days left")
    }
    static var onTrackText: String { String(localized: "spendPace.onTrack", defaultValue: "On track") }
    static var tooFastText: String { String(localized: "spendPace.tooFast", defaultValue: "Spending too fast") }
    static var overLimitText: String { String(localized: "spendPace.overLimit", defaultValue: "Over the limit") }
}

public enum SpendPaceMetrics {
    public static let chartHeight: CGFloat = 140
    /// From this amount a day's share shows no cents.
    static let wholeAmounts: Double = 100
    static let lineWidth: CGFloat = 2.5
    static let idealWidth: CGFloat = 1.5
    static let dash: [CGFloat] = [4, 4]
    static let dot: CGFloat = 10
    static let statusDot: CGFloat = 8
    /// Room at the top and bottom so the line and the dot are not cut.
    static let inset: CGFloat = 6
}

/// Where the chart's values go. Pure, for tests.
enum SpendPaceGeometry {
    static func x(_ day: Int, days: Int, width: CGFloat) -> CGFloat {
        width * CGFloat(day) / CGFloat(max(1, days))
    }

    static func y(_ value: Double, in range: ClosedRange<Double>, height: CGFloat) -> CGFloat {
        let inset = SpendPaceMetrics.inset
        let span = range.upperBound - range.lowerBound
        let share = span > 0 ? (value - range.lowerBound) / span : 0
        return inset + (height - inset * 2) * CGFloat(1 - share)
    }

    /// What was left, one point at the start and one at the end of each day so far.
    static func points(_ pace: SpendPace, size: CGSize) -> [CGPoint] {
        let range = pace.valueRange
        return pace.remainingByDay.enumerated().map { day, value in
            CGPoint(x: x(day, days: pace.days, width: size.width), y: y(value, in: range, height: size.height))
        }
    }

    /// The even pace: from the limit before the first day to zero after the last.
    static func idealPoints(_ pace: SpendPace, size: CGSize) -> [CGPoint] {
        let range = pace.valueRange
        return [
            CGPoint(x: 0, y: y(pace.limit, in: range, height: size.height)),
            CGPoint(x: size.width, y: y(0, in: range, height: size.height)),
        ]
    }
}

private struct SpendPaceLine: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        for point in points.dropFirst() { path.addLine(to: point) }
        return path
    }
}

private struct SpendPaceArea: Shape {
    let points: [CGPoint]
    let baseline: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let first = points.first, let last = points.last, points.count > 1 else { return path }
        path.move(to: CGPoint(x: first.x, y: baseline))
        for point in points { path.addLine(to: point) }
        path.addLine(to: CGPoint(x: last.x, y: baseline))
        path.closeSubpath()
        return path
    }
}

// MARK: - Skeleton

/// Placeholder of a `SpendPaceChart`: the same card, bars for the amount and its lines, a grey
/// block for the chart.
public struct SpendPaceChartSkeleton: View {
    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                SkeletonText(AppTypography.caption, width: 80)
                SkeletonText(AppTypography.h1, width: 160)
                SkeletonText(AppTypography.caption, width: 100)
            }
            Skeleton(height: SpendPaceMetrics.chartHeight)
            HStack {
                SkeletonText(AppTypography.caption, width: 100)
                Spacer()
                SkeletonText(AppTypography.caption, width: 80)
            }
        }
        .shimmer()
        .padding(AppSpacing.lg)
        .cardStyle()
        .skeletonLoadingLabel()
    }
}
