//
//  ParticleCreatureHabit.swift
//  DesignKit
//
//  The creature's own small movements (4.11.0), by its body and by what it wears since 9.24.0. A body
//  has a manner: the slime sways and settles slowly, the flame is quick and never still, the bowl
//  keeps its water level, the drop is light. Each has habits only it can have: a drop falls on the
//  Drop, the slime melts, the Aquarium loses count of its fish, the Spark darts aside. A thing brings
//  one more: a hat is lifted, headphones have a beat.
//  Like a gesture, a habit is a function of its progress, 0…1, drawn through the body.
//

import SwiftUI
import DesignTokens

/// A small movement of the creature's own (9.24.0): it does them by itself while idle
/// (`.creatureAmbience(_:)`), and on request, `.creatureGesture(.habit(.doff), trigger:)`.
///
/// What suits it now: `CreatureBody.habits` and `CreatureAccessory.habit`.
public enum CreatureHabit: String, CaseIterable, Hashable, Sendable {
    // Any body.

    /// The eyes go to one side, then the other, the body turning a little with them.
    case lookAround
    /// It stretches up with its eyes shut and settles.
    case stretch
    /// It rocks from side to side, looking up, as if humming.
    case rock
    /// Two little bounces.
    case bounce

    // The Drop.

    /// A drop falls on it: a ring runs over the glass and it blinks.
    case ripple
    /// It follows one mote with its eyes, round and down, and blinks when it is where it belongs.
    case speck

    // The Slime.

    /// It melts into a puddle, dozes there and takes its time to come back.
    case melt
    /// It wobbles all over.
    case jiggle

    // The Aquarium.

    /// It follows its fish round the bowl and loses it.
    case followFish
    /// It blows a bubble.
    case bubble

    // The Spark.

    /// It darts to one side, to the other and home.
    case dart
    /// It flickers, the light in it jumping.
    case flicker
    /// It flares up and is startled by it.
    case flare

    // The things it wears.

    /// It lifts its hat.
    case doff
    /// It nods to a beat with its eyes shut.
    case groove
    /// It looks at you over its glasses.
    case peer
    /// It turns to one side and the other to be admired.
    case pose
    /// It shivers.
    case shiver
    /// It bows.
    case bow
    /// It looks at who is beside it.
    case glance

    /// How long it lasts, in seconds.
    public var duration: Double {
        switch self {
        case .lookAround, .groove: 3.2
        case .stretch, .ripple: 1.8
        case .rock, .peer: 2.4
        case .bounce: 0.9
        case .speck: 3.4
        case .melt: 4.6
        case .jiggle: 1.3
        case .followFish: 4.2
        case .bubble: 2.2
        case .dart, .flare: 1.7
        case .flicker: 1.2
        case .doff: 2.0
        case .pose, .glance: 2.6
        case .shiver: 1.5
        case .bow: 1.6
        }
    }

    /// The body only it makes sense on; `nil`: any.
    public var body: CreatureBody? {
        switch self {
        case .ripple, .speck: .drop
        case .melt, .jiggle: .slime
        case .followFish, .bubble: .aquarium
        case .dart, .flicker, .flare: .spark
        default: nil
        }
    }

    /// On a body that cannot do it, it looks round instead; a flame is never cold.
    func fitted(to body: CreatureBody) -> CreatureHabit {
        if self == .shiver, body == .spark { return .flicker }
        guard let own = self.body, own != body else { return self }
        return .lookAround
    }
}

public extension CreatureBody {
    /// What this body does by itself (9.24.0), its own habits first.
    var habits: [CreatureHabit] {
        CreatureHabit.allCases.filter { $0.body == self } + CreatureHabit.common
    }
}

extension CreatureHabit {
    static let common: [CreatureHabit] = [.lookAround, .stretch, .rock, .bounce]

    /// What it may do by itself: a body's own habits come twice as often as those of any body, and
    /// so do those of what it wears.
    static func pool(_ body: CreatureBody, wearing things: [CreatureAccessory]) -> [CreatureHabit] {
        let own = allCases.filter { $0.body == body }
        let brought = body == .particles ? [] : things.compactMap { $0.habit?.fitted(to: body) }
        return common + own + own + brought + brought
    }

