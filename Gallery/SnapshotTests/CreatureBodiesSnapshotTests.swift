//
//  CreatureBodiesSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  The bodies of `ParticleCreature` drawn in Metal (9.18.0). Their moods, sizes and what they wear
//  as still frames; what they do as strips of film: the character is driven by hand at 30 frames a
//  second, a finger, a coin or a gesture given at its time, and the frames of a few moments are
//  laid side by side. The same numbers come every run, so a strip is a reference as any other.
//  And the live view in a window: it draws while it moves and stops when it should.
//

import SwiftUI
import Testing
import DesignTokens
@_spi(Gallery) @testable import DesignComponents
@testable import DesignKitGallery

extension ComponentSnapshots {
    @MainActor
    @Suite("Creature bodies")
    struct CreatureBodies {
        private static let moods: [ParticleCreature.Mood] = [
            .idle, .listening, .thinking, .answering, .working(progress: 0.6), .searching,
            .calculating, .connecting, .writing, .happy, .celebrating, .surprised,
            .love, .proud, .wink, .confused, .determined, .worried,
            .sad, .sleepy, .asleep, .glyph("₸"), .glyph("€"), .working(progress: 1),
        ]

        @Test(arguments: [CreatureBody.slime, .aquarium, .spark]) func moods(body: CreatureBody) async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.sm) {
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(84), spacing: 0), count: 4), spacing: 0) {
                        ForEach(Self.moods.indices, id: \.self) { index in
                            ParticleCreature(mood: Self.moods[index]).frame(width: 84, height: 84)
                        }
                    }
                    HStack(spacing: AppSpacing.md) {
                        ForEach([64, 48, 32, 24], id: \.self) { side in
                            ParticleCreature(mood: .idle, style: .compact).frame(width: CGFloat(side), height: CGFloat(side))
                        }
                        ParticleCreature(mood: .thinking, style: .compact).frame(width: 48, height: 48)
                        ParticleCreature(mood: .working(progress: 0.5), style: .compact).frame(width: 48, height: 48)
                    }
                    HStack(spacing: 0) {
                        ParticleCreature(mood: .happy, accessory: .partyHat).frame(width: 84, height: 84)
                        ParticleCreature(mood: .happy, accessory: .headphones).frame(width: 84, height: 84)
                        ParticleCreature(mood: .idle, accessory: .sunglasses).frame(width: 84, height: 84)
                        ParticleCreature(mood: .happy).creatureGestureFrame(.wave, progress: 0.5).frame(width: 84, height: 84)
                    }
                }
                .padding(.top, AppSpacing.lg)
                .creatureBody(body),
                named: body.rawValue
            )
        }

        /// The Drop large, as Ten's screen has it, and in the sizes of an avatar.
        @Test func dropLargeAndSmall() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.md) {
                    ParticleCreature(mood: .idle).frame(width: 260, height: 260)
                    HStack(spacing: AppSpacing.md) {
                        ForEach([64, 48, 32, 24], id: \.self) { side in
                            ParticleCreature(mood: .idle, style: .compact).frame(width: CGFloat(side), height: CGFloat(side))
                        }
                        ParticleCreature(mood: .writing, style: .compact).frame(width: 48, height: 48)
                        ParticleCreature(mood: .working(progress: 0.5), style: .compact).frame(width: 48, height: 48)
                    }
                }
            )
        }

        /// What it wears (9.21.0; fifteen things since 9.22.0): each on every body, and on its avatar.
        @Test(arguments: [CreatureBody.drop, .slime, .aquarium, .spark]) func wear(body: CreatureBody) async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.lg) {
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(88), spacing: 0), count: 4), spacing: AppSpacing.md) {
                        ForEach(CreatureAccessory.allCases, id: \.self) { accessory in
                            ParticleCreature(mood: accessory == .sleepMask ? .asleep : .idle, accessory: accessory)
                                .frame(width: 88, height: 88)
                        }
                    }
                    ForEach([40, 24], id: \.self) { side in
                        LazyVGrid(columns: Array(repeating: GridItem(.fixed(44), spacing: 0), count: 8), spacing: AppSpacing.sm) {
                            ForEach(CreatureAccessory.allCases, id: \.self) { accessory in
                                ParticleCreature(mood: .happy, style: .compact, accessory: accessory)
                                    .frame(width: CGFloat(side), height: CGFloat(side))
                            }
                        }
                    }
                }
                .padding(.vertical, AppSpacing.xl)
                .creatureBody(body),
                named: body.rawValue
            )
        }

        /// Several at once (9.22.0), one in each place: they keep clear of the eyes and of each other.
        @Test(arguments: [CreatureBody.drop, .slime, .aquarium, .spark]) func outfits(body: CreatureBody) async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.xl) {
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(170), spacing: 0), count: 2), spacing: AppSpacing.xl) {
                        ForEach(Self.outfits, id: \.self) { outfit in
                            ParticleCreature(mood: .happy, accessories: outfit).frame(width: 150, height: 150)
                        }
                    }
                    HStack(spacing: AppSpacing.xl) {
                        ForEach(Self.outfits, id: \.self) { outfit in
                            ParticleCreature(mood: .happy, style: .compact, accessories: outfit).frame(width: 40, height: 40)
                        }
                    }
                }
                .padding(.vertical, 40)
                .creatureBody(body),
                named: body.rawValue
            )
        }

        private static let outfits: [[CreatureAccessory]] = [
            [.beanie, .scarf], [.topHat, .starGlasses, .bowTie], [.crown, .sunglasses, .cape],
            [.scholarCap, .glasses, .bowTie, .piggyBank],
        ]

        /// Large, as a wardrobe shows them.
        @Test func wearLarge() async {
            await assertComponentSnapshot(
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(180), spacing: 0), count: 2), spacing: AppSpacing.xl) {
                    ForEach([CreatureAccessory.crown, .glasses, .beanie, .headphones], id: \.self) { accessory in
                        ParticleCreature(mood: .happy, accessory: accessory).frame(width: 180, height: 180)
                    }
                }
                .padding(.vertical, 40)
            )
        }

        /// What it wears goes with it: put on, through a hop, a turn, three taps, a nod, and while it
        /// is surprised, sad and asleep.
        @Test(arguments: [CreatureBody.drop, .slime, .aquarium, .spark]) func wearMoves(body: CreatureBody) async {
            await assertComponentSnapshot(
                Film(rows: Self.wearing.map { $0.film(body, isDark: false, room: 54) }), appearances: [.light],
                testName: "wearMoves.\(body.rawValue)"
            )
        }

        /// An outfit (9.22.0): put on together, through a hop, a turn, and each thing changed by itself.
        @Test(arguments: [CreatureBody.drop, .slime, .aquarium, .spark]) func outfitMoves(body: CreatureBody) async {
            await assertComponentSnapshot(
                Film(rows: Self.dressing.map { $0.film(body, isDark: false, room: 54) }), appearances: [.light],
                testName: "outfitMoves.\(body.rawValue)"
            )
        }

        private static let dressing: [Take] = [
            Take("Puts on a hat, a bow tie, a piggy bank", at: [0.35, 0.5, 0.6, 0.75, 0.9, 1.6]) { act in
                act.wear([.piggyBank, .bowTie, .topHat], at: 0.3)
            },
            Take("Celebrates in a cape and a crown", at: [0.3, 0.5, 0.65, 0.8, 1.0, 2.0], in: [.cape, .sunglasses, .crown]) { act in
                act.mood(.celebrating, at: 0.3)
            },
            Take("Hops in a scarf and a beanie", at: [0.3, 0.4, 0.55, 0.7, 0.95, 1.4], in: [.scarf, .beanie]) { act in
                act.gesture(.hop, at: 0.3)
            },
            Take("Turns in star glasses and a cape", at: [0.45, 0.6, 0.75, 1.0, 1.7, 3.6], in: [.cape, .starGlasses]) { act in
                act.drag(from: 0.5, to: 0.85, by: 100)
            },
            Take("Changes the scarf for a bow tie", at: [0.3, 0.45, 0.6, 0.75, 1.0, 1.6], in: [.scarf, .scholarCap]) { act in
                act.wear([.bowTie, .scholarCap], at: 0.35)
            },
            Take("Three taps in all five", at: [0.5, 1.0, 1.3, 1.8, 2.6, 4.0],
                 in: [.cape, .piggyBank, .scarf, .starGlasses, .scholarCap]) { act in
                for k in 0..<3 {
                    act.press(at: 0.4 + Double(k) * 0.2)
                    act.release(at: 0.5 + Double(k) * 0.2)
                }
            },
        ]

        private static let wearing: [Take] = [
            Take("Puts a party hat on", at: [0.35, 0.5, 0.6, 0.75, 0.9, 1.6]) { act in act.wear([.partyHat], at: 0.3) },
            Take("Celebrates in a crown", at: [0.3, 0.5, 0.65, 0.8, 1.0, 2.0], in: [.crown]) { act in
                act.mood(.celebrating, at: 0.3)
            },
            Take("Hops in a beanie", at: [0.3, 0.4, 0.55, 0.7, 0.95, 1.4], in: [.beanie]) { act in act.gesture(.hop, at: 0.3) },
            Take("Three taps in a taqiya", at: [0.5, 1.0, 1.3, 1.8, 2.6, 4.0], in: [.taqiya]) { act in
                for k in 0..<3 {
                    act.press(at: 0.4 + Double(k) * 0.2)
                    act.release(at: 0.5 + Double(k) * 0.2)
                }
            },
            Take("Turns in headphones", at: [0.45, 0.6, 0.75, 1.0, 1.7, 3.6], in: [.headphones]) { act in
                act.drag(from: 0.5, to: 0.85, by: 100)
            },
            Take("Reads in glasses", at: [0.4, 0.8, 1.2, 1.7, 2.2, 3.0], in: [.glasses]) { act in
                act.mood(.surprised, at: 0.5)
                act.mood(.sad, at: 1.3)
                act.gesture(.nod, at: 2.1)
            },
            Take("Turns in sunglasses", at: [0.45, 0.6, 0.75, 1.0, 1.7, 3.6], in: [.sunglasses]) { act in
                act.drag(from: 0.5, to: 0.85, by: 100)
            },
            Take("Sleeps in a mask", at: [0.3, 0.8, 1.4, 2.4, 2.8, 3.4], in: [.sleepMask]) { act in
                act.mood(.asleep, at: 0.4)
                act.wear([], at: 2.6)
                act.mood(.happy, at: 2.7)
            },
        ]

        // MARK: Film

        /// A finger and a coin: a tap; a held finger; a turn; three taps; a coin.
        @Test(arguments: [CreatureBody.drop, .slime, .aquarium, .spark]) func touches(body: CreatureBody) async {
            await assertComponentSnapshot(
                Film(rows: Self.touches.map { $0.film(body, isDark: false) }), appearances: [.light], testName: "touches.\(body.rawValue)"
            )
        }

        /// The gestures, a spoken line, dozing off.
        @Test(arguments: [CreatureBody.drop, .slime]) func gestures(body: CreatureBody) async {
            await assertComponentSnapshot(
                Film(rows: Self.gestures.map { $0.film(body, isDark: false) }), appearances: [.light], testName: "gestures.\(body.rawValue)"
            )
        }

        /// How it goes from one mood to the next while the assistant works, in the dark.
        @Test(arguments: [CreatureBody.drop, .slime]) func answer(body: CreatureBody) async {
            await assertComponentSnapshot(
                Film(rows: Self.answer.map { $0.film(body, isDark: true) }).environment(\.colorScheme, .dark),
                appearances: [.dark], testName: "answer.\(body.rawValue)"
            )
        }

        /// What only this body does by itself, and how it says hello and points (9.24.0).
        @Test(arguments: [CreatureBody.drop, .slime, .aquarium, .spark]) func habits(body: CreatureBody) async {
            var rows = body.habits.filter { $0.body == body }.map { habit in
                Take(habit.rawValue, at: Self.moments(habit.duration)) { act in act.gesture(.habit(habit), at: 0.3) }
            }
            rows.append(Take("Wave", at: Self.moments(2)) { act in act.gesture(.wave, at: 0.3) })
            rows.append(Take("Point", at: Self.moments(2)) { act in act.gesture(.point(.leading), at: 0.3) })
            rows.append(Take("Hop", at: Self.moments(0.9)) { act in act.gesture(.hop, at: 0.3) })
            await assertComponentSnapshot(
                Film(rows: rows.map { $0.film(body, isDark: false, room: 30) }), appearances: [.light],
                testName: "habits.\(body.rawValue)"
            )
        }

        /// What the things it wears bring (9.24.0).
        /// Two films: all of the things in one are taller than the screen the tests run on.
        @Test(arguments: [0, 1]) func habitsOfThings(half: Int) async {
            let rows = CreatureAccessory.allCases.filter { $0 != .piggyBank }.compactMap { thing in
                thing.habit.map { habit in
                    Take("\(thing.rawValue): \(habit.rawValue)", at: Self.moments(habit.duration), in: [thing]) { act in
                        act.gesture(.habit(habit), at: 0.3)
                    }
                }
            }
            let middle = (rows.count + 1) / 2
            await assertComponentSnapshot(
                Film(rows: (half == 0 ? rows.prefix(middle) : rows.dropFirst(middle)).map { $0.film(.drop, isDark: false, room: 40) }),
                appearances: [.light], testName: "habitsOfThings.\(half + 1)"
            )
        }

        /// The piggy beside it (9.24.0): by itself, petted, with a coin, and with the creature's moods.
        @Test(arguments: [CreatureBody.drop, .slime, .aquarium, .spark]) func piggy(body: CreatureBody) async {
            await assertComponentSnapshot(
                Film(rows: Self.piggy.map { $0.film(body, isDark: false, room: 40) }), appearances: [.light],
                testName: "piggy.\(body.rawValue)"
            )
        }

        /// Six moments of a movement `duration` long that begins at 0.3.
        private static func moments(_ duration: Double) -> [Double] {
            [0.08, 0.25, 0.42, 0.6, 0.78, 0.95].map { 0.3 + $0 * duration }
        }

        private static let piggy: [Take] = [
            Take("Peeks, sniffs", at: [2.6, 3.2, 3.9, 8.0, 8.8, 9.4], in: [.piggyBank]) { _ in },
            Take("Petted", at: [0.42, 0.55, 0.75, 1.0, 1.4, 2.6], in: [.piggyBank]) { act in act.pet(at: 0.3) },
            Take("A coin", at: [0.5, 0.8, 1.15, 1.45, 1.8, 3.2], in: [.piggyBank]) { act in act.gesture(.coin("₸"), at: 0.3) },
            Take("Celebrates", at: [0.45, 0.6, 0.8, 1.0, 1.5, 2.1], in: [.piggyBank]) { act in act.mood(.celebrating, at: 0.3) },
            Take("Listens, is sad", at: [0.5, 0.9, 1.4, 1.7, 2.1, 2.8], in: [.piggyBank]) { act in
                act.mood(.listening, at: 0.3)
                act.mood(.sad, at: 1.5)
            },
            Take("Falls asleep, wakes", at: [0.5, 1.0, 2.0, 2.4, 2.7, 3.4], in: [.piggyBank]) { act in
                act.mood(.asleep, at: 0.3)
                act.mood(.happy, at: 2.2)
            },
        ]

        private static let touches: [Take] = [
            Take("Tap", at: [0.45, 0.6, 0.75, 1.0, 1.6, 3.2]) { act in
                act.press(at: 0.5)
                act.release(at: 0.6)
            },
            Take("Hold", at: [0.4, 0.6, 1.0, 1.6, 1.8, 2.6]) { act in
                act.press(at: 0.5, x: 0.14, y: 0.1)
                act.release(at: 1.7)
            },
            Take("Turn", at: [0.45, 0.6, 0.75, 1.0, 1.7, 3.6]) { act in
                act.drag(from: 0.5, to: 0.85, by: 100)
            },
            Take("Three taps", at: [0.5, 1.0, 1.3, 1.8, 2.6, 4.0]) { act in
                for k in 0..<3 {
                    act.press(at: 0.4 + Double(k) * 0.2)
                    act.release(at: 0.5 + Double(k) * 0.2)
                }
            },
            Take("Coin", at: [0.7, 0.95, 1.2, 1.7, 2.9, 4.0]) { act in act.gesture(.coin("₸"), at: 0.4) },
        ]

        private static let gestures: [Take] = [
            Take("Nod", at: [0.3, 0.45, 0.52, 0.75, 0.97, 1.4]) { act in act.gesture(.nod, at: 0.3) },
            Take("Shake", at: [0.3, 0.45, 0.6, 0.75, 0.9, 1.4]) { act in act.gesture(.shake, at: 0.3) },
            Take("Hop", at: [0.3, 0.4, 0.55, 0.7, 0.95, 1.4]) { act in act.gesture(.hop, at: 0.3) },
            Take("Shrug", at: [0.3, 0.5, 0.8, 1.1, 1.3, 1.6]) { act in act.gesture(.shrug, at: 0.3) },
            Take("Flinch", at: [0.3, 0.37, 0.45, 0.6, 0.8, 1.2]) { act in act.gesture(.flinch, at: 0.3) },
            Take("Perk", at: [0.3, 0.4, 0.5, 0.7, 0.9, 1.3]) { act in act.gesture(.perk, at: 0.3) },
            Take("Wave", at: [0.3, 0.7, 1.0, 1.3, 1.7, 2.2]) { act in act.gesture(.wave, at: 0.3) },
            Take("Point", at: [0.3, 0.7, 1.0, 1.5, 2.0, 2.5]) { act in act.gesture(.point(.trailing), at: 0.3) },
            Take("Says a line", at: [0.4, 0.55, 0.7, 0.85, 1.0, 3.0]) { act in act.say("Three payments", at: 0.3) },
            Take("Dozes off, wakes", at: [0.9, 1.6, 4.0, 7.2, 7.6, 9.4]) { act in
                act.dozesAfter = 1
                act.press(at: 7.3)
                act.release(at: 7.4)
            },
        ]

        private static let answer: [Take] = [
            Take("Listens, thinks", at: [0.5, 1.0, 1.3, 1.6, 2.2, 3.0]) { act in
                act.mood(.listening, at: 0.4)
                act.mood(.thinking, at: 1.4)
            },
            Take("Searches, counts", at: [0.8, 1.2, 1.6, 2.0, 2.4, 3.2]) { act in
                act.mood(.searching, at: 0.3)
                act.mood(.calculating, at: 1.8)
            },
            Take("Connects, writes", at: [0.8, 1.2, 1.6, 2.0, 2.4, 3.2]) { act in
                act.mood(.connecting, at: 0.3)
                act.mood(.writing, at: 1.8)
            },
            Take("Works", at: [0.4, 0.8, 1.2, 1.6, 2.0, 2.4]) { act in
                for k in 0...10 { act.mood(.working(progress: Double(k) / 10), at: 0.3 + Double(k) * 0.18) }
            },
            Take("Answers, is thanked", at: [0.8, 1.3, 1.7, 2.1, 2.5, 3.1]) { act in
                act.mood(.answering, at: 0.3)
                act.mood(.love, at: 1.9)
            },
            Take("Celebrates", at: [0.35, 0.5, 0.7, 1.0, 1.5, 2.4]) { act in act.mood(.celebrating, at: 0.3) },
            Take("Something failed", at: [0.35, 0.5, 0.7, 1.2, 1.9, 2.6]) { act in
                act.mood(.worried, at: 0.3)
                act.mood(.sad, at: 1.4)
            },
        ]

        // MARK: Live

        /// In a window it draws the frames of its timeline, and stops with it.
        @Test func drawsWhileItMoves() async throws {
            let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
            let count = FrameCount()
            CreatureGlassMeter.onFrame = { _ in count.add() }
            defer { CreatureGlassMeter.onFrame = nil }
            let window = UIWindow(windowScene: scene)
            window.rootViewController = UIHostingController(rootView: LiveCreatures())
            window.isHidden = false
            defer { window.isHidden = true }
            // The first of an app waits for its shaders.
            for _ in 0..<100 where count.value < 20 { try await Task.sleep(for: .milliseconds(100)) }
            #expect(count.value >= 20, "drew \(count.value) frames in ten seconds")
            window.rootViewController = UIViewController()
            try await Task.sleep(for: .milliseconds(400))
            let after = count.value
            try await Task.sleep(for: .milliseconds(600))
            #expect(count.value <= after + 1, "a creature that is gone still draws")
        }
    }
}

