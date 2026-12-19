//
//  UnlockMedal.swift
//  DesignKit
//
//  The hero of an unlock (the wow plan's third direction, docs/plans/2026-12-14-wow-ui.md; like
//  QUITTR, Numo and Finch): a metal medal that spins in from the depth, lands with a beat and a
//  sweep of light, then floats under the phone's tilt in front of slowly turning rays. Its tier
//  sets the metal and the light: bronze, silver, gold, platinum (polished gold and platinum
//  catch the light most). Made for `MomentOverlay`'s hero slot, which dims the screen, brings the title and the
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

        /// How bright the light off the metal gets: polished gold and platinum the most.
        var sheenStrength: Double {
            switch self {
            case .bronze: 0.35
            case .silver: 0.55
            case .gold: 0.6
            case .platinum: 0.7
            }
        }
    }

    let systemImage: String
    let tier: Tier
    let size: CGFloat
    let animatesOnAppear: Bool
    let isLive: Bool
    let isInteractive: Bool
    let rendering: TrophyRendering

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @State private var landed = false
    @State private var startDate = Date()
    /// The turn round the upright axis, in degrees: the spin in, a finger's drag.
    @State private var yaw: Double = 0
    @State private var dragStartYaw: Double?
    /// The turn round the level axis, in degrees: a toss.
    @State private var pitch: Double = 0
    /// How high a toss has thrown it, in points (negative is up).
    @State private var lift: CGFloat = 0
    @State private var tapTimes: [Date] = []
    @State private var tosses = 0
    @State private var catches = 0
    /// Whether this medal holds the phone's tilt reading on.
    @State private var tilting = false

    /// - Parameters:
    ///   - systemImage: the symbol struck into the medal (through `Icon`, so Phosphor when the
    ///     app draws Phosphor).
    ///   - tier: the metal and its light.
    ///   - size: the medal's diameter; the light around it takes about 1.8 times that.
    ///   - animatesOnAppear: spins in on its first appearance; `false` shows it landed.
    ///   - isLive: the light around it and the lean with the phone; `false` draws the medal alone,
    ///     still, in its own box, for a shelf of many (`TrophyShelf`).
    ///   - isInteractive: a live medal turns under a finger's sideways drag and, tapped quickly
    ///     three times, is tossed like a coin.
    ///   - rendering: `.drawn` (the default) draws the coin in 2D; `.model` makes it a real 3D
    ///     object (RealityKit), for one hero at a time.
    public init(
        systemImage: String,
        tier: Tier,
        size: CGFloat = UnlockMedalMetrics.size,
        animatesOnAppear: Bool = true,
        isLive: Bool = true,
        isInteractive: Bool = true,
        rendering: TrophyRendering = .drawn
    ) {
        self.systemImage = systemImage
        self.tier = tier
        self.size = size
        self.animatesOnAppear = animatesOnAppear && isLive
        self.isLive = isLive
        self.isInteractive = isInteractive && isLive
        self.rendering = rendering
    }

    private var allowsMotion: Bool { !reduceMotion && designKitMotion }
    private var isLanded: Bool { landed || !allowsMotion || !animatesOnAppear }

    public var body: some View {
        ZStack {
            if isLive {
                light
            }
            coin
                .scaleEffect(isLanded ? 1 : UnlockMedalMetrics.startScale)
                .opacity(isLanded ? 1 : 0)
                .offset(y: lift)
                .shine(trigger: landed, in: Circle())
        }
        .frame(width: size * (isLive ? UnlockMedalMetrics.lightScale : 1),
               height: size * (isLive ? UnlockMedalMetrics.lightScale : 1))
        .contentShape(Rectangle())
        .simultaneousGesture(turn, including: isInteractive ? .all : .none)
        .simultaneousGesture(TapGesture().onEnded { tapped() }, including: isInteractive ? .all : .none)
        .hapticCue(.celebrate, trigger: landed) { _, new in new }
        .hapticCue(.tap, trigger: tosses)
        .hapticCue(.tick, trigger: catches)
        .onAppear {
            guard !landed, allowsMotion, animatesOnAppear else { return }
            yaw = UnlockMedalMetrics.spinDegrees
            withAnimation(.spring(response: UnlockMedalMetrics.spinResponse, dampingFraction: UnlockMedalMetrics.spinDamping)
                .delay(UnlockMedalMetrics.spinDelay)) {
                landed = true
                yaw = 0
            }
        }
        .accessibilityHidden(true)
    }

    /// The coin at its turn, leaning with the phone while it is live.
    /// One view throughout: the timeline only pauses, so the coin is never put up anew when it
    /// lands (a 3D coin would build again).
    private var coin: some View {
        let follows = isLive && allowsMotion && isLanded
        return TimelineView(.animation(paused: !follows)) { _ in
            let gaze = follows ? (CreatureTilt.shared.gaze ?? (x: 0, y: 0)) : (x: 0, y: 0)
            coinBody(yaw: yaw + gaze.x * UnlockMedalMetrics.tiltDegrees,
                     pitch: pitch - gaze.y * UnlockMedalMetrics.tiltDegrees)
        }
        .onChange(of: follows, initial: true) { _, on in follow(on) }
        .onDisappear { follow(false) }
    }

    private func follow(_ on: Bool) {
        guard on != tilting else { return }
        tilting = on
        if on { CreatureTilt.shared.start() } else { CreatureTilt.shared.stop() }
    }

    /// The coin drawn or as a 3D object.
    @ViewBuilder private func coinBody(yaw: Double, pitch: Double) -> some View {
        switch rendering {
        case .drawn:
            UnlockCoin(yaw: yaw, pitch: pitch, systemImage: systemImage, tier: tier, size: size)
        case .model:
            TrophyModel(kind: .coin, yaw: yaw, pitch: pitch, systemImage: systemImage, tier: tier, size: size)
        }
    }

    // MARK: - Touch

    /// A sideways drag turns the medal round its upright axis; let go, it spins on with the
    /// finger's speed and settles face up.
    private var turn: some Gesture {
        DragGesture(minimumDistance: UnlockMedalMetrics.dragSlop)
            .onChanged { value in
                // A mostly vertical drag is the page scrolling, not a turn.
                guard dragStartYaw != nil || abs(value.translation.width) > abs(value.translation.height) else { return }
                let start = dragStartYaw ?? yaw
                if dragStartYaw == nil { dragStartYaw = yaw }
                yaw = start + Double(value.translation.width) * UnlockMedalMetrics.degreesPerPoint
            }
            .onEnded { value in
                guard dragStartYaw != nil else { return }
                dragStartYaw = nil
                let thrown = Double(value.predictedEndTranslation.width - value.translation.width)
                    * UnlockMedalMetrics.degreesPerPoint
                let target = UnlockCoinGeometry.restingYaw(after: yaw + (allowsMotion ? thrown : 0))
                withAnimation(allowsMotion ? .spring(response: 0.9, dampingFraction: 0.8) : nil) {
                    yaw = target
                }
            }
    }

    /// Three quick taps toss the medal: it flies up turning over and over, lands on either side.
    private func tapped() {
        let now = Date()
        tapTimes = tapTimes.filter { now.timeIntervalSince($0) < UnlockMedalMetrics.tossWindow } + [now]
        guard tapTimes.count >= UnlockMedalMetrics.tossTaps, allowsMotion, lift == 0 else { return }
        tapTimes = []
        tosses += 1
        let rise = UnlockMedalMetrics.tossRise
        let turns = Double(Int.random(in: 0...1)) * 180 + 360 * UnlockMedalMetrics.tossTurns
        yaw = UnlockCoinGeometry.restingYaw(after: yaw)
        withAnimation(.linear(duration: rise * 2)) { pitch += turns }
        withAnimation(.easeOut(duration: rise)) {
            lift = -size * UnlockMedalMetrics.tossHeight
        } completion: {
            withAnimation(.easeIn(duration: rise)) {
                lift = 0
            } completion: {
                catches += 1
            }
        }
    }

    // MARK: - Light

    /// A soft halo and, from silver up, soft beams turning slowly behind the medal. Both reach
    /// past the medal's box and fade out with no edge.
    private var light: some View {
        ZStack {
            if tier.rays > 0 {
                TimelineView(.animation(paused: !allowsMotion)) { context in
                    let turn = allowsMotion ? context.date.timeIntervalSince(startDate) * UnlockMedalMetrics.raysDegreesPerSecond : 0
                    UnlockRays(count: tier.rays)
                        .fill(tier.glow.opacity(UnlockMedalMetrics.rayOpacity))
                        .rotationEffect(.degrees(turn))
                        .frame(width: size * UnlockMedalMetrics.raysReach * 2, height: size * UnlockMedalMetrics.raysReach * 2)
                        .blur(radius: size * UnlockMedalMetrics.raysBlur)
                        .mask(RadialGradient(stops: [
                            .init(color: .clear, location: 0.3),
                            .init(color: .white, location: 0.45),
                            .init(color: .white.opacity(0.35), location: 0.72),
                            .init(color: .clear, location: 1),
                        ], center: .center, startRadius: 0, endRadius: size * UnlockMedalMetrics.raysReach))
                }
            }
            UnlockGlow(color: tier.glow, radius: size * UnlockMedalMetrics.glowRadius, strength: 0.5)
        }
        .allowsHitTesting(false)
        .opacity(isLanded ? 1 : 0)
        .scaleEffect(isLanded ? 1 : 0.6)
    }
}

