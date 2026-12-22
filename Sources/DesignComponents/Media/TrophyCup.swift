//
//  TrophyCup.swift
//  DesignKit
//
//  A trophy cup as a 3D object (the owner's ask for Platina, 2026-12-16; a real 3D object,
//  `TrophyModel`, and 3D only since 2026-12-20): a metal cup on a stem and a dark plinth, two
//  handles, flutes down the bowl, a symbol struck on its front and a plaque on the plinth. A
//  sideways drag turns it and it settles facing you; a tap spins it round once. The same tiers
//  as `UnlockMedal`.
//
//  Live (`isLive`, the hero of an unlock or a trophy's screen) it spins in, glows, leans with the
//  phone and takes a finger; still (`isLive: false`, a shelf of many) it is a picture rendered
//  once from the same object. Under
//  Reduce Motion it is simply there and a tap does not spin it; a drag still turns it.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A metal trophy cup you can turn with a finger: handles, flutes and a struck symbol turn while
/// the light stays on the metal.
///
/// ```swift
/// MomentOverlay(title: "Platinum", message: "Every trophy of Astro Bot.",
///               celebrates: true, dismissTitle: "Close") {
///     TrophyCup(systemImage: "star.fill", tier: .platinum)
/// }
/// ```
public struct TrophyCup: View {
    let systemImage: String?
    let tier: UnlockMedal.Tier
    let size: CGFloat
    let animatesOnAppear: Bool
    let isLive: Bool
    let isInteractive: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @State private var landed = false
    /// The turn round the upright axis, in degrees.
    @State private var yaw: Double = 0
    @State private var dragStartYaw: Double?
    @State private var spins = 0
    /// Whether this cup holds the phone's tilt reading on.
    @State private var tilting = false

