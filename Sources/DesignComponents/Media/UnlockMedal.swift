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
//  The coin is a real 3D object (`TrophyModel`, RealityKit; 3D only since the owner's choice of
//  2026-12-20): live it is one `RealityView` that leans with the phone inside RealityKit; still
//  (`isLive: false`, a shelf) it is a picture rendered once from the same object.
//
//  Under Reduce Motion or `.designKitMotion(false)` the medal is simply there: no spin, no rays
//  turning, no tilt; the beat stays.
//

import SwiftUI
import UIKit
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

    }

    let systemImage: String
    let tier: Tier
    let size: CGFloat
    let animatesOnAppear: Bool
    let isLive: Bool
    let isInteractive: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @State private var landed = false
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
    ///   - isLive: a live 3D medal with the light around it that leans with the phone (one hero
    ///     at a time); `false` is a picture of it, still, in its own box, for a shelf of many
    ///     (`TrophyShelf`).
    ///   - isInteractive: a live medal turns under a finger's sideways drag and, tapped quickly
    ///     three times, is tossed like a coin.
    public init(
        systemImage: String,
        tier: Tier,
        size: CGFloat = UnlockMedalMetrics.size,
        animatesOnAppear: Bool = true,
        isLive: Bool = true,
        isInteractive: Bool = true
    ) {
        self.systemImage = systemImage
        self.tier = tier
        self.size = size
        self.animatesOnAppear = animatesOnAppear && isLive
        self.isLive = isLive
        self.isInteractive = isInteractive && isLive
    }

    @available(*, deprecated, message: "UnlockMedal is 3D only: drop rendering:.")
    public init(
        systemImage: String,
        tier: Tier,
        size: CGFloat = UnlockMedalMetrics.size,
        animatesOnAppear: Bool = true,
        isLive: Bool = true,
        isInteractive: Bool = true,
        rendering: TrophyRendering
    ) {
        self.init(systemImage: systemImage, tier: tier, size: size, animatesOnAppear: animatesOnAppear,
                  isLive: isLive, isInteractive: isInteractive)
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
            // The turn it spins in from; the spin starts once the 3D scene is built
            // (`land()`), so building it never stalls the spin.
            guard !landed, allowsMotion, animatesOnAppear else { return }
            yaw = UnlockMedalMetrics.spinDegrees
        }
        .accessibilityHidden(true)
    }

    /// The coin at its turn: live, a 3D object that leans with the phone once it has landed
    /// (the tilt sensor turns its entity, so SwiftUI does nothing while it leans); still, its
    /// picture.
    @ViewBuilder private var coin: some View {
        if isLive {
            let follows = allowsMotion && isLanded
            TrophyModel(kind: .coin, yaw: yaw, pitch: pitch, tilt: follows ? UnlockMedalMetrics.tiltDegrees : 0,
                        systemImage: systemImage, tier: tier, size: size, onReady: land)
                .onChange(of: follows, initial: true) { _, on in follow(on) }
                .onDisappear { follow(false) }
        } else {
            TrophyStill(kind: .coin, systemImage: systemImage, tier: tier, size: size)
        }
    }

    /// Spins in and lands, once the 3D scene is ready.
    private func land() {
        guard !landed, allowsMotion, animatesOnAppear else { return }
        withAnimation(.spring(response: UnlockMedalMetrics.spinResponse, dampingFraction: UnlockMedalMetrics.spinDamping)
            .delay(UnlockMedalMetrics.spinDelay)) {
            landed = true
            yaw = 0
        }
    }

    private func follow(_ on: Bool) {
        guard on != tilting else { return }
        tilting = on
        if on { CreatureTilt.shared.start() } else { CreatureTilt.shared.stop() }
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
    /// past the medal's box and fade out with no edge. The beams are Core Animation gradients
    /// turned by Core Animation: the app does no work while they turn, even while a page scrolls.
    private var light: some View {
        ZStack {
            if tier.rays > 0 {
                UnlockRayField(count: tier.rays, color: tier.glow, opacity: UnlockMedalMetrics.rayOpacity,
                               turns: allowsMotion)
                    .frame(width: size * UnlockMedalMetrics.raysReach * 2, height: size * UnlockMedalMetrics.raysReach * 2)
            }
            UnlockGlow(color: tier.glow, radius: size * UnlockMedalMetrics.glowRadius, strength: 0.5)
        }
        .allowsHitTesting(false)
        .opacity(isLanded ? 1 : 0)
        .scaleEffect(isLanded ? 1 : 0.6)
    }
}

