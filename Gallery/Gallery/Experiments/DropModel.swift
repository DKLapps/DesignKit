//
//  DropModel.swift
//  DesignKit Gallery
//
//  The glass "Drop" probe: what moves it. A soft body on springs (squash, lean, twist, a
//  finger's dent, a tap's ripple, a hop), seven soft lights that go round inside the glass and
//  Ten's swarm among them. The skins (DropSkin) move by the same springs with their own numbers;
//  the bowl's water and fish are in DropWater. Plain numbers: no Metal, no
//  views. The world's y points up; the body is a sphere of radius 1 round `center`.
//

import Foundation
import simd

/// What the Drop shows; the moods of today's `ParticleCreature` that the probe carries over.
enum DropMood: String, CaseIterable, Identifiable {
    case idle, listening, thinking, answering, happy, celebrating, surprised, love, proud, worried, sad, asleep
    /// Three quick taps.
    case dizzy
    /// The coin it was given, as the swarm draws it: ₸.
    case glyph

    var id: String { rawValue }
    var title: String { rawValue.capitalized }

    /// The moods the screen offers; the other two come from a touch and a coin.
    static let offered: [DropMood] = allCases.filter { $0 != .dizzy && $0 != .glyph }

    enum Entrance { case nudge, hop, pop, flinch }

    var entrance: Entrance {
        switch self {
        case .happy, .celebrating: return .hop
        case .surprised, .love, .proud: return .pop
        case .worried: return .flinch
        default: return .nudge
        }
    }

    var squash: Float {
        switch self {
        case .listening, .proud: return 0.05
        case .thinking: return 0.03
        case .surprised: return 0.13
        case .worried: return -0.05
        case .sad: return -0.15
        case .asleep: return -0.12
        default: return 0
        }
    }

    /// To the side, and towards the viewer.
    var lean: SIMD2<Float> {
        switch self {
        case .listening: return [0.10, 0.10]
        case .thinking: return [-0.12, 0]
        case .sad: return [0, 0.16]
        default: return .zero
        }
    }

    /// Where it looks by itself; `nil`: here and there.
    var look: SIMD2<Float>? {
        switch self {
        case .thinking: return [-0.13, 0.13]
        case .sad: return [0, -0.07]
        case .asleep, .dizzy: return .zero
        default: return nil
        }
    }

    var breath: Float {
        switch self {
        case .listening, .worried: return 0.012
        case .thinking, .celebrating, .proud: return 0.03
        case .happy: return 0.05
        case .surprised: return 0.01
        case .asleep: return 0.045
        default: return 0.021
        }
    }

    var isSlow: Bool { self == .sad || self == .asleep }

    /// How lively the glass wall is.
    func waves(voice: Float) -> Float {
        switch self {
        case .celebrating: return 0.034
        case .answering: return 0.018 + 0.014 * voice
        case .listening: return 0.014 + 0.016 * voice
        case .worried: return 0.024
        case .asleep: return 0.005
        case .sad: return 0.006
        case .thinking: return 0.02
        default: return 0.012
        }
    }

    /// How fast the lights go round.
    var turn: Float {
        switch self {
        case .thinking: return 1.5
        case .celebrating: return 1.7
        case .happy: return 0.9
        case .listening: return 0.6
        case .worried: return 1.1
        case .asleep: return 0.12
        case .sad: return 0.2
        default: return 0.55
        }
    }

    /// The four colours of the glass and what is in it, 0…255.
    var tones: [SIMD3<Float>] {
        switch self {
        case .idle: return [[124, 108, 255], [64, 214, 255], [255, 112, 190], [176, 160, 255]]
        case .listening: return [[96, 150, 255], [64, 228, 255], [150, 124, 255], [205, 196, 255]]
        case .thinking: return [[124, 108, 255], [70, 200, 255], [230, 110, 220], [176, 160, 255]]
        case .answering: return [[124, 108, 255], [150, 140, 255], [106, 92, 255], [176, 170, 255]]
        case .happy, .celebrating: return [[46, 214, 150], [255, 214, 90], [90, 236, 180], [60, 200, 230]]
        case .surprised, .dizzy: return [[90, 200, 255], [200, 230, 255], [130, 160, 255], [170, 240, 255]]
        case .love: return [[206, 52, 140], [255, 150, 196], [140, 62, 190], [255, 190, 215]]
        case .proud: return [[118, 92, 226], [255, 202, 96], [160, 96, 230], [255, 226, 150]]
        case .worried: return [[245, 158, 40], [255, 186, 80], [255, 138, 70], [255, 214, 130]]
        case .sad: return [[110, 140, 210], [90, 120, 190], [140, 160, 220], [80, 110, 170]]
        case .asleep: return [[120, 116, 190], [100, 130, 200], [150, 140, 210], [90, 100, 170]]
        case .glyph: return [[84, 76, 214], [170, 146, 255], [132, 84, 226], [255, 214, 120]]
        }
    }
}

// MARK: - Small numbers

enum DropMath {
    static let tau = Float.pi * 2

    static func clamp(_ x: Float, _ low: Float, _ high: Float) -> Float { min(high, max(low, x)) }
    static func mix(_ a: Float, _ b: Float, _ t: Float) -> Float { a + (b - a) * t }
    static func smooth(_ x: Float) -> Float {
        let t = clamp(x, 0, 1)
        return t * t * (3 - 2 * t)
    }
    static func fraction(_ x: Float) -> Float { x - x.rounded(.down) }
    /// 0…1 from a number, the same every time.
    static func hash(_ x: Double) -> Float {
        let v = sin(x * 12.9898 + 4.1) * 43758.5453
        return Float(v - v.rounded(.down))
    }
    /// Two beats and a pause.
    static func heartbeat(_ t: Float) -> Float {
        let first: Float = pow(max(0, sin(t * 7)), 8)
        let second: Float = pow(max(0, sin(t * 7 - 0.9)), 8)
        return first + 0.6 * second
    }
}

struct DropSpring {
    var x: Float
    var v: Float = 0
    var to: Float
    let stiffness: Float
    let damping: Float

    init(_ x: Float = 0, stiffness: Float, damping: Float) {
        self.x = x
        self.to = x
        self.stiffness = stiffness
        self.damping = damping
    }

    mutating func step(_ dt: Float) {
        v += (-(x - to) * stiffness - v * damping) * dt
        x += v * dt
    }

    mutating func set(_ value: Float) {
        x = value
        to = value
        v = 0
    }
}

/// The same "random" numbers every run, so two runs of the measurement do the same work.
private struct DropRandom {
    private var seed: Int = 7
    mutating func next() -> Float {
        seed = (seed * 16807) % 2147483647
        return Float(seed) / 2147483647
    }
}

// MARK: - The swarm

/// One particle: its place on the sphere of the swarm, and where it is now.
struct DropBit {
    let index: Int
    let unit: SIMD3<Float>
    let angle: Float
    let phase: Float
    let q: Float
    let u: Float
    let layer: Float
    let pull: Float
    /// Its place among the thinking rings' comets, if it is one.
    let comet: Comet?
    var p: SIMD3<Float>
    var v: SIMD3<Float> = .zero

    struct Comet {
        let ring: Int
        let offset: Float
        /// 0 for the head, then the tail.
        let place: Int
    }

