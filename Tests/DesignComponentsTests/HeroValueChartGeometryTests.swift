//
//  HeroValueChartGeometryTests.swift
//  DesignKit
//
//  Where HeroValueChart puts its line and the point under the finger (9.5.0).
//

import Testing
import CoreGraphics
@testable import DesignComponents

@Suite("HeroValueChart geometry")
struct HeroValueChartGeometryTests {
    @Test func samplesSpanZeroToOne() {
        let samples = HeroValueChartGeometry.samples(of: [10, 30, 20], count: 5)
        #expect(samples.count == 5)
        #expect(samples.first == 0)
        #expect(samples[2] == 1)
        #expect(samples.last == 0.5)
    }

    @Test func flatValuesSitInTheMiddle() {
        #expect(HeroValueChartGeometry.samples(of: [7, 7, 7], count: 4) == [0.5, 0.5, 0.5, 0.5])
    }

    @Test func fingerPicksTheNearestPoint() {
        #expect(HeroValueChartGeometry.index(atX: -20, count: 5, width: 400) == 0)
        #expect(HeroValueChartGeometry.index(atX: 140, count: 5, width: 400) == 1)
        #expect(HeroValueChartGeometry.index(atX: 160, count: 5, width: 400) == 2)
        #expect(HeroValueChartGeometry.index(atX: 900, count: 5, width: 400) == 4)
    }

    @Test func dotSitsOnTheDrawnLine() {
        let samples = HeroValueChartGeometry.samples(of: [0, 100], count: 96)
        let size = CGSize(width: 300, height: 200)
        let top = HeroValueChartGeometry.y(normalized: 1, height: 200)
        let bottom = HeroValueChartGeometry.y(normalized: 0, height: 200)
        #expect(HeroValueChartGeometry.y(atX: 300, samples: samples, size: size) == top)
        #expect(HeroValueChartGeometry.y(atX: 0, samples: samples, size: size) == bottom)
        #expect(top < bottom)
    }

    @Test func vectorsOfOneLengthInterpolate() {
        var delta = HeroValueVector(values: [1, 3]) - HeroValueVector(values: [0, 1])
        delta.scale(by: 0.5)
        #expect((HeroValueVector(values: [0, 1]) + delta).values == [0.5, 2])
    }
}
