//
//  CreatureCompanion.swift
//  DesignKit
//
//  Who lives beside a body of `ParticleCreature` (9.24.0): the piggy bank. It is alive as the creature
//  is: it breathes, blinks, looks about, at the creature and at the person, sniffs the floor, trots on
//  the spot, shakes itself, sneezes its coin out and catches it. It takes up the creature's mood after
//  a moment (listens with its ears up, hops when it is glad, sleeps when it sleeps), is glad to be
//  petted and catches the coin of `CreatureGesture.coin`. A thing that stands beside the creature
//  (`CreatureAccessory.Place.beside`) is one if its `Traits.isAlive`.
//  Springs and a few timers, plain numbers for Shaders/CreatureWear.h (`Pose`): no Metal, no views.
//

import SwiftUI
import simd

enum CreatureCompanionMetrics {
    /// A coin given: its old one goes in, the new one falls and is caught this long after.
    static let coinSinks: Double = 0.35
    static let caught: Double = 1.05
    static let coinLasts: Double = 3.4
    /// How long it is glad to be petted, and hearts go up from it.
    static let glad: Double = 1.5
    static let hearts: Double = 1.6
    /// The creature gives it room: aside by this much of its radius, over this long.
    static let room: CGFloat = 0.16
    static let makesRoom: Double = 0.5
    /// Where a finger meets it: a circle round its middle, in its size, a little larger than it is.
    static let reach: Float = 1.25
    /// How far past the creature's frame a finger still meets it, a share of the frame's side.
    static let past: CGFloat = 0.22
    /// The creature turns to it for this long when something happens to it.
    static let attention: Double = 2.2
}

/// Something that happened to the creature or to who is beside it (9.24.0): `.onCreatureEvent(_:)`.
public enum CreatureEvent: Hashable, Sendable {
    /// It was tapped.
    case tapped
    /// Who is beside it was petted.
    case petted(CreatureAccessory)
    /// Who is beside it sneezed.
    case sneezed(CreatureAccessory)
    /// Who is beside it caught a coin.
    case caughtCoin(CreatureAccessory)
}

struct CreatureEventAction {
    let action: @MainActor (CreatureEvent) -> Void
}

extension EnvironmentValues {
    @Entry var creatureEvents: CreatureEventAction?
}

public extension View {
    /// Tells what happens to the `ParticleCreature` inside this view and to who is beside it (9.24.0): a
    /// tap, the piggy petted, its sneeze, a coin it caught. For the app's own line or sound; the
    /// movements and the haptics are played already. The sphere of particles tells only its taps.
    ///
    /// ```swift
    /// ParticleCreature(isInteractive: true, speech: line, accessories: [.piggyBank])
    ///     .onCreatureEvent { event in
    ///         if case .sneezed = event { line = CreatureSpeech("Bless you!") }
    ///     }
    /// ```
    func onCreatureEvent(_ action: @escaping @MainActor (CreatureEvent) -> Void) -> some View {
        environment(\.creatureEvents, CreatureEventAction(action: action))
    }
}

final class CreatureCompanion {
    /// Where the creature looks to look at it, -1…1, y down.
    static let side: SIMD2<Double> = [0.62, 0.6]

    /// What it does by itself now and then.
    enum Act: CaseIterable {
        case peek, sniff, trot, shake, sneeze

        var duration: Float {
            switch self {
            case .sniff, .trot: 2.0
            case .shake: 0.9
            case .sneeze: 1.5
            case .peek: 1.8
            }
        }

        /// Their order: the sneeze is rare.
        static let order: [Act] = [.peek, .sniff, .trot, .shake, .sniff, .peek, .trot, .sneeze]
    }

    /// What Shaders/CreatureWear.h draws: `pet`, `petHead`, `petFace`, `petParts`.
    struct Pose: Equatable {
        /// Squash, the height of a hop, roll, the coin's turn.
        var body: SIMD4<Float> = .zero
        /// Turn, nod, tilt, ears: -1 hanging … 1 pricked.
        var head: SIMD4<Float> = .zero
        /// Eyes shut, glad, the mouth open, a sniff.
        var face: SIMD4<Float> = .zero
        /// The tail's wag, the phase and the height of a trot, the coin over its slot.
        var parts: SIMD4<Float> = .zero
        /// Which way it stands, added to the body's own.
        var yaw: Float = 0
    }

    let thing: CreatureAccessory
    let isStill: Bool
    private(set) var pose = Pose()
    /// What happened to it since it was last asked.
    private(set) var events: [CreatureEvent] = []