    static func swarm(_ count: Int) -> [DropBit] {
        let golden = Float.pi * (3 - Float(5).squareRoot())
        return (0..<count).map { i in
            let y = 1 - Float(i) / Float(count - 1) * 2
            let r = max(0, 1 - y * y).squareRoot()
            let angle = Float(i) * golden
            let unit = SIMD3<Float>(cos(angle) * r, y, sin(angle) * r)
            let phase = Float((i * 9301 + 49297) % 233280) / 233280
            return DropBit(
                index: i,
                unit: unit,
                angle: angle.truncatingRemainder(dividingBy: DropMath.tau * 100),
                phase: phase,
                q: DropMath.hash(Double(i) * 1.37),
                u: DropMath.hash(Double(i) * 2.91 + 5),
                layer: i % 5 == 4 ? 0.62 : 1,
                pull: 40 + 70 * DropMath.fraction(phase * 5.1),
                comet: comet(i, count),
                p: unit * 0.8
            )
        }
    }

    private static func comet(_ i: Int, _ count: Int) -> Comet? {
        let stride = max(12, count / 8)
        let place = i % stride - 1
        guard place >= 0, place < 4 else { return nil }
        let group = i / stride
        let groups = (count - 2) / stride + 1
        let ring = group % 3
        let perRing = max(1, (groups - ring + 2) / 3)
        return Comet(ring: ring, offset: Float(group / 3) / Float(perRing) * DropMath.tau, place: place)
    }
}

// MARK: - The body

final class DropModel {
    static let center: Float = 1.06

    /// Which body it is, and that body's numbers.
    let skin: DropSkin
    let build: DropSkin.Build
    private static let hopSpeed: Float = 2.6

    struct Coin {
        enum Stage { case none, falling, inside }
        var stage: Stage = .none
        var y: Float = 0
        var v: Float = 0
        var spin: Float = 0
        var time: Float = 0
        /// How much of it is there yet: the slime's coin melts.
        var size: Float = 1
        /// It became light, or lies in the bowl: nothing of the metal is drawn any more.
        var isGone = false
        /// The body has had it.
        var isDone = false
    }

    struct Light {
        var p: SIMD3<Float>
        var v: SIMD3<Float> = .zero
        var radius: Float = 0
    }

    private(set) var time: Float = 0
    private(set) var mood: DropMood = .idle
    /// When the mood began.
    private(set) var moodStart: Float = 0
    /// No movement: the pose and the face go straight to where they end.
    var isStill = false {
        didSet { if isStill { settle() } }
    }

    private(set) var squash: DropSpring
    private(set) var leanX: DropSpring
    private(set) var leanZ: DropSpring
    private(set) var twist: DropSpring
    private(set) var wobble: [DropSpring]
    private(set) var dent: DropSpring
    private(set) var dentDirection: SIMD3<Float> = [0, 0, 1]
    private(set) var ripple: SIMD3<Float> = [0, 0, 1]
    private(set) var ripplePhase: Float = 0
    private(set) var rippleHeight: Float = 0
    private(set) var y: Float = 0
    private var vy: Float = 0
    var yaw: Float = 0
    private var yawSpeed: Float = 0
    private(set) var elevation: Float = 0.1
    private var restingFor: Float = 9
    private(set) var isHeld = false
    private(set) var isDragging = false
    private var gazeX = DropSpring(stiffness: 120, damping: 18)
    private var gazeY = DropSpring(stiffness: 120, damping: 18)
    /// Where a finger is, for the eyes to follow.
    var look: SIMD2<Float>?
    private var wander: SIMD2<Float> = .zero
    private var nextWander: Float = 2
    private(set) var voice: Float = 0
    private(set) var touch = DropSpring(stiffness: 90, damping: 14)
    private(set) var coin = Coin()
    private var goldStart: Float = -10
    private(set) var gold: SIMD2<Float> = .zero
    private(set) var tones: [SIMD3<Float>]
    private(set) var lights: [Light]
    private(set) var liveliness: Float = 0.012
    /// The light in the middle of the slime and the flame.
    private(set) var glow = DropSpring(0.55, stiffness: 60, damping: 9)
    /// How high the flame stands.
    private(set) var flame: Float = 0.96
    /// What lives in the bowl.
    var water = DropWater()
    private var turning: Float = 0
    private(set) var bits: [DropBit]
    /// When it was last tapped, for the blink.
    private(set) var poke: Float = -100
    private(set) var face = DropFace.of(.idle)
    private(set) var faceBefore: DropFace?
    private var taps: [Float] = []
    private var revertAt: Float = 0
    private var happyAt: Float = 0
    private var nextJump: Float = 0
    private var hopIn: Float = 0
    private var hopPower: Float = 1
    private var random = DropRandom()

    /// - Parameter particles: How many the swarm has; the skin's own number when `nil`.
    init(skin: DropSkin = .drop, particles: Int? = nil) {
        self.skin = skin
        let build = skin.build
        self.build = build
        let k = build.stiffness
        let c = build.damping
        squash = DropSpring(stiffness: k, damping: c)
        // The lean and the twist are one for all skins.
        leanX = DropSpring(stiffness: 175, damping: 10.4)
        leanZ = DropSpring(stiffness: 175, damping: 10.4)
        twist = DropSpring(stiffness: 200, damping: 10.4)
        wobble = [DropSpring](repeating: DropSpring(stiffness: k * 1.15, damping: c * 0.75), count: 3)
        dent = DropSpring(stiffness: k * 1.5, damping: c * 1.5)
        bits = DropBit.swarm(particles ?? build.particles)
        tones = skin.tones(.idle).map { $0 / 255 }
        lights = (0..<7).map { i in Light(p: [cos(Float(i)) * 0.4, 0, sin(Float(i)) * 0.4]) }
    }

    /// How many of the swarm's particles there are; a new number starts the swarm again.
    var particles: Int {
        get { bits.count }
        set {
            guard newValue != bits.count else { return }
            bits = DropBit.swarm(newValue)
            if isStill { settle() }
        }
    }

    // MARK: What it is told

    /// Shows `new`; after `hold` seconds back to idle (0: it stays).
    func show(_ new: DropMood, hold: Float = 0) {
        revertAt = hold > 0 ? time + hold : 0
        guard new != mood else { return }
        faceBefore = isStill ? nil : currentFace
        mood = new
        moodStart = time
        face = DropFace.of(new)
        if isStill {
            settle()
            return
        }
        switch new.entrance {
        case .hop:
            hop(1)
        case .pop:
            squash.v += 3.2
            wobble[2].v += 1.2
        case .flinch:
            leanZ.v -= 5
            wobble[1].v += 2.6
        case .nudge:
            squash.v -= 0.9
            wobble[0].v += 0.7
        }
        nextJump = 0
    }

    func press(_ direction: SIMD3<Float>) {
        isHeld = true
        dentDirection = direction
        dent.to = 0.34 * build.softness
        restingFor = 0
        if mood == .asleep { show(.surprised, hold: 2.2) }
    }

    /// The finger went on over the glass without turning it.
    func slide(to direction: SIMD3<Float>) {
        dentDirection = direction
    }

