//
//  SplitMathTests.swift
//  DesignKit
//
//  SplitEditor's shares and UpcomingPayments' days (9.19.0).
//

import Testing
import Foundation
@testable import DesignComponents

@Suite("SplitMath")
struct SplitMathTests {
    @Test func equalSharesAddUpToTheTotalWithTheOddCentsFirst() {
        let shares = SplitMath.equalShares(total: 10, count: 3)
        #expect(shares == [3.34, 3.33, 3.33])
        #expect(abs(shares.reduce(0, +) - 10) < 0.0001)
    }

    @Test func wholeUnitsWhenThereAreNoCents() {
        #expect(SplitMath.equalShares(total: 12_401, count: 3, fractionDigits: 0) == [4_134, 4_134, 4_133])
        #expect(SplitMath.equalShares(total: 100, count: 0).isEmpty)
    }

    @Test func aPersonLeftOutPaysNothing() {
        let people = [
            SplitParticipant(id: "you", name: "You"),
            SplitParticipant(id: "alex", name: "Alex", isIncluded: false, amount: 50),
            SplitParticipant(id: "dana", name: "Dana"),
        ]
        let split = SplitMath.splitEqually(people, total: 100)
        #expect(split.map(\.amount) == [50, 0, 50])
        #expect(SplitMath.remainder(split, total: 100) == 0)
    }

    @Test func theRemainderSaysWhatIsLeftOrOver() {
        let short = [SplitParticipant(id: "a", name: "A", amount: 30), SplitParticipant(id: "b", name: "B", amount: 40)]
        #expect(SplitMath.remainder(short, total: 100) == 30)
        let over = [SplitParticipant(id: "a", name: "A", amount: 80), SplitParticipant(id: "b", name: "B", amount: 40)]
        #expect(SplitMath.remainder(over, total: 100) == -20)
    }
}

@Suite("UpcomingPayments")
struct UpcomingPaymentsGroupingTests {
    @Test func paymentsAreGroupedByDayEarliestFirst() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let day = 86_400.0
        let start = Date(timeIntervalSince1970: 1_798_000_000)
        let payments = [
            UpcomingPayment(id: "rent", title: "Rent", amount: 250_000, currency: "KZT", date: start + day * 2),
            UpcomingPayment(id: "music", title: "Music", amount: 990, currency: "KZT", date: start + 60),
            UpcomingPayment(id: "tv", title: "TV", amount: 4_990, currency: "KZT", date: start),
        ]
        let days = UpcomingPaymentsGrouping.days(payments, calendar: calendar)
        #expect(days.count == 2)
        #expect(days[0].payments.map(\.id) == ["tv", "music"])
        #expect(days[1].payments.map(\.id) == ["rent"])
    }
}
