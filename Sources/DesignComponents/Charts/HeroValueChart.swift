//
//  HeroValueChart.swift
//  DesignKit
//
//  A screen's hero value over its full-width line, alive under the finger (the wow plan's first
//  direction, docs/plans/2026-12-14-wow-ui.md; like Wealthsimple, Crypto.com and Monzo): a big
//  value with its change, the line edge to edge under it, and the periods to pick below.
//  Press and hold the line, then drag: the value rolls to the point under the finger, each point
//  ticks, the line after it dims and a ruler follows. A new period morphs the line from the old
//  one rather than redrawing it.
//
//  Drawn with paths, not Swift Charts, so the scrub stays at the display's rate: the line is
//  resampled to a fixed number of points, which lets one period's line become the next one's.
//  Under Reduce Motion or `.designKitMotion(false)` the line changes at once and the last
//  point does not pulse.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A big value over its line: press and drag to read any point, pick a period below.
///
/// ```swift
/// HeroValueChart(dataPoints: months, series: balance, title: "Net worth",
///                valueFormat: .currency("KZT"),
///                periods: ["1M", "3M", "1Y", "All"], period: $period)
/// ```
///
/// The app swaps `dataPoints` when `period` changes; the line morphs to the new ones.
public struct HeroValueChart<Point: ChartPoint>: View {
    let dataPoints: [Point]
    let series: ChartSeries<Point>
    let title: String?
    let valueFormat: ChartValueFormat
    let periods: [String]
    @Binding var period: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    /// The point under the finger; `nil`: the last point, nothing scrubbed.
    @State private var scrubIndex: Int?
    @State private var pulses = false
    @ScaledMetric(relativeTo: .largeTitle) private var plotHeight: CGFloat = HeroValueChartMetrics.plotHeight
    @Namespace private var periodNamespace

    /// - Parameters:
    ///   - dataPoints: the period's points in X order, oldest first. Fewer than two: the value
    ///     alone, no line.
    ///   - series: the value of each point and the line's colour (a sign-coloured series takes
    ///     the colour of the change).
    ///   - title: the line above the value ("Net worth").
    ///   - valueFormat: how the value and its change read; `.currency` rolls its digits as an
    ///     amount.
    ///   - periods: the periods' titles under the line ("1M", "1Y"); none: no picker.
    ///   - period: the picked period's title.
    public init(
        dataPoints: [Point],
        series: ChartSeries<Point>,
        title: String? = nil,
        valueFormat: ChartValueFormat = .compact,
        periods: [String] = [],
        period: Binding<String> = .constant("")
    ) {
        self.dataPoints = dataPoints
        self.series = series
        self.title = title
        self.valueFormat = valueFormat
        self.periods = periods
        self._period = period
    }

    private var allowsMotion: Bool { !reduceMotion && designKitMotion }
    private var values: [Double] { dataPoints.map(series.value) }
    private var shownIndex: Int? { scrubIndex ?? (dataPoints.isEmpty ? nil : dataPoints.count - 1) }
    private var shownValue: Double { shownIndex.map { values[$0] } ?? 0 }
    private var firstValue: Double { values.first ?? 0 }
    private var change: Double { shownValue - firstValue }

    /// Whether the change is good news: up, unless less is better.
    private var changeIsGood: Bool {
        series.better == .lower ? change <= 0 : change >= 0
    }

    private var lineColor: Color {
        switch series.coloring {
        case .solid(let color): color
        default: changeIsGood ? AppColors.Status.positive : AppColors.Status.negative
        }
    }