private struct LiveCreatures: View {
    var body: some View {
        VStack {
            ParticleCreature(mood: .thinking, isInteractive: true).frame(width: 200, height: 200)
            ParticleCreature(mood: .working(progress: 0.4), style: .compact).frame(width: 40, height: 40)
        }
    }
}

private final class FrameCount: @unchecked Sendable {
    private let lock = NSLock()
    private var count = 0
    var value: Int {
        lock.lock()
        defer { lock.unlock() }
        return count
    }
    func add() {
        lock.lock()
        count += 1
        lock.unlock()
    }
}

// MARK: - A take

/// What happens to a creature, and at which moments its picture is taken.
@MainActor
private struct Take {
    let title: String
    let moments: [Double]
    let act: Act
    let accessories: [CreatureAccessory]

    init(_ title: String, at moments: [Double], in accessories: [CreatureAccessory] = [], _ write: (Act) -> Void) {
        self.title = title
        self.moments = moments
        self.accessories = accessories
        act = Act()
        write(act)
    }

    /// The script: what to do at a time.
    @MainActor
    final class Act {
        private(set) var steps: [(at: Double, run: (Stagehand) -> Void)] = []
        var dozesAfter: Double?

        func press(at time: Double, x: Double = 0, y: Double = 0) {
            steps.append((time, { $0.press(CGPoint(x: (0.5 + x) * Stagehand.side, y: (0.47 + y) * Stagehand.side)) }))
        }
        func release(at time: Double) { steps.append((time, { $0.release() })) }
        func drag(from start: Double, to end: Double, by distance: Double) {
            let from = CGPoint(x: 0.4 * Stagehand.side, y: 0.47 * Stagehand.side)
            let count = 10
            for k in 0...count {
                let share = Double(k) / Double(count)
                steps.append((start + (end - start) * share, { $0.press(CGPoint(x: from.x + distance * share, y: from.y)) }))
            }
            steps.append((end + 0.01, { $0.release() }))
        }
        func pet(at time: Double) { steps.append((time, { $0.engine.companion?.poke() })) }
        func gesture(_ gesture: CreatureGesture, at time: Double) {
            steps.append((time, { $0.engine.perform(gesture, date: $0.date) }))
        }
        func mood(_ mood: ParticleCreature.Mood, at time: Double) { steps.append((time, { $0.mood = mood })) }
        func wear(_ accessories: [CreatureAccessory], at time: Double) { steps.append((time, { $0.accessories = accessories })) }
        func say(_ line: String, at time: Double) {
            steps.append((time, { $0.engine.speak(CreatureSpeech(line), date: $0.date) }))
        }
    }

