//
//  CreatureSign.swift
//  DesignKit
//
//  A currency's sign for few dots (vNext). A small creature, and any slime, aquarium or flame, has
//  30 to 140 dots for the sign of a coin: too few to fill a letter, whose strokes run together (€'s
//  bars, ₽'s, the middle of $). So the dots stand in one row along the middle of the strokes, one
//  beside the other, and the shapes are drawn here with their bars further apart than a typeface has
//  them. A character with no shape of its own is taken from the typeface's thinnest weight.
//  A swarm large enough to fill a letter (the Drop from 140 pt) still does, and ₸ has bars of its own
//  in the glass (`CreatureGlassModel.largeTenge`).
//

import Foundation
import simd

enum CreatureSign {
    typealias Point = SIMD2<Float>

    /// The sign's dots, and the size of one so that they touch.
    struct Drawing {
        var points: [Point]
        /// A dot's radius, a share of the body's.
        var size: Float
    }

    /// The middle of the sign's strokes, in shares of the body's radius: x to the right, y up.
    /// `nil`: the character has no shape here.
    static func strokes(_ text: String) -> [[Point]]? { shapes[text] }

    /// `text` in no more than `count` dots, evenly along its strokes, each end of a stroke with a dot
    /// on it.
    /// - Parameter scale: How the body draws the sign's width and height: the dots are even there.
    static func drawing(_ text: String, count: Int, scale: Point = [1, 1]) -> Drawing? {
        guard let lines = strokes(text), count >= lines.count * 2 else { return nil }
        let lengths = lines.map { length($0, scale) }
        /// How many gaps a stroke has with the dots `gap` apart.
        func gaps(_ length: Float, _ gap: Float) -> Int { max(1, Int((length / gap).rounded())) }
        var gap = lengths.reduce(0, +) / Float(count - lines.count)
        while lengths.reduce(0, { $0 + gaps($1, gap) }) + lines.count > count { gap *= 1.01 }
        let points = zip(lines, lengths).flatMap { line, length in
            even(line, scale, gaps: gaps(length, gap), length: length)
        }
        return Drawing(points: points, size: min(max(gap * 0.6, CreatureSignMetrics.thin), CreatureSignMetrics.thick))
    }

    private static func length(_ line: [Point], _ scale: Point) -> Float {
        zip(line, line.dropFirst()).reduce(0) { $0 + simd_distance($1.0 * scale, $1.1 * scale) }
    }

    /// `gaps + 1` points along the line, as far apart as the body draws them.
    private static func even(_ line: [Point], _ scale: Point, gaps: Int, length: Float) -> [Point] {
        var points: [Point] = []
        var corner = 0
        var passed: Float = 0
        for k in 0...gaps {
            let goal = length * Float(k) / Float(gaps)
            var side = simd_distance(line[corner] * scale, line[corner + 1] * scale)
            while corner < line.count - 2, passed + side < goal {
                passed += side
                corner += 1
                side = simd_distance(line[corner] * scale, line[corner + 1] * scale)
            }
            let share = side > 0 ? min(1, max(0, (goal - passed) / side)) : 0
            points.append(line[corner] + (line[corner + 1] - line[corner]) * share)
        }
        return points
    }

    // MARK: Shapes

    /// As tall as ₸'s in the glass, under the face.
    private static let middle: Float = -0.145
    private static let half: Float = 0.385

    private static func arc(_ center: Point, _ radius: Point, from start: Float, to end: Float) -> [Point] {
        (0...40).map { k in
            let a = (start + (end - start) * Float(k) / 40) * .pi / 180
            return center + radius * Point(cos(a), sin(a))
        }
    }

    private static func bar(from left: Float, to right: Float, at y: Float) -> [Point] {
        [Point(left, y), Point(right, y)]
    }

    private static func stem(from low: Float, to high: Float, at x: Float) -> [Point] {
        [Point(x, low), Point(x, high)]
    }

    private static let shapes: [String: [[Point]]] = ["€": euro, "$": dollar, "₽": rouble, "₸": tenge]

    private static let euro: [[Point]] = [
        arc(Point(0.07, middle), Point(0.29, half), from: 52, to: 308),
        bar(from: -0.35, to: 0.13, at: middle + 0.095),
        bar(from: -0.35, to: 0.13, at: middle - 0.095),
    ]

    /// Two arcs that meet in the middle, and the ends of the bar over and under them.
    private static let dollar: [[Point]] = {
        let bend: Float = 0.15
        let belly = Point(0.25, bend)
        let upper = arc(Point(0, middle + bend), belly, from: 25, to: 270)
        let lower = arc(Point(0, middle - bend), belly, from: 90, to: -155)
        return [
            upper + lower.dropFirst(),
            stem(from: middle + bend * 2, to: middle + half + 0.03, at: 0),
            stem(from: middle - half - 0.03, to: middle - bend * 2, at: 0),
        ]
    }()

    /// The bowl ends in the upper bar.
    private static let rouble: [[Point]] = {
        let top = middle + half
        let bowl = Point(0.22, 0.195)
        let round = arc(Point(0.06, top - bowl.y), bowl, from: 90, to: -90)
        return [
            stem(from: middle - half, to: top, at: -0.17),
            [Point(-0.17, top)] + round + [Point(-0.35, top - bowl.y * 2)],
            bar(from: -0.35, to: 0.10, at: middle - 0.17),
        ]
    }()

    private static let tenge: [[Point]] = [
        bar(from: -0.30, to: 0.30, at: 0.23),
        bar(from: -0.30, to: 0.30, at: -0.02),
        stem(from: -0.52, to: -0.02, at: 0),
    ]
}

enum CreatureSignMetrics {
    /// A dot's radius, where there are enough of them for a line, and where they are few and far apart.
    static let thin: Float = 0.030
    static let thick: Float = 0.038
    /// The sphere of particles draws a sign by its strokes with no more dots than this; more fill the
    /// letter.
    static let sphereLine = 120
}