    // MARK: - Body

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            header
                .padding(.horizontal, AppSpacing.lg)
            if dataPoints.count >= 2 {
                plot
                    .frame(height: plotHeight)
                    .chartDrawIn()
            }
            if !periods.isEmpty {
                periodPicker
                    .padding(.horizontal, AppSpacing.lg)
            }
        }
        .hapticCue(.select, trigger: scrubIndex) { _, new in new != nil }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            if let title {
                Text(title)
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.Text.secondary)
            }
            valueText(shownValue, font: AppTypography.display, weight: .bold)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .animation(allowsMotion ? AppAnimation.contentSpring : nil, value: shownValue)
            HStack(spacing: AppSpacing.sm) {
                if dataPoints.count >= 2 {
                    changeLine
                }
                if let index = scrubIndex {
                    Text(dataPoints[index].chartTitle)
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.Text.secondary)
                        .transition(.opacity)
                }
            }
            .animation(allowsMotion ? AppAnimation.fastAnimation : nil, value: scrubIndex == nil)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func valueText(_ value: Double, font: Font, weight: Font.Weight, sign: AmountSign = .automatic, color: Color = AppColors.Text.primary) -> some View {
        switch valueFormat {
        case .currency(let code):
            FormattedAmountText(amount: value, currency: code, fontSize: font, fontWeight: weight,
                                color: color, sign: sign)
        case .compact:
            Text(signed(ChartValueFormat.compactString(abs(value)), value: value, sign: sign))
                .font(AppTypography.numbers(font)).fontWeight(weight).foregroundStyle(color)
                .contentTransition(.numericText(value: value))
        case .custom(let format):
            Text(signed(format(abs(value)), value: value, sign: sign))
                .font(AppTypography.numbers(font)).fontWeight(weight).foregroundStyle(color)
                .contentTransition(.numericText(value: value))
        }
    }

    private func signed(_ text: String, value: Double, sign: AmountSign) -> String {
        guard sign == .always else { return value < 0 ? "−" + text : text }
        return (value < 0 ? "−" : "+") + text
    }

    /// "+12 400 ₸ · 4.2 %" from the first point to the shown one.
    private var changeLine: some View {
        let color = change == 0 ? AppColors.Text.secondary
            : (changeIsGood ? AppColors.Text.positive : AppColors.Text.negative)
        return HStack(spacing: AppSpacing.xs) {
            valueText(change, font: AppTypography.bodySmall, weight: .semibold, sign: .always, color: color)
            if firstValue != 0 {
                Text((change / abs(firstValue)).formatted(.percent.precision(.fractionLength(0...1))))
                    .font(AppTypography.numbers(AppTypography.bodySmall))
                    .foregroundStyle(color)
                    .contentTransition(.numericText(value: change))
            }
        }
        .animation(allowsMotion ? AppAnimation.contentSpring : nil, value: change)
    }

    // MARK: - Plot

    private var samples: [Double] {
        HeroValueChartGeometry.samples(of: values, count: HeroValueChartMetrics.sampleCount)
    }

    private var plot: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let line = HeroValueLine(samples: samples)
            let cutX = scrubIndex.map { HeroValueChartGeometry.x(of: $0, count: dataPoints.count, width: size.width) }
            ZStack(alignment: .topLeading) {
                // The area and the line: whole and pale after the finger, full colour before it.
                Group {
                    line.area
                        .fill(LinearGradient(colors: [lineColor.opacity(0.28), lineColor.opacity(0)],
                                             startPoint: .top, endPoint: .bottom))
                    line.stroke(lineColor, style: StrokeStyle(lineWidth: HeroValueChartMetrics.lineWidth,
                                                             lineCap: .round, lineJoin: .round))
                }
                .opacity(cutX == nil ? 1 : HeroValueChartMetrics.dimmedOpacity)
                if let cutX {
                    Group {
                        line.area
                            .fill(LinearGradient(colors: [lineColor.opacity(0.28), lineColor.opacity(0)],
                                                 startPoint: .top, endPoint: .bottom))
                        line.stroke(lineColor, style: StrokeStyle(lineWidth: HeroValueChartMetrics.lineWidth,
                                                                 lineCap: .round, lineJoin: .round))
                    }
                    .mask(alignment: .leading) {
                        Rectangle().frame(width: max(0, cutX))
                    }
                    Rectangle()
                        .fill(AppColors.Text.secondary.opacity(0.4))
                        .frame(width: 1, height: size.height)
                        .offset(x: cutX - 0.5)
                }
                marker(in: size)
            }
            .animation(allowsMotion ? AppAnimation.chartUpdateAnimation : nil, value: samples)
            .contentShape(Rectangle())
            .gesture(scrub(width: size.width))
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement()
        .accessibilityLabel(Text(title ?? ""))
        .accessibilityValue(Text(accessibilityValue))
        .accessibilityAdjustableAction { direction in
            let last = dataPoints.count - 1
            let current = scrubIndex ?? last
            switch direction {
            case .increment: scrubIndex = min(last, current + 1)
            case .decrement: scrubIndex = max(0, current - 1)
            @unknown default: break
            }
        }
    }

    private var accessibilityValue: String {
        guard let index = shownIndex else { return "" }
        return "\(dataPoints[index].chartTitle), \(valueFormat.spokenText(values[index]))"
    }

    /// The dot on the shown point: under the finger, or a pulsing "you are here" at the end.
    private func marker(in size: CGSize) -> some View {
        let index = shownIndex ?? 0
        let x = HeroValueChartGeometry.x(of: index, count: dataPoints.count, width: size.width)
        let y = HeroValueChartGeometry.y(atX: x, samples: samples, size: size)
        let dot = HeroValueChartMetrics.dotSize
        return ZStack {
            Circle()
                .fill(lineColor.opacity(0.22))
                .frame(width: dot * 2.6, height: dot * 2.6)
                .scaleEffect(scrubIndex == nil && allowsMotion ? (pulses ? 1.25 : 0.7) : 1)
                .opacity(scrubIndex == nil && allowsMotion ? (pulses ? 0 : 1) : 1)
            Circle()
                .fill(lineColor)
                .frame(width: dot, height: dot)
                .overlay(Circle().strokeBorder(Color.white.opacity(0.9), lineWidth: 2))
                .shadow(color: lineColor.opacity(0.6), radius: 6)
        }
        .position(x: x, y: y)
        .onAppear {
            guard allowsMotion else { return }
            withAnimation(.easeOut(duration: HeroValueChartMetrics.pulseDuration).repeatForever(autoreverses: false)) {
                pulses = true
            }
        }
        .accessibilityHidden(true)
    }

    /// Press and hold, then drag (as Stocks does): a quick swipe still scrolls the screen.
    private func scrub(width: CGFloat) -> some Gesture {
        LongPressGesture(minimumDuration: HeroValueChartMetrics.pressDuration)
            .sequenced(before: DragGesture(minimumDistance: 0))
            .onChanged { value in
                guard case .second(true, let drag?) = value else { return }
                let index = HeroValueChartGeometry.index(atX: drag.location.x, count: dataPoints.count, width: width)
                if index != scrubIndex { scrubIndex = index }
            }
            .onEnded { _ in
                withAnimation(allowsMotion ? AppAnimation.contentSpring : nil) { scrubIndex = nil }
            }
    }

    // MARK: - Periods

    private var periodPicker: some View {
        HStack(spacing: AppSpacing.xs) {
            ForEach(periods, id: \.self) { title in
                let isPicked = title == period
                Button {
                    withAnimation(allowsMotion ? AppAnimation.contentSpring : nil) { period = title }
                } label: {
                    Text(title)
                        .font(AppTypography.caption.weight(.semibold))
                        .foregroundStyle(isPicked ? AppColors.Text.primary : AppColors.Text.secondary)
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.sm)
                        .frame(maxWidth: .infinity)
                        .background {
                            if isPicked {
                                Capsule()
                                    .fill(lineColor.opacity(0.16))
                                    .matchedGeometryEffect(id: "period", in: periodNamespace)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isPicked ? .isSelected : [])
            }
        }
        .hapticCue(.select, trigger: period)
    }
}