    func drag(_ dx: Float, _ dy: Float) {
        isHeld = true
        isDragging = true
        dent.to = 0.12 * build.softness
        yaw += dx
        yawSpeed = DropMath.mix(yawSpeed, dx * 60, 0.35)
        elevation = DropMath.clamp(elevation + dy, -0.02, 0.75)
        restingFor = 0
    }

    func release(tap: Bool) {
        if tap { poke = time }
        isHeld = false
        dent.to = 0
        restingFor = 0
        if !isDragging && !isStill {
            startRipple(dentDirection, 0.05)
            squash.v += 1.6
            wobble[0].v += 1.3 * (dentDirection.x == 0 ? 0.2 : dentDirection.x)
            wobble[1].v += 1.6 * dentDirection.x
        }
        if tap {
            taps = taps.filter { time - $0 < 1.2 } + [time]
            if taps.count >= 3 {
                taps = []
                show(.dizzy, hold: 2.6)
                if !isStill { yawSpeed += 9 }
            } else if mood == .idle || mood == .happy {
                show(.happy, hold: 1.6)
            }
        }
        isDragging = false
    }

    /// Drops a coin into it.
    func feed() {
        guard coin.stage == .none, water.sinking == nil else { return }
        if isStill {
            if skin == .tank { water.layCoin() }
            show(.happy)
            return
        }
        coin = Coin(stage: .falling, y: 3.7, v: -0.4)
        look = nil
    }

    private func hop(_ power: Float) {
        guard y <= build.floating + 0.02 else { return }
        squash.v -= 3.4
        hopIn = 0.11
        hopPower = power
    }

    private func startRipple(_ direction: SIMD3<Float>, _ height: Float) {
        ripple = direction
        ripplePhase = 0
        rippleHeight = height * build.softness
    }

    // MARK: Still

    private func settle() {
        tones = skin.tones(mood).map { $0 / 255 }
        squash.set(mood.squash)
        leanX.set(mood.lean.x)
        leanZ.set(mood.lean.y)
        twist.set(0)
        dent.set(0)
        for i in wobble.indices { wobble[i].set(0) }
        rippleHeight = 0
        y = build.floating
        vy = 0
        gazeX.set(mood.look?.x ?? 0)
        gazeY.set(mood.look?.y ?? 0)
        touch.set(0)
        faceBefore = nil
        liveliness = 0
        gold = .zero
        coin = Coin()
        glow.set(mood.glow)
        flame = mood.flame
        if skin == .tank { water.settle(mood) }
        moveLights(0)
        for i in bits.indices {
            bits[i].p = place(of: bits[i], at: 3)
            bits[i].v = .zero
        }
    }

    // MARK: Time

    func step(_ dt: Float) {
        if isStill {
            time += dt
            if !isHeld { yaw *= exp(-dt * 2) }
            if revertAt > 0, time > revertAt { show(.idle) }
            return
        }
        var left = min(dt, 0.05)
        while left > 0.00001 {
            let part = min(left, 1 / 120)
            tick(part)
            left -= part
        }
    }

    private func tick(_ dt: Float) {
        time += dt
        let t = time
        if revertAt > 0, t > revertAt { show(.idle) }
        if happyAt > 0, t > happyAt {
            happyAt = 0
            show(.happy, hold: 2)
        }

        let ease = 1 - exp(-dt * 5.5)
        let target = skin.tones(mood)
        for i in tones.indices { tones[i] += (target[i] / 255 - tones[i]) * ease }

        voice = mood == .listening || mood == .answering
            ? 0.5 + 0.5 * sin(t * 7.3) * sin(t * 3.1 + 1) : voice * 0.95
        let pace: Float = mood.isSlow ? 1.35 : 2.2
        squash.to = mood.squash + sin(t * pace) * mood.breath
        if mood == .listening { squash.to += (voice - 0.5) * 0.09 }
        if isHeld, !isDragging { squash.to -= 0.05 }
        var side = mood.lean.x + gazeX.x * 0.35
        if mood == .happy { side += sin(t * 4.4) * 0.13 }
        if mood == .dizzy { side += sin(t * 5) * 0.28 }
        if mood == .worried { side += sin(t * 31) * 0.05 }
        leanX.to = side * 0.6
        leanZ.to = mood.lean.y + (mood == .dizzy ? cos(t * 5) * 0.2 : 0)
        wobble[0].to = mood == .thinking ? sin(t * 2.6) * 0.05 : 0
        wobble[1].to = mood == .thinking ? cos(t * 2.1) * 0.05 : 0

        moveUp(dt)
        turnRound(dt)

        squash.step(dt)
        squash.x = DropMath.clamp(squash.x, -0.42, 0.45)
        leanX.step(dt)
        leanZ.step(dt)
        twist.step(dt)
        dent.step(dt)
        glow.to = mood.glow
        glow.step(dt)
        flame += (mood.flame - flame) * (1 - exp(-dt * 2.4))
        for i in wobble.indices { wobble[i].step(dt) }
        ripplePhase += dt * 17
        rippleHeight *= exp(-dt * 3.4)

        lookRound(dt)
        moveCoin(dt)

        touch.to = isHeld && !isDragging ? 1 : 0
        touch.step(dt)
        let since = t - goldStart
        gold = since < 2.2 ? [since * 0.75, exp(-since * 1.5) * min(1, since * 8)] : .zero

        moveLights(dt)
        if skin == .tank { moveWater(dt) }
        moveBits(dt)
    }

    private func moveWater(_ dt: Float) {
        let landed = water.step(dt, DropWater.Around(
            time: time, mood: mood, bodyY: y, falling: vy, leanX: leanX.x, leanSpeed: leanX.v,
            yawSpeed: yawSpeed, touch: DropMath.clamp(touch.x, 0, 1), finger: dentDirection
        ))
        if landed {
            goldStart = time
            show(.glyph)
            happyAt = time + 2.4
        }
    }

    /// The hop, the fall and the float over the ground.
    private func moveUp(_ dt: Float) {
        if hopIn > 0 {
            hopIn -= dt
            if hopIn <= 0 {
                vy = Self.hopSpeed * hopPower
                squash.v += 4.4
            }
        }
        var rest = build.floating > 0 ? build.floating + sin(time * 1.5) * 0.035 : 0
        if mood.squash < -0.08 { rest -= build.floating * 0.7 }
        if vy != 0 || y > rest + 0.05 {
            vy -= 9.4 * dt
            y += vy * dt
            if y <= rest, vy < 0 {
                let hit = -vy
                y = rest
                vy = 0
                squash.v -= hit * 1.55 * build.softness
                wobble[2].v += hit * 0.5
            }
        } else {
            y += (rest - y) * (1 - exp(-dt * 6))
        }
        if mood == .celebrating {
            nextJump -= dt
            if nextJump < 0, vy == 0 {
                nextJump = 1.05
                hop(0.92)
            }
        }
    }

    /// A spin that runs out, the top late behind it, and home to face the person.
    private func turnRound(_ dt: Float) {
        let before = yawSpeed
        if isHeld {
            yawSpeed *= exp(-dt * 8)
        } else {
            restingFor += dt
            yaw += yawSpeed * dt
            yawSpeed *= exp(-dt * 1.7)
            if restingFor > 1.4 {
                let home = (yaw / DropMath.tau).rounded() * DropMath.tau
                yawSpeed += (-(yaw - home) * 13 - yawSpeed * 4.5) * dt
                elevation += (0.1 - elevation) * (1 - exp(-dt * 1.6))
            }
        }
        twist.to = DropMath.clamp(-yawSpeed * 0.10 * build.softness, -0.9, 0.9)
        twist.v += (yawSpeed - before) * -0.05
    }