    /// - Parameter room: Round the creature's square, for a hat on one that hops.
    func film(_ body: CreatureBody, isDark: Bool, room: CGFloat = 0) -> Film.Row {
        let hand = Stagehand(body, dozesAfter: act.dozesAfter)
        hand.accessories = accessories
        var steps = act.steps.sorted { $0.at < $1.at }
        var pictures: [UIImage] = []
        for moment in moments {
            while hand.time < moment - 0.0001 {
                while let next = steps.first, next.at <= hand.time + 0.0001 {
                    next.run(hand)
                    steps.removeFirst()
                }
                hand.frame(isDark: isDark)
            }
            if let picture = hand.picture(isDark: isDark, room: room, name: "\(title) \(moment)") { pictures.append(picture) }
        }
        return Film.Row(title: title, pictures: pictures)
    }
}

/// Moves the creature's engine and its body through the script, a thirtieth of a second at a time.
@MainActor
private final class Stagehand {
    static let side = 180.0
    let engine = ParticleCreatureEngine()
    /// Its pictures are its own in the renderer's cache.
    private let id = UUID()
    let kind: CreatureGlassKind
    let ambience: CreatureAmbience
    var mood = ParticleCreature.Mood.idle
    var accessories: [CreatureAccessory] = []
    private(set) var time = 0.0
    private var stage: CreatureGlassStage?
    private var pressed: (at: Double, point: CGPoint)?
    private var last = CGPoint.zero