// MARK: - Line shape

/// The line through the resampled values (0 at the bottom, 1 at the top), animatable so one
/// period's line morphs into the next.
struct HeroValueLine: Shape {
    var samples: HeroValueVector

    init(samples: [Double]) {
        self.samples = HeroValueVector(values: samples)
    }

    var animatableData: HeroValueVector {
        get { samples }
        set { samples = newValue }
    }

    func path(in rect: CGRect) -> Path {
        Path { path in
            for (index, point) in points(in: rect).enumerated() {
                index == 0 ? path.move(to: point) : path.addLine(to: point)
            }
        }
    }

    /// The line closed down to the bottom edge, for the fill under it.
    var area: some Shape { HeroValueArea(line: self) }

    func points(in rect: CGRect) -> [CGPoint] {
        let values = samples.values
        guard values.count > 1 else { return [] }
        return values.enumerated().map { index, value in
            CGPoint(x: rect.minX + rect.width * CGFloat(index) / CGFloat(values.count - 1),
                    y: HeroValueChartGeometry.y(normalized: value, height: rect.height) + rect.minY)
        }
    }
}

struct HeroValueArea: Shape {
    var line: HeroValueLine

    var animatableData: HeroValueVector {
        get { line.animatableData }
        set { line.animatableData = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let points = line.points(in: rect)
        guard let first = points.first, let last = points.last else { return Path() }
        return Path { path in
            path.move(to: CGPoint(x: first.x, y: rect.maxY))
            points.forEach { path.addLine(to: $0) }
            path.addLine(to: CGPoint(x: last.x, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

/// A fixed-length vector of doubles SwiftUI can interpolate.
struct HeroValueVector: VectorArithmetic {
    var values: [Double]

    static var zero: HeroValueVector { HeroValueVector(values: []) }

    static func + (lhs: HeroValueVector, rhs: HeroValueVector) -> HeroValueVector {
        combine(lhs, rhs, +)
    }

    static func - (lhs: HeroValueVector, rhs: HeroValueVector) -> HeroValueVector {
        combine(lhs, rhs, -)
    }

    mutating func scale(by rhs: Double) {
        values = values.map { $0 * rhs }
    }

    var magnitudeSquared: Double { values.reduce(0) { $0 + $1 * $1 } }

    /// Element by element; a missing element counts as zero (`zero` is empty).
    private static func combine(_ lhs: HeroValueVector, _ rhs: HeroValueVector,
                                _ op: (Double, Double) -> Double) -> HeroValueVector {
        let count = max(lhs.values.count, rhs.values.count)
        return HeroValueVector(values: (0..<count).map { index in
            op(index < lhs.values.count ? lhs.values[index] : 0,
               index < rhs.values.count ? rhs.values[index] : 0)
        })
    }
}

// MARK: - Geometry

/// Where things go in the plot; pure, so the tests can check it.
enum HeroValueChartGeometry {
    /// `values` resampled to `count` evenly spaced points along X and scaled to 0...1 between
    /// the lowest and the highest value (all 0.5 when flat).
    static func samples(of values: [Double], count: Int) -> [Double] {
        guard values.count > 1, count > 1 else { return Array(repeating: 0.5, count: max(count, 0)) }
        let low = values.min() ?? 0
        let high = values.max() ?? 0
        let span = high - low
        return (0..<count).map { sample in
            let position = Double(sample) / Double(count - 1) * Double(values.count - 1)
            let lower = Int(position.rounded(.down))
            let upper = min(lower + 1, values.count - 1)
            let fraction = position - Double(lower)
            let value = values[lower] + (values[upper] - values[lower]) * fraction
            return span == 0 ? 0.5 : (value - low) / span
        }
    }

    /// Headroom above the highest point and below the lowest, as parts of the height.
    static let topInset: CGFloat = 0.08
    static let bottomInset: CGFloat = 0.14

    static func y(normalized: Double, height: CGFloat) -> CGFloat {
        let usable = height * (1 - topInset - bottomInset)
        return height * topInset + usable * (1 - CGFloat(normalized))
    }

    static func x(of index: Int, count: Int, width: CGFloat) -> CGFloat {
        guard count > 1 else { return width }
        return width * CGFloat(index) / CGFloat(count - 1)
    }

    /// The nearest point to `x`, clamped to the line.
    static func index(atX x: CGFloat, count: Int, width: CGFloat) -> Int {
        guard count > 1, width > 0 else { return 0 }
        let position = (x / width) * CGFloat(count - 1)
        return min(count - 1, max(0, Int(position.rounded())))
    }

    /// The line's height at `x`, read from the drawn samples so the dot sits on the line.
    static func y(atX x: CGFloat, samples: [Double], size: CGSize) -> CGFloat {
        guard samples.count > 1, size.width > 0 else { return size.height / 2 }
        let position = min(max(0, x / size.width), 1) * CGFloat(samples.count - 1)
        let lower = Int(position.rounded(.down))
        let upper = min(lower + 1, samples.count - 1)
        let fraction = Double(position) - Double(lower)
        let value = samples[lower] + (samples[upper] - samples[lower]) * fraction
        return y(normalized: value, height: size.height)
    }
}

enum HeroValueChartMetrics {
    /// The plot's height at the default text size; it grows with Dynamic Type.
    static let plotHeight: CGFloat = 180
    /// Points the line is resampled to, so any period morphs into any other.
    static let sampleCount = 96
    static let lineWidth: CGFloat = 2.5
    /// The line after the finger.
    static let dimmedOpacity: Double = 0.3
    static let dotSize: CGFloat = 12
    static let pulseDuration: Double = 1.6
    /// How long a press waits before it scrubs, so a swipe still scrolls.
    static let pressDuration: Double = 0.12
}

// MARK: - Skeleton

/// Placeholder of a `HeroValueChart`: the title, the value and its change, the plot with a soft
/// corner, the period picker.
public struct HeroValueChartSkeleton: View {
    let showsPeriods: Bool

    @ScaledMetric(relativeTo: .largeTitle) private var plotHeight: CGFloat = HeroValueChartMetrics.plotHeight

    public init(showsPeriods: Bool = true) {
        self.showsPeriods = showsPeriods
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                Skeleton(height: 14, width: 90)
                Skeleton(height: 56, width: 220)
                Skeleton(height: 14, width: 140)
            }
            .padding(.horizontal, AppSpacing.lg)
            Skeleton(height: plotHeight)
            if showsPeriods {
                HStack(spacing: AppSpacing.sm) {
                    ForEach(0..<4, id: \.self) { _ in
                        Skeleton(height: 32, cornerRadius: 16)
                    }
                }
                .padding(.horizontal, AppSpacing.lg)
            }
        }
        .shimmer()
        .skeletonLoadingLabel()
    }
}