    private func lookRound(_ dt: Float) {
        nextWander -= dt
        if nextWander < 0 {
            nextWander = 1.6 + random.next() * 2.8
            if random.next() < 0.45 {
                wander = .zero
            } else {
                let wx = (random.next() - 0.5) * 0.22
                let wy = (random.next() - 0.45) * 0.14
                wander = SIMD2(wx, wy)
            }
        }
        var goal = mood.look ?? wander
        if let look, mood != .asleep { goal = look }
        if coin.stage == .falling { goal = [0, DropMath.clamp((coin.y - 1.4) * 0.16, 0, 0.22)] }
        gazeX.to = goal.x
        gazeY.to = goal.y
        gazeX.step(dt)
        gazeY.step(dt)
    }

    /// It falls and goes through the wall. What then is the skin's: the glass and the flame turn
    /// it into light at once, the slime swallows and melts it, in the bowl it sinks to the sand.
    /// The swarm draws ₸ for it.
    private func moveCoin(_ dt: Float) {
        guard coin.stage != .none else { return }
        coin.time += dt
        if coin.stage == .falling {
            coin.spin += dt * 7
            coin.v -= 7.5 * dt
            coin.y += coin.v * dt
            let top = y + (Self.center + build.top) * (1 + squash.x)
            if coin.y < top + 0.10 { coinMeetsBody() }
        } else {
            coin.spin += dt * 3.2
            let goal = y + (Self.center - 0.36) * (1 + squash.x)
            coin.v += ((goal - coin.y) * 9 - coin.v * 3.4) * dt
            coin.y += coin.v * dt
            if coin.time > 0.62 { coin.size = 1 - DropMath.smooth((coin.time - 0.62) / 0.36) }
            if coin.time > 0.95, !coin.isDone {
                coin.isDone = true
                if skin == .slime {
                    goldStart = time
                    squash.v += 1.8
                    glow.v += 9
                    show(.glyph)
                    happyAt = time + 2.6
                } else if mood == .glyph {
                    squash.v += 1.6
                    glow.v += 9
                    happyAt = time + 2.4
                }
            }
        }
        if coin.stage == .inside, coin.time > 1.4 { coin = Coin() }
    }

    private func coinMeetsBody() {
        coin.stage = .inside
        coin.time = 0
        coin.v = -1.9
        dentDirection = [0, 1, 0]
        dent.v += 9 * build.softness
        squash.v -= 3.4 * build.softness
        startRipple([0, 1, 0], 0.075)
        wobble[2].v += 1.4
        switch skin {
        case .drop, .spark:
            coin.isGone = true
            goldStart = time
            show(.glyph)
        case .slime:
            break
        case .tank:
            water.take(coinAt: coin.y)
            coin = Coin()
        }
    }

    // MARK: Inside the glass

    func point(_ x: Float, _ y: Float, _ z: Float) -> SIMD3<Float> { SIMD3(x, y, z) }

    private func moveLights(_ dt: Float) {
        let t = time
        let held = DropMath.clamp(touch.x, 0, 1)
        let wave: Float = isStill ? 0 : (skin == .tank ? mood.waterWaves : mood.waves(voice: voice))
        liveliness += (wave - liveliness) * (1 - exp(-dt * 4))
        turning += dt * mood.turn
        if skin == .slime { moveBubbles() }
        guard skin == .drop else { return }
        let radii: [Float] = [0.40, 0.33, 0.29, 0.25, 0.22, 0.17, 0.12]
        let towards: [Float] = [0.70, 0.62, 0.46]
        for i in lights.indices {
            let n = Float(i)
            let own = DropMath.hash(Double(i) * 3.7 + 1)
            let a: Float = n / 7 * DropMath.tau + turning * (0.8 + 0.25 * own)
            let ca: Float = cos(a)
            let sa: Float = sin(a)
            let reach: Float = 0.50 + 0.10 * sin(turning * 0.9 + n * 2)
            let height: Float = sin(a + 0.6) * 0.42 + 0.10 * sin(turning * 1.3 + n)
            var goal = point(ca * reach, height, sa * reach * 0.8 - 0.12)
            var radius = radii[i]
            switch mood {
            case .listening:
                let beat = sin(t * 9 + n * 1.3)
                radius *= 0.92 + 0.26 * voice * beat * beat
            case .thinking:
                goal = point(ca * 0.62, sa * 0.36 + 0.16 * cos(a * 2), sa * 0.46)
                radius *= 0.72
            case .celebrating:
                let bounce: Float = abs(sin(t * 3.2 + n * 0.9))
                goal = point(ca * 0.62, -0.45 + bounce * 1.05, sa * 0.5)
                radius *= 0.82
            case .happy:
                goal.y += 0.12 * abs(sin(t * 4.2 + n))
            case .love:
                goal = point(ca * 0.46, sa * 0.40, -0.15)
                radius *= 1.05 + 0.10 * pow(max(0, sin(t * 7)), 6)
            case .worried:
                goal = point(goal.x * 0.75 + 0.03 * sin(t * 31 + n), goal.y * 0.7 - 0.1, goal.z * 0.8)
                radius *= 0.85
            case .surprised:
                goal *= 1.35
                radius *= 0.8
            case .sad, .asleep:
                goal = point(ca * 0.52, -0.60 + 0.06 * sin(turning + n), sa * 0.40)
                radius *= 0.78
            case .glyph:
                goal = point(ca * 0.72, sa * 0.72, -0.35)
                radius *= 0.72
            default:
                break
            }
            if held > 0.01, i < 3 { goal += (dentDirection * towards[i] - goal) * held * 0.5 }
            if dt > 0 {
                let pull: Float = 26
                let drag = 2 * pull.squareRoot() * 0.7
                lights[i].v += ((goal - lights[i].p) * pull - lights[i].v * drag) * dt
                lights[i].p += lights[i].v * dt
                lights[i].radius += (radius - lights[i].radius) * (1 - exp(-dt * 8))
            } else {
                lights[i].p = goal
                lights[i].v = .zero
                lights[i].radius = radius
            }
        }
    }

    /// The slime's bubbles: up slowly through the jelly, gone by its crown.
    private func moveBubbles() {
        let sizes: [Float] = [0.115, 0.075, 0.095, 0.05, 0.065, 0.085, 0.045]
        let pace: Float
        switch mood {
        case .sad, .asleep: pace = 0.02
        case .celebrating: pace = 0.22
        case .thinking: pace = 0.12
        default: pace = 0.055
        }
        for i in lights.indices {
            let n = Double(i)
            let own: Float = 0.6 + 0.8 * DropMath.hash(n * 9.1)
            let f = DropMath.fraction(DropMath.hash(n * 3.7 + 1) + time * pace * own)
            let a: Float = Float(i) * 2.4 + 0.4 * sin(time * 0.6 + Float(i))
            let reach: Float = (0.30 + 0.38 * DropMath.hash(n * 5.3)) * (1 - 0.45 * f)
            lights[i].p = point(cos(a) * reach, 1.16 * f - 0.88, sin(a) * reach * 0.85)
            lights[i].radius = sizes[i] * DropMath.smooth(f / 0.12) * DropMath.smooth((1 - f) / 0.15)
        }
    }

