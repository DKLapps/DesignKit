//
//  ElevationProfile.swift
//  DesignKit
//
//  A route's height along its length (the wow plan's sixth direction,
//  docs/plans/2026-12-14-wow-ui.md; like AllTrails, Strava and komoot): the profile filled under
//  its line, each stretch coloured by how steep it is (gentle, steep, very steep), the lowest and
//  highest heights on the trailing edge and the distances under it. Press and drag along it: a
//  ruler and a dot follow the finger, a label says the height and the distance there, and
//  `onScrub` hands the point to the app so its map can show where on the route it is.
//
//  The map stays in the app (MapKit and its annotations are its own); this is the profile under
//  it, in a sheet over the map or on the route's screen.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A route's height along its length, coloured by grade; press and drag to read any point.
///
/// ```swift
/// ElevationProfile(route.samples.map { .init(distance: $0.metres, elevation: $0.altitude) }) { point in
///     mapModel.highlighted = point.map { route.coordinate(atDistance: $0.distance) }
/// }
/// ```
public struct ElevationProfile: View {
    /// A point of the route: how far along it is and how high, both in metres.
    public struct Sample: Hashable, Sendable {
        public let distance: Double
        public let elevation: Double

        public init(distance: Double, elevation: Double) {
            self.distance = distance
            self.elevation = elevation
        }
    }

    /// How steep a stretch is, by its grade (rise over run).
    public enum Grade: Hashable, Sendable, CaseIterable {
        case gentle, steep, verySteep

        init(slope: Double) {
            switch abs(slope) {
            case ..<ElevationProfileMetrics.steepGrade: self = .gentle
            case ..<ElevationProfileMetrics.verySteepGrade: self = .steep
            default: self = .verySteep
            }
        }

        public var color: Color {
            switch self {
            case .gentle: AppColors.Status.positive
            case .steep: AppColors.Status.warning
            case .verySteep: AppColors.Status.negative
            }
        }
    }

    let samples: [Sample]
    let distanceText: (Double) -> String
    let elevationText: (Double) -> String
    let onScrub: ((Sample?) -> Void)?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scrubIndex: Int?
    @ScaledMetric(relativeTo: .body) private var plotHeight: CGFloat = ElevationProfileMetrics.plotHeight

    /// - Parameters:
    ///   - samples: the route's points in order along it; fewer than two draw nothing.
    ///   - distanceText: a distance in metres as the person reads it; kilometres or miles by their
    ///     region by default.
    ///   - elevationText: a height in metres; metres or feet by their region by default.
    ///   - onScrub: the point under the finger while they drag, `nil` when they let go.
    public init(
        _ samples: [Sample],
        distanceText: @escaping (Double) -> String = ElevationProfile.defaultDistance,
        elevationText: @escaping (Double) -> String = ElevationProfile.defaultElevation,
        onScrub: ((Sample?) -> Void)? = nil
    ) {
        self.samples = samples.sorted { $0.distance < $1.distance }
        self.distanceText = distanceText
        self.elevationText = elevationText
        self.onScrub = onScrub
    }

    /// "12.4 km" or "7.7 mi", by the region.
    public static func defaultDistance(_ metres: Double) -> String {
        Measurement(value: metres, unit: UnitLength.meters)
            .formatted(.measurement(width: .abbreviated, usage: .road, numberFormatStyle: .number.precision(.fractionLength(0...1))))
    }