    /// - Parameters:
    ///   - systemImage: the symbol struck on the bowl's front (through `Icon`, so Phosphor when
    ///     the app turns it on); `nil`: a plain bowl.
    ///   - tier: the metal.
    ///   - size: the cup's height; it is `TrophyCupMetrics.widthRatio` of that wide.
    ///   - animatesOnAppear: spins in on its first appearance; `false` shows it standing.
    ///   - isLive: a live 3D cup with the glow behind it that leans with the phone (one hero at
    ///     a time); `false` is a picture of it, still, for a shelf of many
    ///     (`TrophyShelf(style: .cup)`).
    ///   - isInteractive: a live cup turns under a sideways drag and spins round on a tap.
    public init(
        systemImage: String? = nil,
        tier: UnlockMedal.Tier,
        size: CGFloat = TrophyCupMetrics.size,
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

    @available(*, deprecated, message: "TrophyCup is 3D only: drop rendering:.")
    public init(
        systemImage: String? = nil,
        tier: UnlockMedal.Tier,
        size: CGFloat = TrophyCupMetrics.size,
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
                glow
            }
            cup
                .scaleEffect(isLanded ? 1 : TrophyCupMetrics.startScale, anchor: .bottom)
                .opacity(isLanded ? 1 : 0)
        }
        .frame(width: size * (isLive ? TrophyCupMetrics.glowScale : TrophyCupMetrics.widthRatio),
               height: size * (isLive ? TrophyCupMetrics.glowScale : 1))
        .contentShape(Rectangle())
        .simultaneousGesture(turn, including: isInteractive ? .all : .none)
        .simultaneousGesture(TapGesture().onEnded { spin() }, including: isInteractive ? .all : .none)
        .hapticCue(.celebrate, trigger: landed) { _, new in new }
        .hapticCue(.tap, trigger: spins)
        .onAppear {
            // The turn it spins in from; the spin starts once the 3D scene is built
            // (`land()`), so building it never stalls the spin.
            guard !landed, allowsMotion, animatesOnAppear else { return }
            yaw = TrophyCupMetrics.spinDegrees
        }
        .accessibilityHidden(true)
    }

    /// The cup at its turn on its shadow: live, a 3D object that leans with the phone once it
    /// has landed (the tilt sensor turns it, so SwiftUI does nothing while it leans);
    /// still, its picture.
    /// Platinum is a glowing orb held by blades; the other tiers the fluted cup.
    private var kind: TrophyModel.Kind { tier == .platinum ? .orb : .cup }

    @ViewBuilder private var cup: some View {
        if isLive {
            let follows = allowsMotion && isLanded
            TrophyModel(kind: kind, yaw: yaw, pitch: 0, tilt: follows ? TrophyCupMetrics.tiltDegrees : 0,
                        systemImage: systemImage, tier: tier, size: size, onReady: land)
                .background { TrophyCupFloorShadow(size: size) }
                .onChange(of: follows, initial: true) { _, on in follow(on) }
                .onDisappear { follow(false) }
        } else {
            TrophyStill(kind: kind, systemImage: systemImage, tier: tier, size: size)
                .background { TrophyCupFloorShadow(size: size) }
        }
    }

    /// Spins in and lands, once the 3D scene is ready.
    private func land() {
        guard !landed, allowsMotion, animatesOnAppear else { return }
        withAnimation(.spring(response: TrophyCupMetrics.spinResponse, dampingFraction: TrophyCupMetrics.spinDamping)
            .delay(TrophyCupMetrics.spinDelay)) {
            landed = true
            yaw = 0
        }
    }

    private func follow(_ on: Bool) {
        guard on != tilting else { return }
        tilting = on
        if on { CreatureTilt.shared.start() } else { CreatureTilt.shared.stop() }
    }

    /// A soft glow of the tier's metal behind the cup (platinum: the orb's blue, stronger), wider
    /// than the cup's box and fading out with no edge (`UnlockGlow`).
    private var glow: some View {
        UnlockGlow(color: tier == .platinum ? TrophyCupMetrics.orbGlow : tier.metal[1],
                   radius: size * TrophyCupMetrics.glowRadius, strength: tier == .platinum ? 0.55 : 0.4)
            .offset(y: -size * 0.06)
            .opacity(isLanded ? 1 : 0)
            .scaleEffect(isLanded ? 1 : 0.6)
    }

    // MARK: - Touch

    /// A sideways drag turns the cup; let go, it spins on with the finger's speed and settles
    /// facing you.
    private var turn: some Gesture {
        DragGesture(minimumDistance: TrophyCupMetrics.dragSlop)
            .onChanged { value in
                // A mostly vertical drag is the page scrolling, not a turn.
                guard dragStartYaw != nil || abs(value.translation.width) > abs(value.translation.height) else { return }
                let start = dragStartYaw ?? yaw
                if dragStartYaw == nil { dragStartYaw = yaw }
                yaw = start + Double(value.translation.width) * TrophyCupMetrics.degreesPerPoint
            }
            .onEnded { value in
                guard dragStartYaw != nil else { return }
                dragStartYaw = nil
                let thrown = Double(value.predictedEndTranslation.width - value.translation.width)
                    * TrophyCupMetrics.degreesPerPoint
                let target = TrophyCupGeometry.restingYaw(after: yaw + (allowsMotion ? thrown : 0))
                withAnimation(allowsMotion ? .spring(response: 1.0, dampingFraction: 0.82) : nil) {
                    yaw = target
                }
            }
    }

    /// A tap spins the cup round once, the way it was last turned.
    private func spin() {
        guard allowsMotion else { return }
        spins += 1
        let target = TrophyCupGeometry.restingYaw(after: yaw) + 360
        withAnimation(.spring(response: 0.8, dampingFraction: 0.78)) { yaw = target }
    }
}

/// The soft shadow the cup stands on, under its plinth.
struct TrophyCupFloorShadow: View {
    let size: CGFloat

    var body: some View {
        let k = TrophyCupGeometry.ellipseRatio
        let plinth = CGFloat(TrophyCupGeometry.radius(at: TrophyCupGeometry.bottom - 0.01)) * size
        Ellipse()
            .fill(.black.opacity(0.22))
            .frame(width: plinth * 2.3, height: plinth * k * 2.2)
            .position(x: size * TrophyCupMetrics.widthRatio / 2,
                      y: CGFloat(TrophyCupGeometry.bottom) * size + plinth * k * 0.2)
            .frame(width: size * TrophyCupMetrics.widthRatio, height: size)
    }
}