    private var time: Float = 0
    private var squash = GlassSpring(stiffness: 190, damping: 10)
    private var roll = GlassSpring(stiffness: 150, damping: 9)
    private var turn = GlassSpring(stiffness: 90, damping: 14)
    private var nod = GlassSpring(0.08, stiffness: 90, damping: 14)
    private var tilt = GlassSpring(stiffness: 70, damping: 11)
    private var ears = GlassSpring(0.1, stiffness: 160, damping: 9)
    private var yaw = GlassSpring(stiffness: 55, damping: 11)
    private var shut = GlassSpring(stiffness: 320, damping: 30)
    private var open = GlassSpring(stiffness: 240, damping: 22)
    private var glad = GlassSpring(0.15, stiffness: 60, damping: 14)
    private var step = GlassSpring(stiffness: 120, damping: 18)
    private var y: Float = 0
    private var vy: Float = 0
    private var phase: Float = 0
    private var tail: Float = 0
    private var tailSpeed: Float = 2
    private var act: Act?
    private var actAt: Float = -9
    private var nextAct: Float = 2.2
    private var acts = 0
    private var hasSneezed = false
    private var sneezedAt: Float = -9
    private var pokedAt: Float = -9
    private var coinAt: Float = -9
    private var hasCaught = true
    /// The hops to come: when, and how fast up.
    private var hops: [(at: Float, speed: Float)] = []
    private var mood: CreaturePose = .idle

    init(_ thing: CreatureAccessory, isStill: Bool) {
        self.thing = thing
        self.isStill = isStill
        settle(.idle)
    }

    // MARK: What it is told

    /// A finger petted it.
    func poke() {
        events.append(.petted(thing))
        guard !isStill else { return }
        pokedAt = time
        hops.append((time + 0.02, 1.9))
        ears.v += 6
    }

    /// A coin for it.
    func give() {
        guard !isStill else { return }
        coinAt = time
        hasCaught = false
        act = nil
    }

    /// The creature hops: so does it, a moment later.
    func hopAlong() {
        guard !isStill else { return }
        hops.append((time + 0.14, 1.7))
    }

    func perform(_ next: Act) {
        act = next
        actAt = time
        hasSneezed = false
    }

    func takeEvents() -> [CreatureEvent] {
        defer { events = [] }
        return events
    }

    /// Hearts go up from it, 0…1 of their way; `nil`: none.
    var hearts: Double? {
        let since = Double(time - pokedAt)
        return since >= 0 && since < CreatureCompanionMetrics.hearts ? since / CreatureCompanionMetrics.hearts : nil
    }

    /// How much the creature looks at it now, 0…1.
    var attention: Double {
        [pokedAt, coinAt, sneezedAt].map { at -> Double in
            let since = Double(time - at)
            let lasts = CreatureCompanionMetrics.attention
            guard since >= 0, since < lasts else { return 0 }
            return CreatureMotion.ease(since / 0.2) * (1 - CreatureMotion.ease((since - lasts + 0.4) / 0.4))
        }.max() ?? 0
    }

    /// How far a coin has fallen on its way, under 1 while it falls: the creature looks up at it.
    var isCoinFalling: Bool {
        let since = time - coinAt
        return since >= 0 && since < Float(CreatureCompanionMetrics.caught)
    }

    /// Since it sneezed, in seconds: the creature starts at it.
    var sinceSneeze: Double { Double(time - sneezedAt) }

    // MARK: Time

    /// What it wants to be this moment.
    private struct Wish {
        var squash: Float = 0
        var roll: Float = 0
        var turn: Float = 0
        var nod: Float = 0.10
        var tilt: Float = 0
        var ears: Float = 0.12
        var yaw: Float = 0
        var shut: Float = 0
        var open: Float = 0
        var glad: Float = 0.15
        var step: Float = 0
        var tail: Float = 2.2
        var sniff: Float = 0
        var coin: Float = 0
        var spin: Float = 0
    }

    func step(_ dt: Float, mood new: CreaturePose) {
        guard !isStill, dt > 0 else { return }
        let dt = min(dt, 0.05)
        time += dt
        if new != mood, new == .happy || new == .celebrating { hopAlong() }
        mood = new
        chooseAct()

        var wish = Wish()
        lookAbout(&wish)
        feel(&wish)
        play(&wish)
        if time - pokedAt < Float(CreatureCompanionMetrics.glad) { enjoy(&wish) }
        catchCoin(&wish)

        var left = dt
        while left > 0.00001 {
            let part = min(left, 1 / 120)
            move(part, wish)
            left -= part
        }
        phase += dt * 13
        tailSpeed += (wish.tail - tailSpeed) * min(1, dt * 5)
        tail += dt * tailSpeed
        takePose(wish)
    }