    init(_ body: CreatureBody, dozesAfter: Double?) {
        kind = CreatureGlassKind(body) ?? .drop
        ambience = CreatureAmbience(fidgets: false, dozesAfter: dozesAfter)
    }

    var date: Date { Date(timeIntervalSinceReferenceDate: 1_000 + time) }

    func press(_ point: CGPoint) {
        if pressed == nil { pressed = (time, point) }
        last = point
        engine.touch(at: point, from: pressed!.point, since: time - pressed!.at)
    }

    func release() {
        guard let pressed else { return }
        let moved = hypot(last.x - pressed.point.x, last.y - pressed.point.y)
        if engine.endTouch(moved: moved, after: time - pressed.at) == .tap { engine.poke(at: last, date: date) }
        self.pressed = nil
    }

    func frame(isDark: Bool) {
        time += 1.0 / 30
        stage = engine.glassStage(
            kind: kind, size: CGSize(width: Self.side, height: Self.side), mood: mood, style: .hero, level: nil,
            time: 1_000 + time, runs: true, onLight: !isDark, still: nil, isRTL: false, ambience: ambience, accessories: accessories
        )
    }

    /// The frame as it is now, the body and all that is drawn over it.
    func picture(isDark: Bool, room: CGFloat = 0, name: String) -> UIImage? {
        guard let stage, let renderer = CreatureGlassRenderer.shared else { return nil }
        let side = stage.placement.side
        let key = CreatureGlassRenderer.PictureKey([id, name])
        guard let body = renderer.picture(stage.model, side: side, scale: 2, isDark: isDark, key: key) else { return nil }
        let wide = side * CreatureWearMetrics.room
        let worn = stage.wear.isEmpty ? nil : renderer.picture(stage.model, side: wide, scale: 2, isDark: isDark, wear: stage.wear,
                                                               key: CreatureGlassRenderer.PictureKey([id, name, "worn"]))
        let engine = engine
        let whole = ImageRenderer(content:
            ZStack {
                Image(uiImage: body).resizable().frame(width: side, height: side).position(stage.placement.center)
                Canvas { context, _ in engine.drawOver(stage, in: &context) }
                if let worn {
                    Image(uiImage: worn).resizable().frame(width: wide, height: wide).position(stage.placement.center)
                }
            }
            .frame(width: Self.side, height: Self.side)
            .padding(room)
        )
        whole.scale = 2
        whole.isOpaque = false
        return whole.uiImage
    }
}

/// Strips of frames under each other.
private struct Film: View {
    struct Row {
        let title: String
        let pictures: [UIImage]
    }

    let rows: [Row]

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(rows.indices, id: \.self) { index in
                Text(verbatim: rows[index].title).font(.caption2)
                HStack(spacing: 0) {
                    ForEach(rows[index].pictures.indices, id: \.self) { k in
                        Image(uiImage: rows[index].pictures[k]).resizable().frame(width: 60, height: 60)
                    }
                }
            }
        }
        .frame(width: 360, alignment: .leading)
    }
}
