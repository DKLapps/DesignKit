//
//  HeroScene.swift
//  DesignKit
//
//  A screen's hero picture with depth (vNext), for a first launch, a feature's welcome, an
//  empty screen that should sell what it does: an aurora far behind, symbols orbiting the
//  subject in the middle, the subject floating in front, a big title under them. The layers
//  move apart as the phone tilts or a finger drags, so the picture reads as a scene.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A hero picture in layers that move apart with the phone's tilt and the finger.
///
/// ```swift
/// HeroScene(
///     title: "Every trophy, in one place",
///     message: "Platina follows your games and tells you what is next.",
///     orbit: ["trophy.fill", "gamecontroller.fill", "star.fill", "flame.fill", "bolt.fill"]
/// ) {
///     UnlockMedal(systemImage: "trophy.fill", tier: .platinum, size: 150, animatesOnAppear: false)
/// } footer: {
///     DSButton("Continue", fullWidth: true) { next() }
/// }
/// ```
///
/// The orbit's symbols pass behind the subject and in front of it. Under Reduce Motion and
/// `.designKitMotion(false)` the scene stands still, the symbols round it on their ring.
public struct HeroScene<Subject: View, Footer: View>: View {
    let title: String
    let message: String?
    let tint: Color
    let orbit: [String]
    let subject: Subject
    let footer: Footer

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @ScaledMetric(relativeTo: .largeTitle) private var stageHeight: CGFloat = HeroSceneMetrics.stageHeight
    @State private var drag: CGSize = .zero
    @State private var start = Date()

    /// - Parameters:
    ///   - title: the scene's headline, in display type.
    ///   - message: a line or two under it.
    ///   - tint: the aurora's colour and the orbit's glow; the accent by default.
    ///   - orbit: symbols circling the subject; three to seven read best, none leaves it alone.
    ///   - subject: the picture in the middle: a medal, the creature, the app's icon.
    ///   - footer: under the text, the screen's button.
    public init(
        title: String,
        message: String? = nil,
        tint: Color = AppColors.accent,
        orbit: [String] = [],
        @ViewBuilder subject: () -> Subject,
        @ViewBuilder footer: () -> Footer
    ) {
        self.title = title
        self.message = message
        self.tint = tint
        self.orbit = orbit
        self.subject = subject()
        self.footer = footer()
    }

    private var moves: Bool { designKitMotion && !reduceMotion }

    public var body: some View {
        ZStack {
            if moves {
                TimelineView(.animation) { context in
                    scene(time: context.date.timeIntervalSince(start), tilt: tilt)
                }
                .onAppear { CreatureTilt.shared.start() }
                .onDisappear { CreatureTilt.shared.stop() }
            } else {
                scene(time: 0, tilt: .zero)
            }
        }
        .contentShape(Rectangle())
        .simultaneousGesture(parallaxDrag, including: moves ? .all : .none)
    }

    /// The phone's tilt and the finger's pull together, -1…1 each way.
    private var tilt: CGPoint {
        let gaze = CreatureTilt.shared.gaze ?? (x: 0, y: 0)
        let reach = HeroSceneMetrics.dragReach
        return CGPoint(x: min(max(gaze.x + drag.width / reach, -1), 1),
                       y: min(max(-gaze.y + drag.height / reach, -1), 1))
    }

    private var parallaxDrag: some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { drag = $0.translation }
            .onEnded { _ in withAnimation(AppAnimation.gentleSpring) { drag = .zero } }
    }

    private func scene(time: Double, tilt: CGPoint) -> some View {
        VStack(spacing: AppSpacing.xl) {
            stage(time: time, tilt: tilt)
                .frame(height: stageHeight)
            VStack(spacing: AppSpacing.md) {
                Text(title)
                    .font(AppTypography.h1)
                    .foregroundStyle(AppColors.Text.primary)
                    .multilineTextAlignment(.center)
                    .cascadeIn(index: 0)
                if let message {
                    Text(message)
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.Text.secondary)
                        .multilineTextAlignment(.center)
                        .cascadeIn(index: 1)
                }
            }
            .padding(.horizontal, AppSpacing.xl)
            .offset(x: tilt.x * HeroSceneMetrics.textDepth, y: tilt.y * HeroSceneMetrics.textDepth)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            footer
                .padding(.horizontal, AppSpacing.xl)
                .cascadeIn(index: 2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            AuroraBackground(colors: AuroraBackground.palette(around: tint), intensity: HeroSceneMetrics.auroraIntensity)
                .scaleEffect(1 + 2 * HeroSceneMetrics.farDepth / 400)
                .offset(x: -tilt.x * HeroSceneMetrics.farDepth, y: -tilt.y * HeroSceneMetrics.farDepth)
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
    }

    /// The orbit behind, the subject, the orbit in front.
    private func stage(time: Double, tilt: CGPoint) -> some View {
        GeometryReader { proxy in
            let size = proxy.size
            let places = HeroSceneGeometry.orbit(count: orbit.count, time: time, size: size)
            let bob = moves ? sin(time * 2 * .pi / HeroSceneMetrics.bobPeriod) * HeroSceneMetrics.bob : 0
            ZStack {
                orbitLayer(places.filter { $0.depth < 0 }, tilt: tilt)
                subject
                    .offset(x: tilt.x * HeroSceneMetrics.nearDepth, y: tilt.y * HeroSceneMetrics.nearDepth + bob)
                orbitLayer(places.filter { $0.depth >= 0 }, tilt: tilt)
            }
            .frame(width: size.width, height: size.height)
        }
    }

    private func orbitLayer(_ places: [HeroSceneGeometry.Place], tilt: CGPoint) -> some View {
        ZStack {
            ForEach(places, id: \.index) { place in
                let depth = HeroSceneMetrics.midDepth * (1 + place.depth * 0.5)
                orbitChip(orbit[place.index])
                    .scaleEffect(place.scale)
                    .opacity(place.opacity)
                    .position(x: place.point.x + tilt.x * depth, y: place.point.y + tilt.y * depth)
            }
        }
        .accessibilityHidden(true)
    }

    private func orbitChip(_ symbol: String) -> some View {
        Icon(symbol, size: AppIconSize.md, tint: .monochrome(.white), scalesWithText: false)
            .frame(width: HeroSceneMetrics.chipSize, height: HeroSceneMetrics.chipSize)
            .background(Circle().fill(tint.opacity(0.85)))
            .background(Circle().fill(tint.opacity(0.35)).blur(radius: 10).scaleEffect(1.4))
            .overlay(Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1))
    }
}

