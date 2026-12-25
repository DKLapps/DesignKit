//
//  CreatureGlassWater.swift
//  DesignKit
//
//  What lives in the Aquarium (9.18.0). The water tilts and sloshes when the bowl leans, turns or
//  hops. The goldfish swims rounds under the face, comes to a finger, chases a coin down, and has
//  its own way in every mood. The coins stay on the sand, up to four. While the character works,
//  the water rises with the work done.
//

import Foundation
import simd

struct CreatureGlassWater {
    /// A coin on its way down through the water.
    struct Sinking {
        var y: Float
        var v: Float
        var time: Float = 0

        /// It rocks like a leaf.
        var facing: SIMD3<Float> {
            simd_normalize(SIMD3<Float>(0.35 * sin(time * 5), 0.93, 0.35 * cos(time * 3.7)))
        }
    }

    /// What the bowl does this moment.
    struct Around {
        var time: Float
        var mood: CreaturePose
        var bodyY: Float
        var falling: Float
        var leanX: Float
        var leanSpeed: Float
        var yawSpeed: Float
        /// 0…1, and the direction of the finger from the bowl's middle.
        var touch: Float
        var finger: SIMD3<Float>
        /// The work done, 0…1, while it works: the fish stays under the water.
        var work: Float?
        /// Where the character sends the fish, aside and up, and how much (9.24.0).
        var visit = SIMD3<Float>.zero
    }

    private(set) var fish: SIMD3<Float> = [0, -0.1, -0.5]
    private(set) var heading: SIMD3<Float> = [1, 0, 0]
    private var way: Float = 2.2
    private var tail: Float = 0
    private var speed: Float = 0
    private var tiltX = GlassSpring(stiffness: 46, damping: 2.4)
    private var tiltZ = GlassSpring(stiffness: 46, damping: 2.4)
    private var slosh: Float = 0
    private(set) var sinking: Sinking?
    /// How far each coin on the sand is there, 0…1.
    private(set) var coins: [Float] = []

    static let mostCoins = 4
    /// How high the water stands for the work done.
    private static func level(_ work: Float) -> Float { GlassMath.mix(-0.24, 0.44, work) }
    private static let places: [SIMD2<Float>] = [[0.14, 0.52], [-0.20, 0.50], [0.42, 0.40], [-0.46, 0.38]]

    /// A coin fell in from `coinAt`, in the world's height.
    mutating func take(coinAt height: Float) {
        sinking = Sinking(y: height, v: -1)
        slosh = 0.045
        tiltX.v += 1.6
    }

    /// A coin on the sand at once, for Reduce Motion.
    mutating func layCoin() {
        if coins.count >= Self.mostCoins { coins = [] }
        coins.append(1)
    }

    /// Everything where it ends up in `mood`, standing still.
    mutating func settle(_ mood: CreaturePose) {
        tiltX.set(0)
        tiltZ.set(0)
        slosh = 0
        sinking = nil
        way = 2.2
        fish = place(in: mood, time: 0)
        fish.y = min(fish.y, GlassMath.mix(-0.42, -0.02, GlassMath.smooth((abs(fish.x) - 0.50) / 0.20)))
        way = 2.25
        let on = place(in: mood, time: 0) - fish
        way = 2.2
        let flat = SIMD3<Float>(on.x, 0, on.z * 0.42)
        heading = simd_length(flat) > 0.001 ? simd_normalize(flat) : [-1, 0, 0]
        for i in coins.indices { coins[i] = 1 }
    }

    /// - Returns: Whether a coin has just reached the sand.
    mutating func step(_ dt: Float, _ around: Around) -> Bool {
        let mood = around.mood
        tiltX.to = GlassMath.clamp(-around.leanX * 0.5, -0.2, 0.2)
        let pushX = GlassMath.clamp(-around.leanSpeed * 0.9 - around.yawSpeed * 0.25, -4, 4)
        let pushZ = GlassMath.clamp(around.falling * 0.25, -2, 2)
        tiltX.v += pushX * dt * 6
        tiltZ.v += pushZ * dt * 4
        tiltX.step(dt)
        tiltZ.step(dt)
        tiltX.x = GlassMath.clamp(tiltX.x, -0.34, 0.34)
        tiltZ.x = GlassMath.clamp(tiltZ.x, -0.34, 0.34)
        slosh *= exp(-dt * 1.5)
        if around.falling != 0 { slosh = max(slosh, 0.010) }

        swim(dt, around)
        tail += dt * tailSpeed(mood)
        for i in coins.indices { coins[i] = min(1, coins[i] + dt * 5) }
        return sink(dt, bodyY: around.bodyY)
    }

    private func tailSpeed(_ mood: CreaturePose) -> Float {
        (3 + 9 * min(speed, 1.6)) * (mood == .asleep ? 0.3 : 1)
    }

