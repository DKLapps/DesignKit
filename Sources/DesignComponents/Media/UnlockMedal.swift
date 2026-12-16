//
//  UnlockMedal.swift
//  DesignKit
//
//  The hero of an unlock (the wow plan's third direction, docs/plans/2026-12-14-wow-ui.md; like
//  QUITTR, Numo and Finch): a metal medal that spins in from the depth, lands with a beat and a
//  sweep of light, then floats under the phone's tilt in front of slowly turning rays. Its tier
//  sets the metal and the light: bronze, silver, gold, platinum (a holographic foil on the last
//  two). Made for `MomentOverlay`'s hero slot, which dims the screen, brings the title and the
//  button, and closes it.
//
//  Under Reduce Motion or `.designKitMotion(false)` the medal is simply there: no spin, no rays
//  turning, no tilt; the beat stays.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A metal medal for the moment something is unlocked: it spins in, lands, and floats under the
/// phone's tilt in front of its tier's light.
///
/// ```swift
/// MomentPresenter.shared.present {
///     MomentOverlay(title: "Platinum", message: "Every trophy of Astro Bot.",
///                   celebrates: true, dismissTitle: "Close") {
///         UnlockMedal(systemImage: "trophy.fill", tier: .platinum)
///     }
/// }
/// ```
///
/// Decorative for VoiceOver: the moment's title says what was unlocked.
public struct UnlockMedal: View {
    /// The medal's metal and how much light it throws.
    public enum Tier: String, CaseIterable, Hashable, Sendable {
        case bronze, silver, gold, platinum

        /// The metal from its lightest to its darkest tone.
        var metal: [Color] {
            switch self {
            case .bronze: [Color(red: 0.96, green: 0.74, blue: 0.55), Color(red: 0.78, green: 0.49, blue: 0.29),
                           Color(red: 0.52, green: 0.30, blue: 0.16)]
            case .silver: [Color(red: 0.97, green: 0.97, blue: 0.99), Color(red: 0.74, green: 0.76, blue: 0.80),
                           Color(red: 0.47, green: 0.50, blue: 0.55)]
            case .gold: [Color(red: 1.0, green: 0.93, blue: 0.62), Color(red: 0.93, green: 0.73, blue: 0.25),
                         Color(red: 0.64, green: 0.45, blue: 0.10)]
            case .platinum: [Color(red: 0.94, green: 0.97, blue: 1.0), Color(red: 0.72, green: 0.80, blue: 0.90),
                             Color(red: 0.42, green: 0.50, blue: 0.62)]
            }
        }

        /// The light behind the medal.
        var glow: Color { metal[1] }

        /// How many rays turn behind it; none for bronze.
        var rays: Int {
            switch self {
            case .bronze: 0
            case .silver: 10
            case .gold: 14
            case .platinum: 18
            }
        }

        var isFoil: Bool { self == .gold || self == .platinum }
    }

    let systemImage: String
    let tier: Tier
    let size: CGFloat
    let animatesOnAppear: Bool
    let isLive: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @State private var landed = false
    @State private var startDate = Date()

    /// - Parameters:
    ///   - systemImage: the symbol struck into the medal (through `Icon`, so Phosphor when the
    ///     app draws Phosphor).
    ///   - tier: the metal and its light.
    ///   - size: the medal's diameter; the light around it takes about 1.8 times that.
    ///   - animatesOnAppear: spins in on its first appearance; `false` shows it landed.
    ///   - isLive: the light around it and the lean with the phone; `false` draws the medal alone,
    ///     still, in its own box, for a shelf of many (`TrophyShelf`).
    public init(
        systemImage: String,
        tier: Tier,
        size: CGFloat = UnlockMedalMetrics.size,
        animatesOnAppear: Bool = true,
        isLive: Bool = true
    ) {
        self.systemImage = systemImage
        self.tier = tier
        self.size = size
        self.animatesOnAppear = animatesOnAppear && isLive
        self.isLive = isLive
    }

    private var allowsMotion: Bool { !reduceMotion && designKitMotion }
    private var isLanded: Bool { landed || !allowsMotion || !animatesOnAppear }