/// When a drag lets go, where the medal comes to rest; pure, so the tests can check it.
enum UnlockCoinGeometry {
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

/// Soft beams from the centre, evenly round the circle, reaching to the view's edge: a conic
/// gradient with a soft peak in each slice under a radial fade, both Core Animation layers, turned
/// by a Core Animation rotation that runs in the render server.
struct UnlockRayField: UIViewRepresentable {
    let count: Int
    let color: Color
    /// The beams' opacity at their brightest.
    let opacity: Double
    let turns: Bool

    func makeUIView(context: Context) -> UnlockRaysView {
        UnlockRaysView()
    }

    func updateUIView(_ view: UnlockRaysView, context: Context) {
        view.configure(stops: Self.stops(count: count), color: UIColor(color), opacity: opacity, turns: turns)
    }

    /// Clear between the beams, rising softly to each beam's middle and falling again: where
    /// round the circle (0…1) and how bright (0…1).
    static func stops(count: Int) -> [(location: Double, level: Double)] {
        let count = max(count, 1)
        let slice = 1 / Double(count)
        let half = UnlockMedalMetrics.rayShare / 2
        let profile: [(at: Double, level: Double)] = [
            (0, 0), (0.5 - half, 0), (0.5 - half * 0.45, 0.5), (0.5, 1), (0.5 + half * 0.45, 0.5), (0.5 + half, 0),
        ]
        var stops: [(location: Double, level: Double)] = []
        for index in 0..<count {
            for point in profile {
                stops.append(((Double(index) + point.at) * slice, point.level))
            }
        }
        stops.append((1, 0))
        return stops
    }
}

final class UnlockRaysView: UIView {
    private let rays = CAGradientLayer()
    private let fade = CAGradientLayer()
    private static let spin = "unlockRays.spin"

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        rays.type = .conic
        rays.startPoint = CGPoint(x: 0.5, y: 0.5)
        rays.endPoint = CGPoint(x: 0.5, y: 0)
        fade.type = .radial
        fade.startPoint = CGPoint(x: 0.5, y: 0.5)
        fade.endPoint = CGPoint(x: 1, y: 1)
        fade.colors = ([0, 0, 1, 0.35, 0] as [CGFloat]).map { UIColor.white.withAlphaComponent($0).cgColor }
        fade.locations = [0, 0.3, 0.45, 0.72, 1]
        rays.mask = fade
        layer.addSublayer(rays)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        rays.bounds = bounds
        rays.position = CGPoint(x: bounds.midX, y: bounds.midY)
        fade.frame = bounds
        CATransaction.commit()
    }

    func configure(stops: [(location: Double, level: Double)], color: UIColor, opacity: Double, turns: Bool) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        rays.colors = stops.map { color.withAlphaComponent(opacity * $0.level).cgColor }
        rays.locations = stops.map { NSNumber(value: $0.location) }
        CATransaction.commit()
        if turns, rays.animation(forKey: Self.spin) == nil {
            let spin = CABasicAnimation(keyPath: "transform.rotation.z")
            spin.fromValue = 0
            spin.toValue = 2 * Double.pi
            spin.duration = 360 / UnlockMedalMetrics.raysDegreesPerSecond
            spin.repeatCount = .infinity
            spin.isRemovedOnCompletion = false
            rays.add(spin, forKey: Self.spin)
        } else if !turns {
            rays.removeAnimation(forKey: Self.spin)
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
    /// The coin's thickness against its diameter.
    static let thickness: CGFloat = 0.09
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
    static let rayShare: Double = 0.36
    /// How far the rays reach from the middle against the medal's diameter and how strong; how
    /// far the halo reaches.
    static let raysReach: CGFloat = 1.15
    static let rayOpacity: Double = 0.3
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
