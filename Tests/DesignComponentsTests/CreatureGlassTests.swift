//
//  CreatureGlassTests.swift
//  DesignComponentsTests
//
//  Pins what the bodies of glass do (9.18.0, Media/Glass): every mood in every body stays finite and
//  inside its picture for seconds of frames; a tap, three taps, a held finger, a turn, a coin, the
//  gestures, words, a doze and waking each show what they should and come to rest after; the
//  shaders have what the renderer asks for; a frame's work on the processor is short.
//

import Testing
import Foundation
import Metal
import SwiftUI
import simd
import DesignTokens
@testable import DesignComponents

private let square = CGSize(width: 240, height: 240)
private let start = 1_000.0

@MainActor
struct CreatureGlassTests {
    private static let moods: [ParticleCreature.Mood] = [
        .idle, .listening, .thinking, .answering, .working(progress: 0.5), .searching, .calculating, .connecting,
        .writing, .happy, .celebrating, .surprised, .love, .proud, .wink, .confused, .determined, .worried, .sad,
        .sleepy, .asleep, .glyph("₸"), .glyph("$"),
    ]

    /// A creature driven by hand, 30 frames a second.
    private final class Puppet {
        let engine = ParticleCreatureEngine()
        let kind: CreatureGlassKind
        var style = ParticleCreature.Style.hero
        var mood = ParticleCreature.Mood.idle
        var ambience = CreatureAmbience.still
        var accessories: [CreatureAccessory] = []
        var accessory: CreatureAccessory? {
            get { accessories.first }
            set { accessories = newValue.map { [$0] } ?? [] }
        }
        var time = 0.0
        private(set) var stage: CreatureGlassStage?

        init(_ kind: CreatureGlassKind) {
            self.kind = kind
        }

        var date: Date { Date(timeIntervalSinceReferenceDate: start + time) }
        var model: CreatureGlassModel { stage!.model }
        var center: CGPoint { CGPoint(x: square.width / 2, y: square.height * 0.47) }

        func frame(still: Bool = false) {
            stage = engine.glassStage(
                kind: kind, size: style == .hero ? square : CGSize(width: 40, height: 40), mood: mood, style: style, level: nil,
                time: still ? nil : start + time, runs: true, onLight: true, still: nil, isRTL: false,
                ambience: ambience, accessories: accessories
            )
        }

        /// Runs `seconds` and calls `each` after every frame.
        func run(_ seconds: Double, each: () -> Void = {}) {
            let frames = max(1, Int(seconds * 30 + 0.5))
            for _ in 0..<frames {
                time += 1.0 / 30
                frame()
                each()
            }
        }

        func tap() {
            engine.touch(at: center, from: center, since: 0)
            run(0.07)
            if engine.endTouch(moved: 0, after: 0.07) == .tap { engine.poke(at: center, date: date) }
        }
    }

    private static func isFine(_ stage: CreatureGlassStage) -> Bool {
        let model = stage.model
        let s = model.stance
        let numbers = [s.x, s.y, s.yaw, s.squash, s.twist, s.leanX, s.leanZ, s.pitch]
        guard numbers.allSatisfy(\.isFinite), abs(s.squash) <= 0.5, abs(s.leanX) < 1.5, s.y > -0.4, s.y < 1.2 else { return false }
        guard model.bits.allSatisfy({ $0.p.x.isFinite && $0.p.y.isFinite && $0.p.z.isFinite && abs($0.p.x) < 2.2 && abs($0.p.y) < 4 })
        else { return false }
        let u = model.uniforms(width: 480, height: 480, isDark: false, rays: 3)
        guard u.options.z.isFinite, u.options.w.isFinite, u.tone0.x.isFinite, u.lights.0.x.isFinite, u.lights.6.w.isFinite
        else { return false }
        let eye = model.spot(0.25, 0, side: stage.placement.side)
        return eye.point.x.isFinite && eye.point.y.isFinite
    }

    @Test("Every mood in every body stays finite and in place for three seconds", arguments: CreatureGlassKind.allCases)
    func moods(kind: CreatureGlassKind) {
        for mood in Self.moods {
            let puppet = Puppet(kind)
            puppet.frame()
            puppet.mood = mood
            var bad = 0
            puppet.run(3) { if !Self.isFine(puppet.stage!) { bad += 1 } }
            #expect(bad == 0, "\(kind) \(mood)")
            #expect(puppet.model.pose == CreaturePose(mood), "\(kind) \(mood) is shown in the end")
        }
    }