extension HeroScene where Footer == EmptyView {
    /// A scene with no button under it.
    public init(
        title: String,
        message: String? = nil,
        tint: Color = AppColors.accent,
        orbit: [String] = [],
        @ViewBuilder subject: () -> Subject
    ) {
        self.init(title: title, message: message, tint: tint, orbit: orbit, subject: subject) { EmptyView() }
    }
}

/// Where the orbit's symbols are; pure, so the tests can check it.
enum HeroSceneGeometry {
    struct Place: Equatable {
        var index: Int
        var point: CGPoint
        /// -1 at the back of the ring, 1 at the front.
        var depth: Double
        var scale: Double
        var opacity: Double
    }

    /// The symbols spaced evenly on a tilted ring round the stage's middle, turned by `time`.
    static func orbit(count: Int, time: Double, size: CGSize) -> [Place] {
        guard count > 0 else { return [] }
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let radiusX = min(size.width, size.height * 1.6) * HeroSceneMetrics.orbitWidth / 2
        let radiusY = radiusX * HeroSceneMetrics.orbitFlatness
        let turn = time / HeroSceneMetrics.orbitPeriod * 2 * .pi
        return (0..<count).map { index in
            let angle = turn + Double(index) / Double(count) * 2 * .pi
            let depth = sin(angle)
            return Place(
                index: index,
                point: CGPoint(x: center.x + cos(angle) * radiusX, y: center.y + depth * radiusY),
                depth: depth,
                scale: 0.75 + 0.25 * (depth + 1) / 2,
                opacity: 0.55 + 0.45 * (depth + 1) / 2
            )
        }
    }
}

public enum HeroSceneMetrics {
    /// The picture's height at the default text size; it grows with Dynamic Type.
    public static let stageHeight: CGFloat = 300
    /// How far each layer moves at a full tilt: the aurora least (and the other way), the text a
    /// little, the orbit more, the subject most.
    static let farDepth: CGFloat = 14
    static let textDepth: CGFloat = 4
    static let midDepth: CGFloat = 18
    static let nearDepth: CGFloat = 26
    /// A finger's drag of this many points is a full tilt.
    static let dragReach: CGFloat = 160
    static let orbitWidth: CGFloat = 0.86
    static let orbitFlatness: CGFloat = 0.32
    /// Seconds for one turn of the orbit.
    static let orbitPeriod: Double = 18
    static let chipSize: CGFloat = 44
    static let bob: CGFloat = 6
    static let bobPeriod: Double = 4.5
    static let auroraIntensity: Double = 0.7
}

// MARK: - Skeleton

/// A hero scene while it loads: a grey disc for the subject, the title's and message's lines.
public struct HeroSceneSkeleton: View {
    @ScaledMetric(relativeTo: .largeTitle) private var stageHeight: CGFloat = HeroSceneMetrics.stageHeight

    public init() {}

    public var body: some View {
        VStack(spacing: AppSpacing.xl) {
            Skeleton.circle(stageHeight * 0.5)
                .frame(height: stageHeight)
            VStack(spacing: AppSpacing.md) {
                SkeletonText(AppTypography.h1, width: 260)
                SkeletonText(AppTypography.body, width: 220)
            }
        }
        .frame(maxWidth: .infinity)
        .shimmer()
        .skeletonLoadingLabel()
    }
}
