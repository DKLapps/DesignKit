//
//  HeroSceneGeometryTests.swift
//  DesignKit
//
//  Where HeroScene's orbit puts its symbols (vNext).
//

import Testing
import CoreGraphics
@testable import DesignComponents

@Suite("HeroScene orbit")
struct HeroSceneGeometryTests {
    private let size = CGSize(width: 400, height: 300)

    @Test func noSymbolsNoPlaces() {
        #expect(HeroSceneGeometry.orbit(count: 0, time: 0, size: size).isEmpty)
    }

    @Test func symbolsAreSpreadEvenlyRoundTheMiddle() {
        let places = HeroSceneGeometry.orbit(count: 4, time: 0, size: size)
        #expect(places.map(\.index) == [0, 1, 2, 3])
        let meanX = places.map(\.point.x).reduce(0, +) / 4
        let meanY = places.map(\.point.y).reduce(0, +) / 4
        #expect(abs(meanX - 200) < 0.001)
        #expect(abs(meanY - 150) < 0.001)
    }

    @Test func theFrontIsBiggerAndBrighterThanTheBack() {
        let places = HeroSceneGeometry.orbit(count: 4, time: 0, size: size)
        let front = places.max { $0.depth < $1.depth }!
        let back = places.min { $0.depth < $1.depth }!
        #expect(front.scale > back.scale)
        #expect(front.opacity > back.opacity)
        #expect(front.point.y > back.point.y)
    }

    @Test func timeTurnsTheRing() {
        let still = HeroSceneGeometry.orbit(count: 3, time: 0, size: size)
        let later = HeroSceneGeometry.orbit(count: 3, time: 2, size: size)
        #expect(still[0].point != later[0].point)
        let full = HeroSceneGeometry.orbit(count: 3, time: HeroSceneMetrics.orbitPeriod, size: size)
        #expect(abs(full[0].point.x - still[0].point.x) < 0.001)
    }
}
