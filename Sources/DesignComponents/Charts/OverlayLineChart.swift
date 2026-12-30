//
//  OverlayLineChart.swift
//  DesignKit
//
//  A line over the one it is read against (vNext): this month's running total over the last
//  month's, day by day, with a dotted way to where the month ends; or the money left until
//  payday, falling in steps where a payment goes out, against "if nothing changes". The line has
//  a soft fill down to zero, a ringed dot on its last point and labels under the plot.
//
//  With a `selection` binding it is read under a finger: press and hold, then drag, as
//  `HeroValueChart` and `ElevationProfile` do, so a swipe still scrolls the page. Drawn with
//  paths, not Swift Charts, so the drag keeps the display's rate. The app writes the values
//  beside it from `selection`; the chart itself draws no amounts.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A line drawn over a comparison, with a projected end, axis labels and marks beside its steps.
///
/// ```swift
/// @State private var day: Double?
///
/// OverlayLineChart(points: thisMonth, comparison: lastMonth, projectedEnd: .init(x: 31, y: 412_000),
///                  length: 1...31, axis: [.init(x: 1, text: "1"), .init(x: 12, text: "today", isCurrent: true),
///                                         .init(x: 31, text: "31")],
///                  selection: $day, accessibilityLabel: "Spending this month",
///                  accessibilityValue: { "\(Int($0)) December, \(spent(on: $0))" })
/// ```
public struct OverlayLineChart: View {
    /// A point of a line. Two points of one `x` make a vertical step: the value before it, then after.
    public struct Point: Hashable, Sendable {
        /// The place along the chart, inside its `length`.
        public let x: Double
        public let y: Double

        public init(x: Double, y: Double) {
            self.x = x
            self.y = y
        }
    }

    /// A label under the plot.
    public struct AxisLabel: Hashable, Sendable {
        public let x: Double
        public let text: String
        /// The label of now ("today"): semibold in the chart's colour, and never dropped.
        public let isCurrent: Bool

        public init(x: Double, text: String, isCurrent: Bool = false) {
            self.x = x
            self.text = text
            self.isCurrent = isCurrent
        }
    }

    /// A small text beside the line: what a step is ("rent").
    public struct Mark: Hashable, Sendable {
        public let x: Double
        /// The height the text stands at: the middle of the step reads best.
        public let y: Double
        public let text: String

        public init(x: Double, y: Double, text: String) {
            self.x = x
            self.y = y
            self.text = text
        }
    }

    /// How the comparison is drawn.
    public enum ComparisonStyle: Hashable, Sendable {
        /// Something that happened: last month.
        case solid
        /// Something that would happen: "if nothing changes".
        case dashed
    }