/// The cup's shape, in fractions of its height; pure, so the tests can check it.
enum TrophyCupGeometry {
    /// How flat a level circle looks: the cup is seen a little from above.
    static let ellipseRatio: CGFloat = 0.16
    static let rimTop: Double = 0.07
    static let plinthTop: Double = 0.79
    static let bottom: Double = 0.955

    /// The cup's radius at height `y` (0 the top of the picture, 1 its foot), as a fraction of
    /// its height; 0 above the rim and below the plinth.
    static func radius(at y: Double) -> Double {
        switch y {
        case ..<rimTop: return 0
        case ..<0.16: return 0.31 - (y - rimTop) / (0.16 - rimTop) * 0.015
        case ..<0.50:
            let t = (y - 0.16) / 0.345
            return max(0.045, 0.295 * (1 - t * t).squareRoot())
        case ..<0.56: return 0.045 + 0.028 * sin(.pi * (y - 0.50) / 0.06)
        case ..<0.70:
            let t = (y - 0.56) / 0.14
            return 0.04 + 0.085 * t * t * t
        case ..<0.75: return 0.16
        case ..<plinthTop: return 0.13
        case ..<0.83: return 0.21
        case ...bottom: return 0.235
        default: return 0
        }
    }

    /// Where a point on a circle of the cup lands on the screen: `x` from the axis and `y` down,
    /// in fractions of the height, and how much it faces you (1 straight on, below 0 behind).
    static func project(radius: Double, y: Double, angle: Double) -> (x: Double, y: Double, depth: Double) {
        let a = angle * .pi / 180
        return (radius * sin(a), y + radius * Double(ellipseRatio) * cos(a), cos(a))
    }

    struct Handle {
        var points: [CGPoint]
        /// Below 0 the handle is behind the bowl.
        var depth: Double
    }

    /// A handle at `angle` round the cup: a loop from under the rim out and down to the bowl.
    static func handle(angle: Double) -> Handle {
        let points = handleCurve(steps: 24).map { point -> CGPoint in
            let p = project(radius: point.rho, y: point.y, angle: angle)
            return CGPoint(x: p.x, y: p.y)
        }
        return Handle(points: points, depth: cos(angle * .pi / 180))
    }

    /// A handle's centre line in its own plane: its distance from the axis and its height, from
    /// under the rim out and down to the bowl. The silhouette and the 3D model share it.
    static func handleCurve(steps: Int) -> [(rho: Double, y: Double)] {
        let p0 = (0.285, 0.18), p1 = (0.50, 0.13), p2 = (0.47, 0.42), p3 = (0.17, 0.44)
        return (0...steps).map { step in
            let t = Double(step) / Double(steps)
            let u = 1 - t
            let rho = u * u * u * p0.0 + 3 * u * u * t * p1.0 + 3 * u * t * t * p2.0 + t * t * t * p3.0
            let y = u * u * u * p0.1 + 3 * u * u * t * p1.1 + 3 * u * t * t * p2.1 + t * t * t * p3.1
            return (rho, y)
        }
    }

    /// The nearest whole turn to `yaw`, where the cup faces you.
    static func restingYaw(after yaw: Double) -> Double {
        (yaw / 360).rounded() * 360
    }
}

/// A cup's outline: the bowl, the stem and the plinth, both handles; a locked trophy or a
/// skeleton.
public struct TrophyCupSilhouette: Shape {
    public init() {}

