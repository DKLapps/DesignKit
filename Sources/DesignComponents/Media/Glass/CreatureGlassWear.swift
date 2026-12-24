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

    /// Thin parts are drawn thicker on a small body.
    static func bold(_ side: CGFloat) -> Float { side < 90 ? 1.5 : (side < 150 ? 1.2 : 1) }

    /// How finely, pixels per point: the edges of a solid thing need more than the glass does. A
    /// whole outfit, or a cape alone, is as fine as the glass (9.22.0): it costs the GPU about what
    /// one thing drawn finer does. A small body has few pixels: always fine.
    static func resolution(of worn: [CreatureAccessory], side: CGFloat, load: Int) -> CGFloat {
        switch load {
        case 0:
            let weight = worn.reduce(0) { $0 + $1.weight }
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

extension CreatureAccessory {
    /// Its number in Shaders/CreatureWear.h.
    var shape: Int {
        switch self {
        case .partyHat: 0
        case .crown: 1
        case .beanie: 2
        case .taqiya: 3
        case .headphones: 4
        case .glasses: 5
        case .sunglasses: 6
        case .sleepMask: 7
        case .topHat: 8
        case .scholarCap: 9
        case .starGlasses: 10
        case .scarf: 11
        case .bowTie: 12
        case .cape: 13
        case .piggyBank: 14
        }
    }

    /// What it costs the GPU: 1, or 2 for the cape, twice as much as any other.
    var weight: Int { self == .cape ? 2 : 1 }

    /// Nothing of the eyes is seen through it.
    var coversEyes: Bool { self == .sunglasses || self == .sleepMask }

    /// How much it swings when the body moves: aside, and up.
    var looseness: SIMD2<Float> {
        switch self {
        case .partyHat: [1.2, 1]
        case .crown: [0.9, 1]
        case .beanie: [0.35, 0.3]
        case .topHat: [1, 1]
        case .taqiya, .scholarCap: [0.7, 0.8]
        case .headphones: [0.3, 0.35]
        case .glasses, .sunglasses, .starGlasses: [0, 0.35]
        case .bowTie: [0.6, 0]
        case .cape: [0.8, 0.2]
        case .sleepMask, .scarf, .piggyBank: [0, 0]
        }
    }

    /// What it does to the flame's tongue: presses it down, and keeps it to the middle.
    var flamePress: SIMD2<Float> {
        switch self {
        case .partyHat, .beanie, .taqiya, .topHat, .scholarCap: [1, 1]
        case .crown: [0, 0.8]
        case .headphones: [0.75, 0.8]
        case .glasses, .sunglasses, .sleepMask, .starGlasses, .scarf, .bowTie, .cape, .piggyBank: [0, 0]
        }
    }
}

extension CreatureGlassModel {
    /// Where one thing sits this moment.
    /// - Parameter look: Where the eyes are, `eyesOnBall(_:apart:)`'s, one for all it wears.
    func wear(_ accessory: CreatureAccessory, on: Double?, off: Double?, look: SIMD4<Float>,
              bold: Float) -> CreatureWearUniforms {
        let fit = build.wear
        let placing = CreatureWearMetrics.placing(on: on, off: off)
        let loose = accessory.looseness
        let lift = placing.lift + wearSwing.z * loose.y
        let ball: SIMD2<Float>
        switch accessory {
        case .partyHat: ball = [fit.cone.x, fit.cone.y]
        case .crown: ball = fit.crown
        case .taqiya, .scholarCap: ball = fit.skullcap
        case .topHat: ball = fit.hat
        default: ball = fit.cap
        }

        // A ball round all of it, so a pixel beside it costs nothing.
        var middle: SIMD3<Float>
        var reach: Float
        switch accessory {
        case .partyHat, .crown, .taqiya:
            middle = [0, ball.x + ball.y * 1.12, 0]
            reach = ball.y * 0.82
        case .beanie:
            middle = [0, ball.x + ball.y * 0.92, 0]
            reach = ball.y * 1.16
        case .topHat:
            middle = [0, ball.x + ball.y * 1.16, 0]
            reach = ball.y * 0.92
        case .scholarCap:
            middle = [0, ball.x + ball.y * 0.98, 0]
            reach = ball.y * 1.13
        case .headphones:
            middle = [0, fit.ears.y + fit.ears.z * 0.4, 0]
            reach = fit.ears.x + 0.44
        case .glasses, .sunglasses, .sleepMask, .starGlasses:
            middle = [0, build.faceLift, 0]
            // The stars' tips go a little further out than round frames.
            reach = build.faceSize * max(fit.front, fit.side) + (accessory == .starGlasses ? 0.20 : 0.16)
        case .scarf:
            middle = [0, fit.neck.x - 0.12, 0]
            reach = max(fit.neck.y, fit.neck.z) + 0.40
        case .bowTie:
            middle = [0, fit.neck.x, 0]
            reach = max(fit.neck.y, fit.neck.z) + 0.26
        case .cape:
            middle = [0, -0.46, -0.06]
            reach = 1.66 * max(fit.side * build.faceSize, 0.95)
        case .piggyBank:
            // On the floor, whatever the body does.
            middle = .zero
            reach = fit.stand.z * 1.82 + lift * 0.3
        }
        middle.y += lift * 0.5
        let tall = 1 + stance.squash
        if accessory != .piggyBank {
            // Round the neck and behind, it comes from all sides, not from above.
            let from: Float = accessory.place == .neck || accessory.place == .back ? 0.9 : 0.6
            reach = reach * 1.04 * max(tall, 1 / tall.squareRoot()) + lift * from + abs(stance.leanX) * 0.4
        }

        return CreatureWearUniforms(
            what: [Float(accessory.shape), placing.there, bold, time],
            head: [0, ball.x, 0, ball.y],
            ears: fit.ears,
            eyes: look,
            face: [build.faceLift, build.faceSize, fit.front, fit.side],
            sway: [wearSwing.x * loose.x, wearSwing.y * loose.x, lift, fit.cone.z],
            bound: accessory == .piggyBank
                ? [fit.stand.x, fit.stand.z + lift * 0.3, fit.stand.y, reach]
                : SIMD4(toWorld(middle + [0, Self.center, 0]), reach),
            neck: fit.neck,
            stand: fit.stand
        )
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
