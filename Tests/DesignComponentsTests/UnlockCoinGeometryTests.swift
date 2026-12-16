//
//  UnlockCoinGeometryTests.swift
//  DesignKit
//
//  How UnlockMedal's coin looks at a turn (9.8.0).
//

import Testing
import CoreGraphics
@testable import DesignComponents

@Suite("UnlockMedal coin")
struct UnlockCoinGeometryTests {
    @Test func straightOnShowsTheWholeFaceAndNoEdge() {
        let look = UnlockCoinGeometry.look(yaw: 0, pitch: 0)
        #expect(look.scaleX == 1 && look.scaleY == 1)
        #expect(abs(look.edgeX) < 0.0001 && abs(look.edgeY) < 0.0001)
        #expect(!look.showsBack)
    }

    @Test func edgeOnKeepsASliverAndShowsTheEdge() {
        let look = UnlockCoinGeometry.look(yaw: 90, pitch: 0)
        #expect(look.scaleX == UnlockMedalMetrics.minimumScale)
        #expect(abs(look.edgeX - 1) < 0.0001)
    }

    @Test func halfATurnShowsTheBack() {
        #expect(UnlockCoinGeometry.look(yaw: 180, pitch: 0).showsBack)
        #expect(UnlockCoinGeometry.look(yaw: 0, pitch: 180).showsBack)
        #expect(!UnlockCoinGeometry.look(yaw: 180, pitch: 180).showsBack)
        #expect(!UnlockCoinGeometry.look(yaw: 360, pitch: 0).showsBack)
    }

    @Test func theLightSlidesAsItTurns() {
        let rest = UnlockCoinGeometry.look(yaw: 0, pitch: 0).sheen
        #expect(UnlockCoinGeometry.look(yaw: 30, pitch: 0).sheen > rest)
        #expect(UnlockCoinGeometry.look(yaw: -30, pitch: 0).sheen < rest)
    }

    @Test func aLetGoSettlesFaceUpOnTheNearestTurn() {
        #expect(UnlockCoinGeometry.restingYaw(after: 100) == 0)
        #expect(UnlockCoinGeometry.restingYaw(after: 200) == 360)
        #expect(UnlockCoinGeometry.restingYaw(after: -250) == -360)
    }
}
