//
//  UnlockCoinGeometryTests.swift
//  DesignKit
//
//  Where UnlockMedal's coin comes to rest (9.8.0) and its rays.
//

import Testing
import SwiftUI
@testable import DesignComponents

@Suite("UnlockMedal coin")
struct UnlockCoinGeometryTests {
    @Test func theRaysAreSoftPeaksRoundTheCircle() {
        let stops = UnlockRayField.stops(count: 10)
        #expect(stops.first?.location == 0)
        #expect(stops.last?.location == 1)
        #expect(zip(stops, stops.dropFirst()).allSatisfy { $0.location <= $1.location })
        #expect(stops.map(\.level).max() == 1)
    }

    @Test func aLetGoSettlesFaceUpOnTheNearestTurn() {
        #expect(UnlockCoinGeometry.restingYaw(after: 100) == 0)
        #expect(UnlockCoinGeometry.restingYaw(after: 200) == 360)
        #expect(UnlockCoinGeometry.restingYaw(after: -250) == -360)
    }
}
