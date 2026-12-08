//
//  StatsStripLayoutTests.swift
//  DesignKit
//
//  8.24.0: a StatsStrip keeps its numbers at one size. They stand side by side when each fits its
//  column, in two columns when one does not (Platina's "53 h 50 min" shrank beside "15%").
//

import CoreGraphics
import Testing
@testable import DesignComponents

@Suite("StatsStrip layout")
struct StatsStripLayoutTests {
    private let spacing: CGFloat = 8

    @Test("Numbers that fit their columns stand in a row")
    func fitsInARow() {
        // 4 columns of (329 - 24) / 4 = 76.25 pt.
        let arrangement = StatsStripLayout.arrangement(
            valueWidths: [40, 76, 30, 22], width: 329, spacing: spacing, isStacked: false
        )
        #expect(arrangement == .row)
    }

    @Test("One number wider than its column puts the counters in two columns")
    func oneTooWide() {
        let arrangement = StatsStripLayout.arrangement(
            valueWidths: [40, 110, 30, 22], width: 329, spacing: spacing, isStacked: false
        )
        #expect(arrangement == .twoColumns)
    }

    @Test("A number measured at its column's width still fits")
    func roundingAtTheEdge() {
        // 3 columns of (329 - 16) / 3 = 104.33 pt.
        let arrangement = StatsStripLayout.arrangement(
            valueWidths: [104.5, 60, 20], width: 329, spacing: spacing, isStacked: false
        )
        #expect(arrangement == .row)
    }

    @Test("Accessibility text sizes take two columns", arguments: [3, 4, 5])
    func stacked(count: Int) {
        let arrangement = StatsStripLayout.arrangement(
            valueWidths: Array(repeating: 10, count: count), width: 329, spacing: spacing, isStacked: true
        )
        #expect(arrangement == .twoColumns)
    }

    @Test("One or two counters keep their row", arguments: [1, 2])
    func fewCounters(count: Int) {
        let arrangement = StatsStripLayout.arrangement(
            valueWidths: Array(repeating: 300, count: count), width: 329, spacing: spacing, isStacked: true
        )
        #expect(arrangement == .row)
    }
}
