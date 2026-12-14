//
//  CardStackLayoutTests.swift
//  DesignKit
//
//  Where CardStack puts its cards (vNext).
//

import Testing
import CoreGraphics
@testable import DesignComponents

@Suite("CardStack layout")
struct CardStackLayoutTests {
    @Test func collapsedCardsStepByThePeek() {
        let places = (0..<3).map { CardStackLayout.place(of: $0, count: 3, selected: nil, cardHeight: 200, peek: 50, pull: 0) }
        #expect(places.map(\.y) == [0, 50, 100])
        #expect(CardStackLayout.height(count: 3, selected: nil, cardHeight: 200, peek: 50) == 300)
    }

    @Test func pullSpreadsTheStack() {
        let last = CardStackLayout.place(of: 2, count: 3, selected: nil, cardHeight: 200, peek: 50, pull: 40)
        #expect(last.y == 140)
    }

    @Test func liftedCardGoesOnTopAndTheRestFoldUnderIt() {
        let lifted = CardStackLayout.place(of: 2, count: 3, selected: 2, cardHeight: 200, peek: 50, pull: 0)
        let first = CardStackLayout.place(of: 0, count: 3, selected: 2, cardHeight: 200, peek: 50, pull: 0)
        let second = CardStackLayout.place(of: 1, count: 3, selected: 2, cardHeight: 200, peek: 50, pull: 0)
        #expect(lifted.y == 0)
        #expect(lifted.z > first.z && lifted.z > second.z)
        #expect(first.y > 200 && second.y > first.y)
        #expect(second.scale == 1 && first.scale < 1)
    }

    @Test func rubberGivesLessTheFurtherItGoes() {
        let near = CardStackLayout.rubber(50)
        let far = CardStackLayout.rubber(500)
        #expect(near < 50 && far < 500)
        #expect(far - near < 450)
        #expect(CardStackLayout.rubber(0) == 0)
    }
}