    private func moveBits(_ dt: Float) {
        let isThinking = mood == .thinking
        let isFree = skin == .spark || skin == .tank
        let drag: Float = isFree ? 18 : (isThinking ? 20 : 8.5)
        let held = touch.x
        let since = time - poke
        let tapped = since >= 0 && since < 0.12
        let isWide = mood == .answering || mood == .celebrating
        let limit: Float = isWide ? (skin == .tank ? 0.93 : 1.35) : 0.95
        for i in bits.indices {
            var bit = bits[i]
            let goal = place(of: bit, at: time)
            if isFree, bit.p.y - goal.y > 0.7 {
                // It went out at the top and starts again below.
                bit.p = goal
                bit.v = .zero
            }
            let pull: Float = isFree ? 160 : (isThinking ? 190 : bit.pull)
            bit.v += ((goal - bit.p) * pull - bit.v * drag) * dt
            if held > 0.02, skin == .spark {
                // The sparks gather under the finger.
                let away = bit.p - dentDirection * 0.84
                let l = simd_length_squared(away)
                let way: Float = l.squareRoot() > 0.11 ? -1 : 1.2
                let force: Float = held * dt * 150 * exp(-l * 1.5) * way
                bit.v += away * force
            } else if held > 0.02 {
                let away = bit.p - dentDirection * 0.84
                let l = simd_length_squared(away)
                let force: Float = held * dt * 34 * exp(-l * 4) / (l.squareRoot() + 0.05)
                bit.v += away * force
            }
            if tapped {
                let away = bit.p - dentDirection * 0.8
                let l = simd_length_squared(away)
                let force: Float = dt * 160 * exp(-l * 2.4) / (l.squareRoot() + 0.15)
                bit.v += away * force
            }
            bit.p += bit.v * dt
            let r = simd_length(bit.p)
            if r > limit, skin != .spark { bit.p *= limit / r }
            bits[i] = bit
        }
    }

    /// Whether a particle draws the coin's sign.
    func isSign(_ index: Int) -> Bool { index % 3 == 0 }

    private static let ringRadius: [Float] = [0.66, 0.88, 1.06]
    private static let ringTilt: [Float] = [1.05, 0.55, 1.35]
    private static let ringSpin: [Float] = [1.6, -1.25, 1.0]
    private static let ringTurn: [Float] = [0.55, 0.8, -0.45]

    /// ₸ for the skins: its bars further apart, two rows of larger points.
    private static let largeTenge: [SIMD2<Float>] = {
        var points: [SIMD2<Float>] = []
        func bar(_ a: SIMD2<Float>, _ b: SIMD2<Float>, _ count: Int) {
            for i in 0..<count {
                let middle = a + (b - a) * (Float(i) / Float(count - 1))
                for off: Float in [-0.022, 0.022] {
                    let shift = a.x == b.x ? SIMD2<Float>(off, 0) : SIMD2<Float>(0, off)
                    points.append(middle + shift)
                }
            }
        }
        bar([-0.30, 0.23], [0.30, 0.23], 12)
        bar([-0.30, -0.02], [0.30, -0.02], 12)
        bar([0, -0.09], [0, -0.52], 9)
        return points
    }()

    /// ₸ in points, shares of the radius.
    private static let tenge: [SIMD2<Float>] = {
        var points: [SIMD2<Float>] = []
        func bar(_ a: SIMD2<Float>, _ b: SIMD2<Float>, _ count: Int) {
            for i in 0..<count {
                let middle = a + (b - a) * (Float(i) / Float(count - 1))
                for row in -1...1 {
                    let off = Float(row) * 0.035
                    let shift = a.x == b.x ? SIMD2<Float>(off, 0) : SIMD2<Float>(0, off)
                    points.append(middle + shift)
                }
            }
        }
        bar([-0.30, 0.22], [0.30, 0.22], 26)
        bar([-0.30, 0.06], [0.30, 0.06], 26)
        bar([0, 0.02], [0, -0.52], 24)
        return points
    }()

    /// Where a particle belongs: the rules of today's swarm, in real depth.
    private func place(of bit: DropBit, at t: Float) -> SIMD3<Float> {
        let i = bit.index
        let unit = bit.unit
        if mood != .glyph {
            if skin == .spark { return spark(bit, t) }
            if skin == .tank { return bubble(bit, t) }
        }
        switch mood {
        case .glyph:
            if isSign(i) {
                let q: SIMD2<Float>
                if skin == .drop {
                    let count = Self.tenge.count
                    let share: Float = DropMath.fraction(Float(i) * 0.618034)
                    q = Self.tenge[min(Int(share * Float(count)), count - 1)]
                } else {
                    // A thinner swarm spreads over the whole sign.
                    let count = Self.largeTenge.count
                    let signs = (bits.count + 2) / 3
                    let k = i / 3
                    q = Self.largeTenge[signs >= count ? k % count : k * count / signs]
                }
                let near: Float = 0.42 + 0.05 * sin(t * 2 + bit.phase * 6)
                return point(q.x * 1.15, q.y - 0.10, near)
            }
            let a = bit.angle + t * 0.3
            return point(cos(a) * 0.86, sin(a) * 0.86, (bit.q - 0.5) * 0.24)
        case .thinking:
            if bit.comet == nil, i % 5 == 0 {
                let a = t * 2.2
                let core = turned(unit, a) * 0.24
                return point(core.x, -core.y, core.z)
            }
            let ring = bit.comet?.ring ?? i % 3
            let spin = Self.ringSpin[ring]
            var radius: Float = Self.ringRadius[ring] * 0.86
            if bit.comet == nil { radius *= 1 + (bit.phase - 0.5) * 0.07 }
            let along: Float
            if let comet = bit.comet {
                let behind: Float = Float(comet.place) * 0.075
                along = comet.offset + t * spin * 1.6 + (spin < 0 ? behind : -behind)
            } else {
                along = bit.angle * 3 + t * spin * 0.15
            }
            let tilt = Self.ringTilt[ring]
            let turn = t * Self.ringTurn[ring] + Float(ring) * 2.1
            let x: Float = cos(along) * radius
            let z: Float = sin(along) * radius
            let y1: Float = -z * sin(tilt)
            let flat = turned(point(x, 0, z * cos(tilt)), turn)
            let cn: Float = cos(Float(0.32))
            let sn: Float = sin(Float(0.32))
            let y2: Float = flat.z * sn - y1 * cn
            let z2: Float = y1 * sn + flat.z * cn
            return point(flat.x, y2, z2)
        case .answering where i % 3 == 0:
            let a = Float(i) / Float(bits.count) * DropMath.tau + t * 0.9
            let radius: Float = 1.2 * (1 + (bit.phase - 0.5) * 0.08)
            let z: Float = sin(a) * radius
            let down: Float = z * sin(Float(0.36)) + sin(t * 2 + bit.phase * 6) * 0.012 + 0.05
            return point(cos(a) * radius, -down, z * cos(Float(0.36)))
        case .celebrating:
            let f = DropMath.fraction(bit.u + t * 0.5)
            let a = bit.q * DropMath.tau + t * 0.4
            let radius: Float = 0.16 + f * (0.3 + 0.8 * DropMath.fraction(bit.phase * 9.7))
            let top: Float = 1.15 + 0.85 * DropMath.fraction(bit.phase * 5.3)
            let height: Float = top * 4 * f * (1 - f * 0.92) - 0.75
            return point(cos(a) * radius, height, sin(a) * radius)
        case .sad, .asleep:
            if i % 4 != 0 {
                let radius = bit.u.squareRoot() * 0.82
                let a = bit.angle + t * 0.05
                let floor = -max(0, 0.86 - radius * radius).squareRoot()
                let height: Float = floor + bit.q * 0.16 * (1 - radius * 0.7)
                return point(cos(a) * radius, height, sin(a) * radius)
            }
            return onSphere(bit, t)
        default:
            return onSphere(bit, t)
        }
    }