    /// Everything where the mood puts it in the end: Reduce Motion, a picture.
    func settle(_ mood: CreaturePose) {
        self.mood = mood
        var wish = Wish()
        wish.turn = 0.12
        wish.glad = 0.45
        feel(&wish)
        if mood == .celebrating { wish.shut = 1 }
        squash.set(wish.squash)
        roll.set(0)
        turn.set(wish.turn)
        nod.set(wish.nod)
        tilt.set(wish.tilt)
        ears.set(wish.ears)
        yaw.set(0)
        shut.set(wish.shut)
        open.set(wish.open)
        glad.set(wish.glad)
        step.set(0)
        y = 0
        takePose(wish)
    }

    private func chooseAct() {
        if let act, time - actAt >= act.duration {
            self.act = nil
            nextAct = time + 3 + 3.5 * GlassMath.hash(Double(acts) * 3.3)
        }
        guard act == nil, mood == .idle, time > nextAct, time - pokedAt > 2, time - coinAt > Float(CreatureCompanionMetrics.coinLasts)
        else { return }
        perform(Act.order[acts % Act.order.count])
        acts += 1
    }

    /// Before it, at the creature, about; it breathes and blinks.
    private func lookAbout(_ wish: inout Wish) {
        let k = (time / 1.9).rounded(.down)
        let where_ = GlassMath.hash(Double(k) * 7.7)
        if where_ < 0.45 {
            wish.turn = 0.30
        } else if where_ < 0.75 {
            wish.turn = -0.42
            wish.nod = 0.16
            wish.tilt = 0.06
        } else {
            wish.turn = 0.75 * (GlassMath.hash(Double(k) * 3.1) - 0.4)
            wish.nod = -0.02
        }
        wish.squash = 0.018 * sin(time * 2.6)
        let since = time.truncatingRemainder(dividingBy: 3.7)
        if since < 0.15 { wish.shut = sin(since / 0.15 * .pi) }
    }

    /// It takes up the creature's mood.
    private func feel(_ wish: inout Wish) {
        switch mood {
        case .happy, .proud, .love, .wink, .glyph:
            wish.glad = 0.9
            wish.tail = 11
            wish.ears = 0.5
        case .celebrating:
            wish.glad = 1
            wish.tail = 14
            wish.ears = 0.8
            wish.shut = max(wish.shut, sin(time * 3.2) > 0.2 ? 1 : 0)
            wish.open = 0.6 * (1 - wish.shut)
            if !isStill, y <= 0, hops.isEmpty { hops.append((time + 0.22, 2.1)) }
        case .asleep, .sleepy:
            wish.shut = mood == .asleep ? 1 : 0.6
            wish.ears = -0.55
            wish.nod = -0.10
            wish.turn = -0.12
            wish.squash = -0.17 + 0.045 * sin(time * 1.5)
            wish.tail = 0.3
            wish.tilt = 0.12
        case .listening:
            wish.ears = 1
            wish.turn = 0.3
            wish.nod = 0.12
            wish.tilt = 0.2
        case .thinking, .answering, .searching, .calculating, .connecting, .writing, .working, .confused:
            // On what the creature is doing.
            wish.turn = -0.5
            wish.nod = 0.2
            wish.ears = 0.5
            wish.tilt = mood == .thinking || mood == .confused ? 0.12 : 0
        case .surprised, .dizzy:
            wish.ears = 1
            wish.open = 0.7
            wish.turn = -0.4
            wish.nod = 0.2
        case .sad, .worried:
            wish.ears = -0.9
            wish.turn = -0.45
            wish.nod = 0.02
            wish.tail = 0.5
            wish.shut = max(wish.shut, 0.2)
        case .idle, .determined:
            break
        }
    }

    /// Its own acts.
    private func play(_ wish: inout Wish) {
        guard let act else { return }
        let p = (time - actAt) / act.duration
        func hold(_ up: Float, _ down: Float) -> Float {
            GlassMath.smooth(p / up) * (1 - GlassMath.smooth((p - down) / (1 - down)))
        }
        switch act {
        case .sniff:
            let down = hold(0.15, 0.85)
            wish.nod = 0.08 - 0.42 * down
            wish.turn = 0.35 * sin(p * 5) * down
            wish.sniff = down * sin(time * 26)
            wish.squash -= 0.03 * down
        case .trot:
            let on = hold(0.12, 0.85)
            wish.step = 0.20 * on
            wish.yaw = 0.75 * sin(GlassMath.tau * p) * on
            wish.roll = 0.05 * sin(phase) * on
            wish.tail = 9
            wish.glad = 0.6
        case .shake:
            let on = sin(.pi * p)
            wish.roll = 0.20 * sin(time * 38) * on
            wish.ears = 0.6 * sin(time * 38) * on
            wish.shut = max(wish.shut, on)
        case .peek:
            let on = hold(0.15, 0.85)
            wish.turn = 0.36
            wish.nod = 0.2
            wish.tilt = 0.28 * on
            wish.ears = 0.7 * on
            wish.glad = 0.5
        case .sneeze:
            if p < 0.42 {
                // It comes…
                let on = GlassMath.smooth(p / 0.4)
                wish.nod = 0.26 * on
                wish.shut = GlassMath.smooth(p / 0.3)
                wish.open = 0.7 * on
                wish.squash += 0.10 * on
                wish.ears = 0.4
            } else if p < 0.6 {
                wish.nod = -0.30
                wish.shut = 1
                wish.open = 0.2
                wish.squash -= 0.12
            } else {
                wish.nod = 0.12
                wish.ears = 0.8
            }
            if p >= 0.42, !hasSneezed {
                hasSneezed = true
                sneezedAt = time
                squash.v -= 2.6
                hops.append((time, 1.1))
                events.append(.sneezed(thing))
            }
        }
        // The coin flies up out of the slot and back in.
        let since = time - sneezedAt
        if since >= 0, since < 0.7 {
            wish.coin = 6 * (since / 0.7) * (1 - since / 0.7)
            wish.spin = since * 18
        }
    }

