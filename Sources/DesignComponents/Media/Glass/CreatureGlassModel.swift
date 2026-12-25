//
//  CreatureGlassModel.swift
//  DesignKit
//
//  What moves a body of `ParticleCreature` drawn in Metal (9.18.0): a soft body on springs (squash,
//  lean, twist, a finger's dent, a tap's ripple, a hop), seven soft lights that go round inside
//  it and the swarm among them. The other bodies move by the same springs with their own numbers
//  (CreatureGlassBuild); the bowl's water and fish are in CreatureGlassWater. The pose, the eyes'
//  way and a gesture's moment come from ParticleCreatureEngine each frame (`Input`), so a mood,
//  a gesture or a line means the same in every body. Plain numbers: no Metal, no views. The
//  world's y points up; the body is a sphere of radius 1 round `center`.
//

import Foundation
import simd
import UIKit

// MARK: - Small numbers

enum GlassMath {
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

struct GlassSpring {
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


// MARK: - The swarm

/// One particle: its place on the sphere of the swarm, and where it is now.
struct GlassBit {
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
    /// How bright it is, 0…1; under 0: by its depth.
    var shine: Float = -1

    struct Comet {
        let ring: Int
        let offset: Float
        /// 0 for the head, then the tail.
        let place: Int
    }

    static func swarm(_ count: Int) -> [GlassBit] {
        let golden = Float.pi * (3 - Float(5).squareRoot())
        return (0..<count).map { i in
            let y = 1 - Float(i) / Float(count - 1) * 2
            let r = max(0, 1 - y * y).squareRoot()
            let angle = Float(i) * golden
            let unit = SIMD3<Float>(cos(angle) * r, y, sin(angle) * r)
            let phase = Float((i * 9301 + 49297) % 233280) / 233280
            return GlassBit(
                index: i,
                unit: unit,
                angle: angle.truncatingRemainder(dividingBy: GlassMath.tau * 100),
                phase: phase,
                q: GlassMath.hash(Double(i) * 1.37),
                u: GlassMath.hash(Double(i) * 2.91 + 5),
                layer: i % 5 == 4 ? 0.62 : 1,
                pull: 40 + 70 * GlassMath.fraction(phase * 5.1),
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
        return Comet(ring: ring, offset: Float(group / 3) / Float(perRing) * GlassMath.tau, place: place)
    }
}

// MARK: - What the engine tells it

/// A busy mood's shape this frame (ParticleCreatureBusy.swift).
enum CreatureGlassBusy {
    case none
    case search(CreatureSearch)
    case sums(CreatureSums)
    case network(CreatureNetwork)
    case ribbon(CreatureRibbon)
}

/// The character this frame, for the body to follow.
struct CreatureGlassInput {
    var pose = CreaturePose.idle
    /// Where the eyes look, -1…1, y down.
    var gaze = SIMD2<Float>.zero
    /// The voice it hears, 0…1; `nil`: none is measured.
    var voice: Float?
    /// The work done, 0…1, while it works.
    var work: Float = 0
    /// The click of a sum that came out right, 0…1.
    var flare: Float = 0
    var motion = CreatureMotion.none
    var busy = CreatureGlassBusy.none
    /// The character of `.glyph`.
    var glyph = ""
}

// MARK: - The body

final class CreatureGlassModel {
    static let center: Float = 1.06

    /// Which body it is, and that body's numbers.
    let kind: CreatureGlassKind
    let build: CreatureGlassKind.Build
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

    /// How the body stands this moment: its springs with the gesture's part added.
    struct Stance {
        var x: Float = 0
        var y: Float = 0
        var yaw: Float = 0
        var squash: Float = 0
        var twist: Float = 0
        var leanX: Float = 0
        var leanZ: Float = 0
        /// The face down (a nod), in the radius.
        var pitch: Float = 0
    }

    private(set) var time: Float = 0
    private(set) var input = CreatureGlassInput()
    /// The mood the body shows: the character's, or the one before it until a coin has fallen in.
    private(set) var pose: CreaturePose = .idle
    private var waitsForCoin = false
    /// No movement: the body stands as it ends up.
    let isStill: Bool
    private(set) var stance = Stance()

    private var squash: GlassSpring
    private var leanX: GlassSpring
    private var leanZ: GlassSpring
    private var twist: GlassSpring
    private var wobble: [GlassSpring]
    private var dent: GlassSpring
    private(set) var dentDirection: SIMD3<Float> = [0, 0, 1]
    private var ripple: SIMD3<Float> = [0, 0, 1]
    private var ripplePhase: Float = 0
    private var rippleHeight: Float = 0
    private var y: Float = 0
    private var vy: Float = 0
    private var yaw: Float = 0
    private var yawSpeed: Float = 0
    /// Where a dizzy turn ends.
    private var spinHome: Float?
    private(set) var elevation: Float = 0.1
    private var restingFor: Float = 9
    private(set) var isHeld = false
    private(set) var isDragging = false
    private var gazeX = GlassSpring(stiffness: 120, damping: 18)
    /// What it wears lags behind it: tilted aside, tilted ahead, lifted.
    private var swing = [GlassSpring](repeating: GlassSpring(stiffness: 210, damping: 13), count: 3)
    private var headWas: SIMD3<Float>?
    var wearSwing: SIMD3<Float> { [swing[0].x, swing[1].x, max(swing[2].x, 0)] }
    /// How far a hat presses the flame's tongue down, and keeps it to the middle.
    var flamePress: SIMD2<Float> = .zero
    private var voice: Float = 0
    private var touch = GlassSpring(stiffness: 90, damping: 14)
    private(set) var coin = Coin()
    private var goldStart: Float = -10
    private var gold: SIMD2<Float> = .zero
    private var tones: [SIMD3<Float>]
    private var wantedTones: [SIMD3<Float>]
    private var lights: [Light]
    private var liveliness: Float = 0.012
    /// The light in the middle of the slime and the flame.
    private var glow = GlassSpring(0.55, stiffness: 60, damping: 9)
    /// How high the flame stands.
    private var flame: Float = 0.96
    /// A gesture's burst of it, and how much livelier the wall is (9.24.0).
    private var fire = GlassSpring(stiffness: 150, damping: 16)
    private var stir: Float = 0
    /// The sparks went this much faster while it burst.
    private var rush: Float = 0
    private var tiltWas: Float = 0
    private var hasDripped = false
    /// What lives in the bowl.
    private(set) var water = CreatureGlassWater()
    private var turning: Float = 0
    private(set) var bits: [GlassBit]
    /// The swarm's places on the globe a search and a sum stand on.
    private var globe: [SIMD3<Double>] = []
    /// The sign's points, and the character they draw.
    private var sign: [SIMD2<Float>] = []
    private var signText: String?
    /// The size of its points where they stand along the character's strokes.
    private var signDot: Float?
    /// When it was last tapped, for the swarm's scatter.
    private var poke: Float = -100
    private var nextJump: Float = 0
    private var hopIn: Float = 0
    private var hopPower: Float = 1
    private var wasInAir = false
    /// Small pictures draw their particles larger than the body's scale.
    let grain: Float

    /// - Parameters:
    ///   - particles: How many the swarm has.
    ///   - grain: How much larger they are drawn (a small avatar).
    init(kind: CreatureGlassKind, particles: Int, grain: Float = 1, isStill: Bool) {
        self.kind = kind
        self.isStill = isStill
        self.grain = grain
        let build = kind.build
        self.build = build
        let k = build.stiffness
        let c = build.damping
        squash = GlassSpring(stiffness: k, damping: c)
        // The lean and the twist are one for all bodies.
        leanX = GlassSpring(stiffness: 175, damping: 10.4)
        leanZ = GlassSpring(stiffness: 175, damping: 10.4)
        twist = GlassSpring(stiffness: 200, damping: 10.4)
        wobble = [GlassSpring](repeating: GlassSpring(stiffness: k * 1.15, damping: c * 0.75), count: 3)
        dent = GlassSpring(stiffness: k * 1.5, damping: c * 1.5)
        bits = GlassBit.swarm(max(particles, 24))
        tones = kind.tones(.idle)
        wantedTones = tones
        lights = (0..<7).map { i in Light(p: [cos(Float(i)) * 0.4, 0, sin(Float(i)) * 0.4]) }
        settle()
    }

    /// The colours this moment, 0…255, for what is drawn over the body.
    var palette: [SIMD3<Double>] {
        tones.map { SIMD3<Double>(Double($0.x), Double($0.y), Double($0.z)) * 255 }
    }

    /// The swarm's size; the engine counts a busy mood's shape for as many.
    var count: Int { bits.count }

    // MARK: What it is told

    /// This frame's character. Call it before `step`.
    /// - Parameter runs: `false`: no frames will follow, so nothing can fall in first.
    func follow(_ new: CreatureGlassInput, runs: Bool = true) {
        let before = input
        input = new
        if new.pose == .glyph, new.glyph != signText { spell(new.glyph) }
        if new.pose.isBusy, globe.count != bits.count { globe = CreatureGlobe.places(count: bits.count) }
        if !runs, waitsForCoin {
            waitsForCoin = false
            coin = Coin()
            show(new.pose)
        }
        guard new.pose != before.pose else { return }
        if new.pose == .glyph, !isStill, runs {
            // A coin falls in; the swarm draws its sign when it has.
            waitsForCoin = true
            dropCoin()
        } else {
            waitsForCoin = false
            show(new.pose)
        }
    }

    private func show(_ new: CreaturePose) {
        guard new != pose else { return }
        pose = new
        wantedTones = kind.tones(new)
        nextJump = 0
        guard !isStill else { return }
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
        if new == .dizzy {
            // Once round and back to face the person, so the spirals of the eyes show.
            yawSpeed += 9
            spinHome = (yaw / GlassMath.tau).rounded() * GlassMath.tau + GlassMath.tau
        }
    }

    func press(_ direction: SIMD3<Float>) {
        isHeld = true
        dentDirection = direction
        dent.to = 0.34 * build.softness
        restingFor = 0
    }

    /// The finger went on over the body without turning it.
    func slide(to direction: SIMD3<Float>) {
        dentDirection = direction
    }

    func drag(_ dx: Float, _ dy: Float) {
        isHeld = true
        isDragging = true
        dent.to = 0.12 * build.softness
        yaw += dx
        yawSpeed = GlassMath.mix(yawSpeed, dx * 60, 0.35)
        elevation = GlassMath.clamp(elevation + dy, -0.02, 0.75)
        restingFor = 0
    }

    func release(tap: Bool) {
        if tap { poke = time }
        isHeld = false
        dent.to = 0
        restingFor = 0
        if !isDragging {
            startRipple(dentDirection, 0.05)
            squash.v += 1.6
            wobble[0].v += 1.3 * (dentDirection.x == 0 ? 0.2 : dentDirection.x)
            wobble[1].v += 1.6 * dentDirection.x
        }
        isDragging = false
    }

    private func dropCoin() {
        guard coin.stage == .none, water.sinking == nil else { return }
        coin = Coin(stage: .falling, y: 3.7, v: -0.4)
    }

    /// The coin is in: its sign, if the mood still asks for it.
    private func coinIsIn() {
        goldStart = time
        guard waitsForCoin else { return }
        waitsForCoin = false
        show(.glyph)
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

    /// Everything where the mood puts it in the end.
    func settle() {
        tones = wantedTones
        squash.set(pose.squash)
        leanX.set(pose.lean.x * 0.6)
        leanZ.set(pose.lean.y)
        y = build.floating
        liveliness = 0
        stir = 0
        fire.set(0)
        glow.set(wantedGlow)
        flame = wantedFlame
        if kind == .aquarium { water.settle(pose) }
        if kind == .drop || kind == .slime { moveLights(0) }
        for i in swing.indices { swing[i].set(0) }
        headWas = nil
        for i in bits.indices {
            let (p, shine) = place(of: bits[i], at: isStill ? 3 : 0)
            bits[i].p = p
            bits[i].shine = shine
            bits[i].v = .zero
        }
        takeStance()
    }

    // MARK: Time

    func step(_ dt: Float) {
        // SwiftUI may ask for the same moment again (a new level, a new mood): it has been drawn.
        guard !isStill, dt > 0 else { return }
        let whole = min(dt, 0.05)
        var left = whole
        while left > 0.00001 {
            let part = min(left, 1 / 120)
            tick(part)
            left -= part
        }
        // What floats inside follows softer springs: one step a frame is enough.
        let ease = 1 - exp(-whole * 5.5)
        for i in tones.indices { tones[i] += (wantedTones[i] - tones[i]) * ease }
        turning += whole * pose.turn
        if kind == .drop || kind == .slime { moveLights(whole) }
        moveBits(whole)
        takeStance()
        swingWear(whole)
    }

    private func swingWear(_ dt: Float) {
        let head: SIMD3<Float> = [stance.x + stance.leanX * 0.9, stance.y + stance.squash, stance.leanZ * 0.9]
        let speed = (head - (headWas ?? head)) / dt
        headWas = head
        swing[0].to = GlassMath.clamp(-speed.x * 0.07, -0.22, 0.22)
        swing[1].to = GlassMath.clamp(-speed.z * 0.07, -0.18, 0.18)
        swing[2].to = GlassMath.clamp(-speed.y * 0.05, 0, 0.14)
        for i in swing.indices {
            for _ in 0..<4 { swing[i].step(dt / 4) }
        }
    }

    /// A hat has landed on it.
    func catchHat() {
        guard !isStill else { return }
        squash.v -= 1.1
    }

    private func takeStance() {
        let motion = input.motion
        // A gesture is in the radii of the sphere of particles, whose outline is at 1.2.
        stance = Stance(
            x: Float(motion.dx) / 1.2,
            y: y - Float(motion.dy) / 1.2,
            yaw: yaw + Float(motion.turn) * 0.42,
            squash: GlassMath.clamp(squash.x + Float(motion.sy - 1) * 1.2, -0.45, 0.5),
            twist: twist.x + Float(motion.turn) * 0.25,
            leanX: leanX.x + Float(motion.tilt) * 1.6,
            leanZ: leanZ.x + Float(motion.pitch) * 0.12,
            pitch: Float(motion.pitch) * 0.20
        )
    }

    private var wantedGlow: Float {
        let own = pose == .working ? 0.30 + 0.85 * input.work : pose.glow
        return own + input.flare * 0.5
    }

    private var wantedFlame: Float { pose == .working ? 0.52 + 0.58 * input.work : pose.flame }

    private func tick(_ dt: Float) {
        time += dt
        let t = time
        if pose == .listening || pose == .answering {
            let own: Float = 0.5 + 0.5 * sin(t * 7.3) * sin(t * 3.1 + 1)
            voice += ((pose == .listening ? input.voice ?? own : own) - voice) * min(1, dt * 20)
        } else {
            voice *= exp(-dt * 6)
        }
        let pace: Float = pose.isSlow ? 1.35 : 2.2
        squash.to = pose.squash + sin(t * pace) * pose.breath + input.flare * 0.05
        if pose == .listening { squash.to += (voice - 0.5) * 0.09 }
        if pose == .love { squash.to += 0.05 * GlassMath.heartbeat(t) }
        if pose == .sleepy { squash.to += 0.16 * pow(max(0, sin(t * 1.05)), 12) }
        if isHeld, !isDragging { squash.to -= 0.05 }

        var side = pose.lean.x + gazeX.x * 0.35
        var ahead = pose.lean.y
        switch pose {
        case .happy: side += sin(t * 4.4) * 0.13
        case .confused: side += sin(t * 1.8) * 0.26
        case .worried: side += sin(t * 31) * 0.05
        case .dizzy:
            side += sin(t * 5) * 0.28
            ahead += cos(t * 5) * 0.2
        default: break
        }
        leanX.to = side * 0.6
        leanZ.to = ahead
        let isThinking = pose == .thinking
        wobble[0].to = isThinking ? sin(t * 2.6) * 0.05 : 0
        wobble[1].to = isThinking ? cos(t * 2.1) * 0.05 : 0

        moveUp(dt)
        turnRound(dt)

        squash.step(dt)
        squash.x = GlassMath.clamp(squash.x, -0.42, 0.45)
        leanX.step(dt)
        leanZ.step(dt)
        twist.step(dt)
        dent.step(dt)
        glow.to = wantedGlow
        glow.step(dt)
        flame += (wantedFlame - flame) * (1 - exp(-dt * 2.4))
        for i in wobble.indices { wobble[i].step(dt) }
        ripplePhase += dt * 17
        rippleHeight *= exp(-dt * 3.4)
        gazeX.to = coin.stage == .falling ? 0 : input.gaze.x * 0.13
        gazeX.step(dt)
        landFromGesture()
        followMotion(dt)

        moveCoin(dt)

        touch.to = isHeld && !isDragging ? 1 : 0
        touch.step(dt)
        let since = t - goldStart
        gold = since < 2.2 ? [since * 0.75, exp(-since * 1.5) * min(1, since * 8)] : .zero
        let wave: Float = kind == .aquarium ? pose.waterWaves : pose.waves(voice: voice)
        liveliness += (wave - liveliness) * (1 - exp(-dt * 4))
        if kind == .aquarium { moveWater(dt) }
    }

    /// The jelly and the glass take the landing of a gesture's hop.
    private func landFromGesture() {
        let isInAir = input.motion.lift > 0.02
        if wasInAir, !isInAir {
            wobble[2].v += 1.3
            squash.v -= 1.6 * build.softness
        }
        wasInAir = isInAir
    }

    /// What a gesture does to what only this body has: the fire in it, its wall, a drop on it.
    private func followMotion(_ dt: Float) {
        let motion = input.motion
        fire.to = Float(motion.fire)
        fire.step(dt)
        stir += (Float(motion.stir) - stir) * min(1, dt * 14)
        rush += dt * max(fire.x, 0) * 0.45
        let hasMet = motion.drip >= 1
        if hasMet, !hasDripped { startRipple([0, 1, 0], 0.042) }
        hasDripped = hasMet
    }

    private func moveWater(_ dt: Float) {
        // The bowl tips with a gesture, and the water in it.
        let tilt = Float(input.motion.tilt) * 1.6
        let tipping = (tilt - tiltWas) / dt * 0.75
        tiltWas = tilt
        let visit = SIMD3<Float>(Float(input.motion.visit.x), Float(input.motion.visit.y), Float(input.motion.visit.z))
        let landed = water.step(dt, CreatureGlassWater.Around(
            time: time, mood: pose, bodyY: y, falling: vy, leanX: leanX.x + tilt, leanSpeed: leanX.v + tipping,
            yawSpeed: yawSpeed, touch: GlassMath.clamp(touch.x, 0, 1), finger: dentDirection,
            work: pose == .working ? input.work : nil, visit: visit
        ))
        if landed { coinIsIn() }
    }

    /// The hop, the fall and the float over the ground.
    private func moveUp(_ dt: Float) {
        if hopIn > 0 {
            hopIn -= dt
            if hopIn <= 0 {
                vy = Self.hopSpeed * hopPower
                // A lower jump stretches it less, so its top stays in the picture.
                squash.v += 4.4 * min(1, hopPower)
            }
        }
        var rest = build.floating > 0 ? build.floating + sin(time * 1.5) * 0.035 : 0
        if pose.squash < -0.08 { rest -= build.floating * 0.7 }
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
        if pose == .celebrating {
            nextJump -= dt
            if nextJump < 0, vy == 0 {
                nextJump = 1.05
                hop(build.jump)
            }
        }
    }

    /// A spin that runs out, the top late behind it, and home to face the person.
    private func turnRound(_ dt: Float) {
        let before = yawSpeed
        if isHeld {
            yawSpeed *= exp(-dt * 8)
            spinHome = nil
        } else if let home = spinHome {
            yawSpeed += ((home - yaw) * 13 - yawSpeed * 4.5) * dt
            yaw += yawSpeed * dt
            if abs(home - yaw) < 0.01, abs(yawSpeed) < 0.05 { spinHome = nil }
        } else {
            restingFor += dt
            yaw += yawSpeed * dt
            yawSpeed *= exp(-dt * 1.7)
            if restingFor > 1.4 {
                let home = (yaw / GlassMath.tau).rounded() * GlassMath.tau
                yawSpeed += (-(yaw - home) * 13 - yawSpeed * 4.5) * dt
                elevation += (0.1 - elevation) * (1 - exp(-dt * 1.6))
            }
        }
        twist.to = GlassMath.clamp(-yawSpeed * 0.10 * build.softness, -0.9, 0.9)
        twist.v += (yawSpeed - before) * -0.05
    }

    /// It falls and goes through the wall. What then is the body's own: the glass and the flame
    /// turn it into light at once, the slime swallows and melts it, in the bowl it sinks to the
    /// sand.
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
            if coin.time > 0.62 { coin.size = 1 - GlassMath.smooth((coin.time - 0.62) / 0.36) }
            if coin.time > 0.95, !coin.isDone {
                coin.isDone = true
                squash.v += 1.7
                glow.v += 9
                if kind == .slime { coinIsIn() }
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
        switch kind {
        case .drop, .spark:
            coin.isGone = true
            coinIsIn()
        case .slime:
            break
        case .aquarium:
            water.take(coinAt: coin.y)
            coin = Coin()
        }
    }

    // MARK: Inside the glass

    private func point(_ x: Float, _ y: Float, _ z: Float) -> SIMD3<Float> { SIMD3(x, y, z) }

    private static let lightRadii: [Float] = [0.40, 0.33, 0.29, 0.25, 0.22, 0.17, 0.12]
    private static let lightsTowardsFinger: [Float] = [0.70, 0.62, 0.46]
    private static let lightTempers: [Float] = (0..<7).map { GlassMath.hash(Double($0) * 3.7 + 1) }

    private func moveLights(_ dt: Float) {
        if kind == .slime {
            moveBubbles()
            return
        }
        let t = time
        let held = GlassMath.clamp(touch.x, 0, 1)
        for i in lights.indices {
            let n = Float(i)
            let own = Self.lightTempers[i]
            let a: Float = n / 7 * GlassMath.tau + turning * (0.8 + 0.25 * own)
            let ca: Float = cos(a)
            let sa: Float = sin(a)
            let reach: Float = 0.50 + 0.10 * sin(turning * 0.9 + n * 2)
            let height: Float = sin(a + 0.6) * 0.42 + 0.10 * sin(turning * 1.3 + n)
            var goal = point(ca * reach, height, sa * reach * 0.8 - 0.12)
            var radius = Self.lightRadii[i]
            switch pose {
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
            case .determined:
                goal *= 0.70
                radius *= 0.95
            case .working:
                // The glass fills with light from the floor up as the work goes.
                let work = input.work
                let level: Float = GlassMath.mix(-0.62, 0.55, work)
                let depth: Float = 0.20 + 0.95 * work
                goal = point(ca * 0.52, max(level - own * depth, -0.70) + 0.03 * sin(t * 3 + n), sa * 0.42)
                radius *= 0.62 + 0.50 * work
            case .searching, .calculating, .connecting, .writing:
                // Behind what the swarm draws.
                goal = point(goal.x * 0.85, goal.y * 0.85, goal.z * 0.6 - 0.28)
                radius *= 0.72
            case .sad, .asleep, .sleepy:
                goal = point(ca * 0.52, -0.60 + 0.06 * sin(turning + n), sa * 0.40)
                radius *= 0.78
            case .glyph:
                goal = point(ca * 0.72, sa * 0.72, -0.35)
                radius *= 0.72
            case .idle, .answering, .proud, .wink, .confused, .dizzy:
                break
            }
            if held > 0.01, i < 3 {
                let finger: SIMD3<Float> = dentDirection * Self.lightsTowardsFinger[i]
                goal += (finger - goal) * (held * 0.5)
            }
            if dt > 0 {
                let pull: Float = 26
                let drag: Float = 7.14
                let force: SIMD3<Float> = (goal - lights[i].p) * pull - lights[i].v * drag
                lights[i].v += force * dt
                lights[i].p += lights[i].v * dt
                lights[i].radius += (radius * (1 + 0.35 * max(fire.x, 0)) - lights[i].radius) * (1 - exp(-dt * 8))
            } else {
                lights[i].p = goal
                lights[i].v = .zero
                lights[i].radius = radius
            }
        }
    }

    private static let bubbleSizes: [Float] = [0.115, 0.075, 0.095, 0.05, 0.065, 0.085, 0.045]

    /// The slime's bubbles: up slowly through the jelly, gone by its crown.
    private func moveBubbles() {
        let pace: Float
        switch pose {
        case .sad, .asleep, .sleepy: pace = 0.02
        case .celebrating: pace = 0.22
        case .thinking, .searching, .calculating: pace = 0.12
        case .working: pace = 0.05 + 0.10 * input.work
        default: pace = 0.055
        }
        for i in lights.indices {
            let n = Double(i)
            let own: Float = 0.6 + 0.8 * GlassMath.hash(n * 9.1)
            let f = GlassMath.fraction(GlassMath.hash(n * 3.7 + 1) + time * pace * own)
            let a: Float = Float(i) * 2.4 + 0.4 * sin(time * 0.6 + Float(i))
            let reach: Float = (0.30 + 0.38 * GlassMath.hash(n * 5.3)) * (1 - 0.45 * f)
            lights[i].p = point(cos(a) * reach, 1.16 * f - 0.88, sin(a) * reach * 0.85)
            lights[i].radius = Self.bubbleSizes[i] * GlassMath.smooth(f / 0.12) * GlassMath.smooth((1 - f) / 0.15)
        }
    }

    private func moveBits(_ dt: Float) {
        let isTight = pose == .thinking || pose.isBusy
        let isFree = kind == .spark || kind == .aquarium
        let drag: Float = isFree ? 18 : (isTight ? 20 : 8.5)
        let held = touch.x
        let since = time - poke
        let tapped = since >= 0 && since < 0.12
        let isWide = pose == .answering || pose == .celebrating
        let limit: Float = isWide ? (kind == .aquarium ? 0.93 : 1.35) : 0.95
        let t = time
        for i in bits.indices {
            var bit = bits[i]
            let (goal, shine) = place(of: bit, at: t)
            bit.shine = shine
            if isFree, bit.p.y - goal.y > 0.7 {
                // It went out at the top and starts again below.
                bit.p = goal
                bit.v = .zero
            }
            let pull: Float = isFree ? 160 : (isTight ? 190 : bit.pull)
            let force: SIMD3<Float> = (goal - bit.p) * pull - bit.v * drag
            bit.v += force * dt
            if held > 0.02 {
                let away = bit.p - dentDirection * 0.84
                let l = simd_length_squared(away)
                if kind == .spark {
                    // The sparks gather under the finger.
                    let way: Float = l.squareRoot() > 0.11 ? -1 : 1.2
                    let near: Float = exp(-l * 1.5)
                    let push: Float = held * dt * 150 * near * way
                    bit.v += away * push
                } else {
                    let near: Float = exp(-l * 4) / (l.squareRoot() + 0.05)
                    let push: Float = held * dt * 34 * near
                    bit.v += away * push
                }
            }
            if tapped {
                let away = bit.p - dentDirection * 0.8
                let l = simd_length_squared(away)
                let near: Float = exp(-l * 2.4) / (l.squareRoot() + 0.15)
                let push: Float = dt * 160 * near
                bit.v += away * push
            }
            bit.p += bit.v * dt
            let r = simd_length(bit.p)
            if r > limit, kind != .spark { bit.p *= limit / r }
            bits[i] = bit
        }
    }

    // MARK: The sign

    /// Whether a particle draws the coin's sign.
    private func isSign(_ index: Int) -> Bool { index % 3 == 0 }

    /// How the body draws the sign's width and height: over the sand, in the dome, in the flame.
    private var signShare: SIMD2<Float> {
        switch kind {
        case .drop: [1, 1]
        case .aquarium: [0.76, 0.64]
        case .slime: [0.80, 0.72]
        case .spark: [0.78, 0.72]
        }
    }

    /// The points of `text`: ₸ in bars of its own; a few points along the strokes of any other
    /// character (`CreatureSign`), many over the whole of it.
    private func spell(_ text: String) {
        signText = text
        signDot = nil
        let count = (bits.count + 2) / 3
        if text == "₸", kind == .drop, bits.count > 400 {
            let all = Self.tenge
            sign = (0..<(bits.count + 2) / 3).map { k in
                all[min(Int(GlassMath.fraction(Float(k * 3) * 0.618034) * Float(all.count)), all.count - 1)]
            }
        } else if text == "₸" {
            let all = Self.largeTenge((bits.count + 2) / 3)
            sign = (0..<(bits.count + 2) / 3).map { all[$0 % all.count] }
        } else {
            let fills = kind == .drop && bits.count > 400
            if !fills, let drawing = CreatureSign.drawing(text, count: count, scale: signShare * [Self.signWidth, 1]) {
                sign = (0..<count).map { drawing.points[$0 % drawing.points.count] }
                signDot = drawing.size
                return
            }
            // The thinnest weight is little more than the middle of the strokes.
            let all: [SIMD2<Float>] = GlyphSampler.points(for: text, weight: fills ? .heavy : .ultraLight, step: fills ? 3 : 1)
                .map { q in SIMD2<Float>(Float(q.x) * 1.09, Float(q.y) * -1.25 - 0.06) }
            let spread = Self.spread(all, over: count)
            sign = (0..<count).map { spread[$0 % spread.count] }
            if !fills { signDot = CreatureSignMetrics.thin }
        }
    }

    /// `count` of the points, each as far from those before it as it can be: a few dots still
    /// draw the whole character.
    private static func spread(_ points: [SIMD2<Float>], over count: Int) -> [SIMD2<Float>] {
        guard points.count > count, let first = points.first else { return points }
        var taken = [first]
        var apart = points.map { simd_distance_squared($0, first) }
        while taken.count < count {
            var farthest = 0
            for i in apart.indices where apart[i] > apart[farthest] { farthest = i }
            let next = points[farthest]
            taken.append(next)
            for i in apart.indices { apart[i] = min(apart[i], simd_distance_squared(points[i], next)) }
        }
        return taken
    }

    /// A sign of so few points is one row of them, each larger.
    private static let thinSign = 64

    /// ₸ for the skins, of no more than `count` points: its bars further apart, two even rows of
    /// larger points, or one.
    private static func largeTenge(_ count: Int) -> [SIMD2<Float>] {
        let isThin = count < thinSign
        let rows: [Float] = isThin ? [0] : [-0.022, 0.022]
        let along = Float(count / rows.count)
        // By the bars' lengths: 0.60, 0.60 and 0.43.
        let wide = max(3, Int(along * 0.365))
        let tall = max(2, Int(along) - wide * 2)
        var points: [SIMD2<Float>] = []
        func bar(_ a: SIMD2<Float>, _ b: SIMD2<Float>, _ count: Int) {
            for i in 0..<count {
                let middle = a + (b - a) * (Float(i) / Float(count - 1))
                for off in rows {
                    let shift = a.x == b.x ? SIMD2<Float>(off, 0) : SIMD2<Float>(0, off)
                    points.append(middle + shift)
                }
            }
        }
        bar([-0.30, 0.23], [0.30, 0.23], wide)
        bar([-0.30, -0.02], [0.30, -0.02], wide)
        bar([0, -0.09], [0, -0.52], tall)
        return points
    }

    /// The sign's width against its points'.
    private static let signWidth: Float = 1.15

    /// The size of a point of the sign.
    private var signSize: Float {
        if let signDot { return signDot }
        if bits.count > 400, kind == .drop { return 0.0165 }
        return (bits.count + 2) / 3 < Self.thinSign ? 0.029 : 0.0215
    }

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

    private static let ringRadius: [Float] = [0.66, 0.88, 1.06]
    private static let ringTilt: [Float] = [1.05, 0.55, 1.35]
    private static let ringSpin: [Float] = [1.6, -1.25, 1.0]
    private static let ringTurn: [Float] = [0.55, 0.8, -0.45]

    /// Where a particle belongs, by the rules of the sphere of particles in real depth, and how
    /// bright it is there, 0…1; under 0: by its depth alone.
    private func place(of bit: GlassBit, at t: Float) -> (SIMD3<Float>, Float) {
        let i = bit.index
        if pose.isBusy { return busy(bit) }
        if pose != .glyph {
            if kind == .spark { return (spark(bit, t), -1) }
            if kind == .aquarium { return (bubble(bit, t), -1) }
        }
        switch pose {
        case .glyph:
            if isSign(i), !sign.isEmpty {
                let q = sign[min(i / 3, sign.count - 1)]
                let near: Float = 0.42 + 0.05 * sin(t * 2 + bit.phase * 6)
                return (point(q.x * Self.signWidth, q.y - 0.10, near), -1)
            }
            let a = bit.angle + t * 0.3
            return (point(cos(a) * 0.86, sin(a) * 0.86, (bit.q - 0.5) * 0.24), -1)
        case .thinking:
            return (gyroscope(bit, t), -1)
        case .answering where i % 3 == 0:
            let a = Float(i) / Float(bits.count) * GlassMath.tau + t * 0.9
            let radius: Float = 1.2 * (1 + (bit.phase - 0.5) * 0.08)
            let z: Float = sin(a) * radius
            let down: Float = z * sin(Float(0.36)) + sin(t * 2 + bit.phase * 6) * 0.012 + 0.05
            return (point(cos(a) * radius, -down, z * cos(Float(0.36))), -1)
        case .celebrating:
            let f = GlassMath.fraction(bit.u + t * 0.5)
            let a = bit.q * GlassMath.tau + t * 0.4
            let radius: Float = 0.16 + f * (0.3 + 0.8 * GlassMath.fraction(bit.phase * 9.7))
            let top: Float = 1.15 + 0.85 * GlassMath.fraction(bit.phase * 5.3)
            let height: Float = top * 4 * f * (1 - f * 0.92) - 0.75
            return (point(cos(a) * radius, height, sin(a) * radius), -1)
        case .sad, .asleep:
            guard i % 4 != 0 else { return (onSphere(bit, t), -1) }
            let radius = bit.u.squareRoot() * 0.82
            let a = bit.angle + t * 0.05
            let floor = -max(0, 0.86 - radius * radius).squareRoot()
            let height: Float = floor + bit.q * 0.16 * (1 - radius * 0.7)
            return (point(cos(a) * radius, height, sin(a) * radius), -1)
        case .working:
            // Bright under the line, dim over it, the line itself shining.
            let p = onSphere(bit, t)
            let line: Float = GlassMath.mix(-0.92, 0.92, input.work) + 0.025 * sin(p.x * 4 + t * 3)
            let below = GlassMath.smooth((line - p.y) / 0.16 + 0.5)
            let crest = max(0, 1 - abs(p.y - line) / 0.10)
            let near = GlassMath.clamp((p.z + 0.95) / 1.9, 0, 1)
            let lit: Float = near * (0.18 + 0.52 * below) + 0.34 * below
            return (p, GlassMath.clamp(max(lit, crest), 0, 1))
        default:
            return (onSphere(bit, t), -1)
        }
    }

    /// Thinking: a small core inside three rings that turn in their own planes, comets on them.
    private func gyroscope(_ bit: GlassBit, _ t: Float) -> SIMD3<Float> {
        let i = bit.index
        if bit.comet == nil, i % 5 == 0 {
            let core = turned(bit.unit, t * 2.2) * 0.24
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
    }

    /// The shapes of a search, a sum, a connection and a pen (ParticleCreatureBusy.swift), taken
    /// into the glass: a spot's depth is how near it is, and how bright.
    private func busy(_ bit: GlassBit) -> (SIMD3<Float>, Float) {
        let i = bit.index
        let phase = Double(bit.phase)
        let unit = SIMD3<Double>(Double(bit.unit.x), Double(bit.unit.y), Double(bit.unit.z))
        let spot: CreatureSpot
        switch input.busy {
        case .search(let shape): spot = shape.spot(i < globe.count ? globe[i] : unit, phase: phase)
        case .sums(let shape): spot = shape.spot(i < globe.count ? globe[i] : unit, phase: phase)
        case .network(let shape): spot = shape.spot(index: i, unit, phase: phase)
        case .ribbon(let shape): spot = shape.spot(index: i, count: bits.count, unit, phase: phase)
        case .none: return (onSphere(bit, time), -1)
        }
        let depth = Float(spot.depth)
        let x = Float(spot.x) * 0.9
        let y = -Float(spot.y) * 0.9
        // On the wall where it can be; its side by its depth.
        let across = max(0, 0.81 - x * x - y * y).squareRoot()
        let z = GlassMath.clamp(depth * 2 - 1, -across, across)
        return (point(x, y, z), GlassMath.clamp(depth, 0, 1))
    }

    /// The flame's sparks: up through the fire, off its tip.
    private func spark(_ bit: GlassBit, _ t: Float) -> SIMD3<Float> {
        let pace: Float
        let rise: Float
        switch pose {
        case .asleep: (pace, rise) = (0.10, 1.1)
        case .sad, .sleepy: (pace, rise) = (0.14, 1.5)
        case .celebrating: (pace, rise) = (0.62, 3.0)
        case .happy: (pace, rise) = (0.42, 2.8)
        case .worried, .determined: (pace, rise) = (0.5, 2.5)
        case .working: (pace, rise) = (0.18 + 0.34 * input.work, 1.3 + 1.6 * input.work)
        default: (pace, rise) = (0.27, 2.5)
        }
        let f = GlassMath.fraction(bit.u + (t * pace + rush) * (0.6 + 0.8 * bit.q))
        let h: Float = rise * f - 0.85
        let narrows: Float = h < 0 ? 1 : 1 + 1.1 * h + 0.5 * h * h
        var reach: Float = 0.74 / narrows * GlassMath.fraction(bit.phase * 7.3).squareRoot()
        if h > 1 { reach += (h - 1) * 0.30 }
        let a: Float = bit.angle + t * (0.8 + bit.q) + h * 1.8
        let sway: Float = 0.07 * sin(t * 2.6 - h * 2.4) * max(h, 0)
        return point(cos(a) * reach + sway, h - 0.22, sin(a) * reach)
    }

    /// The bowl's bubbles: two threads from the sand to the surface, and motes in the water.
    private func bubble(_ bit: GlassBit, _ t: Float) -> SIMD3<Float> {
        if bit.index % 3 == 0 {
            let f = GlassMath.fraction(bit.u + t * (0.16 + 0.10 * bit.q))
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

    private func onSphere(_ bit: GlassBit, _ t: Float) -> SIMD3<Float> {
        let unit = bit.unit
        let spin: Float
        switch pose {
        case .listening: spin = 0.6
        case .asleep: spin = 0.12
        case .sad, .sleepy: spin = 0.15
        case .determined: spin = 0.8
        case .working: spin = 0.5
        case .confused: spin = 0.25
        case .dizzy: spin = 1.2
        default: spin = 0.35
        }
        let a = t * spin
        let lean = 0.25 * sin(t * 0.3)
        let spun = turned(unit, a)
        let y: Float = spun.y * cos(lean) - spun.z * sin(lean)
        let z: Float = spun.y * sin(lean) + spun.z * cos(lean)
        var r: Float = (0.93 + 0.07 * sin(t * 1.3 + bit.phase * GlassMath.tau)) * bit.layer
        switch pose {
        case .listening:
            let wave: Float = 0.65 * sin(unit.y * 10 - t * 8) + 0.35 * sin(unit.y * 6.5 + t * 5.3)
            r *= 1 + 0.17 * voice * wave
        case .worried:
            let shake: Float = GlassMath.fraction(sin(t * 37 + bit.phase * 113) * 4375.85) - 0.5
            r = r * 0.80 + shake * 0.03
        case .determined:
            r *= 0.88
        case .surprised:
            r *= 1.05
        case .love:
            r *= 1 + 0.08 * GlassMath.heartbeat(t)
        default:
            break
        }
        r *= 0.9
        return point(spun.x * r, -y * r, z * r)
    }

    // MARK: To the screen

    /// A point of the body to the world: the shader's `toBody`, the other way.
    func toWorld(_ p: SIMD3<Float>) -> SIMD3<Float> {
        let s0 = stance
        let a = s0.yaw + s0.twist * (p.y - 0.3)
        let c = cos(a)
        let s = sin(a)
        let sy = 1 + s0.squash
        let sx = 1 / sy.squareRoot()
        let up = p.y * sy
        let k: Float = max(up, 0) * max(up, 0) * 0.32
        let x: Float = (c * p.x + s * p.z) * sx + s0.leanX * k + s0.x
        let z: Float = (c * p.z - s * p.x) * sx + s0.leanZ * k
        return SIMD3(x, up + s0.y, z)
    }

    /// A point of the world to the body's own space, its middle at the origin: the shader's.
    func toBody(_ p: SIMD3<Float>) -> SIMD3<Float> {
        let s0 = stance
        let up = p.y - s0.y
        let k: Float = max(up, 0) * max(up, 0) * 0.32
        let sy = 1 + s0.squash
        let sx = 1 / sy.squareRoot()
        let x: Float = (p.x - s0.x - s0.leanX * k) / sx
        let y: Float = up / sy
        let z: Float = (p.z - s0.leanZ * k) / sx
        let a = s0.yaw + s0.twist * (y - 0.3)
        let c = cos(a)
        let s = sin(a)
        return SIMD3(c * x - s * z, y - Self.center, s * x + c * z)
    }

    /// The camera: it goes up and down with the drag, always at the body's middle.
    static let distance: Float = 6.4
    static let fieldOfView: Float = 0.272
    private var cameraPlace: SIMD3<Float> {
        [0, Self.center + sin(elevation) * Self.distance, cos(elevation) * Self.distance]
    }
    private var cameraUp: SIMD3<Float> { [0, cos(elevation), -sin(elevation)] }
    private var cameraBack: SIMD3<Float> { [0, sin(elevation), cos(elevation)] }

    private var coinFacing: SIMD3<Float> {
        simd_normalize(SIMD3<Float>(sin(coin.spin) * 0.94, 0.30, cos(coin.spin) * 0.94))
    }

    /// - Parameter isStrong: Increase Contrast: the body's edge is wide and deep.
    /// - Parameter room: The picture takes in this much more than the body's own, the body as large.
    func uniforms(width: Float, height: Float, isDark: Bool, isStrong: Bool = false, rays: Int, room: Float = 1) -> CreatureGlassUniforms {
        func four(_ v: SIMD3<Float>, _ w: Float = 0) -> SIMD4<Float> { SIMD4(v, w) }
        func lamp(_ i: Int) -> SIMD4<Float> { four(lights[i].p, max(lights[i].radius, 0)) }
        let work: Float? = pose == .working ? input.work : nil
        let inside = kind == .aquarium ? water.contents(pose, work: work, isStill: isStill) : (0..<7).map(lamp)
        let there: Float = coin.stage == .none || coin.isGone ? 0 : coin.size
        var metal: SIMD4<Float> = [0, coin.y, 0, there]
        var facing = coinFacing
        var press = GlassMath.clamp(dent.x, -0.25, 0.45)
        var light = max(glow.x + 0.8 * fire.x, 0)
        var tongue = flame
        if kind == .aquarium {
            press *= 0.25
            metal.w *= 0.62
            if let sinking = water.sinking {
                let rock: Float = 0.05 * sin(sinking.time * 5)
                metal = [rock, sinking.y, 0.10, 0.62]
                facing = sinking.facing
            }
        }
        if kind == .spark {
            let flicker: Float = isStill ? 1 : 1 + 0.05 * sin(time * 7.1) * sin(time * 4.3)
            let hot: Float = pose == .working ? 0.62 + 0.45 * input.work : pose.fire
            light = hot * flicker + 0.18 * fire.x
            tongue = GlassMath.clamp(flame + 0.20 * fire.x, 0.40, 1.32)
        }
        let s = stance
        return CreatureGlassUniforms(
            view: [width, height, time, Self.fieldOfView * room],
            camera: four(cameraPlace),
            cameraX: [1, 0, 0, isStrong ? 1 : 0],
            cameraY: four(cameraUp),
            cameraZ: four(cameraBack),
            tone0: four(tones[0], flamePress.x),
            tone1: four(tones[1], flamePress.y),
            tone2: four(tones[2]),
            tone3: four(tones[3]),
            base: [s.x, s.y, 0, s.yaw],
            shape: [s.squash, s.twist, s.leanX, s.leanZ],
            wobble: four(point(wobble[0].x, wobble[1].x, wobble[2].x) * build.softness, liveliness + stir),
            dent: four(dentDirection, press),
            ripple: four(ripple, ripplePhase),
            coin: metal,
            coinNormal: four(facing),
            touch: four(dentDirection, GlassMath.clamp(touch.x, 0, 1.2)),
            gold: [gold.x, gold.y, rippleHeight, pose == .glyph ? 0.12 : 1],
            options: [isDark ? 1 : 0, Float(rays), tongue, light],
            lights: (inside[0], inside[1], inside[2], inside[3], inside[4], inside[5], inside[6])
        )
    }

    /// Where the glass shows a point of the world inside it: what is far is larger, all of it
    /// inside the wall. `edge`: how near the wall it lands, 1 on it.
    private func bent(_ w: SIMD3<Float>) -> (place: SIMD3<Float>, edge: Float, out: SIMD2<Float>) {
        let cx = stance.x + stance.leanX * 0.36
        let cy = stance.y + Self.center * (1 + stance.squash)
        let dx = w.x - cx
        let dy = w.y - cy
        let r = (dx * dx + dy * dy).squareRoot() + 0.0001
        let far = GlassMath.clamp(0.5 - w.z * 0.5, 0, 1)
        let swell: Float = (0.12 + 0.46 * far) * max(0, 1 - r * r)
        let zoom: Float = min(1 + swell, 0.965 / r)
        return (SIMD3(cx + dx * zoom, cy + dy * zoom, w.z), r * zoom, SIMD2(dx / r, dy / r))
    }

    private static let toneOf = [0, 1, 3, 1, 3, 2, 0, 1, 3, 1]

    /// The swarm as the glass shows it: what is far is larger, what is by the wall is pressed
    /// and drawn out along it, what runs leaves a stroke.
    func write(particles out: UnsafeMutableBufferPointer<CreatureGlassParticle>, isDark: Bool) {
        if kind == .slime || kind == .spark {
            writeOpen(particles: out, isDark: isDark)
            return
        }
        let isTank = kind == .aquarium
        let isGlyph = pose == .glyph
        let isThinking = pose == .thinking
        let dim: Float = pose == .asleep ? 0.55 : (pose == .sleepy ? 0.75 : 1)
        let cosYaw = cos(stance.yaw)
        let sinYaw = sin(stance.yaw)
        let gold = SIMD3<Float>(1, 0.80, 0.30)
        let goldInk = SIMD3<Float>(0.72, 0.46, 0.02)
        for i in 0..<min(bits.count, out.count) {
            let bit = bits[i]
            var p = bit.p
            let sign = isGlyph && isSign(i)
            let isLit = bit.shine >= 0
            // Over the sand, under the face.
            if isTank, sign { p = point(p.x * signShare.x, p.y * signShare.y - 0.13, 0.90) }
            if isTank, isLit { p = point(p.x * 0.86, p.y * 0.74 - 0.12, p.z * 0.86) }
            let distance = simd_length(p)
            let seen = bent(toWorld(p + [0, Self.center, 0]))
            let w = seen.place
            let edge = seen.edge
            let along = max(0, (edge - 0.72) / 0.25) * 1.5
            var stretch = SIMD2<Float>(-seen.out.y, seen.out.x) * along
            let rim = 1 - 0.78 * GlassMath.smooth((edge - 0.80) / 0.14)
            let vx = cosYaw * bit.v.x + sinYaw * bit.v.z
            let speed = (vx * vx + bit.v.y * bit.v.y).squareRoot()
            let stroke = min(speed * 0.36, 1.7)
            if stroke > along, speed > 0.5 { stretch = SIMD2(vx, bit.v.y) / speed * stroke }

            let near = isLit ? bit.shine : GlassMath.clamp((w.z + 0.95) / 1.9, 0, 1)
            let fine: Float = bit.q * bit.q * bit.q * bit.q
            var size: Float = 0.0085 + 0.0095 * near * near + 0.007 * fine * near
            var alpha: Float = 0.30 + 0.70 * near * near
            if isLit {
                size = 0.0075 + 0.0195 * near * near
                alpha = 0.22 + 0.78 * near
            } else if isTank {
                let isBubble = i % 3 == 0
                let light: Float = isBubble ? 0.75 : 0.32
                size = isBubble ? 0.012 + 0.014 * bit.q * bit.q : 0.0055
                alpha = bit.p.y > 0.42 ? 0 : light * (0.4 + 0.6 * near)
            } else if isThinking {
                if let comet = bit.comet {
                    size = 0.031 - 0.005 * Float(comet.place)
                    alpha = 1 - Float(comet.place) * 0.16
                } else {
                    // The rings' tracks and the core, clear enough to be seen as such.
                    size *= 1.15
                    alpha = min(1, alpha * 0.9 + 0.08)
                }
            }
            if pose == .celebrating, !isTank {
                size = size * 1.5 + 0.003
                alpha = min(1, alpha * 1.4)
            }
            if sign {
                size = signSize
                alpha = GlassMath.smooth((0.36 - p.y) / 0.08)
            } else if !isGlyph, p.z > 0 {
                // Clear in front of the eyes, and of the whole face in the glass.
                let isOpen = (isLit && pose != .working) || isTank
                alpha *= isOpen ? clearOfEyes(p) : clearOfFace(p)
            } else if !isGlyph, !isLit, !isTank {
                // What is behind the face shows through between its features.
                alpha *= 0.3 + 0.7 * clearOfFace(p)
            }
            let up = w.y - stance.y - Self.center
            let across = w.x - stance.x
            if distance > 1, w.z < 0, across * across + up * up < 1 { alpha = 0 }
            size *= 1.18 / (1 + 0.22 * simd_length(stretch))
            if isDark || isTank, !isGlyph { alpha = min(1, alpha * 1.15) }
            alpha *= rim

            let tone = tones[Self.toneOf[i % 10]]
            var colour = sign ? gold : tone
            if isTank {
                // Bubbles are white on any page.
                colour = sign ? (isDark ? gold : (goldInk - 0.45) / 0.55) : .one
            } else if !isDark {
                // Ink on white; the shader lightens it back by as much.
                // A warm tone stays gold: as deep as the cool ones it is brown, and reads as dirt.
                let deep: SIMD3<Float> = tone.x > tone.z ? [0.92, 0.74, 0.62] : [0.70, 0.60, 0.80]
                let ink = sign ? goldInk : tone * deep
                if !isLit, !isThinking, !sign { alpha *= 0.72 }
                colour = (ink - 0.45) / 0.55
            }
            out[i] = CreatureGlassParticle(
                place: SIMD4(w, size * grain),
                colour: SIMD4(colour, GlassMath.clamp(alpha * dim, 0, 1)),
                stretch: [stretch.x, stretch.y, 0, 0]
            )
        }
    }

    /// The swarm in a body one cannot see through: small lights by its skin, and the sign large.
    private func writeOpen(particles out: UnsafeMutableBufferPointer<CreatureGlassParticle>, isDark: Bool) {
        let isGlyph = pose == .glyph
        let isSpark = kind == .spark
        let dim: Float = pose == .asleep ? 0.55 : (pose == .sleepy ? 0.75 : 1)
        // Gold in the jelly; in a golden flame the sign is burnt dark.
        let ink: SIMD3<Float> = isSpark ? [0.40, 0.12, 0.02] : [1.0, 0.86, 0.42]
        for i in 0..<min(bits.count, out.count) {
            let bit = bits[i]
            let sign = isGlyph && isSign(i)
            let isLit = bit.shine >= 0
            let distance = simd_length(bit.p)
            let p = isSpark ? inFlame(bit.p, sign: sign, isLit: isLit) : inDome(bit.p, distance, sign: sign)
            let w = toWorld(p + [0, Self.center, 0])
            let near = isLit ? bit.shine : GlassMath.clamp((w.z + 0.95) / 1.9, 0, 1)
            var size: Float
            var alpha: Float
            if isLit {
                size = 0.006 + 0.022 * near * near
                alpha = 0.12 + 0.88 * near
            } else if isSpark {
                let h = bit.p.y + 0.22
                size = 0.008 + 0.017 * bit.q * bit.q * bit.q * bit.q
                let fades: Float = GlassMath.smooth((h + 0.8) / 0.3) * GlassMath.smooth((2.3 - h) / 0.8)
                alpha = (0.55 + 0.45 * near) * fades
            } else {
                size = 0.006 + 0.008 * bit.q * bit.q * bit.q
                alpha = 0.35 + 0.5 * near
                if pose == .celebrating {
                    size = size * 1.5 + 0.003
                    alpha = min(1, alpha * 1.4)
                }
            }
            if sign {
                size = signSize
                alpha = GlassMath.smooth((0.36 - p.y) / 0.08)
            } else if isGlyph {
                // Nothing but the sign in the flame: it is narrower than the swarm's ring.
                alpha *= isSpark ? 0 : 0.35
            } else if bit.p.z > 0 {
                alpha *= clearOfEyes(p)
            }
            let up = w.y - stance.y - Self.center
            let across = w.x - stance.x
            if !isSpark, distance > 1, w.z < 0, across * across + up * up < 1 { alpha = 0 }
            var colour = tones[Self.toneOf[i % 10]]
            if isLit { colour += (.one - colour) * 0.55 }
            if sign { colour = isDark ? (ink - 0.2) / 0.8 : (ink - 0.45) / 0.55 }
            out[i] = CreatureGlassParticle(
                place: SIMD4(w, size * grain),
                colour: SIMD4(colour, GlassMath.clamp(alpha * dim, 0, 1)),
                stretch: .zero
            )
        }
    }

    /// Into the slime's dome: no wider than the jelly is.
    private func inDome(_ p: SIMD3<Float>, _ distance: Float, sign: Bool) -> SIMD3<Float> {
        if sign { return point(p.x * signShare.x, p.y * signShare.y - 0.30, 0.80) }
        let m = min(1, 0.80 / (distance + 0.0001))
        return point(p.x * 0.78 * m, p.y * 0.62 * m - 0.42, p.z * 0.72 * m)
    }

    /// Into the flame: the sign low in it, a busy mood's shape round its heart.
    private func inFlame(_ p: SIMD3<Float>, sign: Bool, isLit: Bool) -> SIMD3<Float> {
        if sign { return point(p.x * signShare.x, p.y * signShare.y - 0.34, 0.80) }
        if isLit { return point(p.x * 0.74, p.y * 0.70 - 0.26, p.z * 0.74) }
        return p
    }

    /// 0 in front of an eye, 1 beside it.
    private func clearOfEyes(_ p: SIMD3<Float>) -> Float {
        let high = (p.y - 0.05 - build.faceLift) / 0.27
        let left = simd_length(SIMD2<Float>((p.x + 0.27) / 0.24, high))
        let right = simd_length(SIMD2<Float>((p.x - 0.27) / 0.24, high))
        return GlassMath.smooth((min(left, right) - 0.8) / 0.35)
    }

    /// 0 over the eyes and the mouth, 1 beside the face.
    private func clearOfFace(_ p: SIMD3<Float>) -> Float {
        let across = p.x / 0.50
        let high = (p.y - build.faceLift + 0.04) / 0.40
        return GlassMath.smooth((simd_length(SIMD2<Float>(across, high)) - 0.72) / 0.42)
    }

    // MARK: Touch

    /// The direction from the body's middle to where a finger meets the glass, in the body's own
    /// space; `nil` beside it. `point` runs from the top left of a picture `side` points square.
    func direction(at point: CGPoint, side: CGFloat) -> SIMD3<Float>? {
        guard side > 0 else { return nil }
        let ray = ray(at: point, side: side).way
        let middle: SIMD3<Float> = [stance.x, stance.y + Self.center * (1 + stance.squash), 0]
        let from = cameraPlace - middle
        let radius: Float = 1.04
        let along = simd_dot(from, ray)
        let inside = along * along - simd_length_squared(from) + radius * radius
        guard inside >= 0 else { return nil }
        let p = (from + ray * (-along - inside.squareRoot())) / radius
        return turned(p, -stance.yaw)
    }

    /// From the camera through a point of a picture `side` points square.
    func ray(at point: CGPoint, side: CGFloat) -> (from: SIMD3<Float>, way: SIMD3<Float>) {
        let a = Float((point.x - side / 2) / side) * 2 * Self.fieldOfView
        let b = Float((side / 2 - point.y) / side) * 2 * Self.fieldOfView
        let across = SIMD3<Float>(a, 0, 0)
        let upwards: SIMD3<Float> = cameraUp * b
        return (cameraPlace, simd_normalize(across + upwards - cameraBack))
    }

    // MARK: Over the glass

    /// Where a point of the face lands in a picture `side` points square, and how it is pressed
    /// there.
    struct Spot {
        var point: CGPoint
        var scale: CGSize
        var skew: CGFloat
        var opacity: CGFloat
    }

    /// The body's radius in a picture `side` points square.
    static func radius(in side: CGFloat) -> CGFloat {
        side / 2 / CGFloat(distance * fieldOfView) * 1.012
    }

    /// - Parameters:
    ///   - x: Across the face, in the radius of the sphere of particles, as `CreatureEye.x`.
    ///   - v: Down the face, the same.
    func spot(_ x: Double, _ v: Double, side: CGFloat) -> Spot {
        let s0 = stance
        let unit = Self.radius(in: side) / 1.012
        let radius = Float(unit * 1.012) * build.faceSize
        let rise = Self.center + build.faceLift
        let sy = 1 + s0.squash
        let sx = 1 / sy.squareRoot()
        let middle = rise * sy
        let scale = Float(unit)
        let half = Float(side / 2)
        let cx: Float = half + (s0.leanX * 0.32 * middle * middle + s0.x) * scale
        let cy: Float = half - (s0.y + middle - Self.center) * cos(elevation) * scale
        let turn = s0.yaw + s0.twist * 0.75
        let c = cos(turn)
        let s = sin(turn)
        let fit = Float(CreatureFace.scale / 1.2)
        let u = Float(x) * fit
        let w: Float = 0.04 / 1.2 - Float(v) * fit - s0.pitch
        let z = max(0.05, 1 - u * u - w * w).squareRoot()
        let facing = -s * u + c * z
        let up = (rise + w * build.faceSize) * sy
        let lean = s0.leanX * 0.32 * (up * up - middle * middle)
        let tall = 1 + s0.squash * 0.35
        let across: Float = (c * u + s * z) * sx * radius + lean * scale
        let wide: Float = GlassMath.clamp(facing / z, 0, 1.05) / tall.squareRoot()
        return Spot(
            point: CGPoint(x: CGFloat(cx + across), y: CGFloat(cy - w * sy * radius)),
            scale: CGSize(width: CGFloat(wide), height: CGFloat(tall)),
            skew: CGFloat(-s0.leanX * 0.10),
            opacity: CGFloat(GlassMath.smooth((facing - 0.12) / 0.3))
        )
    }

    /// Where a point beside the body, in its radius from its middle (y down), lands in a picture
    /// `side` points square: it goes up, leans and squashes with the body. For a hat, a hand.
    func silhouette(_ x: Double, _ v: Double, side: CGFloat) -> CGPoint {
        let s0 = stance
        let sy = 1 + s0.squash
        let sx = 1 / sy.squareRoot()
        let up = (Self.center - Float(v)) * sy
        let lift = max(up, 0)
        let wx: Float = Float(x) * sx + s0.leanX * 0.32 * lift * lift + s0.x
        let wy: Float = (up + s0.y - Self.center) * cos(elevation)
        let unit = Self.radius(in: side)
        return CGPoint(x: side / 2 + CGFloat(wx) * unit, y: side / 2 - CGFloat(wy) * unit)
    }

    /// Where a particle shows in a picture `side` points square, and whether it is on the near
    /// side: for the lines between the nodes of a connection.
    func screen(of index: Int, side: CGFloat) -> (point: CGPoint, depth: Double)? {
        guard bits.indices.contains(index) else { return nil }
        let bit = bits[index]
        var p = bit.p
        switch kind {
        case .drop: break
        case .aquarium: p = point(p.x * 0.86, p.y * 0.74 - 0.12, p.z * 0.86)
        case .slime: p = inDome(p, simd_length(p), sign: false)
        case .spark: p = inFlame(p, sign: false, isLit: true)
        }
        var w = toWorld(p + [0, Self.center, 0])
        if kind == .drop || kind == .aquarium { w = bent(w).place }
        return (flat(w, side: side), Double(max(bit.shine, 0)))
    }

    /// A place in the world, in a picture `side` points square.
    func flat(_ w: SIMD3<Float>, side: CGFloat) -> CGPoint {
        let d = w - cameraPlace
        let z = -simd_dot(d, cameraBack) * Self.fieldOfView
        let half = Float(side / 2)
        let x = half + d.x / z * half
        let y = half - simd_dot(d, cameraUp) / z * half
        return CGPoint(x: CGFloat(x), y: CGFloat(y))
    }
}
