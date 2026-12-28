//
//  CreatureSignTests.swift
//  DesignComponentsTests
//
//  The signs drawn with few dots (9.26.1): one row along the strokes, even, each stroke whole.
//

import Testing
import simd
@testable import DesignComponents

@Suite("CreatureSign")
struct CreatureSignTests {
    private static let signs = ["€", "$", "₽", "₸", "£", "¥"]

    /// How many dots a body has for a sign, and how it draws the sign's width and height: the
    /// aquarium, the slime and the flame small, the Drop small, the flame large, the Drop from 140 pt
    /// and from 230.
    private static let bodies: [(count: Int, scale: SIMD2<Float>)] = [
        (30, [0.874, 0.64]), (37, [0.92, 0.72]), (59, [0.897, 0.72]), (87, [1.15, 1]), (140, [0.897, 0.72]),
        (137, [1.15, 1]), (207, [1.15, 1]),
    ]

    @Test("No more dots than there are, and nearly all of them used", arguments: signs)
    func count(sign: String) throws {
        for body in Self.bodies {
            let drawing = try #require(CreatureSign.drawing(sign, count: body.count, scale: body.scale))
            #expect(drawing.count <= body.count)
            #expect(drawing.count >= body.count - 3)
        }
    }

    @Test("Every point of a stroke is under a dot, so it reads as a line", arguments: signs)
    func covers(sign: String) throws {
        let strokes = try #require(CreatureSign.strokes(sign))
        for body in Self.bodies {
            let drawing = try #require(CreatureSign.drawing(sign, count: body.count, scale: body.scale))
            for stroke in strokes {
                for (a, b) in zip(stroke, stroke.dropFirst()) {
                    for k in 0...20 {
                        let at = (a + (b - a) * Float(k) / 20) * body.scale
                        let nearest = drawing.map { simd_distance($0 * body.scale, at) }.min() ?? 1
                        #expect(nearest <= CreatureSignMetrics.dot * 1.15, "\(sign), \(body.count) dots: a gap")
                    }
                }
            }
        }
    }

    /// How much larger the Drop and the aquarium draw a dot than its size, over the face.
    private static let grown: Float = 1.18

    @Test("The two bars of €, ₽, ₸, £ and ¥ stand clear of each other", arguments: ["€", "₽", "₸", "£", "¥"])
    func bars(sign: String) throws {
        for body in Self.bodies {
            let bars = try #require(CreatureSign.strokes(sign)).filter { stroke in
                stroke.count == 2 && stroke[0].y == stroke[1].y
            }.map { $0[0].y }
            // ₽'s upper bar is the end of its bowl.
            let upper = sign == "₽" ? try #require(CreatureSign.strokes(sign)?[1].last).y : try #require(bars.max())
            let lower = try #require(bars.min())
            let between = (upper - lower) * body.scale.y - CreatureSignMetrics.dot * 2 * Self.grown
            #expect(between > 0.03, "\(sign), \(body.count) dots")
        }
    }

    @Test("They stand under the face, in the body")
    func place() throws {
        for sign in Self.signs {
            for point in try #require(CreatureSign.strokes(sign)).joined() {
                #expect(abs(point.x) <= 0.36)
                #expect(point.y <= 0.28 && point.y >= -0.57)
            }
        }
    }

    @Test("A character with no shape, or too few dots, has no drawing")
    func none() {
        #expect(CreatureSign.drawing("₾", count: 90) == nil)
        #expect(CreatureSign.drawing("€", count: 5) == nil)
    }

    @Test("Any character has a row of dots, from the typeface when it has no shape here", arguments: ["₾", "₴", "€"])
    @MainActor func line(sign: String) {
        let line = CreatureSign.line(sign, count: 40)
        #expect(line.count <= 40 && line.count > 30)
        let tall = line.map(\.y)
        #expect((tall.max() ?? 0) - (tall.min() ?? 0) > 0.4, "the whole of it")
    }
}
