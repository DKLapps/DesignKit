//
//  CreatureGlassWear.swift
//  DesignKit
//
//  What a body of glass wears (9.21.0): solid things of their own materials, one in each place
//  since 9.22.0, drawn in Metal over the body and its face (Shaders/CreatureWear.h). Here is where
//  each sits on each body, how it is put on and taken off, how it lags behind a body that hops,
//  leans or turns, and how finely it is drawn.
//

import SwiftUI
import simd

/// Matches `WearUniforms` in Shaders/CreatureWear.h: vectors of four only, so the layouts agree.
struct CreatureWearUniforms: Equatable {
    var what: SIMD4<Float>
    var head: SIMD4<Float>
    var ears: SIMD4<Float>
    var eyes: SIMD4<Float>
    var face: SIMD4<Float>
    var sway: SIMD4<Float>
    var bound: SIMD4<Float>
    var neck: SIMD4<Float>
    var stand: SIMD4<Float>
    /// Who lives beside it (CreatureCompanion.swift); all 0: it stands still.
    var pet: SIMD4<Float> = .zero
    var petHead: SIMD4<Float> = .zero
    var petFace: SIMD4<Float> = .zero
    var petParts: SIMD4<Float> = .zero
}

extension CreatureGlassKind.Fit {
    /// The ball a thing sits on: its middle's height over the body's, its radius; `nil`: not on the head.
    func head(of thing: CreatureAccessory) -> SIMD2<Float>? {
        switch thing.traits.seat {
        case .cone: [cone.x, cone.y]
        case .crown: crown
        case .skullcap: skullcap
        case .hat: hat
        case .cap: cap
        case .ears, .eyes, .neck, .back, .floor: nil
        }
    }
}

enum CreatureWearMetrics {
    /// The picture of what a still body wears is this much larger than the body's: a hat goes over
    /// its edge.
    static let room: CGFloat = 1.6
    /// And of what a moving one wears: the tip of a hat on the highest hop is a little farther out.
    static let liveRoom: CGFloat = 1.7
    /// It drops from here, in the radius, meets the body at `landing` of the way, and bounces.
    static let fall: Float = 0.8
    static let landing: Float = 0.5
    static let bounce: Float = 0.09
    /// Taken off, it rises this far.
    static let rise: Float = 0.6
    /// A lifted hat (`CreatureHabit.doff`): how high, and how far aside it tips.
    static let doffed: Float = 0.36
    static let tipped: Float = 0.20

    /// Thin parts are drawn thicker on a small body.
    static func bold(_ side: CGFloat) -> Float { side < 90 ? 1.5 : (side < 150 ? 1.2 : 1) }

    /// How finely, pixels per point: the edges of a solid thing need more than the glass does. A
    /// whole outfit, or a cape alone, is as fine as the glass (9.22.0): it costs the GPU about what
    /// one thing drawn finer does. A small body has few pixels: always fine.
    static func resolution(of worn: [CreatureAccessory], side: CGFloat, load: Int) -> CGFloat {
        switch load {
        case 0:
            let weight = worn.reduce(0) { $0 + $1.traits.weight }
            return side < 90 || weight < 2 ? 3 : 2
        case 1: return 2
        default: return 1.5
        }
    }

    /// How far it is lifted and how much of it is there: `on` and `off` as `wardrobe(at:)` has them.
    static func placing(on: Double?, off: Double?) -> (lift: Float, there: Float) {
        if let off {
            let x = Float(off)
            return (rise * x * x, 1 - GlassMath.smooth(x))
        }
        guard let on else { return (0, 1) }
        let x = Float(on)
        let there = GlassMath.smooth(x / 0.25)
        if x < landing {
            let fallen = x / landing
            return (fall * (1 - fallen * fallen), there)
        }
        let after = (x - landing) / (1 - landing)
        return (bounce * sin(after * .pi) * (1 - after * 0.5), there)
    }
}