    /// The flame's sparks: up through the fire, off its tip.
    private func spark(_ bit: DropBit, _ t: Float) -> SIMD3<Float> {
        let pace: Float
        let rise: Float
        switch mood {
        case .asleep: (pace, rise) = (0.10, 1.1)
        case .sad: (pace, rise) = (0.14, 1.5)
        case .celebrating: (pace, rise) = (0.62, 3.0)
        case .happy: (pace, rise) = (0.42, 2.8)
        case .worried: (pace, rise) = (0.5, 2.5)
        default: (pace, rise) = (0.27, 2.5)
        }
        let f = DropMath.fraction(bit.u + t * pace * (0.6 + 0.8 * bit.q))
        let h: Float = rise * f - 0.85
        let narrows: Float = h < 0 ? 1 : 1 + 1.1 * h + 0.5 * h * h
        var reach: Float = 0.74 / narrows * DropMath.fraction(bit.phase * 7.3).squareRoot()
        if h > 1 { reach += (h - 1) * 0.30 }
        let a: Float = bit.angle + t * (0.8 + bit.q) + h * 1.8
        let sway: Float = 0.07 * sin(t * 2.6 - h * 2.4) * max(h, 0)
        return point(cos(a) * reach + sway, h - 0.22, sin(a) * reach)
    }

    /// The bowl's bubbles: two threads from the sand to the surface, and motes in the water.
    private func bubble(_ bit: DropBit, _ t: Float) -> SIMD3<Float> {
        if bit.index % 3 == 0 {
            let f = DropMath.fraction(bit.u + t * (0.16 + 0.10 * bit.q))
            let from: SIMD2<Float> = bit.index % 2 == 1 ? [0.52, -0.12] : [-0.48, 0.10]
            let sway: Float = 0.05 * sin(f * 22 + bit.phase * 6)
            return point(from.x + sway + 0.10 * (bit.phase - 0.5), f * 1.02 - 0.60,
                         from.y + 0.12 * (bit.q - 0.5))
        }
        let a = bit.angle + t * 0.10
        let reach: Float = 0.84 * bit.u.squareRoot()
        let height: Float = 0.92 * bit.q + 0.03 * sin(t + bit.phase * 6) - 0.55
        return point(cos(a) * reach, height, sin(a) * reach)
    }

    /// Turned round the upright axis.
    private func turned(_ p: SIMD3<Float>, _ a: Float) -> SIMD3<Float> {
        let c = cos(a)
        let s = sin(a)
        return SIMD3(p.x * c + p.z * s, p.y, p.z * c - p.x * s)
    }

    private func onSphere(_ bit: DropBit, _ t: Float) -> SIMD3<Float> {
        let unit = bit.unit
        let spin: Float
        switch mood {
        case .listening: spin = 0.6
        case .asleep: spin = 0.12
        case .sad: spin = 0.15
        case .dizzy: spin = 1.2
        default: spin = 0.35
        }
        let a = t * spin
        let lean = 0.25 * sin(t * 0.3)
        let spun = turned(unit, a)
        let y: Float = spun.y * cos(lean) - spun.z * sin(lean)
        let z: Float = spun.y * sin(lean) + spun.z * cos(lean)
        var r: Float = (0.93 + 0.07 * sin(t * 1.3 + bit.phase * DropMath.tau)) * bit.layer
        switch mood {
        case .listening:
            let wave: Float = 0.65 * sin(unit.y * 10 - t * 8) + 0.35 * sin(unit.y * 6.5 + t * 5.3)
            r *= 1 + 0.17 * voice * wave
        case .worried:
            let shake: Float = DropMath.fraction(sin(t * 37 + bit.phase * 113) * 4375.85) - 0.5
            r = r * 0.80 + shake * 0.03
        case .surprised:
            r *= 1.05
        case .love:
            r *= 1 + 0.08 * DropMath.heartbeat(t)
        default:
            break
        }
        r *= 0.9
        return point(spun.x * r, -y * r, z * r)
    }

    // MARK: To the screen

    /// A point of the body to the world: the shader's `toBody`, the other way.
    private func toWorld(_ p: SIMD3<Float>) -> SIMD3<Float> {
        let a = yaw + twist.x * (p.y - 0.3)
        let c = cos(a)
        let s = sin(a)
        let sy = 1 + squash.x
        let sx = 1 / sy.squareRoot()
        let up = p.y * sy
        let k: Float = max(up, 0) * max(up, 0) * 0.32
        let x: Float = (c * p.x + s * p.z) * sx + leanX.x * k
        let z: Float = (c * p.z - s * p.x) * sx + leanZ.x * k
        return SIMD3(x, up + y, z)
    }

    /// The camera: it goes up and down with the drag, always at the body's middle.
    static let distance: Float = 6.4
    static let fieldOfView: Float = 0.272
    var cameraPlace: SIMD3<Float> {
        [0, Self.center + sin(elevation) * Self.distance, cos(elevation) * Self.distance]
    }
    var cameraUp: SIMD3<Float> { [0, cos(elevation), -sin(elevation)] }
    var cameraBack: SIMD3<Float> { [0, sin(elevation), cos(elevation)] }

    var coinFacing: SIMD3<Float> {
        simd_normalize(SIMD3<Float>(sin(coin.spin) * 0.94, 0.30, cos(coin.spin) * 0.94))
    }