    let points: [Point]
    let comparison: [Point]
    let projectedEnd: Point?
    let length: ClosedRange<Double>
    let color: Color
    let comparisonStyle: ComparisonStyle
    let axis: [AxisLabel]
    let marks: [Mark]
    let showsZero: Bool
    let height: CGFloat
    let selection: Binding<Double?>?
    let spokenLabel: String
    let spokenValue: (Double) -> String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .caption2) private var labelFontSize: CGFloat = 12
    @State private var drawn: CGFloat = 0
    /// A finger reads the chart. Gesture state, so it also ends when the system takes the touch away.
    @GestureState private var isScrubbing = false

    /// - Parameters:
    ///   - points: The line, in X order; the last point is now (or the day the line runs to).
    ///   - comparison: The grey line under it, in X order: last month whole, or "if nothing changes".
    ///   - projectedEnd: Where the line is heading: a dotted way there from the last point, a hollow
    ///     ring at its end. Not drawn unless it lies after the last point.
    ///   - length: The chart's whole X range (`1...31`).
    ///   - color: The line, its fill and its current label. The app picks it by what the line says
    ///     (red below zero).
    ///   - axis: Labels under the plot; one that would run into a more important one is left out.
    ///   - marks: Texts beside the line's steps.
    ///   - showsZero: A dashed line at zero.
    ///   - height: The plot's height; the labels stand under it.
    ///   - selection: The whole position under the finger, `nil` when nothing is read. Without it the
    ///     chart does not answer a touch.
    ///   - accessibilityLabel: What the chart is, for VoiceOver.
    ///   - accessibilityValue: What VoiceOver reads at a position: the day and its values. The app's
    ///     text, so the app hides its amounts when they are hidden on the screen.
    public init(
        points: [Point],
        comparison: [Point] = [],
        projectedEnd: Point? = nil,
        length: ClosedRange<Double>,
        color: Color = AppColors.accent,
        comparisonStyle: ComparisonStyle = .solid,
        axis: [AxisLabel] = [],
        marks: [Mark] = [],
        showsZero: Bool = false,
        height: CGFloat = OverlayLineChartMetrics.height,
        selection: Binding<Double?>? = nil,
        accessibilityLabel: String,
        accessibilityValue: @escaping (Double) -> String
    ) {
        self.points = points
        self.comparison = comparison
        self.projectedEnd = projectedEnd
        self.length = length
        self.color = color
        self.comparisonStyle = comparisonStyle
        self.axis = axis
        self.marks = marks
        self.showsZero = showsZero
        self.height = height
        self.selection = selection
        self.spokenLabel = accessibilityLabel
        self.spokenValue = accessibilityValue
    }

    private var allowsMotion: Bool { !reduceMotion && designKitMotion }
    /// How much of the line is drawn: all of it from the first frame without motion.
    private var progress: CGFloat { allowsMotion ? drawn : 1 }
    private var selectedX: Double? { selection?.wrappedValue }
    private var data: OverlayLineData {
        OverlayLineData(points: points, comparison: comparison, projectedEnd: projection, marks: marks, length: length)
    }
    /// The projected end, when it lies after the last point.
    private var projection: Point? {
        guard let last = points.last, let projectedEnd, projectedEnd.x > last.x else { return nil }
        return projectedEnd
    }
    /// The positions a finger can read: where any of the lines is.
    private var reach: ClosedRange<Double>? {
        var places = points + comparison
        if let projection { places.append(projection) }
        return OverlayLineGeometry.reach(of: places, length: length)
    }

    // MARK: - Body

    public var body: some View {
        VStack(spacing: AppSpacing.xs) {
            plot
                .frame(height: height)
            if !axis.isEmpty {
                axisRow
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement()
        .accessibilityLabel(Text(spokenLabel))
        .accessibilityValue(Text((selectedX ?? points.last?.x).map(spokenValue) ?? ""))
        .modifier(OverlayLineAdjustable(isOn: selection != nil, adjust: { step($0) }))
        .hapticCue(.select, trigger: selectedX) { _, new in new != nil }
        .onChange(of: isScrubbing) { _, isScrubbing in
            // Back to now when the finger lifts, or the touch is taken away.
            if !isScrubbing { select(nil) }
        }
        .onAppear {
            guard drawn == 0 else { return }
            withAnimation(allowsMotion ? AppAnimation.chartAppearAnimation : nil) { drawn = 1 }
        }
    }

    private var plot: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let scale = OverlayLineScale(size: size, length: length, values: data.valueRange)
            ZStack(alignment: .topLeading) {
                rules(scale)
                comparisonLine(scale)
                line(scale)
                markTexts(scale)
                reading(scale)
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            .animation(allowsMotion ? AppAnimation.chartUpdateAnimation : nil, value: data)
            .contentShape(Rectangle())
            .gesture(scrub(width: size.width), isEnabled: selection != nil)
        }
    }

    // MARK: - Lines

    /// Zero, and the thin line down from the last point while nothing is read.
    @ViewBuilder
    private func rules(_ scale: OverlayLineScale) -> some View {
        if showsZero {
            OverlayLineShape(points: [CGPoint(x: 0, y: scale.zero), CGPoint(x: scale.size.width, y: scale.zero)])
                .stroke(AppColors.Border.opaque, style: StrokeStyle(lineWidth: 1, dash: OverlayLineChartMetrics.dash))
        }
        if let last = points.last, selectedX == nil, OverlayLineGeometry.isNow(last, axis: axis) {
            ruler(at: scale.x(last.x), height: scale.size.height)
                .opacity(Double(progress))
        }
    }

    private func ruler(at x: CGFloat, height: CGFloat) -> some View {
        Rectangle()
            .fill(AppColors.Text.secondary.opacity(OverlayLineChartMetrics.rulerOpacity))
            .frame(width: 1, height: height)
            .offset(x: x - 0.5)
    }

    @ViewBuilder
    private func comparisonLine(_ scale: OverlayLineScale) -> some View {
        if comparison.count > 1 {
            OverlayLineShape(points: comparison.map(scale.point))
                .stroke(AppColors.Data.neutral,
                        style: StrokeStyle(lineWidth: OverlayLineChartMetrics.comparisonWidth, lineCap: .round, lineJoin: .round,
                                           dash: comparisonStyle == .dashed ? OverlayLineChartMetrics.dash : []))
                // Another number of points cannot turn into this one: the lines cross-fade.
                .id(comparison.count)
                .transition(.opacity)
        }
    }

    @ViewBuilder
    private func line(_ scale: OverlayLineScale) -> some View {
        let placed = points.map(scale.point)
        if let last = points.last, let projection {
            OverlayLineShape(points: [scale.point(last), scale.point(projection)])
                .stroke(color, style: StrokeStyle(lineWidth: OverlayLineChartMetrics.projectionWidth, lineCap: .round,
                                                  dash: OverlayLineChartMetrics.dots))
                .opacity(Double(progress))
        }
        if placed.count > 1 {
            ZStack {
                OverlayLineArea(points: placed, baseline: scale.zero)
                    .fill(LinearGradient(stops: fill(under: placed, scale), startPoint: .top, endPoint: .bottom))
                    .opacity(Double(progress))
                OverlayLineShape(points: placed)
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: OverlayLineChartMetrics.lineWidth, lineCap: .round, lineJoin: .round))
            }
            .id(placed.count)
            .transition(.opacity)
        }
        if let projection {
            hollowRing
                .position(scale.point(projection))
                .opacity(Double(progress))
        }
    }

    /// The fill's colour down the plot: fullest at the line's highest and lowest, none at zero.
    private func fill(under placed: [CGPoint], _ scale: OverlayLineScale) -> [Gradient.Stop] {
        OverlayLineGeometry.fillStops(for: placed.map(\.y), zero: scale.zero, height: scale.size.height)
            .map { Gradient.Stop(color: color.opacity($0.isFull ? OverlayLineChartMetrics.fillOpacity : 0), location: $0.location) }
    }

    // MARK: - Marks

    @ViewBuilder
    private func markTexts(_ scale: OverlayLineScale) -> some View {
        let rects = OverlayLineGeometry.markRects(
            marks.map { (anchor: scale.point(Point(x: $0.x, y: $0.y)), size: textSize($0.text)) },
            line: points.map(scale.point),
            comparison: comparison.map(scale.point),
            ends: ([points.last, projection].compactMap { $0 }).map(scale.point),
            in: scale.size
        )
        ForEach(marks.indices, id: \.self) { index in
            Text(marks[index].text)
                .font(AppTypography.caption2)
                .foregroundStyle(AppColors.Text.secondary)
                .lineLimit(1)
                .minimumScaleFactor(OverlayLineChartMetrics.markScale)
                .frame(width: rects[index].width, height: rects[index].height)
                .position(x: rects[index].midX, y: rects[index].midY)
                .opacity(Double(progress))
        }
    }

    /// The room a text in `caption2` takes.
    private func textSize(_ text: String) -> CGSize {
        CGSize(width: chartTextWidth(text, fontSize: fontSize) + AppSpacing.xxs,
               height: (fontSize * OverlayLineChartMetrics.lineHeight).rounded(.up))
    }

    private var fontSize: CGFloat { AppTypography.scaled(labelFontSize) }

    // MARK: - The point read

    /// The dot on the last point; while a position is read, a ruler and a dot on each line there.
    @ViewBuilder
    private func reading(_ scale: OverlayLineScale) -> some View {
        if let x = selectedX {
            ruler(at: scale.x(x), height: scale.size.height)
            if let y = OverlayLineGeometry.value(at: x, on: comparison) {
                ringedDot(AppColors.Data.neutral, size: OverlayLineChartMetrics.comparisonDot)
                    .position(scale.point(Point(x: x, y: y)))
            }
            if let last = points.last, let projection, x > last.x,
               let y = OverlayLineGeometry.value(at: x, on: [last, projection]) {
                hollowRing
                    .position(scale.point(Point(x: x, y: y)))
            }
        }
        if let last = points.last {
            // After the last point there is nothing to stand on yet: the dot waits on it.
            let read = selectedX.flatMap { x in OverlayLineGeometry.value(at: x, on: points).map { Point(x: x, y: $0) } }
            ringedDot(color, size: OverlayLineChartMetrics.dot)
                .position(scale.point(read ?? last))
                .opacity(Double(progress))
        }
    }

    private func ringedDot(_ color: Color, size: CGFloat) -> some View {
        Circle()
            .fill(color)
            .padding(OverlayLineChartMetrics.ring)
            .background(Circle().fill(.surfaceBackground))
            .frame(width: size, height: size)
    }

    private var hollowRing: some View {
        Circle()
            .fill(.surfaceBackground)
            .overlay(Circle().strokeBorder(color, lineWidth: OverlayLineChartMetrics.ring))
            .frame(width: OverlayLineChartMetrics.hollowDot, height: OverlayLineChartMetrics.hollowDot)
    }

    // MARK: - Axis

    private var axisRow: some View {
        // A hidden line of the style gives the row its height.
        Text(verbatim: "0")
            .font(AppTypography.caption2)
            .hidden()
            .frame(maxWidth: .infinity)
            .overlay(alignment: .topLeading) {
                GeometryReader { proxy in
                    let labels = OverlayLineGeometry.axisLabels(
                        axis, widths: axis.map(axisWidth), length: length, width: proxy.size.width,
                        gap: AppSpacing.sm, keepsEnds: dynamicTypeSize.isAccessibilitySize
                    )
                    ZStack(alignment: .topLeading) {
                        Color.clear
                        ForEach(labels, id: \.index) { label in
                            axisText(axis[label.index])
                                // `anchor` of the text's width stands on `x`: its start at the plot's
                                // start, its end at the plot's end, its middle in between.
                                .alignmentGuide(.leading) { $0.width * label.anchor - label.x }
                        }
                    }
                }
            }
    }

    private func axisText(_ label: AxisLabel) -> some View {
        Text(label.text)
            .font(AppTypography.caption2)
            .fontWeight(label.isCurrent ? .semibold : .regular)
            .foregroundStyle(label.isCurrent ? AppColors.readable(color) : AppColors.Text.secondary)
            .lineLimit(1)
            .fixedSize()
    }

    /// The width a label takes; semibold runs a little wider than the regular it is measured in.
    private func axisWidth(_ label: AxisLabel) -> CGFloat {
        chartTextWidth(label.text, fontSize: fontSize) * (label.isCurrent ? OverlayLineChartMetrics.semiboldWidth : 1)
    }

    // MARK: - Touch

    /// Press and hold, then drag, so the page still scrolls under a swipe.
    private func scrub(width: CGFloat) -> some Gesture {
        LongPressGesture(minimumDuration: OverlayLineChartMetrics.pressDuration)
            .sequenced(before: DragGesture(minimumDistance: 0))
            .updating($isScrubbing) { value, isScrubbing, _ in
                if case .second(true, _) = value { isScrubbing = true }
            }
            .onChanged { value in
                guard case .second(true, let drag?) = value, let reach else { return }
                select(OverlayLineGeometry.position(atX: drag.location.x, width: width, length: length, reach: reach))
            }
    }

    private func select(_ x: Double?) {
        guard let selection, selection.wrappedValue != x else { return }
        withAnimation(allowsMotion && x == nil ? AppAnimation.contentSpring : nil) { selection.wrappedValue = x }
    }

    /// VoiceOver's swipe up (forward) or down moves the position by one.
    private func step(_ direction: AccessibilityAdjustmentDirection) {
        guard let reach, let current = selectedX ?? points.last?.x else { return }
        switch direction {
        case .increment: select(OverlayLineGeometry.next(after: current, reach: reach))
        case .decrement: select(OverlayLineGeometry.previous(before: current, reach: reach))
        @unknown default: break
        }
    }
}