    /// The habit `quiet` seconds into a quiet spell, its progress and its first side (1 right,
    /// -1 left); `nil` between them. The same quiet gives the same habit, never the one before.
    static func at(quiet: Double, from pool: [CreatureHabit] = common) -> (habit: CreatureHabit, progress: Double, side: Double)? {
        let first = CreatureAmbienceMetrics.firstFidget
        let period = CreatureAmbienceMetrics.fidgetPeriod
        guard quiet >= first, !pool.isEmpty else { return nil }
        let u = quiet - first
        let k = (u / period).rounded(.down)
        let habit = shown(Int(k), from: pool)
        let start = noise(k * 78.233 + 4.1) * (period - habit.duration - 1)
        let progress = (u - k * period - start) / habit.duration
        guard progress >= 0, progress < 1 else { return nil }
        return (habit, progress, noise(k * 39.425 + 7.7) < 0.5 ? 1 : -1)
    }

    /// The `k`-th of a quiet spell: a pick of its own, or the next in the pool if that was just shown.
    private static func shown(_ k: Int, from pool: [CreatureHabit]) -> CreatureHabit {
        var last: CreatureHabit?
        for i in 0...k {
            let at = min(pool.count - 1, Int(noise(Double(i) * 12.9898 + 1.3) * Double(pool.count)))
            let next = (0..<pool.count).lazy.map { pool[(at + $0) % pool.count] }.first { $0 != last }
            last = next ?? pool[at]
        }
        return last ?? pool[0]
    }

    /// 0…1, the same for the same input.
    private static func noise(_ x: Double) -> Double {
        let v = sin(x) * 43758.5453
        return v - v.rounded(.down)
    }
}

// MARK: - A body's manner

/// How a body moves in the gestures all of them share (9.24.0).
struct CreatureManner {
    /// How high it hops, in the sphere's radius, how far it crouches before and squashes after.
    var hop = 0.38
    var crouch = 0.10
    var splat = 0.12
    /// How long a gesture takes it: over 1 slower.
    var pace = 1.0
    /// How far it swings when it shakes its head.
    var swing = 1.0
    /// Whether it makes a hand of its particles; if not, it waves and points with all of itself.
    var hasHand = true

    static func of(_ body: CreatureBody) -> CreatureManner {
        switch body {
        case .particles: CreatureManner()
        case .drop: CreatureManner(hop: 0.32)
        case .slime: CreatureManner(hop: 0.27, crouch: 0.20, splat: 0.26, pace: 1.18, swing: 1.5, hasHand: false)
        case .aquarium: CreatureManner(hop: 0.15, crouch: 0.05, splat: 0.05, pace: 1.12, swing: 0.8, hasHand: false)
        case .spark: CreatureManner(hop: 0.22, crouch: 0.09, splat: 0.08, pace: 0.8, swing: 1.1, hasHand: false)
        }
    }
}

extension CreatureGesture {
    /// How long it lasts on `body`, in seconds.
    func duration(on body: CreatureBody) -> Double {
        switch self {
        case .coin, .habit: duration
        default: duration * CreatureManner.of(body).pace
        }
    }
}

// MARK: - Motion

extension CreatureMotion {
    /// The motion of `gesture` on `body`: the sphere's (`of(_:progress:isRTL:)`), in that body's manner.
    static func of(_ gesture: CreatureGesture, on body: CreatureBody, progress: Double, isRTL: Bool) -> CreatureMotion {
        let p = min(max(progress, 0), 1)
        if case .habit(let habit) = gesture {
            return .habit(habit.fitted(to: body), progress: p, side: isRTL ? -1 : 1)
        }
        var m = of(gesture, progress: p, isRTL: isRTL)
        guard body != .particles else { return m }
        let manner = CreatureManner.of(body)
        let isSlime = body == .slime
        switch gesture {
        case .nod:
            if isSlime { m.sy = 1 - 0.08 * m.pitch }
            m.fire = 0.12 * m.pitch
        case .shake:
            // The flame shakes thrice, the rest twice.
            let turns: Double = body == .spark ? 6 : 4
            let swing = sin(turns * .pi * p) * sin(.pi * p)
            m.dx = 0.07 * swing * manner.swing
            m.tilt = 0.05 * swing * manner.swing
            m.gazeX = swing > 0 ? 0.8 : -0.8
            m.gazeWeight = abs(swing)
            m.turn = swing
            m.stir = 0.02 * abs(swing)
        case .hop:
            if p < 0.18 {
                m.sy = 1 - manner.crouch * sin(.pi * p / 0.18)
            } else if p < 0.7 {
                let air = m.lift
                m.dy = -manner.hop * air
                m.sy = 1 + (isSlime ? 0.13 : 0.05) * air
                m.fire = 0.2 * air
                m.stir = 0.02 * air
            } else {
                let land = (p - 0.7) / 0.3
                m.sy = 1 - manner.splat * sin(.pi * land) * (1 - land)
                m.fire = 0.2 * (1 - land)
            }
        case .shrug:
            if isSlime { m.sy = 1 - (1 - m.sy) * 2 }
            m.fire = -0.12 * m.gazeWeight
        case .perk:
            if isSlime { m.sy = 1 + (m.sy - 1) * 1.9 }
            m.fire = 0.4 * (m.eyeScale - 1) / 0.18
        case .wave where !manner.hasHand:
            m = wave(body, p, side: isRTL ? -1 : 1)
        case .point(let direction) where !manner.hasHand:
            m = point(direction, body, p, side: isRTL ? -1 : 1)
        default:
            break
        }
        return m
    }

