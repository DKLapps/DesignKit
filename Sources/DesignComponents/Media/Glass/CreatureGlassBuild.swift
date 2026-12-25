//
//  CreatureGlassBuild.swift
//  DesignKit
//
//  What each body of `ParticleCreature` drawn in Metal is (9.18.0): the numbers of its shape and of
//  how it moves, its colours in every mood, and what a mood does to a body: how it stands, leans,
//  breathes, how fast what is inside goes round. The face, the gestures and the moods themselves
//  are ParticleCreature's, one for all bodies.
//

import DesignTokens
import simd

/// A body drawn in Metal; `CreatureBody` without the sphere of particles.
enum CreatureGlassKind: String, CaseIterable, Hashable, Sendable {
    case drop, aquarium, slime, spark

    init?(_ body: CreatureBody) {
        switch body {
        case .drop: self = .drop
        case .aquarium: self = .aquarium
        case .slime: self = .slime
        case .spark: self = .spark
        case .particles: return nil
        }
    }

    var body: CreatureBody {
        switch self {
        case .drop: return .drop
        case .aquarium: return .aquarium
        case .slime: return .slime
        case .spark: return .spark
        }
    }

    /// Its functions in the shaders' library: `creatureDropVertex` and so on.
    var shaderName: String {
        switch self {
        case .drop: return "creatureDrop"
        case .aquarium: return "creatureAquarium"
        case .slime: return "creatureSlime"
        case .spark: return "creatureSpark"
        }
    }

    /// The numbers of a body. Lengths are in the body's radius.
    struct Build {
        /// The spring of the squash; the others follow from it.
        var stiffness: Float
        var damping: Float
        /// How far it gives.
        var softness: Float
        /// How high it hangs over the floor; 0: it stands.
        var floating: Float = 0.10
        /// How hard it jumps for joy: its top stays inside its picture.
        var jump: Float = 0.92
        /// How many particles the hero's swarm has.
        var particles: Int
        /// Its top over its middle, where a coin meets it.
        var top: Float = 0.92
        /// Where the face is over the middle, and its size.
        var faceLift: Float = 0
        var faceSize: Float = 1
        /// How dark the eyes are on a body that glows by itself; `nil`: ink on a light page,
        /// light on a dark one.
        var inkDepth: Double?
        /// The avatar's middle under the picture's, a share of its height, and how much more of
        /// the picture it takes in.
        var avatarDrop: Double = 0
        var avatarRoom: Double = 1
        /// The hero's middle under the picture's, a share of its height.
        var heroDrop: Double = 0
        /// Where what it wears sits (CreatureGlassWear.swift).
        var wear = Fit()
    }

    /// The body as a head: lengths in its radius, from its middle.
    struct Fit {
        /// The ball a cap is pulled over: how high its middle is, and its radius.
        var cap: SIMD2<Float> = [0, 1]
        /// The ball a skullcap sits on.
        var skullcap: SIMD2<Float> = [0, 1]
        /// The ball a crown stands on.
        var crown: SIMD2<Float> = [0, 1]
        /// The ball a paper cone stands on, and how askew.
        var cone: SIMD3<Float> = [0, 1, 0.22]
        /// The ball a hat with a brim stands on.
        var hat: SIMD2<Float> = [0, 1]
        /// Half of its width at the ears, their height, how far its top is over them, the size of
        /// the cups.
        var ears: SIMD4<Float> = [0.99, 0.02, 0.98, 1]
        /// How far it stands out of the face's ball in front and at the side.
        var front: Float = 1
        var side: Float = 1
        /// Under the mouth: the height, half of the width and of the depth there, how far what
        /// hangs from it stands out.
        var neck: SIMD4<Float> = [-0.62, 0.785, 0.785, 0.10]
        /// What stands beside it: aside and ahead of its middle on the floor, its size, which way
        /// it looks.
        var stand: SIMD4<Float> = [1.30, 0.70, 0.42, -0.38]
    }

    var build: Build {
        switch self {
        case .drop:
            return Build(stiffness: 150, damping: 7.5, softness: 1.2, jump: 0.68, particles: 620)
        case .aquarium:
            return Build(stiffness: 240, damping: 13, softness: 0.5, floating: 0, particles: 200, top: 0.86,
                         faceLift: 0.12, faceSize: 0.92, avatarDrop: 0.025, avatarRoom: 1.02,
                         wear: Fit(cap: [-0.12, 1.06], skullcap: [-0.17, 1.14], crown: [-0.13, 1.17], cone: [-0.28, 1.30, 0.08],
                                    hat: [-0.13, 1.17], ears: [0.99, 0.02, 1.06, 1], front: 1.08, side: 1.08,
                                    neck: [-0.70, 0.715, 0.715, 0.12]))
        case .slime:
            return Build(stiffness: 105, damping: 5.2, softness: 1.25, floating: 0, particles: 260, top: 0.50,
                         faceLift: -0.36, faceSize: 0.90, inkDepth: 0.80, avatarDrop: 0.11, avatarRoom: 1.12,
                         heroDrop: 0.05,
                         wear: Fit(cap: [-0.44, 1], skullcap: [-0.44, 1], crown: [-0.44, 1], cone: [-0.44, 1, 0.22],
                                    hat: [-0.44, 1], ears: [1, -0.34, 0.92, 0.95], front: 1.035, side: 1.10,
                                    neck: [-0.735, 0.975, 0.915, 0.55], stand: [1.54, 0.80, 0.42, -0.38]))
        case .spark:
            return Build(stiffness: 130, damping: 9, softness: 0.8, jump: 0.45, particles: 420, top: 1.30,
                         faceLift: -0.36, faceSize: 0.84, inkDepth: 0.82, avatarDrop: -0.03, avatarRoom: 1.06,
                         heroDrop: -0.03,
                         wear: Fit(cap: [-0.08, 0.72], skullcap: [-0.08, 0.72], crown: [-0.08, 0.72], cone: [-0.08, 0.72, 0.18],
                                    hat: [0.02, 0.72], ears: [0.76, -0.28, 0.94, 0.8], front: 0.95, side: 0.89,
                                    neck: [-0.72, 0.60, 0.60, 0.12], stand: [1.14, 0.72, 0.42, -0.38]))
        }
    }