extension CreatureGlassModel {
    /// Where one thing sits this moment.
    /// - Parameters:
    ///   - look: Where the eyes are, `eyesOnBall(_:apart:)`'s, one for all it wears.
    ///   - companion: How who is beside it stands, if it lives.
    func wear(_ accessory: CreatureAccessory, on: Double?, off: Double?, look: SIMD4<Float>,
              bold: Float, companion: CreatureCompanion.Pose? = nil) -> CreatureWearUniforms {
        let fit = build.wear
        let traits = accessory.traits
        let placing = CreatureWearMetrics.placing(on: on, off: off)
        let loose = traits.looseness
        let doff = accessory.isHat ? Float(input.motion.doff) : 0
        let lift = placing.lift + wearSwing.z * loose.y + CreatureWearMetrics.doffed * doff
        let tip = CreatureWearMetrics.tipped * doff

        // What it sits on, and a ball round all of it, so a pixel beside it costs nothing.
        var ball = fit.cap
        var middle = SIMD3<Float>.zero
        var reach: Float = 1
        func onHead(_ head: SIMD2<Float>, _ up: Float, _ far: Float) {
            ball = head
            middle = [0, head.x + head.y * up, 0]
            reach = head.y * far
        }
        switch traits.seat {
        case .cone(let up, let far): onHead([fit.cone.x, fit.cone.y], up, far)
        case .crown(let up, let far): onHead(fit.crown, up, far)
        case .skullcap(let up, let far): onHead(fit.skullcap, up, far)
        case .hat(let up, let far): onHead(fit.hat, up, far)
        case .cap(let up, let far): onHead(fit.cap, up, far)
        case .ears:
            middle = [0, fit.ears.y + fit.ears.z * 0.4, 0]
            reach = fit.ears.x + 0.44
        case .eyes(let past):
            middle = [0, build.faceLift, 0]
            reach = build.faceSize * max(fit.front, fit.side) + past
        case .neck(let under, let past):
            middle = [0, fit.neck.x - under, 0]
            reach = max(fit.neck.y, fit.neck.z) + past
        case .back:
            middle = [0, -0.46, -0.06]
            reach = 1.66 * max(fit.side * build.faceSize, 0.95)
        case .floor:
            return beside(accessory, placing: placing, look: look, bold: bold, pose: companion ?? CreatureCompanion.Pose())
        }
        middle.y += lift * 0.5
        let tall = 1 + stance.squash
        // Round the neck and behind, it comes from all sides, not from above.
        let from: Float = traits.place == .neck || traits.place == .back ? 0.9 : 0.6
        reach = reach * 1.04 * max(tall, 1 / tall.squareRoot()) + lift * from + abs(stance.leanX) * 0.4 + tip * 0.5

        return CreatureWearUniforms(
            what: [Float(traits.number), placing.there, bold, time],
            head: [0, ball.x, 0, ball.y],
            ears: fit.ears,
            eyes: look,
            face: [build.faceLift, build.faceSize, fit.front, fit.side],
            sway: [wearSwing.x * loose.x + tip, wearSwing.y * loose.x, lift, fit.cone.z],
            bound: SIMD4(toWorld(middle + [0, Self.center, 0]), reach),
            neck: fit.neck,
            stand: fit.stand
        )
    }

    /// Who stands on the floor beside it, whatever the body does.
    private func beside(_ accessory: CreatureAccessory, placing: (lift: Float, there: Float), look: SIMD4<Float>,
                        bold: Float, pose: CreatureCompanion.Pose) -> CreatureWearUniforms {
        let fit = build.wear
        var stand = fit.stand
        stand.w += pose.yaw
        let size = stand.z
        // Its coin goes high over it, and it hops.
        let coin = max(pose.parts.w, 0) * size
        let up = pose.body.y * size
        let reach: Float = size * 1.95 + (coin + up) * 0.6 + placing.lift * 0.3
        let middle: Float = size + coin * 0.55 + up * 0.5 + placing.lift * 0.3
        return CreatureWearUniforms(
            what: [Float(accessory.traits.number), placing.there, bold, time],
            head: [0, fit.cap.x, 0, fit.cap.y],
            ears: fit.ears,
            eyes: look,
            face: [build.faceLift, build.faceSize, fit.front, fit.side],
            sway: [0, 0, placing.lift, fit.cone.z],
            bound: [stand.x, middle, stand.y, reach],
            neck: fit.neck,
            stand: stand,
            pet: pose.body,
            petHead: pose.head,
            petFace: pose.face,
            petParts: pose.parts
        )
    }