    @Test("One mood after another, a second each, without a break", arguments: CreatureGlassKind.allCases)
    func chain(kind: CreatureGlassKind) {
        let puppet = Puppet(kind)
        puppet.frame()
        for mood in Self.moods + Self.moods.reversed() {
            puppet.mood = mood
            puppet.run(1) { #expect(Self.isFine(puppet.stage!), "\(kind) \(mood)") }
        }
    }

    @Test("A still frame shows each mood settled", arguments: CreatureGlassKind.allCases)
    func still(kind: CreatureGlassKind) {
        for mood in Self.moods {
            let puppet = Puppet(kind)
            puppet.mood = mood
            puppet.frame(still: true)
            #expect(Self.isFine(puppet.stage!))
            #expect(puppet.model.pose == CreaturePose(mood))
        }
    }

    @Test("A tap makes it glad and dents it; it rests after", arguments: CreatureGlassKind.allCases)
    func tap(kind: CreatureGlassKind) {
        let puppet = Puppet(kind)
        puppet.frame()
        puppet.run(0.5)
        puppet.tap()
        puppet.run(0.2)
        #expect(puppet.engine.pose == .happy)
        #expect(puppet.model.pose == .happy)
        puppet.run(4)
        #expect(puppet.engine.pose == .idle)
        #expect(!puppet.model.isHeld)
        #expect(abs(puppet.model.stance.squash) < 0.08)
    }

    @Test("Three quick taps make it dizzy, then it comes round")
    func dizzy() {
        let puppet = Puppet(.drop)
        puppet.frame()
        for _ in 0..<3 {
            puppet.tap()
            puppet.run(0.15)
        }
        #expect(puppet.model.pose == .dizzy)
        // Once round, and its spiral eyes face the person while it is still dizzy.
        puppet.run(1.3)
        #expect(puppet.model.pose == .dizzy)
        #expect(cos(Double(puppet.model.stance.yaw)) > 0.8)
        puppet.run(6)
        #expect(puppet.model.pose == .idle)
        // It has turned back to face the person.
        let yaw = Double(puppet.model.stance.yaw)
        #expect(abs(sin(yaw / 2)) < 0.12)
    }

    @Test("A held finger gathers the light, and lets it go", arguments: CreatureGlassKind.allCases)
    func hold(kind: CreatureGlassKind) {
        let puppet = Puppet(kind)
        puppet.frame()
        let point = CGPoint(x: puppet.center.x + 12, y: puppet.center.y + 10)
        puppet.engine.touch(at: point, from: point, since: 0)
        puppet.run(1)
        #expect(puppet.model.isHeld)
        #expect(puppet.model.uniforms(width: 100, height: 100, isDark: false, rays: 1).touch.w > 0.7)
        #expect(puppet.engine.endTouch(moved: 0, after: 1) == .none, "a long hold is not a tap")
        puppet.run(2)
        #expect(!puppet.model.isHeld)
        #expect(puppet.model.uniforms(width: 100, height: 100, isDark: false, rays: 1).touch.w < 0.05)
        #expect(puppet.model.pose == .idle)
    }

    @Test("A quick drag turns it; let go, it spins on and comes back", arguments: CreatureGlassKind.allCases)
    func turn(kind: CreatureGlassKind) {
        let puppet = Puppet(kind)
        puppet.frame()
        let from = puppet.center
        var farthest = 0.0
        for step in 0...10 {
            let at = CGPoint(x: from.x + Double(step) * 9, y: from.y)
            puppet.engine.touch(at: at, from: from, since: Double(step) / 30)
            puppet.run(1.0 / 30)
            farthest = max(farthest, Double(puppet.model.stance.yaw))
        }
        #expect(puppet.model.isDragging)
        #expect(farthest > 0.6)
        #expect(puppet.engine.endTouch(moved: 90, after: 0.36) == .none)
        puppet.run(7)
        #expect(abs(sin(Double(puppet.model.stance.yaw) / 2)) < 0.1)
    }

    @Test("A coin falls in, its sign shows, it is glad and goes back", arguments: CreatureGlassKind.allCases)
    func coin(kind: CreatureGlassKind) {
        let puppet = Puppet(kind)
        puppet.frame()
        puppet.run(0.3)
        puppet.engine.perform(.coin("₸"), date: puppet.date)
        puppet.run(0.2)
        #expect(puppet.model.coin.stage == .falling)
        var seen: Set<String> = []
        puppet.run(CreatureCoin.length) { seen.insert("\(puppet.model.pose)") }
        #expect(seen.contains("glyph"), "\(kind) draws the sign")
        #expect(seen.contains("happy"))
        puppet.run(1.5)
        #expect(puppet.model.pose == .idle)
        #expect(puppet.model.coin.stage == .none)
        #expect(puppet.model.water.coins.count == (kind == .aquarium ? 1 : 0))
    }

    @Test("Every gesture moves it and lets it stand as before", arguments: [
        CreatureGesture.nod, .shake, .hop, .shrug, .flinch, .perk, .wave, .point(.leading), .point(.trailing), .point(.up), .point(.down),
    ])
    func gestures(gesture: CreatureGesture) {
        for kind in [CreatureGlassKind.drop, .slime] {
            let puppet = Puppet(kind)
            puppet.frame()
            puppet.run(1)
            let before = puppet.model.stance
            puppet.engine.perform(gesture, date: puppet.date)
            var moved: Float = 0
            puppet.run(gesture.duration) {
                let s = puppet.model.stance
                let part = abs(s.y - before.y) + abs(s.yaw - before.yaw) + abs(s.squash - before.squash)
                moved = max(moved, part + abs(s.leanX - before.leanX) + abs(s.pitch))
                #expect(Self.isFine(puppet.stage!))
            }
            #expect(moved > 0.06, "\(kind) \(gesture)")
            puppet.run(2)
            #expect(abs(puppet.model.stance.yaw) < 0.05 && puppet.model.stance.pitch == 0)
        }
    }

    @Test("It talks while the letters leave, and the eyes go to a thought")
    func speech() {
        let puppet = Puppet(.drop)
        puppet.frame()
        puppet.engine.speak(CreatureSpeech("Three payments this week"), date: puppet.date)
        var widest = 0.0
        puppet.run(1) { widest = max(widest, puppet.stage!.moment.face.mouth.open) }
        #expect(puppet.stage!.moment.face.mouth.form == .open || widest > 0.3)
        #expect(widest > 0.3)
        puppet.run(6)
        #expect(puppet.stage!.moment.face.mouth.form == .none)
    }

    @Test("Left alone it dozes off; a touch wakes it")
    func doze() {
        let puppet = Puppet(.drop)
        puppet.ambience = CreatureAmbience(fidgets: true, dozesAfter: 3)
        puppet.frame()
        puppet.run(3.5)
        #expect(puppet.model.pose == .sleepy)
        puppet.run(6)
        #expect(puppet.model.pose == .asleep)
        puppet.tap()
        puppet.run(0.2)
        #expect(puppet.model.pose == .happy)
        puppet.run(2)
        #expect(puppet.model.pose == .idle)
    }

    @Test("The work done fills it: more of the swarm is bright", arguments: CreatureGlassKind.allCases)
    func work(kind: CreatureGlassKind) {
        guard kind == .drop || kind == .slime else { return }
        func bright(_ progress: Double) -> Int {
            let puppet = Puppet(kind)
            puppet.mood = .working(progress: progress)
            puppet.frame(still: true)
            return puppet.model.bits.filter { $0.shine > 0.5 }.count
        }
        let steps = [0.1, 0.4, 0.7, 1.0].map(bright)
        #expect(steps == steps.sorted())
        #expect(steps[3] > steps[0] * 2)
    }

    @Test("Off the screen it does not move, and shows a new mood at once")
    func held() {
        let engine = ParticleCreatureEngine()
        func frame(_ mood: ParticleCreature.Mood, _ time: Double, runs: Bool) -> CreatureGlassStage {
            engine.glassStage(kind: .drop, size: square, mood: mood, style: .hero, level: nil, time: start + time,
                              runs: runs, onLight: true, still: nil, isRTL: false, ambience: .still, accessories: [])!
        }
        _ = frame(.idle, 0, runs: true)
        let before = frame(.idle, 0.03, runs: true).model.bits.map(\.p)
        let after = frame(.idle, 5, runs: false).model.bits.map(\.p)
        #expect(before == after)
        #expect(frame(.sad, 5, runs: false).model.pose == .sad)
        #expect(abs(engine.glass!.stance.squash - CreaturePose.sad.squash) < 0.001)
    }

    @Test("Held still, it shows a new mood whole: the face, the work done, a sign with no coin before it", arguments: CreatureGlassKind.allCases)
    func paused(kind: CreatureGlassKind) {
        let engine = ParticleCreatureEngine()
        func frame(_ mood: ParticleCreature.Mood, runs: Bool) -> CreatureGlassStage {
            engine.glassStage(kind: kind, size: square, mood: mood, style: .hero, level: nil, time: start,
                              runs: runs, onLight: true, still: nil, isRTL: false, ambience: .still, accessories: [])!
        }
        _ = frame(.happy, runs: true)
        #expect(frame(.sad, runs: false).moment.face.left.color == CreatureFace.of(.sad).left.color)
        _ = frame(.working(progress: 0.7), runs: false)
        #expect(engine.workShown == 0.7)
        #expect(frame(.working(progress: 0.9), runs: false).model.input.work == Float(0.9))
        #expect(frame(.glyph("₸"), runs: false).model.pose == .glyph)
        #expect(engine.glass!.coin.stage == .none)
    }

    @Test("Asked for the same moment again, it stands as it was")
    func sameMoment() {
        let puppet = Puppet(.drop)
        puppet.frame()
        puppet.run(1)
        let before = puppet.model.uniforms(width: 100, height: 100, isDark: false, rays: 1).lights
        puppet.mood = .thinking
        puppet.frame()
        let after = puppet.model.uniforms(width: 100, height: 100, isDark: false, rays: 1).lights
        #expect(before.0 == after.0 && before.3 == after.3)
    }

    @Test("The avatar shows a coin and a celebration as glad, as the sphere of particles did")
    func compact() {
        let puppet = Puppet(.drop)
        puppet.style = .compact
        for mood in [ParticleCreature.Mood.celebrating, .glyph("₸")] {
            puppet.mood = mood
            puppet.frame()
            puppet.run(0.5)
            #expect(puppet.model.pose == .happy)
        }
    }

    // MARK: What it wears

    private static func isFine(_ wear: CreatureWearUniforms) -> Bool {
        let all = [wear.what, wear.head, wear.ears, wear.eyes, wear.face, wear.sway, wear.bound, wear.neck, wear.stand,
                   wear.pet, wear.petHead, wear.petFace, wear.petParts]
        guard all.allSatisfy({ $0.x.isFinite && $0.y.isFinite && $0.z.isFinite && $0.w.isFinite }) else { return false }
        return wear.bound.w > 0.3 && wear.bound.w < 3.5 && abs(wear.eyes.x) < 1 && abs(wear.eyes.z) < 1 && abs(wear.sway.z) < 1
    }

    @Test("Each thing sits on every body in every mood, through a hop and a turn", arguments: CreatureGlassKind.allCases)
    func wears(kind: CreatureGlassKind) {
        for accessory in CreatureAccessory.allCases {
            let puppet = Puppet(kind)
            puppet.accessory = accessory
            puppet.frame()
            #expect(puppet.stage?.wear.count == 1, "it starts dressed")
            #expect(puppet.stage?.wear.first?.what.y == 1)
            var bad = 0
            for mood in Self.moods {
                puppet.mood = mood
                puppet.run(0.4) { if !puppet.stage!.wear.allSatisfy(Self.isFine) { bad += 1 } }
            }
            puppet.mood = .idle
            puppet.engine.perform(.hop, date: puppet.date)
            puppet.run(1) { if !puppet.stage!.wear.allSatisfy(Self.isFine) { bad += 1 } }
            #expect(bad == 0, "\(kind) \(accessory)")
        }
    }

    @Test("Put on, it drops onto the head; changed, the old one leaves as the new one comes; taken off, it is gone")
    func dresses() {
        let puppet = Puppet(.drop)
        puppet.frame()
        puppet.run(0.5)
        #expect(puppet.stage?.wear.isEmpty == true)
        puppet.accessory = .crown
        puppet.run(0.1)
        #expect(puppet.stage!.wear.count == 1)
        #expect(puppet.stage!.wear[0].sway.z > 0.4, "it is still over the head")
        puppet.run(1.4)
        #expect(puppet.stage!.wear[0].what.y == 1)
        #expect(puppet.stage!.wear[0].sway.z < 0.03, "it sits")
        puppet.accessory = .beanie
        puppet.run(0.1)
        #expect(puppet.stage!.wear.count == 2)
        puppet.run(1.4)
        #expect(puppet.stage!.wear.map(\.what.x) == [Float(CreatureAccessory.beanie.traits.number)])
        puppet.accessory = nil
        puppet.run(1)
        #expect(puppet.stage!.wear.isEmpty)
    }

    @Test("One thing in each place: of two in one place the later stays, in the order they are drawn")
    func outfits() {
        #expect(CreatureAccessory.outfit([.crown, .scarf, .beanie, .cape]) == [.cape, .scarf, .beanie])
        #expect(CreatureAccessory.outfit([]).isEmpty)
        for place in CreatureAccessory.Place.allCases {
            #expect(CreatureAccessory.allCases.contains { $0.place == place }, "\(place)")
        }
        #expect(Set(CreatureAccessory.allCases.map(\.traits.number)).count == CreatureAccessory.allCases.count)
        #expect(ParticleCreature(style: .compact, accessories: [.piggyBank, .crown]).accessories == [.crown],
                "an avatar has no room beside it")
        #expect(ParticleCreature(accessory: .crown).accessories == [.crown])
    }

