//
//  DropSkin.swift
//  DesignKit Gallery
//
//  The glass "Drop" probe: the bodies Ten can have. The face, the moods, the touch and the coin
//  are one for all; the shape, the material, how it moves and what it does with the coin are the
//  skin's own.
//

import simd

enum DropSkin: String, CaseIterable, Identifiable {
    /// Clear glass with soft lights and the swarm inside: Ten itself.
    case drop
    /// A round bowl with water, weeds and a goldfish. The coins stay on the sand.
    case tank
    /// Thick jelly that has run over the floor. The coin melts in it.
    case slime
    /// A living flame, no glass. The coin burns.
    case spark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .drop: return "Drop"
        case .tank: return "Aquarium"
        case .slime: return "Slime"
        case .spark: return "Spark"
        }
    }

    /// `BODY` in the shader's source.
    var shaderNumber: Int {
        switch self {
        case .drop: return 0
        case .tank: return 1
        case .slime: return 2
        case .spark: return 3
        }
    }

    /// The numbers of a body.
    struct Build {
        /// The spring of the squash; the others follow from it.
        var stiffness: Float
        var damping: Float
        /// How far it gives.
        var softness: Float
        /// How high it hangs over the floor; 0: it stands.
        var floating: Float = 0.10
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
    }

    var build: Build {
        switch self {
        case .drop:
            return Build(stiffness: 150, damping: 7.5, softness: 1.2, particles: 620)
        case .tank:
            return Build(stiffness: 240, damping: 13, softness: 0.5, floating: 0, particles: 200, top: 0.86,
                         faceLift: 0.12, faceSize: 0.92, avatarDrop: 0.025, avatarRoom: 1.02)
        case .slime:
            return Build(stiffness: 105, damping: 5.2, softness: 1.25, floating: 0, particles: 260, top: 0.50,
                         faceLift: -0.36, faceSize: 0.90, inkDepth: 0.80, avatarDrop: 0.11, avatarRoom: 1.12)
        case .spark:
            return Build(stiffness: 130, damping: 9, softness: 0.8, particles: 420, top: 1.30,
                         faceLift: -0.36, faceSize: 0.84, inkDepth: 0.82, avatarDrop: -0.03, avatarRoom: 1.06)
        }
    }

    /// The four colours in a mood, 0…255: the skin's own where the mood does not call for one.
    func tones(_ mood: DropMood) -> [SIMD3<Float>] {
        switch (self, mood) {
        case (.tank, .idle), (.tank, .answering):
            return [[36, 116, 214], [92, 206, 246], [120, 170, 255], [214, 244, 255]]
        case (.tank, .listening):
            return [[40, 126, 230], [84, 226, 250], [130, 170, 255], [214, 248, 255]]
        case (.tank, .thinking):
            return [[76, 96, 224], [104, 190, 250], [180, 150, 255], [225, 238, 255]]
        case (.tank, .happy):
            return [[20, 150, 190], [96, 230, 226], [140, 220, 255], [220, 255, 250]]
        case (.tank, .celebrating):
            return [[20, 150, 190], [96, 230, 226], [255, 210, 120], [235, 255, 245]]
        case (.slime, .idle), (.slime, .answering):
            return [[70, 178, 74], [190, 240, 110], [240, 255, 130], [232, 255, 200]]
        case (.slime, .listening):
            return [[40, 160, 150], [130, 238, 200], [200, 255, 190], [220, 255, 245]]
        case (.slime, .thinking):
            return [[90, 120, 226], [150, 220, 240], [220, 190, 255], [230, 245, 255]]
        case (.slime, .happy):
            return [[104, 190, 40], [226, 244, 90], [255, 250, 140], [246, 255, 205]]
        case (.slime, .celebrating):
            return [[232, 74, 140], [255, 190, 120], [255, 235, 140], [255, 232, 225]]
        case (.spark, .idle):
            return [[110, 70, 255], [255, 120, 220], [70, 150, 255], [255, 236, 250]]
        case (.spark, .listening):
            return [[60, 110, 255], [90, 235, 255], [120, 90, 255], [225, 250, 255]]
        case (.spark, .thinking):
            return [[120, 60, 255], [90, 200, 255], [240, 90, 220], [240, 235, 255]]
        case (.spark, .answering):
            return [[110, 70, 255], [255, 140, 220], [90, 130, 255], [255, 240, 252]]
        case (.spark, .happy):
            return [[255, 122, 40], [255, 222, 90], [255, 70, 120], [255, 250, 215]]
        case (.spark, .celebrating):
            return [[255, 84, 70], [255, 220, 80], [240, 60, 190], [255, 250, 210]]
        case (.spark, .proud):
            return [[240, 130, 30], [255, 226, 120], [170, 80, 240], [255, 250, 220]]
        case (.spark, .glyph):
            return [[255, 138, 28], [255, 214, 84], [255, 98, 66], [255, 248, 205]]
        default:
            return mood.tones
        }
    }
}

extension DropMood {
    /// The light in the slime's middle.
    var glow: Float {
        switch self {
        case .idle: return 0.55
        case .listening: return 0.75
        case .thinking: return 0.9
        case .answering, .happy, .love: return 1
        case .celebrating: return 1.25
        case .surprised: return 0.7
        case .proud: return 1.1
        case .worried: return 0.45
        case .sad: return 0.22
        case .asleep: return 0.16
        case .dizzy: return 0.6
        case .glyph: return 1.2
        }
    }

    /// How high the flame stands.
    var flame: Float {
        switch self {
        case .asleep: return 0.42
        case .sad: return 0.58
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
        case .asleep: return 0.55
        case .sad: return 0.68
        case .glyph: return 0.80
        case .happy: return 1.05
        case .celebrating: return 1.12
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
