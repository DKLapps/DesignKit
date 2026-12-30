//
//  OverlayLineGeometryTests.swift
//  DesignKit
//
//  Where OverlayLineChart puts its lines, labels and marks, and what a finger reads (9.34.0).
//

import Testing
import CoreGraphics
@testable import DesignComponents

@Suite("OverlayLineChart geometry")
struct OverlayLineGeometryTests {
    private typealias Point = OverlayLineChart.Point
    private typealias Label = OverlayLineChart.AxisLabel

    private func data(_ values: [Double], projected: Double? = nil) -> OverlayLineData {
        OverlayLineData(points: values.enumerated().map { Point(x: Double($0.offset + 1), y: $0.element) }, comparison: [],
                        projectedEnd: projected.map { Point(x: 31, y: $0) }, marks: [], length: 1...31)
    }

    // MARK: Values

    @Test func theHeightAlwaysHoldsZero() {
        #expect(data([40, 90]).valueRange == 0...90)
        #expect(data([40, 90], projected: 300).valueRange == 0...300)
        #expect(data([50, -20, 10]).valueRange == -20...50)
        #expect(data([-50, -20]).valueRange == -50...0)
        // Nothing yet: a height all the same, so nothing divides by zero.
        #expect(data([]).valueRange == 0...1)
        #expect(data([0, 0]).valueRange == 0...1)
    }

    @Test func valuesStandBetweenTheInsets() {
        let scale = OverlayLineScale(size: CGSize(width: 300, height: 116), length: 1...31, values: -100...100)
        let inset = OverlayLineChartMetrics.inset
        #expect(scale.y(100) == inset)
        #expect(scale.y(-100) == 116 - inset)
        #expect(scale.zero == 58)
        #expect(scale.x(1) == 0)
        #expect(scale.x(16) == 150)
        #expect(scale.x(31) == 300)
    }

    // MARK: Reading

    @Test func fingerReadsTheNearestWholePosition() {
        func read(_ x: CGFloat, reach: ClosedRange<Double> = 1...31) -> Double {
            OverlayLineGeometry.position(atX: x, width: 300, length: 1...31, reach: reach)
        }
        #expect(read(-40) == 1)
        #expect(read(14) == 2)
        #expect(read(16) == 3)
        #expect(read(900) == 31)
        // No line after the 12th: the finger stops there.
        #expect(read(290, reach: 1...12) == 12)
        #expect(read(290, reach: 1...12.6) == 12)
    }

    @Test func voiceOverMovesByOneAndStopsAtTheEnds() {
        #expect(OverlayLineGeometry.next(after: 12, reach: 1...31) == 13)
        #expect(OverlayLineGeometry.next(after: 31, reach: 1...31) == 31)
        #expect(OverlayLineGeometry.next(after: 12.5, reach: 1...31) == 13)
        #expect(OverlayLineGeometry.previous(before: 12, reach: 1...31) == 11)
        #expect(OverlayLineGeometry.previous(before: 12.5, reach: 1...31) == 12)
        #expect(OverlayLineGeometry.previous(before: 1, reach: 1...31) == 1)
    }

    @Test func reachCoversEveryLineInsideTheLength() {
        #expect(OverlayLineGeometry.reach(of: [Point(x: 1, y: 0), Point(x: 40, y: 0)], length: 1...31) == 1...31)
        #expect(OverlayLineGeometry.reach(of: [], length: 1...31) == nil)
    }

    @Test func aStepReadsAsTheValueAfterIt() {
        let line = [Point(x: 1, y: 100), Point(x: 5, y: 80), Point(x: 5, y: 30), Point(x: 9, y: 10)]
        #expect(OverlayLineGeometry.value(at: 3, on: line) == 90)
        #expect(OverlayLineGeometry.value(at: 5, on: line) == 30)
        #expect(OverlayLineGeometry.value(at: 7, on: line) == 20)
        #expect(OverlayLineGeometry.value(at: 9, on: line) == 10)
        #expect(OverlayLineGeometry.value(at: 10, on: line) == nil)
        #expect(OverlayLineGeometry.value(at: 1, on: []) == nil)
    }

    @Test func theThinLineMarksTheLastPointOnlyWhenItIsNow() {
        let last = Point(x: 12, y: 0)
        #expect(OverlayLineGeometry.isNow(last, axis: []))
        #expect(OverlayLineGeometry.isNow(last, axis: [Label(x: 12, text: "today", isCurrent: true)]))
        #expect(!OverlayLineGeometry.isNow(last, axis: [Label(x: 1, text: "today", isCurrent: true)]))
    }

    // MARK: Fill