/// Makes a chart that is read adjustable for VoiceOver; a still one stays a plain element.
private struct OverlayLineAdjustable: ViewModifier {
    let isOn: Bool
    let adjust: (AccessibilityAdjustmentDirection) -> Void

    func body(content: Content) -> some View {
        if isOn {
            content.accessibilityAdjustableAction(adjust)
        } else {
            content
        }
    }
}

public enum OverlayLineChartMetrics {
    /// The plot's height, without the labels under it.
    public static let height: CGFloat = 160
    static let lineWidth: CGFloat = 3
    static let comparisonWidth: CGFloat = 2
    static let projectionWidth: CGFloat = 2.5
    static let dash: [CGFloat] = [4, 4]
    /// Round caps on dashes of no length: dots.
    static let dots: [CGFloat] = [0.01, 6]
    static let fillOpacity: Double = 0.25
    static let rulerOpacity: Double = 0.4
    /// The dots, their ring in the surface's colour included.
    static let dot: CGFloat = 14
    static let comparisonDot: CGFloat = 11
    static let hollowDot: CGFloat = 11
    static let ring: CGFloat = 2
    /// Room above and below the values, so a line and its dot are not cut.
    static let inset: CGFloat = 8
    /// A mark's text from its step.
    static let markGap: CGFloat = 6
    static let markScale: CGFloat = 0.8
    static let lineHeight: CGFloat = 1.25
    static let semiboldWidth: CGFloat = 1.08
    /// How long a press waits before it reads, so a swipe still scrolls.
    static let pressDuration: Double = 0.12
}