/// The medal as a coin seen at a turn: its face foreshortened, the milled edge showing beside it,
/// the back when it has turned over, a band of light sliding across the metal as it turns.
/// Animatable, so a spring between two turns passes through every angle.
struct UnlockCoin: View, Animatable {
    var yaw: Double
    var pitch: Double
    let systemImage: String
    let tier: UnlockMedal.Tier
    let size: CGFloat

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(yaw, pitch) }
        set { yaw = newValue.first; pitch = newValue.second }
    }

    var body: some View {
        let view = UnlockCoinGeometry.look(yaw: yaw, pitch: pitch)
        let thickness = size * UnlockMedalMetrics.thickness
        let metal = tier.metal
        let layers = UnlockMedalMetrics.edgeLayers
        ZStack {
            // The edge: discs of the rim's darker metal stacked back from the face.
            ForEach(0..<layers, id: \.self) { index in
                let depth = CGFloat(layers - index) / CGFloat(layers)
                Circle()
                    .fill(index % 2 == 0 ? metal[2] : metal[1].mix(with: metal[2], by: 0.5))
                    .frame(width: size, height: size)
                    .scaleEffect(x: view.scaleX, y: view.scaleY)
                    .offset(x: -view.edgeX * thickness * depth, y: -view.edgeY * thickness * depth)
            }
            Group {
                if view.showsBack {
                    UnlockMedalFace(systemImage: nil, tier: tier, size: size, sheen: view.sheen)
                } else {
                    UnlockMedalFace(systemImage: systemImage, tier: tier, size: size, sheen: view.sheen)
                }
            }
            .scaleEffect(x: view.scaleX, y: view.scaleY)
        }
        .frame(width: size, height: size)
        .shadow(color: metal[2].opacity(0.45), radius: size * 0.08, y: size * 0.05)
    }
}

