//
//  ChipFlowFitTests.swift
//  DesignKit
//
//  8.27.0: how many chips `ChipFlow` shows in its rows, the rest as "+N".
//

import CoreGraphics
import Testing
@testable import DesignComponents

@Suite("Chip flow fit")
struct ChipFlowFitTests {
    @Test("Rows are FlowLayout's: a row ends when the next chip does not fit")
    func rows() {
        #expect(ChipFlowFit.rows([], width: 100, spacing: 8) == 0)
        #expect(ChipFlowFit.rows([40, 40], width: 100, spacing: 8) == 1)
        #expect(ChipFlowFit.rows([40, 40, 40], width: 100, spacing: 8) == 2)
        // Wider than the row: it gets the row to itself.
        #expect(ChipFlowFit.rows([40, 300, 40], width: 100, spacing: 8) == 3)
    }

    @Test("Everything that fits is shown, without +N")
    func allFit() {
        let shown = ChipFlowFit.shownCount(widths: [40, 40, 40, 40], moreWidth: 30,
                                           available: 100, maxRows: 2, spacing: 8)
        #expect(shown == 4)
    }

    @Test("What does not fit leaves room for +N on the last row")
    func overflow() {
        // One row of 100: 40 + 8 + 40 fits, but +N (30) needs its own room, so one chip and +N.
        let shown = ChipFlowFit.shownCount(widths: [40, 40, 40], moreWidth: 30,
                                           available: 100, maxRows: 1, spacing: 8)
        #expect(shown == 1)
        // Two rows: 40 40 | 40 +N.
        let two = ChipFlowFit.shownCount(widths: [40, 40, 40, 40, 40], moreWidth: 30,
                                         available: 100, maxRows: 2, spacing: 8)
        #expect(two == 3)
    }

    @Test("A row exactly full is not trusted to the half point")
    func exactRow() {
        // 46 + 8 + 46 = 100: FlowLayout would keep it on one row, but rounding of the measured
        // widths could wrap it, so the fit leaves half a point and shows +N instead.
        let shown = ChipFlowFit.shownCount(widths: [46, 46], moreWidth: 30,
                                           available: 100, maxRows: 1, spacing: 8)
        #expect(shown == 1)
    }

    @Test("No room even for one chip leaves +N alone")
    func onlyMore() {
        let shown = ChipFlowFit.shownCount(widths: [90, 90], moreWidth: 30,
                                           available: 100, maxRows: 1, spacing: 8)
        #expect(shown == 0)
    }
}