    func uniforms(width: Float, height: Float, isDark: Bool, rays: Int) -> DropUniforms {
        func four(_ v: SIMD3<Float>, _ w: Float = 0) -> SIMD4<Float> { SIMD4(v, w) }
        func lamp(_ i: Int) -> SIMD4<Float> { four(lights[i].p, max(lights[i].radius, 0)) }
        let inside = skin == .tank ? water.contents(mood, isStill: isStill) : (0..<7).map(lamp)
        let there: Float = coin.stage == .none || coin.isGone ? 0 : coin.size
        var metal: SIMD4<Float> = [0, coin.y, 0, there]
        var facing = coinFacing
        var press = DropMath.clamp(dent.x, -0.25, 0.45)
        var light = max(glow.x, 0)
        if skin == .tank {
            press *= 0.25
            metal.w *= 0.62
            if let sinking = water.sinking {
                let rock: Float = 0.05 * sin(sinking.time * 5)
                metal = [rock, sinking.y, 0.10, 0.62]
                facing = sinking.facing
            }
        }
        if skin == .spark {
            let flicker: Float = isStill ? 1 : 1 + 0.05 * sin(time * 7.1) * sin(time * 4.3)
            light = mood.fire * flicker
        }
        return DropUniforms(
            view: [width, height, time, Self.fieldOfView],
            camera: four(cameraPlace),
            cameraX: [1, 0, 0, 0],
            cameraY: four(cameraUp),
            cameraZ: four(cameraBack),
            tone0: four(tones[0]),
            tone1: four(tones[1]),
            tone2: four(tones[2]),
            tone3: four(tones[3]),
            base: [0, y, 0, yaw],
            shape: [squash.x, twist.x, leanX.x, leanZ.x],
            wobble: four(point(wobble[0].x, wobble[1].x, wobble[2].x) * build.softness, liveliness),
            dent: four(dentDirection, press),
            ripple: four(ripple, ripplePhase),
            coin: metal,
            coinNormal: four(facing),
            touch: four(dentDirection, DropMath.clamp(touch.x, 0, 1.2)),
            gold: [gold.x, gold.y, rippleHeight, mood == .glyph ? 0.12 : 1],
            options: [isDark ? 1 : 0, Float(rays), flame, light],
            lights: (inside[0], inside[1], inside[2], inside[3], inside[4], inside[5], inside[6])
        )
    }

    /// The swarm as the glass shows it: what is far is larger, what is by the wall is pressed
    /// and drawn out along it, what runs leaves a stroke.
    func write(particles out: UnsafeMutableBufferPointer<DropParticle>, isDark: Bool) {
        if skin == .slime || skin == .spark {
            writeOpen(particles: out, isDark: isDark)
            return
        }
        let isTank = skin == .tank
        let isGlyph = mood == .glyph
        let isThinking = mood == .thinking
        let dim: Float = mood == .asleep ? 0.55 : 1
        let cx = leanX.x * 0.36
        let cy = y + Self.center * (1 + squash.x)
        let cosYaw = cos(yaw)
        let sinYaw = sin(yaw)
        let toneOf = [0, 1, 3, 1, 3, 2, 0, 1, 3, 1]
        let gold = SIMD3<Float>(1, 0.80, 0.30)
        let goldInk = SIMD3<Float>(0.72, 0.46, 0.02)
        for i in 0..<min(bits.count, out.count) {
            let bit = bits[i]
            var p = bit.p
            let sign = isGlyph && isSign(i)
            // Over the sand, under the face.
            if isTank, sign { p = point(p.x * 0.76, p.y * 0.64 - 0.13, 0.90) }
            let distance = simd_length(p)
            var w = toWorld(p + [0, Self.center, 0])
            let dx = w.x - cx
            let dy = w.y - cy
            let r = (dx * dx + dy * dy).squareRoot() + 0.0001
            let far = DropMath.clamp(0.5 - w.z * 0.5, 0, 1)
            let swell: Float = (0.12 + 0.46 * far) * max(0, 1 - r * r)
            let zoom: Float = min(1 + swell, 0.965 / r)
            w.x = cx + dx * zoom
            w.y = cy + dy * zoom
            let edge = r * zoom
            let along = max(0, (edge - 0.72) / 0.25) * 1.5
            var stretch = SIMD2<Float>(-dy / r, dx / r) * along
            let rim = 1 - 0.78 * DropMath.smooth((edge - 0.80) / 0.14)
            let vx = cosYaw * bit.v.x + sinYaw * bit.v.z
            let speed = (vx * vx + bit.v.y * bit.v.y).squareRoot()
            let stroke = min(speed * 0.36, 1.7)
            if stroke > along, speed > 0.5 { stretch = SIMD2(vx, bit.v.y) / speed * stroke }

            let near = DropMath.clamp((w.z + 0.95) / 1.9, 0, 1)
            var size: Float = 0.0085 + 0.0095 * near * near + 0.007 * pow(bit.q, 4) * near
            var alpha: Float = 0.30 + 0.70 * near * near
            if isTank {
                let isBubble = i % 3 == 0
                let light: Float = isBubble ? 0.75 : 0.32
                size = isBubble ? 0.012 + 0.014 * bit.q * bit.q : 0.0055
                alpha = bit.p.y > 0.42 ? 0 : light * (0.4 + 0.6 * near)
            } else if isThinking {
                if let comet = bit.comet {
                    size = 0.024 - 0.004 * Float(comet.place)
                    alpha = 1 - Float(comet.place) * 0.18
                } else {
                    alpha *= 0.55
                }
            }
            if mood == .celebrating, !isTank {
                size = size * 1.5 + 0.003
                alpha = min(1, alpha * 1.4)
            }
            if sign {
                size = isTank ? 0.0215 : 0.0165
                alpha = DropMath.smooth((0.36 - p.y) / 0.08)
            } else if !isGlyph, p.z > 0 {
                // Clear in front of the eyes.
                alpha *= clearOfEyes(p)
            }
            let up = w.y - y - Self.center
            if distance > 1, w.z < 0, w.x * w.x + up * up < 1 { alpha = 0 }
            size *= 1.18 / (1 + 0.22 * simd_length(stretch))
            if isDark || isTank, !isGlyph { alpha = min(1, alpha * 1.15) }
            alpha *= rim

            let tone = tones[toneOf[i % 10]]
            var colour = sign ? gold : tone
            if isTank {
                // Bubbles are white on any page.
                colour = sign ? (isDark ? gold : (goldInk - 0.45) / 0.55) : .one
            } else if !isDark {
                // Ink on white, as today's Ten; the shader lightens it back by as much.
                let ink = sign ? goldInk : tone * SIMD3<Float>(0.70, 0.60, 0.80)
                colour = (ink - 0.45) / 0.55
            }
            out[i] = DropParticle(
                place: SIMD4(w, size),
                colour: SIMD4(colour, DropMath.clamp(alpha * dim, 0, 1)),
                stretch: [stretch.x, stretch.y, 0, 0]
            )
        }
    }

