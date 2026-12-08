//
//  MetaLineWrapsTests.swift
//  DesignKit
//
//  8.24.0: facts that do not fit on one line go on as few lines as they fit, each whole
//  (Platina's trophy rows broke "Silver" and a date mid-word). The ways are tried in order.
//

import Testing
@testable import DesignComponents

@Suite("MetaLine wraps")
struct MetaLineWrapsTests {
    @Test("Fewer lines first, the earlier lines fuller")
    func threeFacts() {
        #expect(MetaLine.wraps(count: 3) == [
            [0..<3],
            [0..<2, 2..<3],
            [0..<1, 1..<3],
            [0..<1, 1..<2, 2..<3],
        ])
    }

    @Test("Every way, each once", arguments: 1...6)
    func everyWay(count: Int) {
        let wraps = MetaLine.wraps(count: count)
        #expect(wraps.count == 1 << (count - 1))
        #expect(Set(wraps.map { $0.map(\.count) }).count == wraps.count)
        for lines in wraps {
            // The lines cover the facts in order, none left out.
            #expect(lines.first?.lowerBound == 0)
            #expect(lines.last?.upperBound == count)
            #expect(zip(lines, lines.dropFirst()).allSatisfy { $0.upperBound == $1.lowerBound })
        }
        #expect(zip(wraps, wraps.dropFirst()).allSatisfy { $0.count <= $1.count })
    }

    @Test("Over six facts: one line, or one fact a line")
    func manyFacts() {
        #expect(MetaLine.wraps(count: 7) == [[0..<7], (0..<7).map { $0..<($0 + 1) }])
    }

    @Test("No facts, no lines")
    func none() {
        #expect(MetaLine.wraps(count: 0).isEmpty)
    }
}
