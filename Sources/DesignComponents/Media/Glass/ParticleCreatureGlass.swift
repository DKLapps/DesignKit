//
//  ParticleCreatureGlass.swift
//  DesignKit
//
//  `ParticleCreature` in a body of glass (9.18.0): what joins the character (ParticleCreatureEngine:
//  the moods, the gaze, the gestures, the words) to the body (CreatureGlassModel). The body is
//  drawn in Metal; over it, in one Canvas, its face, a hand, the lines of a connection and the
//  small things beside it (z's, hearts, sparkles, a question mark), each put where the body carries
//  it as it turns, leans and squashes; over that, in Metal again, what it wears.
//

import SwiftUI
import DesignTokens
import simd

/// Where the picture of a body stands in the creature's square.
struct CreatureGlassPlacement: Equatable {
    /// The picture's side: more than the square's, so what flies off has room.
    let side: CGFloat
    let center: CGPoint

    var origin: CGPoint { CGPoint(x: center.x - side / 2, y: center.y - side / 2) }

    /// The body takes the place of the sphere of particles: its outline is 1.2 of its radius.
    /// - Parameter aside: How far it stands aside for who is beside it, a share of its radius.
    init(geo: CreatureGeometry, style: ParticleCreature.Style, build: CreatureGlassKind.Build, aside: CGFloat = 0) {
        let radius = geo.radius * 1.2
        let whole = radius / CreatureGlassModel.radius(in: 1)
        let float = CGFloat(build.floating) * radius
        switch style {
        case .hero:
            side = whole
            center = CGPoint(x: geo.cx - aside * radius, y: geo.restY + float - whole * build.heroDrop)
        case .compact:
            side = whole / build.avatarRoom
            let shift = build.avatarDrop == 0 ? float / build.avatarRoom : -side * build.avatarDrop
            center = CGPoint(x: geo.cx, y: geo.restY + shift)
        }
    }
}

enum CreatureGlassMetrics {
    /// While something happens (a finger, a new mood, a gesture, a coin) it is drawn 60 times a
    /// second, for this long after; at rest 30, and 24 in Low Power Mode.
    static let livelyFor: Double = 1.6
    static let restInterval: Double = 1.0 / 30
    static let livelyInterval: Double = 1.0 / 60
    static let savingInterval: Double = 1.0 / 24
    /// A touch shorter than this is a tap; one that moves this far within `turnWithin` turns the
    /// body.
    static let tap: Double = 0.35
    static let turnFrom: Double = 7
    static let turnWithin: Double = 0.26

    /// How many particles: the body's own in a large hero, fewer in a smaller one.
    static func particles(side: CGFloat, style: ParticleCreature.Style, build: CreatureGlassKind.Build) -> Int {
        let share: Double
        switch style {
        case .hero: share = side >= 230 ? 1 : (side >= 140 ? 0.66 : 0.42)
        case .compact: share = side >= 60 ? 0.36 : 0.26
        }
        return max(90, Int(Double(build.particles) * share))
    }

    /// The z's, the hearts and the question mark: clear of the body, large enough to read.
    static let signsAway: Double = 1.25
    static let signsGrow: Double = 1.6
    /// How far the eyes are deepened on a light page under Increase Contrast.
    static let strongFace: Double = 0.62
    /// Room round the creature's square for what jumps out of it, a hat most of all, a share of
    /// its side.
    static let overflow: CGFloat = 0.25

    /// A small body's particles are drawn larger than its scale.
    static func grain(style: ParticleCreature.Style) -> Float { style == .hero ? 1 : 1.35 }

    /// A small face is drawn larger than its numbers.
    static func faceGrowth(_ side: CGFloat, style: ParticleCreature.Style) -> Double {
        guard style == .compact else { return 1 }
        return side > 50 ? 1 : (side > 30 ? 1.12 : 1.3)
    }
}

/// How a touch ended.
enum CreatureTouchEnd {
    /// Not a tap: it was held, turned or lost.
    case none
    /// A tap on the creature.
    case tap
    /// Who is beside it was petted.
    case petted
}

/// A body and where it stands, kept by the engine from frame to frame.
struct CreatureGlassStage {
    let model: CreatureGlassModel
    var placement: CreatureGlassPlacement
    /// The creature's square.
    var size: CGSize
    var moment: ParticleCreatureEngine.Moment
    /// Counts the frames.
    var number: Int
    /// What it wears, drawn over the body and the face (CreatureGlassWear.swift).
    var wear: [CreatureWearUniforms] = []
}