    // MARK: Colours

    /// The four colours in a mood, 0…1: the body's own where the mood does not call for one.
    func tones(_ pose: CreaturePose) -> [SIMD3<Float>] {
        let own: [SIMD3<Float>]?
        switch self {
        case .drop: own = Self.dropTones(pose)
        case .aquarium: own = Self.aquariumTones(pose)
        case .slime: own = Self.slimeTones(pose)
        case .spark: own = Self.sparkTones(pose)
        }
        if let own { return own.map { $0 / 255 } }
        return CreaturePalette.of(pose).map { SIMD3<Float>(Float($0.x), Float($0.y), Float($0.z)) / 255 }
    }

    /// The Drop wears the character's palette; three moods are deeper, for the glass.
    private static func dropTones(_ pose: CreaturePose) -> [SIMD3<Float>]? {
        switch pose {
        case .love: return [[206, 52, 140], [255, 150, 196], [140, 62, 190], [255, 190, 215]]
        case .proud: return [[118, 92, 226], [255, 202, 96], [160, 96, 230], [255, 226, 150]]
        case .glyph: return [[84, 76, 214], [170, 146, 255], [132, 84, 226], [255, 214, 120]]
        case .dizzy: return [[90, 200, 255], [200, 230, 255], [130, 160, 255], [170, 240, 255]]
        default: return nil
        }
    }

    private static func aquariumTones(_ pose: CreaturePose) -> [SIMD3<Float>]? {
        switch pose {
        case .idle, .answering, .wink, .determined, .writing:
            return [[36, 116, 214], [92, 206, 246], [120, 170, 255], [214, 244, 255]]
        case .listening, .searching, .connecting, .working:
            return [[40, 126, 230], [84, 226, 250], [130, 170, 255], [214, 248, 255]]
        case .thinking, .confused:
            return [[76, 96, 224], [104, 190, 250], [180, 150, 255], [225, 238, 255]]
        case .happy, .calculating:
            return [[20, 150, 190], [96, 230, 226], [140, 220, 255], [220, 255, 250]]
        case .celebrating:
            return [[20, 150, 190], [96, 230, 226], [255, 210, 120], [235, 255, 245]]
        default:
            return dropTones(pose)
        }
    }

    private static func slimeTones(_ pose: CreaturePose) -> [SIMD3<Float>]? {
        switch pose {
        case .idle, .answering, .wink, .working:
            return [[70, 178, 74], [190, 240, 110], [240, 255, 130], [232, 255, 200]]
        case .listening, .searching, .connecting:
            return [[40, 160, 150], [130, 238, 200], [200, 255, 190], [220, 255, 245]]
        case .calculating:
            return [[48, 170, 110], [150, 244, 160], [226, 255, 150], [226, 255, 220]]
        case .writing:
            return [[70, 178, 74], [190, 240, 110], [255, 190, 170], [240, 255, 210]]
        case .thinking, .confused:
            return [[90, 120, 226], [150, 220, 240], [220, 190, 255], [230, 245, 255]]
        case .determined:
            return [[38, 140, 62], [140, 220, 90], [214, 240, 110], [214, 250, 180]]
        case .sleepy:
            return [[84, 140, 104], [150, 200, 150], [196, 220, 160], [214, 236, 206]]
        case .asleep:
            return [[82, 126, 112], [142, 184, 158], [178, 204, 170], [204, 226, 208]]
        case .happy:
            return [[104, 190, 40], [226, 244, 90], [255, 250, 140], [246, 255, 205]]
        case .celebrating:
            return [[232, 74, 140], [255, 190, 120], [255, 235, 140], [255, 232, 225]]
        default:
            return dropTones(pose)
        }
    }

