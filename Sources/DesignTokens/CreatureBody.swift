//
//  CreatureBody.swift
//  DesignKit
//
//  What an app's character is made of (9.18.0): `ParticleCreature` is one character with one
//  face, the same moods, gestures, words and things to wear, in a body the app chooses.
//

import SwiftUI

/// The body of `ParticleCreature` (9.18.0).
///
/// ```swift
/// init() {
///     DesignKitTheme.creature = .slime            // the whole app
/// }
/// ParticleCreature(mood: .happy)
///     .creatureBody(.aquarium)                    // one of them
/// ```
public enum CreatureBody: String, CaseIterable, Hashable, Sendable {
    /// A drop of clear glass with soft lights and a swarm of particles inside. The default.
    case drop
    /// Thick jelly that stands on the floor, a light in its middle.
    case slime
    /// A round bowl with water, weeds and a goldfish; the coins stay on the sand.
    case aquarium
    /// A living flame, no glass.
    case spark
    /// The sphere of particles it was until 9.18.0, drawn without Metal. The others fall back to
    /// it where the GPU cannot draw them (a widget, an app in the background).
    case particles
}

extension EnvironmentValues {
    /// The body set on a subtree; `nil`: the app's (`DesignKitTheme.creature`).
    @Entry var creatureBodyOverride: CreatureBody?
}

public extension EnvironmentValues {
    /// The body `ParticleCreature` has here: the subtree's or the app's.
    var creatureBody: CreatureBody { creatureBodyOverride ?? DesignKitTheme.creature }
}

public extension View {
    /// Gives every `ParticleCreature` inside this view `body` instead of the app's
    /// `DesignKitTheme.creature` (9.18.0).
    func creatureBody(_ body: CreatureBody) -> some View {
        environment(\.creatureBodyOverride, body)
    }
}
