//
//  ElevationProfileGeometryTests.swift
//  DesignKit
//
//  ElevationProfile's grades, stretches and plot points (9.7.0).
//

import Testing
import CoreGraphics
@testable import DesignComponents

@Suite("ElevationProfile geometry")
struct ElevationProfileGeometryTests {
    private func route(_ heights: [Double], step: Double = 100) -> [ElevationProfile.Sample] {
        heights.enumerated().map { ElevationProfile.Sample(distance: Double($0.offset) * step, elevation: $0.element) }
    }

    @Test func gradesByAbsoluteSlope() {
        #expect(ElevationProfile.Grade(slope: 0.05) == .gentle)
        #expect(ElevationProfile.Grade(slope: -0.1) == .steep)
        #expect(ElevationProfile.Grade(slope: 0.2) == .verySteep)
        #expect(ElevationProfile.Grade(slope: -0.15) == .verySteep)
    }

    @Test func neighbouringStretchesOfOneGradeJoin() {
        // 100 m steps: +2 m, +3 m (gentle), +10 m (steep), +20 m (very steep), -1 m (gentle).
        let stretches = ElevationProfileGeometry.stretches(route([0, 2, 5, 15, 35, 34]))
        #expect(stretches == [
            .init(range: 0...2, grade: .gentle),
            .init(range: 2...3, grade: .steep),
            .init(range: 3...4, grade: .verySteep),
            .init(range: 4...5, grade: .gentle),
        ])
    }

    @Test func climbCountsUpAndDownApart() {
        let climb = ElevationProfileGeometry.climb(route([100, 150, 120, 180]))
        #expect(climb.up == 110)
        #expect(climb.down == 30)
    }

    @Test func pointsSpanTheWidthAndPutTheHighestOnTop() {
        let samples = route([100, 300, 200])
        let bounds = ElevationProfileGeometry.bounds(of: samples)
        let points = ElevationProfileGeometry.points(samples, bounds: bounds, size: CGSize(width: 200, height: 100))
        #expect(points.map(\.x) == [0, 100, 200])
        #expect(points[1].y < points[2].y)
        #expect(points[2].y < points[0].y)
        #expect(abs(points[1].y - 10) < 0.001)
    }

    @Test func aFlatRouteSitsInTheMiddle() {
        let samples = route([500, 500])
        let bounds = ElevationProfileGeometry.bounds(of: samples)
        let points = ElevationProfileGeometry.points(samples, bounds: bounds, size: CGSize(width: 100, height: 100))
        #expect(points[0].y > 10 && points[0].y < 95)
    }

    @Test func nearestPicksTheClosestX() {
        let points = [CGPoint(x: 0, y: 0), CGPoint(x: 50, y: 0), CGPoint(x: 100, y: 0)]
        #expect(ElevationProfileGeometry.nearest(toX: 70, in: points) == 1)
        #expect(ElevationProfileGeometry.nearest(toX: 90, in: points) == 2)
    }
}
