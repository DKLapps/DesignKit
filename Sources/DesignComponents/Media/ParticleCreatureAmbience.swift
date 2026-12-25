//
//  ParticleCreatureAmbience.swift
//  DesignKit
//
//  The creature's life of its own (4.11.0): while it is idle and nothing happens it looks round,
//  stretches with its eyes shut, rocks from side to side or gives a little bounce now and then,
//  and, if asked, dozes off after a while (sleepy, then asleep) and wakes at a touch, a line or a
//  gesture; and it daydreams, thinking a picture the app gives it now and then. Off by default: a
//  creature on a screen someone reads should not move on its own. What the movements are, by its body
//  and by what it wears: ParticleCreatureHabit.swift.
//

import SwiftUI

/// What `ParticleCreature` does on its own while it is idle and nothing happens (4.11.0). Give
/// it with `.creatureAmbience(_:)`.
///
/// ```swift
/// ParticleCreature(mood: .idle, isInteractive: true)
///     .creatureAmbience(CreatureAmbience(dozesAfter: 40))   // fidgets, dozes after 40 s
/// ```
public struct CreatureAmbience: Hashable, Sendable {
    /// Now and then (about every 11 s, the first after 6 s of quiet) it looks round, stretches,
    /// rocks or bounces, and since 9.24.0 does what only its body can (`CreatureBody.habits`) or what
    /// the things it wears bring (`CreatureAccessory.habit`). The hero style only.
    public var fidgets: Bool
    /// Seconds of quiet after which it dozes off: sleepy, then asleep 5 s later. A touch, a
    /// line, a gesture or a new mood wakes it. `nil` never.
    public var dozesAfter: Double?
    /// SF Symbols it daydreams of, taking turns: about every 30 to 60 s while idle, with nothing
    /// said, it thinks one for a few seconds (a picture thought, hidden from VoiceOver). Give it
    /// what is on the person's mind: the next payment, a goal. Empty: no daydreams.
    public var daydreams: [String]
    /// Words it thinks to itself, in turn with the pictures of `daydreams` (9.24.0): short, one or two
    /// lines, in the app's language. Hidden from VoiceOver, as the pictures are.
    public var thoughts: [String]

    public init(fidgets: Bool = true, dozesAfter: Double? = nil, daydreams: [String] = [], thoughts: [String] = []) {
        self.fidgets = fidgets
        self.dozesAfter = dozesAfter.map { max($0, 1) }
        self.daydreams = daydreams
        self.thoughts = thoughts
    }

    /// Everything it may think, a picture and a line by turns.
    var musings: [Musing] {
        var all: [Musing] = []
        for k in 0..<max(daydreams.count, thoughts.count) {
            if k < daydreams.count { all.append(.picture(daydreams[k])) }
            if k < thoughts.count { all.append(.words(thoughts[k])) }
        }
        return all
    }

    enum Musing: Hashable {
        case picture(String)
        case words(String)
    }

    /// Nothing of its own: the default.
    public static let still = CreatureAmbience(fidgets: false)
    /// Fidgets, never dozes.
    public static let lively = CreatureAmbience()
}

public extension View {
    /// What the `ParticleCreature` inside this view does on its own while it is idle (4.11.0).
    /// Nothing under Reduce Motion or with `.designKitMotion(false)`.
    func creatureAmbience(_ ambience: CreatureAmbience) -> some View {
        environment(\.creatureAmbience, ambience)
    }
}

extension EnvironmentValues {
    @Entry var creatureAmbience: CreatureAmbience = .still
}

enum CreatureAmbienceMetrics {
    /// The quiet before the first fidget, and one fidget in each period after.
    static let firstFidget: Double = 6
    static let fidgetPeriod: Double = 11
    /// Sleepy for this long before it falls asleep.
    static let drowse: Double = 5
    /// A daydream comes after `daydreamEvery` plus up to `daydreamSpread` seconds, and stays this
    /// long.
    static let daydreamEvery: Double = 30
    static let daydreamSpread: Double = 30
    static let daydreamLength: Double = 3.5

    /// The wait before daydream `turn`, the same for the same turn.
    static func daydreamWait(_ turn: Int) -> Double {
        let v = sin(Double(turn) * 12.9898 + 4.7) * 43758.5453
        return daydreamEvery + daydreamSpread * (v - v.rounded(.down))
    }
}
