//
//  SpendPaceTests.swift
//  DesignKit
//
//  The arithmetic of SpendPaceChart and the grouping of PaymentCard's number (9.17.0).
//

import Testing
import SwiftUI
@testable import DesignComponents

@Suite("SpendPace")
struct SpendPaceTests {
    @Test func anEvenPaceIsOnTrack() {
        // 31 days, 310 to spend, 10 a day for 10 days.
        let pace = SpendPace(spent: (1...10).map { Double($0) * 10 }, limit: 310, days: 31)
        #expect(pace.remaining == 210)
        #expect(pace.daysLeft == 21)
        #expect(pace.perDay == 10)
        #expect(pace.status == .onTrack)
    }

    @Test func spendingFasterThanTheEvenPaceIsTooFast() {
        let pace = SpendPace(spent: (1...10).map { Double($0) * 15 }, limit: 310, days: 31)
        #expect(pace.status == .tooFast)
        #expect(pace.perDay == 160.0 / 21)
    }

    @Test func passingTheLimitIsOverAndLeavesNothingADay() {
        let pace = SpendPace(spent: [100, 250, 400], limit: 300, days: 30)
        #expect(pace.status == .over)
        #expect(pace.remaining == -100)
        #expect(pace.perDay == 0)
    }

    @Test func theEvenPaceRunsFromTheLimitToZero() {
        let pace = SpendPace(spent: [], limit: 300, days: 30)
        #expect(pace.idealRemaining(afterDay: 0) == 300)
        #expect(pace.idealRemaining(afterDay: 15) == 150)
        #expect(pace.idealRemaining(afterDay: 30) == 0)
        #expect(pace.idealRemaining(afterDay: 40) == 0)
        #expect(pace.remainingByDay == [300])
        #expect(pace.status == .onTrack)
    }

    @Test func onTheLastDayWhatIsLeftIsForToday() {
        let pace = SpendPace(spent: Array(repeating: 100, count: 30), limit: 300, days: 30)
        #expect(pace.daysLeft == 0)
        #expect(pace.perDay == 200)
    }

    @Test func moreDaysThanThePeriodAreDropped() {
        let pace = SpendPace(spent: Array(repeating: 1, count: 40), limit: 100, days: 30)
        #expect(pace.daysElapsed == 30)
    }

    @Test func theChartGoesBelowZeroOnlyWhenOver() {
        let calm = SpendPace(spent: [50], limit: 300, days: 30)
        #expect(calm.valueRange == 0...300)
        let over = SpendPace(spent: [100, 400], limit: 300, days: 30)
        #expect(over.valueRange == -100...300)
        let size = CGSize(width: 300, height: 100)
        let points = SpendPaceGeometry.points(over, size: size)
        #expect(points.count == 3)
        #expect(points[0].x == 0)
        #expect(points[2].x == 20)
        // The limit at the top, below zero at the bottom, each inside the inset.
        #expect(points[0].y == SpendPaceMetrics.inset)
        #expect(points[2].y == size.height - SpendPaceMetrics.inset)
    }
}

@Suite("PaymentCard")
struct PaymentCardFormatTests {
    @Test func theNumberIsShownInGroupsOfFour() {
        #expect(PaymentCardFormat.grouped("4400430212344417") == "4400 4302 1234 4417")
        #expect(PaymentCardFormat.grouped("4400 4302-1234 4417") == "4400 4302 1234 4417")
        #expect(PaymentCardFormat.grouped("374245455400126") == "3742 4545 5400 126")
        #expect(PaymentCardFormat.grouped("—") == "—")
    }
}

@Suite("PaymentCard frost")
struct PaymentCardFrostTests {
    @Test func theFrostIsTheSameEachTimeAndLeavesTheMiddleClear() {
        let size = CGSize(width: 360, height: 227)
        let first = PaymentCardFrostGeometry.ferns(in: size)
        #expect(first.stems == PaymentCardFrostGeometry.ferns(in: size).stems)
        #expect(!first.stems.isEmpty && !first.twigs.isEmpty)
        // The middle of the card, where nothing is written, stays clear of stems.
        let middle = CGRect(x: 150, y: 95, width: 60, height: 36)
        var points: [CGPoint] = []
        first.stems.forEach { element in
            switch element {
            case .move(let point), .line(let point): points.append(point)
            default: break
            }
        }
        #expect(!points.contains { middle.contains($0) })
    }

    @Test func aCardWithNoSizeHasNoFrost() {
        #expect(PaymentCardFrostGeometry.ferns(in: .zero).stems.isEmpty)
    }
}