// MARK: - Shapes

/// A line through points, animatable while their number stays the same.
struct OverlayLineShape: Shape {
    var vector: HeroValueVector

    init(points: [CGPoint]) {
        vector = HeroValueVector(values: points.flatMap { [Double($0.x), Double($0.y)] })
    }

    var animatableData: HeroValueVector {
        get { vector }
        set { vector = newValue }
    }

    var points: [CGPoint] {
        stride(from: 0, to: vector.values.count - 1, by: 2).map {
            CGPoint(x: vector.values[$0], y: vector.values[$0 + 1])
        }
    }

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.addLines(points)
        }
    }
}

/// The line closed to a baseline (zero), above it or below.
struct OverlayLineArea: Shape {
    var line: OverlayLineShape
    var baseline: CGFloat

    init(points: [CGPoint], baseline: CGFloat) {
        line = OverlayLineShape(points: points)
        self.baseline = baseline
    }

    var animatableData: AnimatablePair<HeroValueVector, CGFloat> {
        get { AnimatablePair(line.vector, baseline) }
        set {
            line.vector = newValue.first
            baseline = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let points = line.points
        guard let first = points.first, let last = points.last else { return Path() }
        return Path { path in
            path.addLines([CGPoint(x: first.x, y: baseline)] + points + [CGPoint(x: last.x, y: baseline)])
            path.closeSubpath()
        }
    }
}

// MARK: - Geometry

/// What the plot shows: a change of it moves the lines.
struct OverlayLineData: Equatable {
    var points: [OverlayLineChart.Point]
    var comparison: [OverlayLineChart.Point]
    var projectedEnd: OverlayLineChart.Point?
    var marks: [OverlayLineChart.Mark]
    var length: ClosedRange<Double>