    /// Petted: a hop, eyes shut with joy.
    private func enjoy(_ wish: inout Wish) {
        let since = time - pokedAt
        wish.glad = 1
        wish.shut = since > 0.12 ? 1 : 0
        wish.open = since < 0.12 || since > 0.9 ? 0.8 : 0
        wish.tail = 15
        wish.ears = 0.7
        wish.nod = 0.2
        wish.turn = 0.3
    }

    /// The coin in its slot goes in, another falls: it looks up with an open mouth, catches it with
    /// a gulp and hops.
    private func catchCoin(_ wish: inout Wish) {
        let since = time - coinAt
        guard since >= 0, since < Float(CreatureCompanionMetrics.coinLasts) else { return }
        let sinks = Float(CreatureCompanionMetrics.coinSinks)
        let caught = Float(CreatureCompanionMetrics.caught)
        if since < sinks {
            wish.coin = -0.62 * GlassMath.smooth(since / sinks)
            wish.spin = 0
            wish.nod = 0.30
            wish.turn = 0.1
            wish.ears = 1
            wish.open = 0
        } else if since < caught {
            let fallen = (since - sinks) / (caught - sinks)
            wish.coin = 5.2 * (1 - fallen * fallen)
            wish.spin = (1 - fallen) * 9
            wish.nod = 0.34
            wish.turn = 0.05
            wish.ears = 1
            wish.open = 0.75
        } else {
            let after = since - caught
            wish.coin = 0.10 * abs(sin(after * 14)) * exp(-after * 7)
            wish.spin = 0
            wish.glad = 1
            wish.tail = 15
            wish.ears = 0.8
            wish.turn = 0.30
            wish.nod = 0.16
            wish.shut = after > 0.15 && after < 1.7 ? 1 : 0
            wish.open = 0
            if !hasCaught {
                hasCaught = true
                squash.v -= 4.2
                hops += [(time + 0.30, 2.0), (time + 0.85, 1.6)]
                events.append(.caughtCoin(thing))
            }
        }
    }

    private func move(_ dt: Float, _ wish: Wish) {
        while let next = hops.firstIndex(where: { $0.at <= time }) {
            let hop = hops.remove(at: next)
            guard y <= 0.02 else { continue }
            vy = hop.speed
            y = 0.001
            squash.v += 2.6
        }
        if y > 0 || vy > 0 {
            vy -= 9.4 * dt
            y += vy * dt
            if y <= 0 {
                squash.v -= max(-vy, 0) * 1.3
                y = 0
                vy = 0
            }
        }
        squash.to = wish.squash
        roll.to = wish.roll
        turn.to = wish.turn
        nod.to = wish.nod
        tilt.to = wish.tilt
        ears.to = wish.ears
        yaw.to = wish.yaw
        shut.to = wish.shut
        open.to = wish.open
        glad.to = wish.glad
        step.to = wish.step
        squash.step(dt)
        roll.step(dt)
        turn.step(dt)
        nod.step(dt)
        tilt.step(dt)
        ears.step(dt)
        yaw.step(dt)
        shut.step(dt)
        open.step(dt)
        glad.step(dt)
        step.step(dt)
    }

    private func takePose(_ wish: Wish) {
        pose = Pose(
            body: [GlassMath.clamp(squash.x, -0.35, 0.3), y, roll.x, wish.spin],
            head: [turn.x, nod.x, tilt.x, GlassMath.clamp(ears.x, -1, 1)],
            face: [GlassMath.clamp(shut.x, 0, 1), GlassMath.clamp(glad.x, 0, 1), GlassMath.clamp(open.x, 0, 1), wish.sniff],
            parts: [sin(tail), phase, max(step.x, 0), wish.coin],
            yaw: yaw.x
        )
    }
}
