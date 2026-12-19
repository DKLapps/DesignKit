//
//  TrophyCup.swift
//  DesignKit
//
//  A trophy cup as a 3D object (the owner's ask for Platina, 2026-12-16): a metal cup on a stem
//  and a dark plinth, two handles, flutes down the bowl, a symbol struck on its front and a
//  plaque on the plinth. It is a body of revolution drawn as a stack of shaded discs, so the
//  light on the metal stays where the light is while the cup turns; the handles, the flutes, the
//  symbol and the plaque turn with it. A sideways drag turns it and it settles facing you; a tap
//  spins it round once. The same tiers as `UnlockMedal`.
//
//  Live (`isLive`, the hero of an unlock or a trophy's screen) it spins in, glows, leans with the
//  phone and takes a finger; still (`isLive: false`, a shelf of many) it is a picture. Under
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
    let rendering: TrophyRendering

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
    ///   - isLive: the glow behind it and the lean with the phone; `false` draws the cup alone,
    ///     still, for a shelf of many (`TrophyShelf(style: .cup)`).
    ///   - isInteractive: a live cup turns under a sideways drag and spins round on a tap.
    ///   - rendering: `.drawn` (the default) draws the cup in 2D; `.model` makes it a real 3D
    ///     object (RealityKit), for one hero at a time.
    public init(
        systemImage: String? = nil,
        tier: UnlockMedal.Tier,
        size: CGFloat = TrophyCupMetrics.size,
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
            guard !landed, allowsMotion, animatesOnAppear else { return }
            yaw = TrophyCupMetrics.spinDegrees
            withAnimation(.spring(response: TrophyCupMetrics.spinResponse, dampingFraction: TrophyCupMetrics.spinDamping)
                .delay(TrophyCupMetrics.spinDelay)) {
                landed = true
                yaw = 0
            }
        }
        .accessibilityHidden(true)
    }

    /// The cup at its turn, leaning with the phone once it has landed. One view throughout: the
    /// timeline only pauses, so the cup is never put up anew when it lands (a 3D cup would
    /// build again, and both showed for a moment).
    private var cup: some View {
        let follows = isLive && allowsMotion && isLanded
        return TimelineView(.animation(paused: !follows)) { _ in
            let gaze = follows ? (CreatureTilt.shared.gaze ?? (x: 0, y: 0)) : (x: 0, y: 0)
            cupBody(yaw: yaw + gaze.x * TrophyCupMetrics.tiltDegrees, light: gaze.x * 0.25)
        }
        .onChange(of: follows, initial: true) { _, on in follow(on) }
        .onDisappear { follow(false) }
    }

    private func follow(_ on: Bool) {
        guard on != tilting else { return }
        tilting = on
        if on { CreatureTilt.shared.start() } else { CreatureTilt.shared.stop() }
    }

    /// The cup drawn or as a 3D object; the 3D cup on the same shadow as the drawn one.
    @ViewBuilder private func cupBody(yaw: Double, light: Double) -> some View {
        switch rendering {
        case .drawn:
            TrophyCupBody(yaw: yaw, light: light, systemImage: systemImage, tier: tier, size: size)
        case .model:
            TrophyModel(kind: .cup, yaw: yaw, pitch: 0, systemImage: systemImage, tier: tier, size: size)
                .background { TrophyCupFloorShadow(size: size) }
        }
    }

    /// A soft glow of the tier's metal behind the cup, wider than the cup's box and fading out
    /// with no edge (`UnlockGlow`).
    private var glow: some View {
        UnlockGlow(color: tier.metal[1], radius: size * TrophyCupMetrics.glowRadius, strength: 0.4)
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

/// The cup drawn at a turn. Animatable, so a spring between two turns passes every angle.
struct TrophyCupBody: View, Animatable {
    var yaw: Double
    /// Where the light falls across the metal, -1…1 against its resting place (the phone's tilt).
    var light: Double
    let systemImage: String?
    let tier: UnlockMedal.Tier
    let size: CGFloat

    var animatableData: Double {
        get { yaw }
        set { yaw = newValue }
    }

    private enum Symbol: Hashable { case dark, light }

    var body: some View {
        Canvas { context, canvas in
            draw(in: &context, canvas: canvas)
        } symbols: {
            if let systemImage {
                Icon(source: .sfSymbol(systemImage),
                     style: .glyph(size * TrophyCupMetrics.symbolScale, tint: .monochrome(tier.metal[2])))
                    .tag(Symbol.dark)
                Icon(source: .sfSymbol(systemImage),
                     style: .glyph(size * TrophyCupMetrics.symbolScale, tint: .monochrome(tier.metal[0])))
                    .tag(Symbol.light)
            }
        }
        .frame(width: size * TrophyCupMetrics.widthRatio, height: size)
    }

    private func draw(in context: inout GraphicsContext, canvas: CGSize) {
        let s = size
        let cx = canvas.width / 2
        let k = TrophyCupGeometry.ellipseRatio
        let metal = tier.metal
        let cupShade = Self.shading(metal, strength: tier.sheenStrength, light: light)
        let baseShade = Self.shading(TrophyCupMetrics.plinth, strength: 0.28, light: light)
        let handles = [yaw + 90, yaw - 90].map { TrophyCupGeometry.handle(angle: $0) }

        // The floor shadow.
        let floorY = CGFloat(TrophyCupGeometry.bottom) * s
        let plinthR = CGFloat(TrophyCupGeometry.radius(at: TrophyCupGeometry.bottom - 0.01)) * s
        context.fill(Path(ellipseIn: CGRect(x: cx - plinthR * 1.15, y: floorY - plinthR * k * 0.9,
                                            width: plinthR * 2.3, height: plinthR * k * 2.2)),
                     with: .color(.black.opacity(0.22)))

        // Handles behind the bowl.
        for handle in handles where handle.depth < 0 {
            strokeHandle(handle, in: &context, cx: cx, metal: metal, behind: true)
        }

        // The body: discs from the bottom up, each shaded across; a step's top face lighter.
        let step = Double(0.75 / s)
        var y = TrophyCupGeometry.bottom
        while y >= TrophyCupGeometry.rimTop {
            let r = CGFloat(TrophyCupGeometry.radius(at: y))
            if r > 0 {
                let isBase = y >= TrophyCupGeometry.plinthTop
                let isTopFace = CGFloat(TrophyCupGeometry.radius(at: y - step)) < r - 0.006
                let centreY = CGFloat(y) * s
                let rect = CGRect(x: cx - r * s, y: centreY - r * k * s, width: r * 2 * s, height: r * k * 2 * s)
                let shade: Gradient
                if isTopFace {
                    shade = isBase ? Gradient(colors: [TrophyCupMetrics.plinth[0], TrophyCupMetrics.plinth[1]])
                                   : Gradient(colors: [metal[0], metal[1]])
                } else {
                    shade = isBase ? baseShade : cupShade
                }
                context.fill(Path(ellipseIn: rect),
                             with: .linearGradient(shade,
                                                   startPoint: CGPoint(x: rect.minX, y: rect.midY),
                                                   endPoint: CGPoint(x: rect.maxX, y: rect.midY)))
            }
            y -= step
        }

        // The rim and the inside of the bowl.
        let lip = CGFloat(TrophyCupGeometry.radius(at: TrophyCupGeometry.rimTop)) * s
        let rimY = CGFloat(TrophyCupGeometry.rimTop) * s
        context.fill(Path(ellipseIn: CGRect(x: cx - lip, y: rimY - lip * k, width: lip * 2, height: lip * k * 2)),
                     with: .linearGradient(Gradient(colors: [metal[0], metal[1]]),
                                           startPoint: CGPoint(x: cx - lip, y: rimY), endPoint: CGPoint(x: cx + lip, y: rimY)))
        let inner = lip * TrophyCupMetrics.innerRatio
        context.fill(Path(ellipseIn: CGRect(x: cx - inner, y: rimY - inner * k, width: inner * 2, height: inner * k * 2)),
                     with: .linearGradient(Gradient(colors: [metal[2], metal[2].mix(with: metal[1], by: 0.5), metal[1]]),
                                           startPoint: CGPoint(x: cx, y: rimY - inner * k),
                                           endPoint: CGPoint(x: cx, y: rimY + inner * k)))

        // Flutes down the bowl, turning with it.
        for index in 0..<TrophyCupMetrics.flutes {
            let angle = yaw + Double(index) * 360 / Double(TrophyCupMetrics.flutes)
            let facing = cos(angle * .pi / 180)
            guard facing > 0.05 else { continue }
            var path = Path()
            for (i, fy) in stride(from: TrophyCupMetrics.fluteTop, through: TrophyCupMetrics.fluteBottom, by: 0.01).enumerated() {
                let p = TrophyCupGeometry.project(radius: TrophyCupGeometry.radius(at: fy), y: fy, angle: angle)
                let point = CGPoint(x: cx + CGFloat(p.x) * s, y: CGFloat(p.y) * s)
                if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            context.stroke(path, with: .color(metal[2].opacity(0.35 * facing)), lineWidth: max(0.75, s * 0.006))
            context.stroke(path.offsetBy(dx: -max(0.75, s * 0.006), dy: 0),
                           with: .color(metal[0].opacity(0.45 * facing)), lineWidth: max(0.5, s * 0.004))
        }

        // The symbol struck on the front, foreshortened as it turns.
        let front = TrophyCupGeometry.project(radius: TrophyCupGeometry.radius(at: TrophyCupMetrics.symbolY),
                                              y: TrophyCupMetrics.symbolY, angle: yaw)
        if front.depth > 0.12,
           let dark = context.resolveSymbol(id: Symbol.dark),
           let lit = context.resolveSymbol(id: Symbol.light) {
            var face = context
            face.opacity = min(1, (front.depth - 0.12) * 4)
            face.translateBy(x: cx + CGFloat(front.x) * s, y: CGFloat(front.y) * s)
            face.scaleBy(x: CGFloat(front.depth), y: 1)
            face.draw(lit, at: CGPoint(x: 0, y: 1.2))
            face.draw(dark, at: .zero)
        }

        // The plaque on the plinth.
        let plaque = TrophyCupGeometry.project(radius: TrophyCupGeometry.radius(at: TrophyCupMetrics.plaqueY),
                                               y: TrophyCupMetrics.plaqueY, angle: yaw)
        if plaque.depth > 0.05 {
            let w = TrophyCupMetrics.plaqueWidth * s * CGFloat(plaque.depth)
            let h = TrophyCupMetrics.plaqueHeight * s
            let rect = CGRect(x: cx + CGFloat(plaque.x) * s - w / 2, y: CGFloat(plaque.y) * s - h / 2, width: w, height: h)
            context.fill(Path(roundedRect: rect, cornerRadius: h * 0.15),
                         with: .linearGradient(Gradient(colors: [metal[0], metal[1], metal[2]]),
                                               startPoint: CGPoint(x: rect.minX, y: rect.minY),
                                               endPoint: CGPoint(x: rect.maxX, y: rect.maxY)))
        }

        // Handles in front of the bowl.
        for handle in handles where handle.depth >= 0 {
            strokeHandle(handle, in: &context, cx: cx, metal: metal, behind: false)
        }
    }

    private func strokeHandle(_ handle: TrophyCupGeometry.Handle, in context: inout GraphicsContext,
                              cx: CGFloat, metal: [Color], behind: Bool) {
        let s = size
        var path = Path()
        for (i, point) in handle.points.enumerated() {
            let p = CGPoint(x: cx + point.x * s, y: point.y * s)
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        let width = TrophyCupMetrics.handleWidth * s
        let style = StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
        context.stroke(path, with: .color(metal[2]), style: style)
        context.stroke(path, with: .color(behind ? metal[2].mix(with: metal[1], by: 0.4) : metal[1]),
                       style: StrokeStyle(lineWidth: width * 0.7, lineCap: .round, lineJoin: .round))
        if !behind {
            context.stroke(path.offsetBy(dx: -width * 0.15, dy: -width * 0.1), with: .color(metal[0]),
                           style: StrokeStyle(lineWidth: width * 0.25, lineCap: .round, lineJoin: .round))
        }
    }

    /// Light across a turned metal surface: dark at the sides, bright where the light falls a
    /// little left of the middle, a narrow white glint in it.
    static func shading(_ metal: [Color], strength: Double, light: Double) -> Gradient {
        let centre = min(0.7, max(0.2, 0.36 + light * 0.2))
        return Gradient(stops: [
            .init(color: metal[2], location: 0),
            .init(color: metal[1], location: max(0, centre - 0.2)),
            .init(color: metal[0], location: centre - 0.05),
            .init(color: metal[0].mix(with: .white, by: strength), location: centre),
            .init(color: metal[0], location: centre + 0.06),
            .init(color: metal[1], location: centre + 0.3),
            .init(color: metal[2], location: 0.92),
            .init(color: metal[1].mix(with: metal[2], by: 0.5), location: 1),
        ])
    }
}

/// The soft shadow the cup stands on, where the drawn cup puts it.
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
    /// under the rim out and down to the bowl. The drawn cup and the 3D model share it.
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