    /// "1 240 m" or "4 068 ft", by the region.
    public static func defaultElevation(_ metres: Double) -> String {
        Measurement(value: metres, unit: UnitLength.meters)
            .formatted(.measurement(width: .abbreviated, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(0))))
    }

    private var bounds: ElevationProfileGeometry.Bounds { ElevationProfileGeometry.bounds(of: samples) }

    public var body: some View {
        if samples.count >= 2 {
            VStack(spacing: AppSpacing.xs) {
                HStack(alignment: .top, spacing: AppSpacing.sm) {
                    plot
                        .frame(height: plotHeight)
                    VStack(alignment: .leading) {
                        Text(elevationText(bounds.maxElevation))
                        Spacer()
                        Text(elevationText(bounds.minElevation))
                    }
                    .font(AppTypography.numbers(AppTypography.caption2))
                    .foregroundStyle(AppColors.Text.tertiary)
                    .frame(height: plotHeight)
                    .accessibilityHidden(true)
                }
                HStack {
                    Text(distanceText(0))
                    Spacer()
                    Text(distanceText(bounds.length / 2))
                    Spacer()
                    Text(distanceText(bounds.length))
                }
                .font(AppTypography.numbers(AppTypography.caption2))
                .foregroundStyle(AppColors.Text.tertiary)
                .accessibilityHidden(true)
            }
            .hapticCue(.select, trigger: scrubIndex) { _, new in new != nil }
        }
    }

    private var plot: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let points = ElevationProfileGeometry.points(samples, bounds: bounds, size: size)
            ZStack(alignment: .topLeading) {
                // Each stretch filled in its grade's colour, fading down.
                ForEach(Array(ElevationProfileGeometry.stretches(samples).enumerated()), id: \.offset) { _, stretch in
                    ElevationStretchShape(points: Array(points[stretch.range]))
                        .fill(LinearGradient(colors: [stretch.grade.color.opacity(0.45), stretch.grade.color.opacity(0.08)],
                                             startPoint: .top, endPoint: .bottom))
                }
                ElevationLineShape(points: points)
                    .stroke(AppColors.Text.primary.opacity(0.8),
                            style: StrokeStyle(lineWidth: ElevationProfileMetrics.lineWidth, lineCap: .round, lineJoin: .round))
                if let index = scrubIndex {
                    let point = points[index]
                    Rectangle()
                        .fill(AppColors.Text.secondary.opacity(0.5))
                        .frame(width: 1, height: size.height)
                        .offset(x: point.x - 0.5)
                    Circle()
                        .fill(AppColors.accent)
                        .overlay(Circle().strokeBorder(Color.white, lineWidth: 2))
                        .frame(width: ElevationProfileMetrics.dotSize, height: ElevationProfileMetrics.dotSize)
                        .position(point)
                    scrubLabel(samples[index])
                        .position(x: min(max(point.x, 60), size.width - 60), y: -AppSpacing.lg)
                }
            }
            .contentShape(Rectangle())
            .gesture(scrub(points: points))
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement()
        .accessibilityLabel(Text(accessibilitySummary))
        .accessibilityValue(Text(scrubIndex.map { accessibilityPoint(samples[$0]) } ?? ""))
        .accessibilityAdjustableAction { direction in
            let step = max(1, samples.count / ElevationProfileMetrics.voiceOverSteps)
            let current = scrubIndex ?? -step
            switch direction {
            case .increment: setScrub(min(samples.count - 1, current + step))
            case .decrement: setScrub(max(0, current - step))
            @unknown default: break
            }
        }
    }

    private func scrubLabel(_ sample: Sample) -> some View {
        HStack(spacing: AppSpacing.xs) {
            Text(elevationText(sample.elevation))
                .font(AppTypography.numbers(AppTypography.caption).weight(.semibold))
            Text(distanceText(sample.distance))
                .font(AppTypography.numbers(AppTypography.caption2))
                .foregroundStyle(AppColors.Text.secondary)
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.xs)
        .background(.regularMaterial, in: Capsule())
        .fixedSize()
    }

    private var accessibilitySummary: String {
        let climb = ElevationProfileGeometry.climb(samples)
        return "\(distanceText(bounds.length)), ↑ \(elevationText(climb.up)), ↓ \(elevationText(climb.down))"
    }

    private func accessibilityPoint(_ sample: Sample) -> String {
        "\(distanceText(sample.distance)), \(elevationText(sample.elevation))"
    }

    /// Press and hold, then drag, so a sheet or a screen still scrolls under a quick swipe.
    private func scrub(points: [CGPoint]) -> some Gesture {
        LongPressGesture(minimumDuration: ElevationProfileMetrics.pressDuration)
            .sequenced(before: DragGesture(minimumDistance: 0))
            .onChanged { value in
                guard case .second(true, let drag?) = value else { return }
                let index = ElevationProfileGeometry.nearest(toX: drag.location.x, in: points)
                if index != scrubIndex { setScrub(index) }
            }
            .onEnded { _ in setScrub(nil) }
    }

    private func setScrub(_ index: Int?) {
        scrubIndex = index
        onScrub?(index.map { samples[$0] })
    }
}

/// The line along the profile's points.
struct ElevationLineShape: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        Path { path in
            guard let first = points.first else { return }
            path.move(to: first)
            points.dropFirst().forEach { path.addLine(to: $0) }
        }
    }
}