    /// Hello without a hand: the slime sways all of itself, the bowl tips and its fish comes to the
    /// glass, the flame waves its tongue.
    private static func wave(_ body: CreatureBody, _ p: Double, side: Double) -> CreatureMotion {
        var m = CreatureMotion()
        let reach = ease(p / 0.16) * ease((1 - p) / 0.16)
        let u = min(max((p - 0.1) / 0.8, 0), 1)
        let swing = sin(2 * .pi * (body == .spark ? 4 : 2) * u) * sin(.pi * u) * side
        switch body {
        case .slime:
            m.tilt = 0.25 * swing
            m.dx = 0.05 * swing
            m.sy = 1 + 0.10 * reach - 0.07 * abs(swing)
            m.eyeScale = 1 + 0.06 * reach
        case .aquarium:
            m.tilt = 0.10 * swing
            m.turn = 0.25 * swing
            let along: Double = 0.46 + 0.10 * sin(p * 24)
            let up: Double = -0.16 + 0.04 * sin(p * 12)
            m.visit = [along * side, up, reach]
            m.gazeX = 0.7 * side
            m.gazeY = 0.2
            m.gazeWeight = reach
        default:
            m.tilt = 0.17 * swing
            m.sy = 1 + 0.07 * reach
            m.fire = 0.45 * reach
            m.stir = 0.02 * reach
        }
        return m
    }

    /// A hint without a hand: it leans that way, twice, and looks; the fish swims there.
    private static func point(_ direction: CreatureGesture.Direction, _ body: CreatureBody, _ p: Double, side: Double) -> CreatureMotion {
        var m = CreatureMotion()
        let reach = ease(p / 0.2) * ease((1 - p) / 0.18)
        let u = min(max((p - 0.2) / 0.62, 0), 1)
        let poke = reach + 0.35 * sin(2 * .pi * 2 * u) * sin(.pi * u)
        var x = 0.0
        var y = 0.0
        switch direction {
        case .trailing: x = side
        case .leading: x = -side
        case .up: y = -1
        case .down: y = 1
        }
        m.tilt = 0.15 * poke * x
        m.dx = 0.05 * poke * x
        m.sy = 1 - 0.10 * poke * y
        m.gazeX = 0.9 * x
        m.gazeY = 0.9 * y
        m.gazeWeight = reach
        m.turn = 0.45 * reach * x
        m.pitch = 0.6 * reach * y
        m.fire = 0.3 * max(poke, 0) * (y < 0 ? 1.6 : 1)
        if body == .aquarium {
            let along: Double = x == 0 ? 0.62 : 0.68 * x
            let up: Double = y > 0 ? -0.44 : -0.14
            m.visit = [along, up, reach]
        }
        return m
    }