    public func path(in rect: CGRect) -> Path {
        let s = rect.height
        let cx = rect.midX
        let k = TrophyCupGeometry.ellipseRatio
        func point(_ x: Double, _ y: Double) -> CGPoint {
            CGPoint(x: cx + CGFloat(x) * s, y: rect.minY + CGFloat(y) * s)
        }
        let ys = Array(stride(from: TrophyCupGeometry.rimTop, through: TrophyCupGeometry.bottom, by: 0.005))
        var outline = Path()
        // Down the left side, round the front of the plinth's foot, up the right side.
        outline.move(to: point(-TrophyCupGeometry.radius(at: ys[0]), ys[0]))
        for y in ys { outline.addLine(to: point(-TrophyCupGeometry.radius(at: y), y)) }
        let foot = TrophyCupGeometry.radius(at: TrophyCupGeometry.bottom)
        for step in 0...16 {
            let a = Double.pi * Double(step) / 16
            outline.addLine(to: point(-foot * cos(a), TrophyCupGeometry.bottom + foot * Double(k) * sin(a)))
        }
        for y in ys.reversed() { outline.addLine(to: point(TrophyCupGeometry.radius(at: y), y)) }
        outline.closeSubpath()
        let lip = CGFloat(TrophyCupGeometry.radius(at: TrophyCupGeometry.rimTop)) * s
        let rimY = rect.minY + CGFloat(TrophyCupGeometry.rimTop) * s
        outline = outline.union(Path(ellipseIn: CGRect(x: cx - lip, y: rimY - lip * k, width: lip * 2, height: lip * k * 2)))
        for angle in [90.0, -90.0] {
            var handle = Path()
            for (i, p) in TrophyCupGeometry.handle(angle: angle).points.enumerated() {
                let at = point(Double(p.x), Double(p.y))
                if i == 0 { handle.move(to: at) } else { handle.addLine(to: at) }
            }
            outline = outline.union(handle.strokedPath(StrokeStyle(lineWidth: TrophyCupMetrics.handleWidth * s,
                                                                   lineCap: .round, lineJoin: .round)))
        }
        return outline
    }
}

public enum TrophyCupMetrics {
    /// The cup's height in a moment's hero slot.
    public static let size: CGFloat = 170
    /// Its width against its height, handles included.
    public static let widthRatio: CGFloat = 1.0
    static let glowScale: CGFloat = 1.5
    /// How far the glow reaches from the cup's middle, against its height.
    static let glowRadius: CGFloat = 1.1
    static let startScale: CGFloat = 0.3
    static let symbolScale: CGFloat = 0.2
    /// The symbol's size on the platinum cup's orb, against the cup's height.
    static let orbSymbolScale: CGFloat = 0.26
    /// The platinum cup's glow: the orb's light.
    static let orbGlow = Color(red: 0.35, green: 0.7, blue: 1.0)
    static let symbolY: Double = 0.27
    static let innerRatio: CGFloat = 0.9
    static let flutes = 14
    static let fluteTop: Double = 0.19
    static let fluteBottom: Double = 0.47
    static let handleWidth: CGFloat = 0.04
    static let plaqueY: Double = 0.9
    static let plaqueWidth: CGFloat = 0.2
    static let plaqueHeight: CGFloat = 0.07
    /// The plinth's dark lacquer: light, middle, shadow.
    static let plinth: [Color] = [Color(red: 0.36, green: 0.34, blue: 0.38), Color(red: 0.19, green: 0.18, blue: 0.21),
                                  Color(red: 0.08, green: 0.08, blue: 0.10)]
    static let tiltDegrees: Double = 25
    static let degreesPerPoint: Double = 0.9
    static let dragSlop: CGFloat = 8
    /// The spin in: two turns from 30 % of its size.
    static let spinDegrees: Double = 720
    static let spinResponse: Double = 1.1
    static let spinDamping: Double = 0.8
    static let spinDelay: Double = 0.15
}

// MARK: - Skeleton

/// Placeholder of a `TrophyCup`: its grey outline.
public struct TrophyCupSkeleton: View {
    let size: CGFloat

    public init(size: CGFloat = TrophyCupMetrics.size) {
        self.size = size
    }

    public var body: some View {
        TrophyCupSilhouette()
            .fill(Skeleton.fill)
            .frame(width: size * TrophyCupMetrics.widthRatio, height: size)
            .shimmer()
            .skeletonLoadingLabel()
    }
}