/// A stretch of the profile closed down to the bottom edge.
struct ElevationStretchShape: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        guard let first = points.first, let last = points.last else { return Path() }
        return Path { path in
            path.move(to: CGPoint(x: first.x, y: rect.maxY))
            points.forEach { path.addLine(to: $0) }
            path.addLine(to: CGPoint(x: last.x, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

/// The profile's geometry; pure, so the tests can check it.
enum ElevationProfileGeometry {
    struct Bounds: Equatable {
        var length: Double
        var minElevation: Double
        var maxElevation: Double
    }

    /// A run of neighbouring points of one grade; the range includes the point it ends on.
    struct Stretch: Equatable {
        var range: ClosedRange<Int>
        var grade: ElevationProfile.Grade
    }

    static func bounds(of samples: [ElevationProfile.Sample]) -> Bounds {
        let elevations = samples.map(\.elevation)
        return Bounds(length: (samples.last?.distance ?? 0) - (samples.first?.distance ?? 0),
                      minElevation: elevations.min() ?? 0, maxElevation: elevations.max() ?? 0)
    }

    /// The samples in the plot: distance across, height up with headroom above and below.
    static func points(_ samples: [ElevationProfile.Sample], bounds: Bounds, size: CGSize) -> [CGPoint] {
        let start = samples.first?.distance ?? 0
        let span = max(bounds.maxElevation - bounds.minElevation, ElevationProfileMetrics.minimumSpan)
        let floor = bounds.minElevation - (span - (bounds.maxElevation - bounds.minElevation)) / 2
        let usable = size.height * (1 - ElevationProfileMetrics.topInset - ElevationProfileMetrics.bottomInset)
        return samples.map { sample in
            let x = bounds.length > 0 ? (sample.distance - start) / bounds.length * size.width : 0
            let y = size.height * ElevationProfileMetrics.topInset + usable * (1 - (sample.elevation - floor) / span)
            return CGPoint(x: x, y: y)
        }
    }

    /// The stretches of one grade, in order.
    static func stretches(_ samples: [ElevationProfile.Sample]) -> [Stretch] {
        guard samples.count >= 2 else { return [] }
        var result: [Stretch] = []
        for index in 1..<samples.count {
            let run = samples[index].distance - samples[index - 1].distance
            let slope = run > 0 ? (samples[index].elevation - samples[index - 1].elevation) / run : 0
            let grade = ElevationProfile.Grade(slope: slope)
            if let last = result.last, last.grade == grade, last.range.upperBound == index - 1 {
                result[result.count - 1].range = last.range.lowerBound...index
            } else {
                result.append(Stretch(range: (index - 1)...index, grade: grade))
            }
        }
        return result
    }

    /// Metres climbed and descended along the route.
    static func climb(_ samples: [ElevationProfile.Sample]) -> (up: Double, down: Double) {
        zip(samples, samples.dropFirst()).reduce((0, 0)) { total, pair in
            let change = pair.1.elevation - pair.0.elevation
            return change > 0 ? (total.0 + change, total.1) : (total.0, total.1 - change)
        }
    }

    static func nearest(toX x: CGFloat, in points: [CGPoint]) -> Int {
        guard !points.isEmpty else { return 0 }
        return points.indices.min { abs(points[$0].x - x) < abs(points[$1].x - x) } ?? 0
    }
}

public enum ElevationProfileMetrics {
    /// The plot's height at the default text size; it grows with Dynamic Type.
    public static let plotHeight: CGFloat = 120
    /// Grades from which a stretch is steep (8 %) and very steep (15 %).
    public static let steepGrade: Double = 0.08
    public static let verySteepGrade: Double = 0.15
    static let lineWidth: CGFloat = 2
    static let dotSize: CGFloat = 12
    static let pressDuration: Double = 0.12
    static let topInset: CGFloat = 0.1
    static let bottomInset: CGFloat = 0.05
    /// A flat route still gets 20 m of height, so a few metres do not look like a mountain.
    static let minimumSpan: Double = 20
    /// How many steps VoiceOver's swipes take along the route.
    static let voiceOverSteps = 20
}

// MARK: - Skeleton

/// Placeholder of an `ElevationProfile`: the plot with a soft corner, the labels beside and under it.
public struct ElevationProfileSkeleton: View {
    @ScaledMetric(relativeTo: .body) private var plotHeight: CGFloat = ElevationProfileMetrics.plotHeight

    public init() {}

    public var body: some View {
        VStack(spacing: AppSpacing.xs) {
            HStack(alignment: .top, spacing: AppSpacing.sm) {
                Skeleton(height: plotHeight)
                VStack(alignment: .leading) {
                    SkeletonText(AppTypography.caption2, width: 36)
                    Spacer()
                    SkeletonText(AppTypography.caption2, width: 36)
                }
                .frame(height: plotHeight)
            }
            HStack {
                SkeletonText(AppTypography.caption2, width: 32)
                Spacer()
                SkeletonText(AppTypography.caption2, width: 40)
                Spacer()
                SkeletonText(AppTypography.caption2, width: 40)
            }
        }
        .shimmer()
        .skeletonLoadingLabel()
    }
}