    @Test func theFillFadesToZeroFromBothSides() {
        typealias Stop = OverlayLineGeometry.FillStop
        #expect(OverlayLineGeometry.fillStops(for: [20, 80], zero: 50, height: 100)
            == [Stop(location: 0.2, isFull: true), Stop(location: 0.5, isFull: false), Stop(location: 0.8, isFull: true)])
        #expect(OverlayLineGeometry.fillStops(for: [20, 100], zero: 100, height: 100)
            == [Stop(location: 0.2, isFull: true), Stop(location: 1, isFull: false)])
    }

    // MARK: Axis

    private func axis(_ labels: [Label], widths: CGFloat = 20, keepsEnds: Bool = false) -> [OverlayLineGeometry.AxisPlace] {
        OverlayLineGeometry.axisLabels(labels, widths: labels.map { $0.isCurrent ? 40 : widths }, length: 1...31,
                                       width: 300, gap: 8, keepsEnds: keepsEnds)
    }

    @Test func labelsAtTheEndsStayInside() {
        let places = axis([Label(x: 1, text: "1"), Label(x: 16, text: "16"), Label(x: 31, text: "31")])
        #expect(places.map(\.index) == [0, 1, 2])
        #expect(places.map(\.anchor) == [0, 0.5, 1])
        #expect(places.map(\.x) == [0, 150, 300])
    }

    @Test func aLabelRunningIntoTodayGivesWay() {
        let labels = [Label(x: 1, text: "1"), Label(x: 8, text: "8"), Label(x: 23, text: "today", isCurrent: true),
                      Label(x: 24, text: "24"), Label(x: 31, text: "31")]
        #expect(axis(labels).map(\.index) == [0, 1, 2, 4])
        // Today at the end takes the last label's place.
        let end = [Label(x: 1, text: "1"), Label(x: 30, text: "today", isCurrent: true), Label(x: 31, text: "31")]
        #expect(axis(end).map(\.index) == [0, 1])
    }

    @Test func largeTextKeepsTheEndsAndToday() {
        let labels = [Label(x: 1, text: "1"), Label(x: 8, text: "8"), Label(x: 14, text: "today", isCurrent: true),
                      Label(x: 24, text: "24"), Label(x: 31, text: "31")]
        #expect(axis(labels, keepsEnds: true).map(\.index) == [0, 2, 4])
    }

    // MARK: Marks

    private let plot = CGSize(width: 300, height: 160)
    private let text = CGSize(width: 40, height: 16)

    private func rects(_ anchors: [CGPoint], line: [CGPoint], ends: [CGPoint] = []) -> [CGRect] {
        OverlayLineGeometry.markRects(anchors.map { (anchor: $0, size: text) }, line: line, comparison: [], ends: ends, in: plot)
    }

    @Test func aMarkStandsRightOfItsStep() {
        let line = [CGPoint(x: 0, y: 20), CGPoint(x: 100, y: 30), CGPoint(x: 100, y: 90), CGPoint(x: 300, y: 120)]
        let rect = rects([CGPoint(x: 100, y: 60)], line: line)[0]
        #expect(rect.minX == 100 + OverlayLineChartMetrics.markGap)
        #expect(rect.midY == 60)
        #expect(!OverlayLineGeometry.crosses(line, rect))
    }

    @Test func aMarkWithNoRoomOnTheRightStandsLeft() {
        let line = [CGPoint(x: 0, y: 20), CGPoint(x: 280, y: 30), CGPoint(x: 280, y: 110), CGPoint(x: 300, y: 112)]
        let rect = rects([CGPoint(x: 280, y: 70)], line: line, ends: [CGPoint(x: 300, y: 112)])[0]
        #expect(rect.maxX == 280 - OverlayLineChartMetrics.markGap)
        #expect(CGRect(origin: .zero, size: plot).contains(rect))
    }

    @Test func aMarkKeepsClearOfTheLinesEndAndOfOtherMarks() {
        let end = CGPoint(x: 260, y: 70)
        let line = [CGPoint(x: 0, y: 20), CGPoint(x: 220, y: 30), CGPoint(x: 220, y: 70), end]
        let first = rects([CGPoint(x: 220, y: 60)], line: line, ends: [end])[0]
        #expect(!first.contains(end))
        let two = rects([CGPoint(x: 100, y: 60), CGPoint(x: 110, y: 62)], line: [])
        #expect(!two[0].intersects(two[1]))
    }

    @Test func aMarkAtTheEdgeStaysInsideThePlot() {
        for anchor in [CGPoint(x: 0, y: 0), CGPoint(x: 300, y: 160), CGPoint(x: 150, y: 158)] {
            #expect(CGRect(origin: .zero, size: plot).contains(rects([anchor], line: [])[0]))
        }
    }

    @Test func aLineCrossesOnlyWhatItRunsThrough() {
        let rect = CGRect(x: 50, y: 50, width: 20, height: 20)
        #expect(OverlayLineGeometry.crosses([CGPoint(x: 0, y: 0), CGPoint(x: 100, y: 100)], rect))
        #expect(OverlayLineGeometry.crosses([CGPoint(x: 60, y: 0), CGPoint(x: 60, y: 100)], rect))
        #expect(!OverlayLineGeometry.crosses([CGPoint(x: 0, y: 0), CGPoint(x: 100, y: 20)], rect))
        #expect(!OverlayLineGeometry.crosses([CGPoint(x: 50, y: 0), CGPoint(x: 50, y: 100)], rect))
    }
}