    /// The swarm in a body one cannot see through: small lights by its skin, and the sign large.
    private func writeOpen(particles out: UnsafeMutableBufferPointer<DropParticle>, isDark: Bool) {
        let isGlyph = mood == .glyph
        let isSpark = skin == .spark
        let dim: Float = mood == .asleep ? 0.55 : 1
        let toneOf = [0, 1, 3, 1, 3, 2, 0, 1, 3, 1]
        // Gold in the jelly; in a golden flame the sign is burnt dark.
        let ink: SIMD3<Float> = isSpark ? [0.40, 0.12, 0.02] : [1.0, 0.86, 0.42]
        for i in 0..<min(bits.count, out.count) {
            let bit = bits[i]
            var p = bit.p
            let distance = simd_length(p)
            let sign = isGlyph && isSign(i)
            if sign {
                p = point(p.x * (isSpark ? 0.78 : 0.80), p.y * 0.72 - (isSpark ? 0.34 : 0.30), 0.80)
            } else if !isSpark {
                // Into the dome: no wider than the jelly is.
                let m = min(1, 0.80 / (distance + 0.0001))
                p = point(p.x * 0.78 * m, p.y * 0.62 * m - 0.42, p.z * 0.72 * m)
            }
            let w = toWorld(p + [0, Self.center, 0])
            let near = DropMath.clamp((w.z + 0.95) / 1.9, 0, 1)
            var size: Float
            var alpha: Float
            if isSpark {
                let h = bit.p.y + 0.22
                size = 0.008 + 0.017 * pow(bit.q, 4)
                let fades: Float = DropMath.smooth((h + 0.8) / 0.3) * DropMath.smooth((2.3 - h) / 0.8)
                alpha = (0.55 + 0.45 * near) * fades
            } else {
                size = 0.006 + 0.008 * bit.q * bit.q * bit.q
                alpha = 0.35 + 0.5 * near
                if mood == .celebrating {
                    size = size * 1.5 + 0.003
                    alpha = min(1, alpha * 1.4)
                }
            }
            if sign {
                size = 0.0215
                alpha = DropMath.smooth((0.36 - p.y) / 0.08)
            } else if isGlyph {
                alpha *= 0.35
            } else if bit.p.z > 0 {
                alpha *= clearOfEyes(p)
            }
            let up = w.y - y - Self.center
            if !isSpark, distance > 1, w.z < 0, w.x * w.x + up * up < 1 { alpha = 0 }
            var colour = tones[toneOf[i % 10]]
            if sign { colour = isDark ? (ink - 0.2) / 0.8 : (ink - 0.45) / 0.55 }
            out[i] = DropParticle(
                place: SIMD4(w, size),
                colour: SIMD4(colour, DropMath.clamp(alpha * dim, 0, 1)),
                stretch: .zero
            )
        }
    }

    /// 0 in front of an eye, 1 beside it.
    private func clearOfEyes(_ p: SIMD3<Float>) -> Float {
        let high = (p.y - 0.05 - build.faceLift) / 0.27
        let left = simd_length(SIMD2<Float>((p.x + 0.27) / 0.24, high))
        let right = simd_length(SIMD2<Float>((p.x - 0.27) / 0.24, high))
        return DropMath.smooth((min(left, right) - 0.8) / 0.35)
    }

    // MARK: Touch

    /// The direction from the body's middle to where a finger meets the glass, in the body's own
    /// space; `nil` beside it. `point` runs from the top left of a view of `size`.
    func direction(at point: CGPoint, in size: CGSize) -> SIMD3<Float>? {
        guard size.height > 0 else { return nil }
        let a = Float((point.x - size.width / 2) / size.height) * 2 * Self.fieldOfView
        let b = Float((size.height / 2 - point.y) / size.height) * 2 * Self.fieldOfView
        let ray = simd_normalize(SIMD3<Float>(a, 0, 0) + cameraUp * b - cameraBack)
        let from = cameraPlace - [0, y + Self.center * (1 + squash.x), 0]
        let radius: Float = 1.04
        let along = simd_dot(from, ray)
        let inside = along * along - simd_length_squared(from) + radius * radius
        guard inside >= 0 else { return nil }
        let p = (from + ray * (-along - inside.squareRoot())) / radius
        return turned(p, -yaw)
    }

    /// Where the eyes go for a finger at `point`.
    func gaze(at point: CGPoint, in size: CGSize) -> SIMD2<Float> {
        guard size.width > 0, size.height > 0 else { return .zero }
        let x = Float((point.x - size.width / 2) / size.width) * 0.5
        let y = Float((size.height * 0.48 - point.y) / size.height) * 0.42
        return SIMD2(DropMath.clamp(x, -0.2, 0.2), DropMath.clamp(y, -0.16, 0.16))
    }

    // MARK: The face

    /// The face on its way from one mood to the next (0.32 s and a small overshoot).
    var currentFace: DropFace {
        let since = time - moodStart
        guard let faceBefore, since < 0.52 else { return face }
        let m = DropMath.clamp(since / 0.32, 0, 1) - 1
        let cube: Float = 2.4 * m * m * m
        let square: Float = 1.4 * m * m
        return DropFace.blend(faceBefore, face, Double(1 + cube + square))
    }

    /// The face as it is this moment: the gaze, blinks and beats added.
    var livingFace: DropFace {
        guard !isStill else { return face }
        let gaze: SIMD2<Double>
        if coin.stage == .falling {
            gaze = [0, -Double(DropMath.clamp((coin.y - 1.2) * 0.6, 0, 1))]
        } else if let look {
            gaze = [Double(DropMath.clamp(look.x / 0.2, -1, 1)), Double(DropMath.clamp(-look.y / 0.16, -1, 1))]
        } else {
            gaze = DropFace.glance(Double(time))
        }
        let squints = isHeld && !isDragging && mood == .idle && dentDirection.z > 0.75
        return currentFace.living(mood: mood, time: Double(time), gaze: gaze, poke: Double(poke),
                                  voice: Double(voice), squint: squints ? Double(DropMath.clamp(touch.x, 0, 1)) : 0)
    }

    /// Where a point of the face lands in a view of `size`, and how it is pressed there.
    struct Spot {
        var point: CGPoint
        var scale: CGSize
        var skew: CGFloat
        var opacity: CGFloat
    }

    /// The body's radius in a view `height` tall.
    static func radius(in height: CGFloat) -> CGFloat {
        height / 2 / CGFloat(distance * fieldOfView) * 1.012
    }

    func spot(_ x: Double, _ v: Double, in size: CGSize) -> Spot {
        let unit = Self.radius(in: size.height) / 1.012
        let radius = Float(unit * 1.012) * build.faceSize
        let rise = Self.center + build.faceLift
        let sy = 1 + squash.x
        let sx = 1 / sy.squareRoot()
        let middle = rise * sy
        let scale = Float(unit)
        let halfWidth = Float(size.width / 2)
        let halfHeight = Float(size.height / 2)
        let cx: Float = halfWidth + leanX.x * 0.32 * middle * middle * scale
        let cy: Float = halfHeight - (y + middle - Self.center) * cos(elevation) * scale
        let turn = yaw + twist.x * 0.75
        let c = cos(turn)
        let s = sin(turn)
        let fit = Float(DropFace.scale / 1.2)
        let u = Float(x) * fit
        let drift: Float = isStill ? 0 : sin(time * 1.3) * 0.01
        let w: Float = 0.04 / 1.2 - Float(v) * fit + drift
        let z = max(0.05, 1 - u * u - w * w).squareRoot()
        let facing = -s * u + c * z
        let up = (rise + w * build.faceSize) * sy
        let lean = leanX.x * 0.32 * (up * up - middle * middle)
        let tall = 1 + squash.x * 0.35
        let across: Float = (c * u + s * z) * sx * radius + lean * scale
        let wide: Float = DropMath.clamp(facing / z, 0, 1.05) / tall.squareRoot()
        return Spot(
            point: CGPoint(x: CGFloat(cx + across), y: CGFloat(cy - w * sy * radius)),
            scale: CGSize(width: CGFloat(wide), height: CGFloat(tall)),
            skew: CGFloat(-leanX.x * 0.10),
            opacity: CGFloat(DropMath.smooth((facing - 0.12) / 0.3))
        )
    }
}
