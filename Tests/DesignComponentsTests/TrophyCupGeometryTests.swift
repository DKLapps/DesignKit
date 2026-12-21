//
//  TrophyCupGeometryTests.swift
//  DesignKit
//
//  The shape of TrophyCup and how its features turn (9.8.0).
//

import Testing
import CoreGraphics
@testable import DesignComponents

@Suite("TrophyCup geometry")
struct TrophyCupGeometryTests {
    @Test func theBowlIsWiderThanTheStemAndThePlinthIsWiderThanTheFoot() {
        let rim = TrophyCupGeometry.radius(at: 0.1)
        let stem = TrophyCupGeometry.radius(at: 0.6)
        let foot = TrophyCupGeometry.radius(at: 0.72)
        let plinth = TrophyCupGeometry.radius(at: 0.9)
        #expect(rim > stem * 4)
        #expect(foot > stem)
        #expect(plinth > foot)
    }

    @Test func nothingIsDrawnAboveTheRimOrBelowThePlinth() {
        #expect(TrophyCupGeometry.radius(at: 0.0) == 0)
        #expect(TrophyCupGeometry.radius(at: 0.99) == 0)
    }

    @Test func theBowlNarrowsDownwards() {
        var last = TrophyCupGeometry.radius(at: 0.17)
        for y in stride(from: 0.2, through: 0.49, by: 0.03) {
            let r = TrophyCupGeometry.radius(at: y)
            #expect(r <= last)
            last = r
        }
    }

    @Test func aPointFacingYouIsInFrontAndOneTurnedAwayIsBehind() {
        let front = TrophyCupGeometry.project(radius: 0.3, y: 0.3, angle: 0)
        #expect(abs(front.x) < 0.0001 && front.depth == 1)
        let side = TrophyCupGeometry.project(radius: 0.3, y: 0.3, angle: 90)
        #expect(abs(side.x - 0.3) < 0.0001 && abs(side.depth) < 0.0001)
        let back = TrophyCupGeometry.project(radius: 0.3, y: 0.3, angle: 180)
        #expect(back.depth < 0 && back.y < front.y)
    }

    @Test func handlesStandOutAtTheSidesWhenFacingYou() {
        let right = TrophyCupGeometry.handle(angle: 90)
        let left = TrophyCupGeometry.handle(angle: -90)
        #expect(right.points.map(\.x).max()! > 0.4)
        #expect(left.points.map(\.x).min()! < -0.4)
        #expect(abs(right.depth) < 0.0001)
    }

    @Test func itSettlesOnTheNearestWholeTurn() {
        #expect(TrophyCupGeometry.restingYaw(after: 100) == 0)
        #expect(TrophyCupGeometry.restingYaw(after: 250) == 360)
        #expect(TrophyCupGeometry.restingYaw(after: -200) == -360)
    }
}
