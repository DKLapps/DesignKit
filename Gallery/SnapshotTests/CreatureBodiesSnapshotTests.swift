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

    init(_ title: String, at moments: [Double], _ write: (Act) -> Void) {
        self.title = title
        self.moments = moments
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
        func gesture(_ gesture: CreatureGesture, at time: Double) {
            steps.append((time, { $0.engine.perform(gesture, date: $0.date) }))
        }
        func mood(_ mood: ParticleCreature.Mood, at time: Double) { steps.append((time, { $0.mood = mood })) }
        func say(_ line: String, at time: Double) {
            steps.append((time, { $0.engine.speak(CreatureSpeech(line), date: $0.date) }))
        }
    }

    func film(_ body: CreatureBody, isDark: Bool) -> Film.Row {
        let hand = Stagehand(body, dozesAfter: act.dozesAfter)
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
            if let picture = hand.picture(isDark: isDark, name: "\(title) \(moment)") { pictures.append(picture) }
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
        if engine.endTouch(moved: moved, after: time - pressed.at) { engine.poke(at: last, date: date) }
        self.pressed = nil
    }

    func frame(isDark: Bool) {
        time += 1.0 / 30
        stage = engine.glassStage(
            kind: kind, size: CGSize(width: Self.side, height: Self.side), mood: mood, style: .hero, level: nil,
            time: 1_000 + time, runs: true, onLight: !isDark, still: nil, isRTL: false, ambience: ambience, accessory: nil
        )
    }

    /// The frame as it is now, the body and all that is drawn over it.
    func picture(isDark: Bool, name: String) -> UIImage? {
        guard let stage, let renderer = CreatureGlassRenderer.shared else { return nil }
        let side = stage.placement.side
        let key = CreatureGlassRenderer.PictureKey([id, name])
        guard let body = renderer.picture(stage.model, side: side, scale: 2, isDark: isDark, key: key) else { return nil }
        let engine = engine
        let whole = ImageRenderer(content:
            ZStack {
                Image(uiImage: body).resizable().frame(width: side, height: side).position(stage.placement.center)
                Canvas { context, _ in engine.drawOver(stage, in: &context) }
            }
            .frame(width: Self.side, height: Self.side)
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