extension ParticleCreatureEngine {
    /// Takes the character and its body of glass to `time`.
    /// - Parameters:
    ///   - time: `nil`: a still frame, everything where the mood puts it in the end.
    ///   - runs: `false` holds a live body still (off the screen): a new mood shows at once.
    func glassStage(
        kind: CreatureGlassKind,
        size: CGSize,
        mood: ParticleCreature.Mood,
        style: ParticleCreature.Style,
        level: Double?,
        time: Double?,
        runs: Bool,
        onLight: Bool,
        still: CreatureGestureFrame?,
        isRTL: Bool,
        ambience: CreatureAmbience,
        accessories: [CreatureAccessory],
        ink: CreatureInkStrength = .standard
    ) -> CreatureGlassStage? {
        let build = kind.build
        let side = min(size.width, size.height)
        let count = CreatureGlassMetrics.particles(side: side, style: style, build: build)
        guard let moment = advance(size: size, mood: mood, style: style, level: level, time: time, onLight: onLight,
                                   ink: ink, still: still, isRTL: isRTL, ambience: ambience, accessories: accessories,
                                   swarm: count, settles: !runs, body: kind.body)
        else { return nil }
        let isStill = time == nil
        let model: CreatureGlassModel
        if let kept = glass, kept.kind == kind, kept.count == count, kept.isStill == isStill {
            model = kept
        } else {
            model = CreatureGlassModel(kind: kind, particles: count, grain: CreatureGlassMetrics.grain(style: style),
                                       isStill: isStill)
            glass = model
            glassTime = nil
        }
        let isNew = glassTime == nil
        let pieces = wardrobe(at: moment.t)
        let companion = self.companion(among: pieces, isStill: isStill)
        let before = model.input
        let new = input(for: moment, level: level)
        model.flamePress = Self.press(of: pieces)
        model.follow(new, runs: runs)
        let changed = before.pose != new.pose || before.work != new.work || model.pose != new.pose
        if isStill || isNew || (!runs && changed) {
            model.settle()
            companion?.settle(pose)
        } else if runs, let last = glassTime {
            model.step(Float(moment.t - last))
            companion?.step(Float(moment.t - last), mood: pose)
        }
        glassTime = moment.t
        if let companion { tell(companion.takeEvents()) }
        let placement = CreatureGlassPlacement(geo: moment.geo, style: style, build: build, aside: aside(pieces))
        glassPlacement = placement
        glassFrames += 1
        return CreatureGlassStage(model: model, placement: placement, size: size, moment: moment, number: glassFrames,
                                  wear: wear(pieces, on: model, at: moment, side: placement.side))
    }

    /// Who lives beside it now: made when it is put there, gone when it has left.
    private func companion(among pieces: [(accessory: CreatureAccessory, on: Double?, off: Double?)], isStill: Bool) -> CreatureCompanion? {
        let thing = pieces.last { $0.accessory.traits.isAlive }?.accessory
        if let companion, companion.thing == thing, companion.isStill == isStill { return companion }
        companion = thing.map { CreatureCompanion($0, isStill: isStill) }
        return companion
    }

    /// How far the body stands aside for it, a share of the radius.
    private func aside(_ pieces: [(accessory: CreatureAccessory, on: Double?, off: Double?)]) -> CGFloat {
        var share = 0.0
        for piece in pieces where piece.accessory.traits.isAlive {
            let lasts = piece.off == nil ? CreatureAccessoryMetrics.wear : CreatureAccessoryMetrics.shed
            let since = (piece.on ?? piece.off ?? 1) * lasts / CreatureCompanionMetrics.makesRoom
            let eased = CreatureMotion.ease(since)
            share = max(share, piece.off == nil ? eased : 1 - eased)
        }
        return CreatureCompanionMetrics.room * share
    }