    private static func sparkTones(_ pose: CreaturePose) -> [SIMD3<Float>]? {
        switch pose {
        case .idle, .wink, .working, .writing:
            return [[110, 70, 255], [255, 120, 220], [70, 150, 255], [255, 236, 250]]
        case .listening, .searching, .connecting:
            return [[60, 110, 255], [90, 235, 255], [120, 90, 255], [225, 250, 255]]
        case .thinking, .confused, .calculating:
            return [[120, 60, 255], [90, 200, 255], [240, 90, 220], [240, 235, 255]]
        case .answering:
            return [[110, 70, 255], [255, 140, 220], [90, 130, 255], [255, 240, 252]]
        case .happy, .determined:
            return [[255, 122, 40], [255, 222, 90], [255, 70, 120], [255, 250, 215]]
        case .celebrating:
            return [[255, 84, 70], [255, 220, 80], [240, 60, 190], [255, 250, 210]]
        case .proud:
            return [[240, 130, 30], [255, 226, 120], [170, 80, 240], [255, 250, 220]]
        case .glyph:
            return [[255, 138, 28], [255, 214, 84], [255, 98, 66], [255, 248, 205]]
        case .sad:
            // An ember: the light in it stays warm.
            return [[96, 104, 196], [156, 160, 236], [130, 112, 206], [255, 214, 176]]
        case .sleepy, .asleep:
            return [[126, 98, 186], [190, 160, 230], [150, 104, 190], [255, 206, 160]]
        default:
            return dropTones(pose)
        }
    }
}

// MARK: - What a mood does to a body

extension CreaturePose {
    enum Entrance { case nudge, hop, pop, flinch }

    /// How a body takes the mood up.
    var entrance: Entrance {
        switch self {
        case .happy, .celebrating: return .hop
        case .surprised, .love, .proud, .wink: return .pop
        case .worried: return .flinch
        default: return .nudge
        }
    }

    /// Stretched up (over 0) or slumped down.
    var squash: Float {
        switch self {
        case .listening, .proud: return 0.05
        case .thinking, .searching, .connecting: return 0.03
        case .surprised: return 0.13
        case .worried, .determined: return -0.05
        case .sleepy: return -0.09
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
        case .wink: return [0.20, 0]
        case .determined: return [0, 0.12]
        case .writing: return [0.05, 0.06]
        case .sad: return [0, 0.16]
        case .sleepy: return [0, 0.08]
        default: return .zero
        }
    }

    var breath: Float {
        switch self {
        case .listening, .worried, .determined, .calculating: return 0.012
        case .thinking, .celebrating, .proud: return 0.03
        case .happy: return 0.05
        case .surprised: return 0.01
        case .asleep: return 0.045
        case .sleepy: return 0.035
        default: return 0.021
        }
    }

    var isSlow: Bool { self == .sad || self == .asleep || self == .sleepy }

    /// Busy with something the swarm shows (ParticleCreatureBusy.swift).
    var isBusy: Bool {
        switch self {
        case .searching, .calculating, .connecting, .writing: return true
        default: return false
        }
    }

    /// How lively the glass wall is.
    func waves(voice: Float) -> Float {
        switch self {
        case .celebrating: return 0.034
        case .answering: return 0.018 + 0.014 * voice
        case .listening: return 0.014 + 0.016 * voice
        case .worried: return 0.024
        case .asleep: return 0.005
        case .sad, .sleepy: return 0.006
        case .thinking: return 0.02
        case .determined, .calculating: return 0.008
        default: return 0.012
        }
    }

    /// How fast the lights go round.
    var turn: Float {
        switch self {
        case .thinking: return 1.5
        case .celebrating: return 1.7
        case .happy: return 0.9
        case .determined: return 1.2
        case .worried: return 1.1
        case .working: return 0.8
        case .listening, .searching: return 0.6
        case .asleep: return 0.12
        case .sad, .sleepy: return 0.2
        default: return 0.55
        }
    }

    /// The light in the slime's middle.
    var glow: Float {
        switch self {
        case .listening, .searching, .connecting: return 0.75
        case .thinking, .calculating, .writing: return 0.9
        case .answering, .happy, .love: return 1
        case .celebrating: return 1.25
        case .surprised, .wink, .determined: return 0.7
        case .proud: return 1.1
        case .worried: return 0.45
        case .sad: return 0.22
        case .sleepy: return 0.3
        case .asleep: return 0.16
        case .dizzy: return 0.6
        case .glyph: return 1.2
        case .idle, .confused, .working: return 0.55
        }
    }

    /// How high the flame stands.
    var flame: Float {
        switch self {
        case .asleep: return 0.62
        case .sad: return 0.70
        case .sleepy: return 0.74
        case .worried, .surprised: return 0.84
        case .listening: return 0.92
        case .proud: return 0.98
        case .glyph: return 1.02
        case .happy: return 1.04
        case .celebrating: return 1.14
        default: return 0.96
        }
    }

    /// How hot its middle is.
    var fire: Float {
        switch self {
        case .asleep: return 0.66
        case .sad, .sleepy: return 0.76
        case .glyph: return 0.80
        case .happy: return 1.05
        case .celebrating, .determined: return 1.12
        default: return 0.94
        }
    }

    /// How much the bowl's wall moves.
    var waterWaves: Float {
        switch self {
        case .celebrating: return 0.02
        case .worried: return 0.012
        default: return 0.004
        }
    }
}