    public var body: some View {
        ZStack {
            if isLive {
                light
            }
            medal
                .rotation3DEffect(.degrees(isLanded ? 0 : UnlockMedalMetrics.spinDegrees), axis: (x: 0, y: 1, z: 0),
                                  perspective: 0.5)
                .scaleEffect(isLanded ? 1 : UnlockMedalMetrics.startScale)
                .opacity(isLanded ? 1 : 0)
                .modifier(UnlockTilt(active: isLive && allowsMotion && isLanded, maxAngle: UnlockMedalMetrics.tiltDegrees))
                .shine(trigger: landed, in: Circle())
        }
        .frame(width: size * (isLive ? UnlockMedalMetrics.lightScale : 1),
               height: size * (isLive ? UnlockMedalMetrics.lightScale : 1))
        .hapticCue(.celebrate, trigger: landed) { _, new in new }
        .onAppear {
            guard !landed, allowsMotion, animatesOnAppear else { return }
            withAnimation(.spring(response: UnlockMedalMetrics.spinResponse, dampingFraction: UnlockMedalMetrics.spinDamping)
                .delay(UnlockMedalMetrics.spinDelay)) {
                landed = true
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: - Light

    /// A soft halo and, from silver up, rays turning slowly behind the medal.
    private var light: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [tier.glow.opacity(0.55), tier.glow.opacity(0)],
                                     center: .center, startRadius: size * 0.3, endRadius: size * 0.9))
            if tier.rays > 0 {
                TimelineView(.animation(paused: !allowsMotion)) { context in
                    let turn = allowsMotion ? context.date.timeIntervalSince(startDate) * UnlockMedalMetrics.raysDegreesPerSecond : 0
                    UnlockRays(count: tier.rays)
                        .fill(tier.glow.opacity(0.35))
                        .rotationEffect(.degrees(turn))
                        .mask(RadialGradient(colors: [.white, .white.opacity(0)], center: .center,
                                             startRadius: size * 0.35, endRadius: size * 0.9))
                }
            }
        }
        .opacity(isLanded ? 1 : 0)
        .scaleEffect(isLanded ? 1 : 0.6)
    }

    // MARK: - Medal

    private var medal: some View {
        let metal = tier.metal
        return ZStack {
            // The rim: the metal turning round the edge.
            Circle()
                .fill(AngularGradient(colors: [metal[0], metal[2], metal[1], metal[0], metal[2], metal[0]],
                                      center: .center))
            // The face, a step in from the rim, lit from the top left.
            Circle()
                .fill(LinearGradient(colors: [metal[0], metal[1], metal[2]],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .padding(size * UnlockMedalMetrics.rimWidth)
                .overlay(
                    Circle()
                        .strokeBorder(LinearGradient(colors: [metal[2].opacity(0.8), metal[0]],
                                                     startPoint: .topLeading, endPoint: .bottomTrailing),
                                      lineWidth: 1.5)
                        .padding(size * UnlockMedalMetrics.rimWidth)
                )
            // The symbol, struck in: dark metal with a light edge under it.
            Icon(source: .sfSymbol(systemImage),
                 style: .glyph(size * UnlockMedalMetrics.symbolScale, tint: .monochrome(metal[2])))
                .shadow(color: metal[0].opacity(0.9), radius: 0, x: 0, y: 1.5)
                .shadow(color: .black.opacity(0.25), radius: 0, x: 0, y: -1)
        }
        .frame(width: size, height: size)
        .modifier(UnlockFoil(active: tier.isFoil))
        .shadow(color: metal[2].opacity(0.5), radius: size * 0.08, y: size * 0.05)
    }
}

/// Holographic foil on gold and platinum.
private struct UnlockFoil: ViewModifier {
    let active: Bool

    func body(content: Content) -> some View {
        if active {
            content.holographic(strength: UnlockMedalMetrics.foilStrength)
        } else {
            content
        }
    }
}

/// The medal leans with the phone (the creature's tilt reading, `CreatureTilt`).
private struct UnlockTilt: ViewModifier {
    let active: Bool
    let maxAngle: Double

    func body(content: Content) -> some View {
        if active {
            TimelineView(.animation) { _ in
                let gaze = CreatureTilt.shared.gaze ?? (x: 0, y: 0)
                content
                    .rotation3DEffect(.degrees(gaze.x * maxAngle), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                    .rotation3DEffect(.degrees(-gaze.y * maxAngle), axis: (x: 1, y: 0, z: 0), perspective: 0.6)
            }
            .onAppear { CreatureTilt.shared.start() }
            .onDisappear { CreatureTilt.shared.stop() }
        } else {
            content
        }
    }
}

/// Thin wedges from the centre, evenly round the circle.
struct UnlockRays: Shape {
    let count: Int

    func path(in rect: CGRect) -> Path {
        let centre = CGPoint(x: rect.midX, y: rect.midY)
        let radius = hypot(rect.width, rect.height) / 2
        let step = 2 * Double.pi / Double(max(count, 1))
        let half = step * UnlockMedalMetrics.rayShare / 2
        return Path { path in
            for index in 0..<count {
                let angle = Double(index) * step
                path.move(to: centre)
                path.addArc(center: centre, radius: radius, startAngle: .radians(angle - half),
                            endAngle: .radians(angle + half), clockwise: false)
                path.closeSubpath()
            }
        }
    }
}

public enum UnlockMedalMetrics {
    /// The medal's default diameter.
    public static let size: CGFloat = 180
    /// The light's box against the medal.
    static let lightScale: CGFloat = 1.8
    static let rimWidth: CGFloat = 0.07
    static let symbolScale: CGFloat = 0.42
    static let foilStrength: Double = 0.45
    /// The spin in: a turn and a half round its upright axis from 30 % of its size.
    static let spinDegrees: Double = 540
    static let startScale: CGFloat = 0.3
    static let spinResponse: Double = 0.9
    static let spinDamping: Double = 0.72
    /// After the screen behind has dimmed.
    static let spinDelay: Double = 0.15
    static let raysDegreesPerSecond: Double = 8
    /// Each ray's share of its slice of the circle.
    static let rayShare: Double = 0.4
    /// The largest lean with the phone.
    static let tiltDegrees: Double = 14
}

// MARK: - Skeleton

/// Placeholder of an `UnlockMedal`: a grey disc in the medal's place.
public struct UnlockMedalSkeleton: View {
    let size: CGFloat

    public init(size: CGFloat = UnlockMedalMetrics.size) {
        self.size = size
    }

    public var body: some View {
        Skeleton(height: size, width: size, cornerRadius: size / 2)
            .frame(width: size * UnlockMedalMetrics.lightScale, height: size * UnlockMedalMetrics.lightScale)
            .shimmer()
            .skeletonLoadingLabel()
    }
}