    /// The motion of a habit at `progress` (0…1), starting to `side`.
    static func habit(_ habit: CreatureHabit, progress p: Double, side: Double) -> CreatureMotion {
        var m = CreatureMotion()
        let p = min(max(p, 0), 1)
        /// Up by `up` of the way, down again from `down` on.
        func hold(_ up: Double, _ down: Double, _ over: Double) -> Double {
            ease(p / up) * (1 - ease((p - down) / over))
        }
        /// A blink at `start`, `length` of the way long.
        func blink(_ start: Double, _ length: Double) -> Double {
            sin(min(max((p - start) / length, 0), 1) * .pi)
        }
        switch habit {
        case .lookAround:
            // To one side, hold, to the other, hold, back.
            let first = hold(0.12, 0.42, 0.12)
            let second = ease((p - 0.42) / 0.12) * (1 - ease((p - 0.84) / 0.16))
            let look = side * (first - second)
            m.gazeX = look >= 0 ? 0.9 : -0.9
            m.gazeY = -0.15
            m.gazeWeight = abs(look)
            m.tilt = 0.035 * look
            m.dx = 0.025 * look
            m.turn = 0.4 * look
        case .stretch:
            let rise = hold(0.4, 0.62, 0.2)
            let settle = p > 0.82 ? sin(.pi * (p - 0.82) / 0.18) : 0
            m.sy = 1 + 0.1 * rise - 0.05 * settle
            m.sx = 1 - 0.05 * rise + 0.03 * settle
            m.dy = -0.05 * rise
            m.blink = ease((p - 0.12) / 0.15) * (1 - ease((p - 0.66) / 0.12))
        case .rock:
            let swing = sin(2 * .pi * 2 * p) * sin(.pi * p)
            m.tilt = 0.07 * swing * side
            m.dx = 0.02 * swing * side
            m.gazeY = -0.5
            m.gazeWeight = sin(.pi * p)
        case .bounce:
            let air = abs(sin(2 * .pi * p))
            m.dy = -0.12 * air
            m.sy = 1 + 0.03 * air
            m.sx = 1 - 0.02 * air
            m.lift = 0.4 * air
            m.fire = 0.15 * air
        case .ripple:
            m.gazeY = -0.9
            m.gazeWeight = hold(0.15, 0.5, 0.2)
            m.drip = min(max((p - 0.12) / 0.18, 0), 1)
            let since = p - 0.30
            if since > 0 {
                let ring = exp(-since * 7) * sin(min(since * 16, .pi * 3))
                m.sy = 1 - 0.10 * ring
                m.blink = ease(since / 0.04) * (1 - ease((since - 0.08) / 0.10))
                m.stir = 0.05 * exp(-since * 4)
            }
        case .speck:
            let look = hold(0.08, 0.86, 0.12)
            let a = p * 5.2 * side
            m.gazeX = 0.85 * sin(a)
            m.gazeY = -0.55 * cos(a * 0.9)
            m.gazeWeight = look
            m.turn = 0.30 * sin(a) * look
            m.tilt = 0.05 * sin(a) * look
            m.eyeScale = 1 + 0.06 * look
            m.blink = blink(0.80, 0.06)
        case .melt:
            let down = hold(0.32, 0.66, 0.20)
            m.sy = 1 - 0.29 * down
            m.blink = 0.62 * ease((p - 0.1) / 0.25) * (1 - ease((p - 0.70) / 0.12))
            m.gazeY = 0.5
            m.gazeWeight = down
            if p > 0.82 {
                let back = (p - 0.82) / 0.18
                m.sy = 1 + 0.09 * sin(back * .pi * 2) * (1 - back)
            }
        case .jiggle:
            let left = 1 - p
            m.tilt = 0.17 * sin(2 * .pi * 5 * p) * left * ease(p / 0.08) * side
            m.sy = 1 + 0.10 * sin(2 * .pi * 5 * p + 1) * left
        case .followFish:
            let look = hold(0.08, 0.9, 0.1)
            let a = 2 * .pi * p * side
            let up = pow(sin(a), 4)
            // It lost it: it looks the other way with wide eyes.
            let lost = ease((p - 0.66) / 0.05) * (1 - ease((p - 0.86) / 0.06))
            let aside = abs(sin(a)) > 0.2 ? lost : 0
            let along: Double = 0.60 * sin(a)
            let height: Double = -0.40 + 0.34 * up
            m.visit = [along, height, look]
            m.gazeX = sin(a) * (1 - 1.7 * aside)
            let onFish: Double = 0.75 - 0.5 * up
            m.gazeY = onFish + (-0.5 - onFish) * lost
            m.gazeWeight = look
            m.tilt = 0.03 * sin(a) * look
            m.turn = 0.35 * sin(a) * look
            m.eyeScale = 1 + 0.12 * lost
            m.blink = max(blink(0.655, 0.035), blink(0.80, 0.04))
        case .bubble:
            let blow = hold(0.12, 0.8, 0.15)
            m.gazeY = -0.7
            m.gazeWeight = blow
            m.mouth = blow > 0.1 ? 0.75 * blow : nil
            m.stir = 0.01 * blow
            m.sy = 1 + 0.03 * blow * sin(p * 40)
        case .dart:
            func path(_ p: Double) -> Double {
                let away: Double = -0.30 * ease(p / 0.13)
                let across: Double = 0.62 * ease((p - 0.34) / 0.16)
                let home: Double = -0.32 * ease((p - 0.72) / 0.13)
                return side * (away + across + home)
            }
            let speed = (path(p + 0.012) - path(p - 0.012)) / 0.024
            m.dx = path(p)
            m.tilt = min(max(speed * 0.075, -0.30), 0.30)
            // The eyes get there first.
            let ahead: Double = (path(p + 0.10) - m.dx) * 4 + m.dx * 1.6
            m.gazeX = min(max(ahead, -1), 1)
            m.gazeWeight = hold(0.06, 0.9, 0.1)
            m.fire = 0.55 * min(abs(speed) * 0.35, 1)
            m.sy = 1 - 0.05 * min(abs(speed) * 0.3, 1)
            m.blink = blink(0.60, 0.08)
        case .flicker:
            let much = sin(.pi * p)
            m.dx = 0.025 * sin(p * 70) * much
            m.fire = 0.5 * sin(p * 31) * much
            m.stir = 0.05 * much
        case .flare:
            let low = hold(0.28, 0.30, 0.05)
            m.sy = 1 - 0.08 * low
            m.fire = -0.35 * low
            if p > 0.32 {
                let since = (p - 0.32) / 0.68
                let burst = exp(-since * 3.2) * ease(since / 0.05)
                m.fire = burst
                m.sy = 1 + 0.13 * burst
                m.eyeScale = 1 + 0.22 * burst
                m.gazeY = -0.9
                m.gazeWeight = burst
            }
        case .doff:
            let lifted = hold(0.22, 0.66, 0.2)
            m.doff = lifted
            m.smile = lifted
            m.pitch = 0.8 * lifted
            m.gazeY = 0.3
            m.gazeWeight = 0.6 * lifted
            m.sy = 1 - 0.03 * lifted
        case .groove:
            let on = hold(0.1, 0.88, 0.12)
            let beat = sin(2 * .pi * 5 * p)
            m.tilt = 0.09 * beat * on
            m.dy = 0.03 * abs(beat) * on
            m.sy = 1 - 0.035 * abs(beat) * on
            m.blink = 0.95 * ease((p - 0.08) / 0.08) * (1 - ease((p - 0.86) / 0.08))
        case .peer:
            let look = hold(0.18, 0.78, 0.2)
            m.pitch = 0.9 * look
            m.gazeX = 0.3 * side
            m.gazeY = -0.8
            m.gazeWeight = look
            m.eyeScale = 1 + 0.08 * look
        case .pose:
            let tall = hold(0.15, 0.82, 0.18)
            m.sy = 1 + 0.08 * tall
            let one: Double = 0.8 * ease((p - 0.1) / 0.15)
            let other: Double = -1.6 * ease((p - 0.45) / 0.15)
            let home: Double = 0.8 * ease((p - 0.82) / 0.18)
            m.turn = side * (one + other + home)
            m.pitch = -0.25 * tall
            m.gazeY = -0.2
            m.gazeWeight = 0.5 * tall
        case .shiver:
            let cold = hold(0.1, 0.7, 0.3)
            m.dx = 0.02 * sin(p * 95) * cold
            m.sy = 1 - 0.05 * cold
            m.blink = 0.5 * cold
        case .bow:
            let down = hold(0.3, 0.6, 0.3)
            m.pitch = 1.1 * down
            m.sy = 1 - 0.05 * down
            m.gazeY = 0.5
            m.gazeWeight = down
            m.blink = 0.95 * ease((p - 0.2) / 0.1) * (1 - ease((p - 0.6) / 0.1))
        case .glance:
            let look = hold(0.12, 0.8, 0.18)
            m.gazeX = CreatureCompanion.side.x
            m.gazeY = CreatureCompanion.side.y
            m.gazeWeight = look
            m.turn = 0.42 * look
            m.tilt = 0.05 * look
        }
        return m
    }

    /// What it does because of who is beside it, on top of its own: the stronger look wins.
    mutating func add(_ other: CreatureMotion) {
        dx += other.dx
        dy += other.dy
        sx *= other.sx
        sy *= other.sy
        tilt += other.tilt
        turn += other.turn
        pitch += other.pitch
        blink = max(blink, other.blink)
        eyeScale *= other.eyeScale
        if other.gazeWeight > gazeWeight {
            gazeX = other.gazeX
            gazeY = other.gazeY
            gazeWeight = other.gazeWeight
        }
    }

    static func ease(_ x: Double) -> Double {
        let c = min(max(x, 0), 1)
        return c * c * (3 - 2 * c)
    }
}