    private func wear(_ pieces: [(accessory: CreatureAccessory, on: Double?, off: Double?)], on model: CreatureGlassModel,
                      at moment: Moment, side: CGFloat) -> [CreatureWearUniforms] {
        guard !pieces.isEmpty else { return [] }
        // It meets the body: the body feels it. Of several, the last to come.
        let on = pieces.compactMap { $0.on }.min()
        if let on, let before = wearOn, before < Double(CreatureWearMetrics.landing), on >= Double(CreatureWearMetrics.landing) {
            model.catchHat()
        }
        wearOn = on
        let shift = Self.faceShift(moment)
        let grow = CreatureGlassMetrics.faceGrowth(min(moment.geo.width, moment.geo.height), style: moment.style)
        let face = moment.face
        // The frames are as wide in every mood; the eyes move in them.
        let eyes = SIMD2((face.left.x + face.right.x) / 2 * grow + shift.x, (face.left.y + face.right.y) / 2 * grow + shift.y)
        let bold = CreatureWearMetrics.bold(side)
        let look = model.eyesOnBall(eyes, apart: CreatureFace().right.x * grow)
        return pieces.map { piece in
            model.wear(piece.accessory, on: piece.on, off: piece.off, look: look, bold: bold,
                       companion: companion?.thing == piece.accessory ? companion?.pose : nil)
        }
    }

    /// What a hat does to the flame, as far as it is on.
    private static func press(of pieces: [(accessory: CreatureAccessory, on: Double?, off: Double?)]) -> SIMD2<Float> {
        var press = SIMD2<Float>.zero
        for piece in pieces {
            var share: Float = 1
            if let on = piece.on { share = GlassMath.smooth(Float(on) / CreatureWearMetrics.landing) }
            if let off = piece.off { share = 1 - GlassMath.smooth(Float(off)) }
            press = simd_max(press, piece.accessory.traits.flamePress * share)
        }
        return press
    }

    /// The engine's face is round an anchor in the view; how far that is from the middle of the
    /// face, in the face's units.
    private static func faceShift(_ moment: Moment) -> (x: Double, y: Double) {
        let geo = moment.geo
        let unit = geo.radius * CreatureFace.scale
        return ((moment.face.anchor.x - geo.cx) / unit, (moment.face.anchor.y - moment.cy + geo.radius * 0.04) / unit)
    }

    private func input(for moment: Moment, level: Double?) -> CreatureGlassInput {
        var input = CreatureGlassInput()
        input.pose = pose
        input.gaze = SIMD2(Float(moment.gaze.x), Float(moment.gaze.y))
        input.voice = level.map { Float($0) }
        input.work = Float(workShown)
        input.flare = Float(busyFlare)
        input.motion = moment.motion
        input.glyph = glyphText
        switch pose {
        case .searching: input.busy = .search(search)
        case .calculating: input.busy = .sums(sums)
        case .connecting: input.busy = .network(network)
        case .writing: input.busy = .ribbon(ribbon)
        default: break
        }
        return input
    }

    // MARK: Touch

    func touch(at point: CGPoint, from start: CGPoint, since time: Double) {
        pointer = point
        guard let glass, let glassPlacement else { return }
        let origin = glassPlacement.origin
        let inside = CGPoint(x: point.x - origin.x, y: point.y - origin.y)
        if touchLast == nil, companion != nil {
            // Who is beside it is petted, not the body.
            let place = glass.companionPlace(side: glassPlacement.side)
            let reach = place.radius * CGFloat(CreatureCompanionMetrics.reach)
            touchesCompanion = hypot(inside.x - place.center.x, inside.y - place.center.y) < reach
        }
        if touchesCompanion {
            touchLast = point
            return
        }
        let direction = glass.direction(at: inside, side: glassPlacement.side)
        guard let last = touchLast else {
            touchLast = point
            touchesGlass = direction != nil
            if let direction { glass.press(direction) }
            return
        }
        let went = hypot(point.x - start.x, point.y - start.y)
        // Off at once: it turns. Held in place first: the light follows the finger.
        if glass.isDragging || (went > CreatureGlassMetrics.turnFrom && time < CreatureGlassMetrics.turnWithin) {
            glass.drag(Float(point.x - last.x) * 0.0105, Float(point.y - last.y) * 0.004)
        } else if touchesGlass, let direction {
            glass.slide(to: direction)
        }
        touchLast = point
    }

    /// - Returns: Whom it tapped, if it was a tap.
    func endTouch(moved: Double, after time: Double) -> CreatureTouchEnd {
        pointer = nil
        let isTap = moved < ParticleCreatureMetrics.tapSlop && time < CreatureGlassMetrics.tap
        if touchesCompanion {
            touchesCompanion = false
            touchLast = nil
            guard isTap else { return .none }
            companion?.poke()
            return .petted
        }
        if let glass {
            let wasTurned = glass.isDragging
            if touchesGlass || wasTurned { glass.release(tap: isTap && !wasTurned) }
        }
        touchLast = nil
        touchesGlass = false
        return isTap ? .tap : .none
    }