    /// Where who is beside it shows in a picture `side` points square: its middle, and its radius.
    func companionPlace(side: CGFloat) -> (center: CGPoint, radius: CGFloat) {
        let stand = build.wear.stand
        let middle = SIMD3<Float>(stand.x, stand.z, stand.y)
        let away = max(Self.distance - middle.z, 1)
        let radius = CGFloat(stand.z / (away * Self.fieldOfView)) * side / 2
        return (flat(middle, side: side), radius)
    }

    /// The square of a picture `side` points wide, `room` larger than the body's, that holds a ball
    /// of the world.
    func square(round ball: SIMD4<Float>, side: CGFloat, room: CGFloat) -> CGRect {
        let middle = SIMD3<Float>(ball.x, ball.y, ball.z)
        let own = side / room
        let at = flat(middle, side: own)
        // Nearer than its middle by its radius, it is that much larger.
        let away = max(Self.distance - middle.z - ball.w, 1)
        let half = CGFloat(ball.w / (away * Self.fieldOfView)) * own / 2 + 2
        let shift = (side - own) / 2
        return CGRect(x: at.x + shift - half, y: at.y + shift - half, width: half * 2, height: half * 2)
    }

    /// The eyes on the face's ball, so that frames in the round stand where the flat eyes are
    /// drawn: the camera looks a little from above, and what is near is larger.
    /// - Parameters:
    ///   - eyes: Between the eyes, in the face's own units, `spot(_:_:side:)`'s.
    ///   - apart: Half of what is between them.
    func eyesOnBall(_ eyes: SIMD2<Double>, apart: Double) -> SIMD4<Float> {
        let fit = build.wear
        let unit = Float(CreatureFace.scale / 1.2)
        let near = 1 - fit.front * build.faceSize * cos(elevation) / Self.distance
        // Where they are on a body that stands straight.
        var u = Float(eyes.x) * unit * near
        var v = ((0.04 / 1.2 - Float(eyes.y) * unit - stance.pitch) * near + fit.front * sin(elevation)) / cos(elevation)
        // And where they are on this one, as long as they face the viewer.
        let side: CGFloat = 2
        let spot = spot(eyes.x, eyes.y, side: side)
        if spot.opacity > 0.01, let found = onBall(spot.point, side: side) {
            let share = Float(spot.opacity)
            u += (found.x - u) * share
            v += (found.y - v) * share
        }
        let half = Float(apart) * unit * near
        return [u - half, v, u + half, v]
    }

    /// The direction, on the face's ball, of a point of a picture `side` points square.
    private func onBall(_ point: CGPoint, side: CGFloat) -> SIMD2<Float>? {
        let fit = build.wear
        let ray = ray(at: point, side: side)
        var t = Self.distance - 1.6
        for _ in 0..<28 {
            var p = toBody(ray.from + ray.way * t) - [0, build.faceLift, 0]
            p /= build.faceSize
            p /= [fit.side, 1, fit.front]
            let away = simd_length(p) - 1
            if away < 0.002 {
                p /= simd_length(p)
                return [GlassMath.clamp(p.x, -0.8, 0.8), GlassMath.clamp(p.y, -0.8, 0.8)]
            }
            t += away * 0.7
            if t > Self.distance + 1 { break }
        }
        return nil
    }
}