    @Test("Several at once: each comes and goes by itself", arguments: CreatureGlassKind.allCases)
    func wearsSeveral(kind: CreatureGlassKind) {
        let puppet = Puppet(kind)
        puppet.accessories = CreatureAccessory.outfit([.topHat, .starGlasses, .bowTie, .cape, .piggyBank])
        puppet.frame()
        #expect(puppet.stage!.wear.count == 5)
        #expect(puppet.stage!.wear.allSatisfy { $0.what.y == 1 }, "it starts dressed")
        // The hat is changed: the other four stay as they are.
        puppet.accessories = CreatureAccessory.outfit([.crown, .starGlasses, .bowTie, .cape, .piggyBank])
        puppet.run(0.1)
        #expect(puppet.stage!.wear.count == 6)
        #expect(puppet.stage!.wear.filter { $0.what.y == 1 }.count == 4)
        puppet.run(1.4)
        var bad = 0
        for mood in Self.moods {
            puppet.mood = mood
            puppet.run(0.3) { if !puppet.stage!.wear.allSatisfy(Self.isFine) { bad += 1 } }
        }
        #expect(bad == 0)
        #expect(puppet.stage!.wear.map(\.what.x) == [.cape, .piggyBank, .bowTie, .starGlasses, .crown].map {
            (thing: CreatureAccessory) in Float(thing.traits.number)
        })
        puppet.accessories = []
        puppet.run(1)
        #expect(puppet.stage!.wear.isEmpty)
    }

    // MARK: The piggy beside it

    /// With the piggy, its place on the page and its uniforms.
    private static func withPiggy(_ kind: CreatureGlassKind) -> Puppet {
        let puppet = Puppet(kind)
        puppet.accessory = .piggyBank
        puppet.frame()
        puppet.run(0.5)
        return puppet
    }

    private static func pet(_ puppet: Puppet) {
        let stage = puppet.stage!
        let place = puppet.model.companionPlace(side: stage.placement.side)
        let point = CGPoint(x: stage.placement.origin.x + place.center.x, y: stage.placement.origin.y + place.center.y)
        puppet.engine.touch(at: point, from: point, since: 0)
        puppet.run(0.07)
        #expect(puppet.engine.endTouch(moved: 0, after: 0.07) == .petted)
    }

    @Test("At rest the piggy breathes, blinks, looks about and does something of its own", arguments: CreatureGlassKind.allCases)
    func piggyLives(kind: CreatureGlassKind) {
        let puppet = Self.withPiggy(kind)
        var turns: Set<Int> = []
        var shut: Float = 0
        var busiest: Float = 0
        puppet.run(20) {
            let wear = puppet.stage!.wear[0]
            turns.insert(Int((wear.petHead.x * 5).rounded()))
            shut = max(shut, wear.petFace.x)
            busiest = max(busiest, abs(wear.petFace.w) + wear.petParts.z)
            #expect(Self.isFine(wear))
        }
        #expect(turns.count > 2, "it looks at more than one thing")
        #expect(shut > 0.5, "it blinks")
        #expect(busiest > 0.1, "it sniffs or trots")
    }

    @Test("The piggy hops along a moment after the creature, and lands")
    func piggyHops() {
        let puppet = Self.withPiggy(.drop)
        puppet.engine.perform(.hop, date: puppet.date)
        var highest: Float = 0
        puppet.run(0.1)
        #expect(puppet.stage!.wear[0].pet.y == 0, "not yet")
        puppet.run(1) { highest = max(highest, puppet.stage!.wear[0].pet.y) }
        #expect(highest > 0.1)
        puppet.run(1)
        #expect(puppet.stage!.wear[0].pet.y == 0)
    }

    @Test("Petted, the piggy is glad and says so, and the creature looks at it and is not tapped")
    func piggyIsPetted() {
        let puppet = Self.withPiggy(.slime)
        var told: [CreatureEvent] = []
        Self.pet(puppet)
        told += puppet.engine.companion!.takeEvents()
        puppet.run(0.4)
        #expect(puppet.stage!.wear[0].petFace.y > 0.6)
        #expect(puppet.engine.companion!.hearts != nil)
        #expect(puppet.model.pose == .idle, "the tap was the piggy's")
        #expect(puppet.stage!.moment.motion.gazeX > 0.5)
        #expect(told == [.petted(.piggyBank)])
    }

    @Test("A coin falls into the piggy and not into the creature; both are glad", arguments: CreatureGlassKind.allCases)
    func piggyCatches(kind: CreatureGlassKind) {
        let puppet = Self.withPiggy(kind)
        puppet.engine.perform(.coin("₸"), date: puppet.date)
        var highest: Float = 0
        var poses: Set<String> = []
        puppet.run(1.8) {
            highest = max(highest, puppet.stage!.wear[0].petParts.w)
            poses.insert("\(puppet.model.pose)")
            #expect(puppet.model.coin.stage == .none)
        }
        #expect(highest > 2, "it falls from over the piggy")
        #expect(poses == ["idle", "happy"])
        #expect(puppet.stage!.wear[0].petFace.y > 0.6)
        puppet.run(3)
        #expect(puppet.model.pose == .idle)
        #expect(abs(puppet.stage!.wear[0].petParts.w) < 0.02, "the coin is in its slot")
    }

    @Test("It sleeps when the creature sleeps, and stands still, awake, under Reduce Motion")
    func piggySleepsAndStands() {
        let puppet = Self.withPiggy(.drop)
        puppet.mood = .asleep
        puppet.run(1.5)
        #expect(puppet.stage!.wear[0].petFace.x > 0.9)
        #expect(puppet.stage!.wear[0].petHead.w < -0.3, "its ears hang")
        let still = Puppet(.drop)
        still.accessory = .piggyBank
        still.frame(still: true)
        let first = still.stage!.wear[0]
        still.time += 3
        still.frame(still: true)
        #expect(first.petFace.x == 0 && first.pet.y == 0)
        #expect(still.stage!.wear[0].petHead == first.petHead && still.stage!.wear[0].petParts == first.petParts)
        still.engine.companion!.poke()
        #expect(still.engine.companion!.takeEvents() == [.petted(.piggyBank)], "petted, it still tells the app")
    }

    @Test("A finger reaches all of the piggy, past the creature's frame too", arguments: CreatureGlassKind.allCases)
    func piggyIsReached(kind: CreatureGlassKind) {
        let puppet = Self.withPiggy(kind)
        let stage = puppet.stage!
        let place = puppet.model.companionPlace(side: stage.placement.side)
        let right = stage.placement.origin.x + place.center.x + place.radius
        let bottom = stage.placement.origin.y + place.center.y
        #expect(right < stage.size.width * (1 + CreatureCompanionMetrics.past))
        #expect(bottom > stage.size.height / 2 && bottom < stage.size.height)
    }

    @Test("The creature stands aside for it, and back when it has left")
    func room() {
        let puppet = Puppet(.drop)
        puppet.frame()
        let alone = puppet.stage!.placement.center.x
        puppet.accessory = .piggyBank
        puppet.run(1.2)
        #expect(puppet.stage!.placement.center.x < alone - 3)
        puppet.accessory = nil
        puppet.run(1)
        #expect(puppet.stage!.placement.center.x == alone)
    }

    // MARK: Habits

    @Test("Each habit moves the body it is of, stays fine and ends where it began", arguments: CreatureHabit.allCases)
    func habits(habit: CreatureHabit) {
        let kinds = habit.body.flatMap(CreatureGlassKind.init).map { [$0] } ?? CreatureGlassKind.allCases
        for kind in kinds {
            let puppet = Puppet(kind)
            puppet.accessories = [.topHat]
            puppet.frame()
            puppet.engine.perform(.habit(habit), date: puppet.date)
            var moved = 0.0
            puppet.run(habit.duration) {
                let m = puppet.stage!.moment.motion
                let body = abs(m.dx) + abs(m.dy) + abs(m.sy - 1) + abs(m.tilt) + abs(m.turn) + abs(m.pitch)
                moved = max(moved, body + m.gazeWeight + m.blink + abs(m.fire))
                #expect(Self.isFine(puppet.stage!) && puppet.stage!.wear.allSatisfy(Self.isFine))
            }
            #expect(moved > 0.05, "\(habit) on \(kind)")
            puppet.run(0.2)
            #expect(!puppet.stage!.moment.motion.movesSphere)
        }
        // No jump at either end.
        for side in [-1.0, 1] {
            for p in [0.0, 1] {
                let m = CreatureMotion.habit(habit, progress: p, side: side)
                #expect(abs(m.dx) + abs(m.dy) + abs(m.tilt) + abs(m.turn) + abs(m.sy - 1) + m.gazeWeight + m.doff < 0.12, "\(habit) at \(p)")
            }
        }
    }

    @Test("A body does by itself only what suits it, and what its things bring")
    func habitPool() {
        for kind in CreatureGlassKind.allCases {
            let pool = CreatureHabit.pool(kind.body, wearing: [.topHat, .headphones])
            #expect(pool.allSatisfy { $0.body == nil || $0.body == kind.body })
            #expect(pool.contains(.doff) && pool.contains(.groove))
            #expect(kind.body.habits.contains { $0.body == kind.body })
        }
        #expect(CreatureHabit.pool(.particles, wearing: [.topHat]) == CreatureHabit.common)
        #expect(CreatureHabit.melt.fitted(to: .drop) == .lookAround)
        #expect(CreatureHabit.melt.fitted(to: .slime) == .melt)
        #expect(!CreatureHabit.pool(.spark, wearing: [.beanie, .scarf]).contains(.shiver), "a flame is never cold")
        // Not the same one twice running.
        let pool = CreatureHabit.pool(.spark, wearing: [])
        var last: CreatureHabit?
        for k in 0..<40 {
            let from = CreatureAmbienceMetrics.firstFidget + Double(k) * CreatureAmbienceMetrics.fidgetPeriod
            let now = stride(from: 0.0, to: CreatureAmbienceMetrics.fidgetPeriod, by: 0.2).lazy
                .compactMap { CreatureHabit.at(quiet: from + $0, from: pool)?.habit }.first
            #expect(now != nil && now != last, "\(k)")
            last = now
        }
    }

    @Test("A hat is lifted and put back; without a hand a body waves with all of itself")
    func manners() {
        let puppet = Puppet(.drop)
        puppet.accessory = .topHat
        puppet.frame()
        puppet.run(0.5)
        let sat = puppet.stage!.wear[0].sway.z
        puppet.engine.perform(.habit(.doff), date: puppet.date)
        var highest: Float = 0
        puppet.run(2.2) { highest = max(highest, puppet.stage!.wear[0].sway.z) }
        #expect(highest > sat + 0.3)
        #expect(abs(puppet.stage!.wear[0].sway.z - sat) < 0.05)
        for body in CreatureBody.allCases {
            let wave = CreatureMotion.of(.wave, on: body, progress: 0.4, isRTL: false)
            #expect((wave.hand != nil) == CreatureManner.of(body).hasHand, "\(body)")
            #expect(wave.movesSphere)
        }
    }

    @Test("What it may think of: pictures and words by turns")
    func musings() {
        let ambience = CreatureAmbience(daydreams: ["star", "leaf"], thoughts: ["Hm"])
        #expect(ambience.musings == [.picture("star"), .words("Hm"), .picture("leaf")])
        #expect(CreatureAmbience.lively.musings.isEmpty)
        #expect(CreatureSpeech(musing: .words("Hm"), id: "1").isMusing)
    }

    @Test("No hat is cut off by its picture: put on, through a celebration, a hop, a tap", arguments: CreatureGlassKind.allCases)
    func hatsFit(kind: CreatureGlassKind) {
        for accessory in CreatureAccessory.allCases where kind.build.wear.head(of: accessory) != nil {
            let top = accessory.traits.top
            #expect(top > 1.2, "its words would go over it")
            let puppet = Puppet(kind)
            puppet.frame()
            var highest = CGFloat.infinity
            var out: Float = 0
            func look() {
                guard let wear = puppet.stage?.wear.first else { return }
                let head = SIMD3<Float>(0, wear.head.y + top * wear.head.w + wear.sway.z, 0)
                let place = puppet.model.toWorld(head + [0, CreatureGlassModel.center, 0])
                highest = min(highest, puppet.model.flat(place, side: 100).y)
                // The shader draws nothing outside this ball.
                let ball = SIMD3(wear.bound.x, wear.bound.y, wear.bound.z)
                out = max(out, simd_distance(place, ball) / wear.bound.w)
            }
            puppet.accessory = accessory
            puppet.run(1.5, each: look)
            puppet.mood = .celebrating
            puppet.run(3, each: look)
            puppet.engine.perform(.hop, date: puppet.date)
            puppet.run(1, each: look)
            puppet.mood = .idle
            puppet.tap()
            puppet.run(2, each: look)
            let room = (CreatureWearMetrics.liveRoom - 1) / 2 * 100
            #expect(highest > -room, "\(kind) \(accessory): \(highest)")
            #expect(out < 1, "\(kind) \(accessory) is out of its ball: \(out)")
        }
    }

    /// The frames of the glasses are in the round and the eyes are drawn flat: they must meet.
    @Test("The glasses stand round the eyes: straight, squashed, leaning, looking aside", arguments: CreatureGlassKind.allCases)
    func glassesOnEyes(kind: CreatureGlassKind) {
        let puppet = Puppet(kind)
        puppet.accessory = .glasses
        puppet.frame()
        for mood in [ParticleCreature.Mood.idle, .sad, .surprised, .listening, .confused] {
            puppet.mood = mood
            puppet.run(1.5)
            let model = puppet.model
            let wear = puppet.stage!.wear[0]
            let fit = kind.build.wear
            // Between the lenses, on the body, to the picture.
            let at = SIMD2((wear.eyes.x + wear.eyes.z) / 2, (wear.eyes.y + wear.eyes.w) / 2)
            let out = SIMD3(at.x * fit.side, at.y, (1 - at.x * at.x - at.y * at.y).squareRoot() * fit.front)
            let place = model.toWorld(out * kind.build.faceSize + [0, CreatureGlassModel.center + kind.build.faceLift, 0])
            #expect(simd_distance(place, SIMD3(wear.bound.x, wear.bound.y, wear.bound.z)) < wear.bound.w)
            let shown = model.flat(place, side: 200)
            let face = puppet.stage!.moment.face
            let geo = puppet.stage!.moment.geo
            let unit = geo.radius * CreatureFace.scale
            let x = (face.left.x + face.right.x) / 2 + (face.anchor.x - geo.cx) / unit
            let y = (face.left.y + face.right.y) / 2 + (face.anchor.y - puppet.stage!.moment.cy + geo.radius * 0.04) / unit
            let eyes = model.spot(x, y, side: 200).point
            #expect(hypot(shown.x - eyes.x, shown.y - eyes.y) < 200 * 0.012, "\(kind) \(mood)")
        }
    }

    @Test("The world and the body's own space go both ways")
    func spaces() {
        let puppet = Puppet(.slime)
        puppet.mood = .confused
        puppet.frame()
        puppet.run(0.7)
        for p in [SIMD3<Float>(0.3, 0.4, 0.8), [-0.7, -0.2, 0.1], [0, 1.2, 0]] {
            let there = puppet.model.toWorld(p + [0, CreatureGlassModel.center, 0])
            #expect(simd_length(puppet.model.toBody(there) - p) < 0.001)
        }
    }

    // MARK: Metal

    @Test("Each body draws what it wears", arguments: CreatureGlassKind.allCases)
    func wearPictures(kind: CreatureGlassKind) throws {
        let renderer = try #require(CreatureGlassRenderer.shared)
        let puppet = Puppet(kind)
        for accessory in CreatureAccessory.allCases {
            puppet.accessory = accessory
            puppet.frame()
            puppet.run(1.2)
            let picture = renderer.picture(puppet.model, side: 104, scale: 1, isDark: false, wear: puppet.stage!.wear,
                                           key: CreatureGlassRenderer.PictureKey(["\(kind) \(accessory) worn"]))
            #expect(picture?.size == CGSize(width: 104, height: 104), "\(kind) \(accessory)")
        }
    }

    @Test("An outfit is drawn as finely as the glass, one thing finer")
    func wearResolution() {
        let one = CreatureWearMetrics.resolution(of: [.beanie], side: 240, load: 0)
        #expect(one == 3)
        #expect(CreatureWearMetrics.resolution(of: [.scarf, .beanie], side: 240, load: 0) == 2)
        #expect(CreatureWearMetrics.resolution(of: [.cape], side: 240, load: 0) == 2)
        #expect(CreatureWearMetrics.resolution(of: [.cape, .beanie], side: 40, load: 0) == 3, "an avatar has few pixels")
        #expect(CreatureWearMetrics.resolution(of: [.beanie], side: 240, load: 2) < 2)
    }

    /// Each as it is drawn on the hero: one thing three pixels a point, an outfit two.
    @Test("What an outfit costs the GPU next to the heaviest single thing", arguments: CreatureGlassKind.allCases)
    func wearCost(kind: CreatureGlassKind) throws {
        let renderer = try #require(CreatureGlassRenderer.shared)
        let side: CGFloat = 280
        func cost(_ things: [CreatureAccessory]) -> Double {
            let puppet = Puppet(kind)
            puppet.accessories = CreatureAccessory.outfit(things)
            puppet.frame()
            let scale = CreatureWearMetrics.resolution(of: puppet.accessories, side: side, load: 0)
            return (0..<8).map { k in
                _ = renderer.picture(puppet.model, side: side * CreatureWearMetrics.room, scale: scale, isDark: false,
                                     wear: puppet.stage!.wear,
                                     key: CreatureGlassRenderer.PictureKey(["\(kind) \(things) cost \(k)"]))
                return renderer.pictureTime
            }.min() ?? 0
        }
        let single = CreatureAccessory.allCases.map { ($0, cost([$0])) }
        let outfits: [[CreatureAccessory]] = [
            [.beanie, .scarf], [.topHat, .starGlasses, .bowTie], [.scholarCap, .glasses, .bowTie, .piggyBank],
            [.crown, .sunglasses, .cape], [.crown, .sunglasses, .scarf, .cape, .piggyBank],
        ]
        func line(_ name: String, _ time: Double) -> String { "\(name) \(String(format: "%.2f", time * 1000))" }
        print("CreatureWear \(kind), ms: " + single.map { line($0.0.rawValue, $0.1) }.joined(separator: ", "))
        let heaviest = single.filter { $0.0.traits.weight == 1 }.map(\.1).max() ?? 0
        for outfit in outfits {
            let time = cost(outfit)
            print("CreatureWear \(kind), " + line(outfit.map(\.rawValue).joined(separator: "+"), time))
            // Loose: a CI machine shares its GPU.
            if heaviest > 0.0001 { #expect(time < heaviest * 4, "\(outfit)") }
        }
    }

    @Test("The shaders the package ships draw every body")
    func pictures() throws {
        try #require(MTLCreateSystemDefaultDevice() != nil)
        let renderer = try #require(CreatureGlassRenderer.shared)
        for kind in CreatureGlassKind.allCases {
            let model = CreatureGlassModel(kind: kind, particles: 200, isStill: true)
            let picture = renderer.picture(model, side: 80, scale: 2, isDark: false,
                                           key: CreatureGlassRenderer.PictureKey(["\(kind) test"]))
            #expect(picture?.size == CGSize(width: 80, height: 80), "\(kind)")
        }
    }

    @Test("A live body shows after a picture was made first", arguments: CreatureGlassKind.allCases)
    func liveAfterPicture(kind: CreatureGlassKind) throws {
        let renderer = try #require(CreatureGlassRenderer.shared)
        let model = CreatureGlassModel(kind: kind, particles: 100, isStill: true)
        _ = renderer.picture(model, side: 40, scale: 1, isDark: true, key: CreatureGlassRenderer.PictureKey(["\(kind) first"]))
        renderer.prepare(kind)
        #expect(renderer.bodies.ready.contains(kind))
    }

    @Test("The numbers Metal reads are laid out as the shaders have them")
    func layout() {
        #expect(MemoryLayout<CreatureGlassUniforms>.stride == 26 * 16)
        #expect(MemoryLayout<CreatureGlassParticle>.stride == 3 * 16)
        #expect(MemoryLayout<CreatureWearUniforms>.stride == 13 * 16)
    }

    @Test("Many bodies, or a slow GPU, are drawn more cheaply; when it is calm again, finely")
    func load() {
        func play(_ load: CreatureGlassLoad, bodies: Int, gpu: Double, from start: Double, seconds: Double) {
            for frame in 0..<Int(seconds * 30) {
                for _ in 0..<bodies { load.add(gpu, at: start + Double(frame) / 30) }
            }
        }
        guard !ProcessInfo.processInfo.isLowPowerModeEnabled, ProcessInfo.processInfo.thermalState.rawValue < 2 else { return }
        let load = CreatureGlassLoad()
        play(load, bodies: 1, gpu: 0.0027, from: 0, seconds: 5)
        #expect(load.level == 0, "one body on a phone of today")
        play(load, bodies: 9, gpu: 0.0027, from: 5, seconds: 2.5)
        #expect(load.level >= 1, "nine at once")
        play(load, bodies: 1, gpu: 0.0007, from: 8, seconds: 12)
        #expect(load.level == 0, "one again")
        play(load, bodies: 1, gpu: 0.030, from: 20, seconds: 3.5)
        #expect(load.level == 2, "a slow GPU")
    }

    /// A frame at 30 a second has 33 ms; the moods, the springs, the swarm and what Metal is given
    /// have a small part of it, on a loaded CI machine and without optimisation too.
    @Test("A frame is short work for the processor")
    func cost() {
        for (kind, mood) in [(CreatureGlassKind.drop, ParticleCreature.Mood.idle), (.drop, .calculating), (.slime, .idle)] {
            let puppet = Puppet(kind)
            puppet.mood = mood
            puppet.frame()
            let room = UnsafeMutableBufferPointer<CreatureGlassParticle>.allocate(capacity: puppet.model.count)
            defer { room.deallocate() }
            // The best of three: the other tests run at the same time and can only slow it down.
            let clock = ContinuousClock()
            var best = Duration.seconds(60)
            for _ in 0..<3 {
                best = min(best, clock.measure {
                    puppet.run(4) {
                        _ = puppet.model.uniforms(width: 480, height: 480, isDark: false, rays: 3)
                        puppet.model.write(particles: room, isDark: false)
                    }
                })
            }
            let frame = best / Duration.seconds(120)
            print("CreatureGlass \(kind) \(mood): \(frame * 1000) ms a frame")
            #expect(frame < 0.033)
        }
    }
}