    // MARK: Over the body

    /// The face and all that goes with it, over the body's picture.
    func drawOver(_ stage: CreatureGlassStage, in context: inout GraphicsContext) {
        let moment = stage.moment
        let model = stage.model
        let build = model.build
        let geo = moment.geo
        let side = stage.placement.side
        let origin = stage.placement.origin
        let hero = moment.style == .hero
        let onLight = moment.onLight
        let palette = model.palette
        let radius = Double(CreatureGlassModel.radius(in: side))

        // The picture's own space from here on.
        var body = context
        body.translateBy(x: origin.x, y: origin.y)

        if linksShown > 0.01 { drawLinks(in: body, model: model, side: side, palette: palette, onLight: onLight) }

        if hero, let hand = moment.motion.hand, hand.reach > 0.02 {
            // Beside the body as it stands, without its lean.
            let middle = model.silhouette(0, 0, side: side)
            var hand = hand
            hand.x *= CreatureHandMetrics.clear
            hand.y *= CreatureHandMetrics.clear
            drawHand(hand, in: body, center: middle, radius: radius / 1.2, palette: palette,
                     lineWidth: max(1, 1.5 * geo.scale), onLight: onLight, isSolid: true)
            drawHandDots(hand, in: body, center: middle, radius: radius / 1.2, tone: palette[1], onLight: onLight)
        }

        // The engine's face is round an anchor in the view; the body's is on its own front.
        let shift = Self.faceShift(moment)
        let grow = CreatureGlassMetrics.faceGrowth(min(stage.size.width, stage.size.height), style: moment.style)
        let spot: CreatureFaceRenderer.Placing = { x, y in model.spot(x + shift.x, y + shift.y, side: side) }
        let isStrong = moment.ink == .increased
        let faceDepth = isStrong ? CreatureGlassMetrics.strongFace : CreatureInk.faceDepth
        let ink = build.inkDepth ?? (onLight ? faceDepth : 0)
        // Dark glasses and a mask cover the eyes: nothing of them looks out round the edge.
        var covered = 0.0
        for piece in wardrobe(at: moment.t) where piece.accessory.traits.coversEyes {
            var share = 1.0
            if let on = piece.on { share *= CreatureBusyMath.smooth((on - 0.4) / 0.2) }
            if let off = piece.off { share *= 1 - CreatureBusyMath.smooth(off / 0.3) }
            covered = max(covered, share)
        }
        CreatureFaceRenderer.draw(moment.face, in: body, radius: radius * Double(build.faceSize) / 1.2, hero: hero,
                                  time: moment.t, ink: ink, grow: grow, eyes: 1 - covered, spot: spot)
        if let tear = moment.tear {
            let eye = moment.face.left
            let place = spot(eye.x, eye.y + eye.height / 2 + tear * 0.45)
            var drops = body
            drops.opacity = place.opacity
            CreatureFaceRenderer.tear(at: place.point, radius: radius / 1.2, in: &drops, ink: onLight ? 1 : 0)
        }

        guard hero else { return }
        if moment.motion.drip > 0, moment.motion.drip < 1 {
            drawDrip(moment.motion.drip, in: body, model: model, side: side, tone: palette[0], onLight: onLight)
        }
        if let companion, let way = companion.hearts {
            drawHearts(way, in: body, at: model.companionPlace(side: side), onLight: onLight)
        }
        let middle = model.silhouette(0, 0, side: side)
        if pose != .answering || model.kind == .drop || model.kind == .aquarium {
            drawExtras(in: &context, geo: geo, t: moment.t, cy: origin.y + middle.y, onLight: onLight,
                       away: CreatureGlassMetrics.signsAway, grow: CreatureGlassMetrics.signsGrow)
        }
    }