    /// The values the plot's height spans, zero always among them.
    var valueRange: ClosedRange<Double> {
        var values: [Double] = points.map(\.y)
        values += comparison.map(\.y)
        values += marks.map(\.y)
        if let projectedEnd { values.append(projectedEnd.y) }
        let low = min(0, values.min() ?? 0)
        let high = max(0, values.max() ?? 0)
        return high > low ? low...high : 0...1
    }
}

/// From the data to the plot.
struct OverlayLineScale {
    let size: CGSize
    let length: ClosedRange<Double>
    let values: ClosedRange<Double>

    func x(_ x: Double) -> CGFloat {
        OverlayLineGeometry.x(x, length: length, width: size.width)
    }

    func y(_ value: Double) -> CGFloat {
        let inset = OverlayLineChartMetrics.inset
        let share = (value - values.lowerBound) / (values.upperBound - values.lowerBound)
        return inset + max(0, size.height - inset * 2) * CGFloat(1 - share)
    }

    var zero: CGFloat { y(0) }

    func point(_ point: OverlayLineChart.Point) -> CGPoint {
        CGPoint(x: x(point.x), y: y(point.y))
    }
}

/// Where things go in the plot; pure, so the tests can check it.
enum OverlayLineGeometry {
    static func x(_ x: Double, length: ClosedRange<Double>, width: CGFloat) -> CGFloat {
        let span = length.upperBound - length.lowerBound
        guard span > 0 else { return 0 }
        return width * CGFloat((x - length.lowerBound) / span)
    }

    // MARK: Reading