/// One face of the medal: the rim, the face a step in, the symbol struck in (or, on the back,
/// rings turned into the metal), and the light across it.
struct UnlockMedalFace: View {
    let systemImage: String?
    let tier: UnlockMedal.Tier
    let size: CGFloat
    /// Where the light's band crosses the face, -1…1 from the leading edge to the trailing.
    let sheen: Double

    var body: some View {
        let metal = tier.metal
        ZStack {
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
            if let systemImage {
                // The symbol, struck in: dark metal with a light edge under it.
                Icon(source: .sfSymbol(systemImage),
                     style: .glyph(size * UnlockMedalMetrics.symbolScale, tint: .monochrome(metal[2])))
                    .shadow(color: metal[0].opacity(0.9), radius: 0, x: 0, y: 1.5)
                    .shadow(color: .black.opacity(0.25), radius: 0, x: 0, y: -1)
            } else {
                // The back: rings turned into the metal.
                ForEach(1..<4, id: \.self) { ring in
                    Circle()
                        .strokeBorder(metal[2].opacity(0.35), lineWidth: 1)
                        .padding(size * (UnlockMedalMetrics.rimWidth + 0.08 * CGFloat(ring)))
                }
            }
            sheenBand
        }
        .frame(width: size, height: size)
    }

    /// Light off polished metal: a soft wide band and a narrow bright core, slanting across the
    /// face, in the metal's own lightest tone.
    private var sheenBand: some View {
        let centre = 0.5 + sheen * 0.45
        let soft = UnlockMedalMetrics.sheenSoft
        let core = UnlockMedalMetrics.sheenCore
        let tone = tier.metal[0]
        return Circle()
            .fill(LinearGradient(stops: [
                .init(color: tone.opacity(0), location: max(0, centre - soft)),
                .init(color: tone.opacity(0.35), location: max(0, centre - core)),
                .init(color: .white.opacity(tier.sheenStrength), location: centre),
                .init(color: tone.opacity(0.35), location: min(1, centre + core)),
                .init(color: tone.opacity(0), location: min(1, centre + soft)),
            ], startPoint: .topLeading, endPoint: .bottomTrailing))
            .blendMode(.screen)
            .allowsHitTesting(false)
    }
}