    /// A drop on its way to the glass (`CreatureHabit.ripple`).
    private func drawDrip(_ fallen: Double, in context: GraphicsContext, model: CreatureGlassModel, side: CGFloat, tone: RGB, onLight: Bool) {
        let radius = Double(CreatureGlassModel.radius(in: side))
        let top = model.silhouette(0, -1, side: side)
        let size = radius * 0.052 * CreatureMotion.ease(fallen / 0.3)
        let y = top.y - radius * 0.72 * (1 - fallen * fallen) - size
        var drop = Path()
        drop.move(to: CGPoint(x: top.x, y: y - size * 2.5))
        drop.addQuadCurve(to: CGPoint(x: top.x + size, y: y), control: CGPoint(x: top.x + size * 0.45, y: y - size))
        drop.addArc(center: CGPoint(x: top.x, y: y), radius: size, startAngle: .zero, endAngle: .degrees(180), clockwise: false)
        drop.addQuadCurve(to: CGPoint(x: top.x, y: y - size * 2.5), control: CGPoint(x: top.x - size * 0.45, y: y - size))
        let colour = onLight ? tone * 0.75 : tone + (RGB(repeating: 255) - tone) * 0.35
        context.fill(drop, with: .color(CreatureFaceRenderer.color(colour, 0.85)))
    }

    /// Hearts go up from who is petted.
    private func drawHearts(_ way: Double, in context: GraphicsContext, at place: (center: CGPoint, radius: CGFloat), onLight: Bool) {
        var layer = context
        let radius = Double(place.radius)
        let lasts = CreatureCompanionMetrics.hearts
        for k in 0..<3 {
            let own = (way * lasts - 0.12 * Double(k)) / 1.2
            guard own > 0, own < 1 else { continue }
            let n = Double(k)
            let sway: Double = 0.10 * sin(own * 7 + n)
            let aside: Double = -0.12 + 0.36 * n + 0.33 * own + sway
            let x = Double(place.center.x) + radius * aside
            let y = Double(place.center.y) - radius * (0.95 + 1.3 * own)
            let size: Double = radius * (0.0125 - 0.0018 * n) * CreatureMotion.ease(own / 0.2)
            layer.opacity = 1 - CreatureMotion.ease((own - 0.6) / 0.4)
            let heart = Self.heart(at: CGPoint(x: x, y: y), scale: size)
            layer.fill(heart, with: .color(CreatureFaceRenderer.color(onLight ? CreatureInk.heart : CreaturePalette.heart, 1)))
        }
    }

    /// A connection's lines between its nodes, the far ones fainter.
    private func drawLinks(in context: GraphicsContext, model: CreatureGlassModel, side: CGFloat, palette: [RGB], onLight: Bool) {
        var layer = context
        // In a body one cannot see through they are light on any page.
        let isInk = onLight && (model.kind == .drop || model.kind == .aquarium)
        if !isInk { layer.blendMode = .plusLighter }
        let tone = isInk ? palette[0] * 0.7 : palette[1] + (RGB(repeating: 255) - palette[1]) * 0.35
        let width = max(0.6, side / 260)
        for link in network.links {
            guard let a = model.screen(of: network.particle(ofNode: link.a), side: side),
                  let b = model.screen(of: network.particle(ofNode: link.b), side: side)
            else { continue }
            let near = a.depth + b.depth < 1 ? CreatureNetworkInk.far : 1
            var path = Path()
            path.move(to: a.point)
            path.addLine(to: b.point)
            let alpha = (0.25 + 0.75 * link.strength) * (isInk ? CreatureNetworkInk.ink : CreatureNetworkInk.light)
            layer.stroke(path, with: .color(CreatureFaceRenderer.color(tone, alpha * near * linksShown)), lineWidth: width)
        }
    }

    /// The particles that made the hand, along its outline.
    private func drawHandDots(_ hand: CreatureHand, in context: GraphicsContext, center: CGPoint, radius: Double,
                              tone: RGB, onLight: Bool) {
        let formed = CreatureBusyMath.smooth((hand.reach - 0.2) / 0.6)
        guard formed > 0.01 else { return }
        var dots = Path()
        let size = max(0.8, radius * 0.013)
        for point in hand.points(count: CreatureHandMetrics.particles, center: center, radius: radius) {
            dots.addEllipse(in: CGRect(x: point.x - size, y: point.y - size, width: size * 2, height: size * 2))
        }
        let colour = onLight ? tone * 0.6 : tone + (RGB(repeating: 255) - tone) * 0.5
        context.fill(dots, with: .color(CreatureFaceRenderer.color(colour, 0.9 * formed)))
    }
}