    /// The positions the lines cover, inside the chart's length.
    static func reach(of points: [OverlayLineChart.Point], length: ClosedRange<Double>) -> ClosedRange<Double>? {
        let places = points.map { min(max($0.x, length.lowerBound), length.upperBound) }
        guard let low = places.min(), let high = places.max() else { return nil }
        return low...high
    }

    /// The nearest whole position to a touch at `x`, kept to `reach`.
    static func position(atX x: CGFloat, width: CGFloat, length: ClosedRange<Double>, reach: ClosedRange<Double>) -> Double {
        guard width > 0 else { return reach.upperBound }
        let place = length.lowerBound + Double(x / width) * (length.upperBound - length.lowerBound)
        return whole(place.rounded(), in: reach)
    }

    static func next(after x: Double, reach: ClosedRange<Double>) -> Double {
        whole(x.rounded(.down) + 1, in: reach)
    }

    static func previous(before x: Double, reach: ClosedRange<Double>) -> Double {
        whole(x.rounded(.up) - 1, in: reach)
    }

    /// `x` kept to the whole positions of `reach` (to its start when it holds none).
    private static func whole(_ x: Double, in reach: ClosedRange<Double>) -> Double {
        let low = reach.lowerBound.rounded(.up)
        let high = reach.upperBound.rounded(.down)
        guard low <= high else { return reach.lowerBound }
        return min(max(x, low), high)
    }

    /// The line's value at `x`, after a step that stands there; `nil` where the line is not.
    static func value(at x: Double, on points: [OverlayLineChart.Point]) -> Double? {
        guard let first = points.first, let last = points.last, x >= first.x, x <= last.x,
              let index = points.lastIndex(where: { $0.x <= x }) else { return nil }
        let point = points[index]
        guard point.x < x, index + 1 < points.count else { return point.y }
        let next = points[index + 1]
        return point.y + (next.y - point.y) * (x - point.x) / (next.x - point.x)
    }

    /// Whether the last point is now, which the thin line marks: no label names another place as current.
    static func isNow(_ last: OverlayLineChart.Point, axis: [OverlayLineChart.AxisLabel]) -> Bool {
        let current = axis.filter(\.isCurrent)
        return current.isEmpty || current.contains { abs($0.x - last.x) < 0.5 }
    }

    // MARK: Fill

    struct FillStop: Equatable {
        var location: CGFloat
        var isFull: Bool
    }

    /// Down the plot: full at the line's highest point above zero, clear at zero, full again at its
    /// lowest below it. Locations are parts of `height`, never falling.
    static func fillStops(for heights: [CGFloat], zero: CGFloat, height: CGFloat) -> [FillStop] {
        guard height > 0, let top = heights.min(), let bottom = heights.max() else { return [] }
        var stops: [FillStop] = []
        if top < zero { stops.append(FillStop(location: top / height, isFull: true)) }
        stops.append(FillStop(location: zero / height, isFull: false))
        if bottom > zero { stops.append(FillStop(location: bottom / height, isFull: true)) }
        return stops
    }

    // MARK: Axis

    struct AxisPlace: Equatable {
        /// The label's index in the axis.
        var index: Int
        var x: CGFloat
        /// The part of the text's width that stands on `x`: 0 its start, 0.5 its middle, 1 its end.
        var anchor: CGFloat
    }

    /// Which labels are drawn and how each stands: centred on its place, moved inside at the plot's
    /// ends. The current label stays, then the first and the last, then the others in order; one that
    /// comes nearer than `gap` to a label already kept is left out.
    /// - Parameter keepsEnds: only the first, the current and the last (large text).
    static func axisLabels(_ labels: [OverlayLineChart.AxisLabel], widths: [CGFloat], length: ClosedRange<Double>,
                           width: CGFloat, gap: CGFloat, keepsEnds: Bool) -> [AxisPlace] {
        guard width > 0, labels.count == widths.count, !labels.isEmpty else { return [] }
        let byPlace = labels.indices.sorted { (labels[$0].x, $0) < (labels[$1].x, $1) }
        let current = byPlace.filter { labels[$0].isCurrent }
        var order = current
        for index in [byPlace[0], byPlace[byPlace.count - 1]] where !order.contains(index) { order.append(index) }
        if !keepsEnds { order += byPlace.filter { !order.contains($0) } }

        var kept: [(place: AxisPlace, start: CGFloat, end: CGFloat)] = []
        for index in order {
            let place = x(labels[index].x, length: length, width: width)
            let start = max(0, min(place - widths[index] / 2, width - widths[index]))
            let end = start + widths[index]
            guard kept.allSatisfy({ end + gap <= $0.start || $0.end + gap <= start }) else { continue }
            let anchor = widths[index] > 0 ? (place - start) / widths[index] : 0
            kept.append((AxisPlace(index: index, x: place, anchor: anchor), start, end))
        }
        return kept.sorted { $0.start < $1.start }.map(\.place)
    }