/// How the coin looks at a turn; pure, so the tests can check it.
enum UnlockCoinGeometry {
    struct Look: Equatable {
        /// The face's width and height against a coin seen straight on.
        var scaleX: CGFloat
        var scaleY: CGFloat
        /// Which way and how much the edge shows, -1…1 on each axis.
        var edgeX: CGFloat
        var edgeY: CGFloat
        var showsBack: Bool
        /// Where the light crosses the face, -1…1.
        var sheen: Double
    }

    static func look(yaw: Double, pitch: Double) -> Look {
        let y = yaw * .pi / 180
        let p = pitch * .pi / 180
        let minimum = UnlockMedalMetrics.minimumScale
        return Look(
            scaleX: max(CGFloat(abs(cos(y))), minimum),
            scaleY: max(CGFloat(abs(cos(p))), minimum),
            edgeX: CGFloat(sin(y)),
            edgeY: CGFloat(sin(p)),
            showsBack: cos(y) * cos(p) < 0,
            sheen: UnlockMedalMetrics.restingSheen + sin(y) * 0.8 - sin(p) * 0.5
        )
    }

    /// The nearest whole turn to `yaw`, where the medal shows its face.
    static func restingYaw(after yaw: Double) -> Double {
        (yaw / 360).rounded() * 360
    }
}

/// A glow of `color` that fades from the middle to nothing at `radius` along a smooth curve, so
/// it shows no edge; it may reach past its view's box. The light behind `UnlockMedal` and
/// `TrophyCup`.
struct UnlockGlow: View {
    let color: Color
    let radius: CGFloat
    /// The opacity at the middle.
    let strength: Double

    var body: some View {
        Circle()
            .fill(RadialGradient(stops: [
                .init(color: color.opacity(strength), location: 0),
                .init(color: color.opacity(strength * 0.62), location: 0.25),
                .init(color: color.opacity(strength * 0.3), location: 0.5),
                .init(color: color.opacity(strength * 0.1), location: 0.75),
                .init(color: color.opacity(0), location: 1),
            ], center: .center, startRadius: 0, endRadius: radius))
            .frame(width: radius * 2, height: radius * 2)
            .allowsHitTesting(false)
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
    /// The coin's thickness against its diameter, and the discs its edge is drawn with.
    static let thickness: CGFloat = 0.09
    static let edgeLayers = 8
    /// Edge on, the face keeps this much width, so it never vanishes into a line.
    static let minimumScale: CGFloat = 0.04
    /// The light's band: where it rests, its soft width and its bright core, along the diagonal.
    static let restingSheen: Double = -0.35
    static let sheenSoft: Double = 0.32
    static let sheenCore: Double = 0.08
    /// A drag of one point turns the medal this many degrees.
    static let degreesPerPoint: Double = 0.9
    static let dragSlop: CGFloat = 8
    /// Three taps within this many seconds toss it.
    static let tossTaps = 3
    static let tossWindow: Double = 0.7
    /// A toss: up for this long and down as long, this high against the medal, this many turns.
    static let tossRise: Double = 0.36
    static let tossHeight: CGFloat = 0.9
    static let tossTurns: Double = 3
    /// The spin in: a turn and a half round its upright axis from 30 % of its size.
    static let spinDegrees: Double = 540
    static let startScale: CGFloat = 0.3
    static let spinResponse: Double = 0.9
    static let spinDamping: Double = 0.72
    /// After the screen behind has dimmed.
    static let spinDelay: Double = 0.15
    static let raysDegreesPerSecond: Double = 8
    /// Each ray's share of its slice of the circle.
    static let rayShare: Double = 0.3
    /// How far the rays reach from the middle against the medal's diameter, how soft they are
    /// and how strong; how far the halo reaches.
    static let raysReach: CGFloat = 1.15
    static let raysBlur: CGFloat = 0.035
    static let rayOpacity: Double = 0.28
    static let glowRadius: CGFloat = 1.05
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
