//
//  CreatureSignTests.swift
//  DesignComponentsTests
//
//  The signs drawn with few dots (vNext): one row along the strokes, even, each stroke whole.
//

import Testing
import simd
@testable import DesignComponents

@Suite("CreatureSign")
struct CreatureSignTests {
    private static let signs = ["€", "$", "₽", "₸"]

    /// How many dots a body has for a sign, and how it draws the sign's width and height: the
    /// aquarium, the slime and the flame small, the Drop small, the flame large.
    private static let bodies: [(count: Int, scale: SIMD2<Float>)] = [
        (30, [0.874, 0.64]), (37, [0.92, 0.72]), (59, [0.897, 0.72]), (87, [1.15, 1]), (140, [0.897, 0.72]),
    ]

    @Test("No more dots than there are, and nearly all of them used", arguments: signs)
    func count(sign: String) throws {
        for body in Self.bodies {
            let drawing = try #require(CreatureSign.drawing(sign, count: body.count, scale: body.scale))
            #expect(drawing.points.count <= body.count)
            #expect(drawing.points.count >= body.count - 3)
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
                        let nearest = drawing.points.map { simd_distance($0 * body.scale, at) }.min() ?? 1
                        #expect(nearest <= drawing.size * 1.1, "\(sign), \(body.count) dots: a gap")
                    }
                }
            }
        }
    }

    @Test("The two bars of €, ₽ and ₸ are apart by more than a dot", arguments: ["€", "₽", "₸"])
    func bars(sign: String) throws {
        for body in Self.bodies {
            let drawing = try #require(CreatureSign.drawing(sign, count: body.count, scale: body.scale))
            let bars = try #require(CreatureSign.strokes(sign)).filter { stroke in
                stroke.count == 2 && stroke[0].y == stroke[1].y
            }.map { $0[0].y }
            // ₽'s upper bar is the end of its bowl.
            let upper = sign == "₽" ? try #require(CreatureSign.strokes(sign)?[1].last).y : try #require(bars.max())
            let lower = try #require(bars.min())
            #expect((upper - lower) * body.scale.y > drawing.size * 2.2, "\(sign), \(body.count) dots")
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
        #expect(CreatureSign.drawing("£", count: 90) == nil)
        #expect(CreatureSign.drawing("€", count: 5) == nil)
    }
}