    // MARK: Marks

    /// Where each mark's text goes: beside its step, right of it when there is room, inside the plot,
    /// clear of the lines' ends and of the texts before it, and off the line where it can be.
    static func markRects(_ marks: [(anchor: CGPoint, size: CGSize)], line: [CGPoint], comparison: [CGPoint],
                          ends: [CGPoint], in size: CGSize) -> [CGRect] {
        let reach = OverlayLineChartMetrics.dot / 2 + 1
        let dots = ends.map { CGRect(x: $0.x - reach, y: $0.y - reach, width: reach * 2, height: reach * 2) }
        var placed: [CGRect] = []
        for mark in marks {
            // A falling line leaves room right of a step and above it, or left of it and below.
            let lift = mark.size.height
            let right = mark.anchor.x + OverlayLineChartMetrics.markGap
            let left = mark.anchor.x - OverlayLineChartMetrics.markGap - mark.size.width
            let candidates: [(x: CGFloat, dy: CGFloat)] = [
                (right, 0), (left, 0), (right, -lift), (left, lift), (right, lift), (left, -lift),
            ]
            var best: (rect: CGRect, cost: Int)?
            for candidate in candidates {
                let width = min(mark.size.width, size.width)
                let x = max(0, min(candidate.x, size.width - width))
                let y = max(0, min(mark.anchor.y + candidate.dy - lift / 2, size.height - lift))
                let rect = CGRect(x: x, y: y, width: width, height: lift)
                var cost = 0
                if x != candidate.x { cost += 100 }
                cost += dots.filter { $0.intersects(rect) }.count * 10
                cost += placed.filter { $0.intersects(rect) }.count * 10
                if crosses(line, rect) { cost += 3 }
                if crosses(comparison, rect) { cost += 1 }
                if best.map({ cost < $0.cost }) ?? true { best = (rect, cost) }
            }
            placed.append(best?.rect ?? .zero)
        }
        return placed
    }

    /// Whether a line through `points` runs through `rect`.
    static func crosses(_ points: [CGPoint], _ rect: CGRect) -> Bool {
        zip(points, points.dropFirst()).contains { segment($0, $1, crosses: rect) }
    }

    /// The part of the segment inside each side of the rectangle, cut down in turn; something left
    /// means it runs through.
    private static func segment(_ start: CGPoint, _ end: CGPoint, crosses rect: CGRect) -> Bool {
        var low: CGFloat = 0
        var high: CGFloat = 1
        for (from, delta, least, most) in [
            (start.x, end.x - start.x, rect.minX, rect.maxX),
            (start.y, end.y - start.y, rect.minY, rect.maxY),
        ] {
            if delta == 0 {
                if from <= least || from >= most { return false }
            } else {
                let first = (least - from) / delta
                let second = (most - from) / delta
                low = max(low, min(first, second))
                high = min(high, max(first, second))
            }
        }
        return low < high
    }
}

// MARK: - Skeleton

/// Placeholder of an `OverlayLineChart`: a block for the plot and bars for the labels under it.
public struct OverlayLineChartSkeleton: View {
    let height: CGFloat
    let showsAxis: Bool

    /// - Parameters:
    ///   - height: The chart's `height:`.
    ///   - showsAxis: Bars for its labels.
    public init(height: CGFloat = OverlayLineChartMetrics.height, showsAxis: Bool = true) {
        self.height = height
        self.showsAxis = showsAxis
    }

    public var body: some View {
        VStack(spacing: AppSpacing.xs) {
            Skeleton(height: height)
            if showsAxis {
                HStack {
                    SkeletonText(AppTypography.caption2, width: 20)
                    Spacer()
                    SkeletonText(AppTypography.caption2, width: 40)
                    Spacer()
                    SkeletonText(AppTypography.caption2, width: 20)
                }
            }
        }
        .shimmer()
        .skeletonLoadingLabel()
    }
}
