//
//  ElapsedTimeScheduleTests.swift
//  DesignKit
//
//  `RelativeTime`'s `.elapsed` and `.clock` redraw when the elapsed time's text changes (8.23.0):
//  every second for the first minute, then every minute, each moment a hair after the change.
//

import Foundation
import SwiftUI
import Testing
@testable import DesignComponents
@testable import DesignSupport

@Suite("Elapsed time schedule")
struct ElapsedTimeScheduleTests {
    /// A start with a fraction that does not add up exactly in a `Date`.
    private let start = Date(timeIntervalSinceReferenceDate: 815_000_000.37)

    private func entries(from elapsed: TimeInterval, count: Int) -> [Date] {
        Array(ElapsedTimeSchedule(start: start)
            .entries(from: start.addingTimeInterval(elapsed), mode: .normal)
            .prefix(count))
    }

    /// The entries as whole seconds from the start, as the text counts them.
    private func seconds(from elapsed: TimeInterval, count: Int) -> [TimeInterval] {
        entries(from: elapsed, count: count).map { $0.timeIntervalSince(start).rounded(.down) }
    }

    @Test("Every second for the first minute, then every minute")
    func secondsThenMinutes() {
        #expect(seconds(from: 0.5, count: 3) == [0, 1, 2])
        #expect(seconds(from: 58.4, count: 4) == [58, 59, 60, 120])
        #expect(seconds(from: 3_725, count: 2) == [3_720, 3_780])
    }

    @Test("The first moment is the last change, so the text is current at once")
    func startsAtTheLastChange() {
        let now = start.addingTimeInterval(12 * 60 + 20)
        let first = entries(from: 12 * 60 + 20, count: 1)[0]
        #expect(first <= now)
        #expect(Formatting.elapsedTime(first.timeIntervalSince(start)) == Formatting.elapsedTime(12 * 60 + 20))
    }

    @Test("Each moment falls after its change: the text never reads the second before")
    func neverRoundsDown() {
        for date in entries(from: 0.5, count: 70) {
            let elapsed = date.timeIntervalSince(start)
            #expect(elapsed - elapsed.rounded(.down) > 0)
        }
    }

    @Test("Before the start: now, then the start and each second after it")
    func beforeTheStart() {
        let dates = entries(from: -5, count: 3)
        #expect(dates[0] == start.addingTimeInterval(-5))
        #expect(dates[1].timeIntervalSince(start).rounded(.down) == 0)
        #expect(dates[2].timeIntervalSince(start).rounded(.down) == 1)
    }
}