    /// Where the fish wants to be.
    private func place(in mood: CreaturePose, time t: Float) -> SIMD3<Float> {
        let front = sin(way)
        let height: Float = 0.05 * sin(t * 1.3) - 0.16 * front - 0.14
        let round = SIMD3<Float>(cos(way) * 0.64, height, front * 0.44 - 0.06)
        switch mood {
        case .celebrating: return SIMD3(round.x, 0.22 * sin(way * 3), round.z)
        case .worried: return SIMD3(round.x, 0.04 * sin(t * 9) - 0.36, round.z)
        case .listening: return SIMD3(0.50, 0.04 * sin(t * 2) - 0.30, 0.34)
        case .sad, .sleepy: return SIMD3(round.x, -0.42, round.z)
        case .asleep: return SIMD3(0.30, 0.015 * sin(t * 1.2) - 0.47, 0.34)
        case .glyph:
            let y: Float = 0.05 * sin(t * 2) - 0.16
            return SIMD3(0.50, y, 0.10 * cos(t * 1.6) - 0.10)
        default: return round
        }
    }

    private static func pace(_ mood: CreaturePose) -> Float {
        switch mood {
        case .thinking, .searching, .determined: return 1.7
        case .celebrating: return 2.4
        case .happy, .connecting: return 1.4
        case .listening: return 0.35
        case .worried: return 2.2
        case .sad, .sleepy: return 0.25
        case .asleep: return 0
        default: return 0.75
        }
    }

    private mutating func swim(_ dt: Float, _ around: Around) {
        way += dt * Self.pace(around.mood)
        var goal = place(in: around.mood, time: around.time)
        let touch = around.touch
        if touch > 0.02 {
            var finger = around.finger * 0.66
            finger.y = GlassMath.clamp(finger.y, -0.42, 0.26)
            goal += (finger - goal) * touch
        }
        let visit = around.visit
        if visit.z > 0.02 {
            goal += (SIMD3(visit.x, visit.y, 0.36) - goal) * min(visit.z, 1)
        }
        if let sinking {
            let height = GlassMath.clamp(sinking.y - around.bodyY - CreatureGlassModel.center, -0.42, 0.30)
            goal = SIMD3(0.26 * cos(around.time * 3), height, 0.26 * sin(around.time * 3))
        } else {
            // Under the face: up only by the walls.
            let aside = GlassMath.smooth((abs(fish.x) - 0.50) / 0.20)
            goal.y = min(goal.y, GlassMath.mix(-0.42, visit.z > 0.02 ? -0.18 : -0.02, aside))
            if let work = around.work { goal.y = min(goal.y, Self.level(work) - 0.14) }
        }
        let isDrawn = touch > 0.02 || sinking != nil
        let pull: Float = visit.z > 0.02 ? 5.2 : (isDrawn ? 3.2 : 1.9)
        let v = (goal - fish) * pull
        speed = simd_length(v)
        fish += v * dt
        guard speed > 0.06 else { return }
        let turn = 1 - exp(-dt * (2.2 + speed * 3))
        let to = SIMD3<Float>(v.x / speed, GlassMath.clamp(v.y / speed, -0.26, 0.26), v.z / speed * 0.42)
        var new = heading + (to - heading) * turn
        // Never straight up or down.
        let flat = (new.x * new.x + new.z * new.z).squareRoot()
        if flat < 0.2 * max(simd_length(new), 0.0001) { new.x += 0.3 }
        heading = simd_normalize(new)
    }

    private mutating func sink(_ dt: Float, bodyY: Float) -> Bool {
        guard var coin = sinking else { return false }
        coin.time += dt
        let isInWater = coin.y - bodyY - CreatureGlassModel.center < 0.40
        coin.v += (isInWater ? (-0.62 - coin.v) * 5 : -7.5) * dt
        coin.y += coin.v * dt
        if coin.y - bodyY - CreatureGlassModel.center < -0.54 {
            sinking = nil
            if coins.count >= Self.mostCoins { coins = [] }
            coins.append(0)
            return true
        }
        sinking = coin
        return false
    }

    /// The seven vectors CreatureAquarium.metal reads.
    /// - Parameter work: The work done, 0…1, while it works: the water stands that high.
    func contents(_ mood: CreaturePose, work: Float?, isStill: Bool) -> [SIMD4<Float>] {
        // Over the eyes when they make room for a coin's sign.
        var level: Float = mood == .sad ? 0.34 : (mood == .glyph ? 0.60 : 0.44)
        if let work { level = Self.level(work) }
        var all: [SIMD4<Float>] = [
            SIMD4(fish, 0.62),
            SIMD4(heading, tail),
            SIMD4(level, tiltX.x, tiltZ.x, isStill ? 0 : slosh),
        ]
        for i in 0..<Self.mostCoins {
            let place = Self.places[i]
            all.append(i < coins.count ? SIMD4(place.x, place.y, 0, coins[i]) : .zero)
        }
        return all
    }
}
