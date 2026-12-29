//
//  StoryClockTests.swift
//  DesignKit
//
//  A story's time and touches (9.30.0): a hold stops the slide and never steps it, a tap steps, and
//  the time goes on from where it stood.
//

import Testing
import CoreGraphics
import Foundation
import SwiftUI
@testable import DesignComponents

@Suite("Story clock")
struct StoryClockTests {
    private let start = Date(timeIntervalSinceReferenceDate: 1_000)
    private func at(_ seconds: TimeInterval) -> Date { start.addingTimeInterval(seconds) }

    @Test func runsWithTheTime() {
        let clock = StoryClock(runningSince: start)
        #expect(clock.isRunning)
        #expect(clock.elapsed(at: at(2)) == 2)
    }

    @Test func standsWhileHeldAndGoesOnFromTheSamePlace() {
        var clock = StoryClock(runningSince: start)
        clock.pause(at: at(2))
        #expect(!clock.isRunning)
        #expect(clock.elapsed(at: at(2)) == 2)
        #expect(clock.elapsed(at: at(60)) == 2)
        clock.resume(at: at(60))
        #expect(clock.elapsed(at: at(60)) == 2)
        #expect(clock.elapsed(at: at(61.5)) == 3.5)
    }

    @Test func severalHoldsAddUp() {
        var clock = StoryClock(runningSince: start)
        clock.pause(at: at(1))
        clock.resume(at: at(10))
        clock.pause(at: at(11))
        clock.resume(at: at(30))
        #expect(clock.elapsed(at: at(32)) == 4)
    }

    @Test func aSecondPauseOrResumeChangesNothing() {
        var clock = StoryClock(runningSince: start)
        clock.resume(at: at(3))
        #expect(clock.elapsed(at: at(4)) == 4)
        clock.pause(at: at(4))
        clock.pause(at: at(9))
        #expect(clock.elapsed(at: at(9)) == 4)
    }

    @Test func aSlidesMotionIsDrawnOnlyWhileItRuns() {
        let running = StorySchedule(clock: StoryClock(ranBefore: 0.5, runningSince: start), end: 1)
        let dates = running.entries(from: start, mode: .normal)
        #expect(dates.count > 25)
        #expect(dates.last == at(0.5))
        let held = StorySchedule(clock: StoryClock(ranBefore: 0.5), end: 1)
        #expect(held.entries(from: start, mode: .normal) == [start])
        let over = StorySchedule(clock: StoryClock(ranBefore: 2, runningSince: start), end: 1)
        #expect(over.entries(from: start, mode: .normal) == [start])
    }

    @Test func theCountStandsWhileHeld() {
        var clock = StoryClock(runningSince: start)
        clock.pause(at: at(0.8))
        let first = StoryNumber.count(to: 191, at: clock.elapsed(at: at(1)))
        let later = StoryNumber.count(to: 191, at: clock.elapsed(at: at(20)))
        #expect(first == later)
        #expect(first > 0 && first < 191)
        #expect(StoryNumber.count(to: 191, at: 5) == 191)
    }
}

@Suite("Story touch")
struct StoryTouchTests {
    private func outcome(
        _ seconds: TimeInterval, x: CGFloat = 300, moved: CGSize = .zero, isRightToLeft: Bool = false
    ) -> StoryTouch {
        .outcome(seconds: seconds, startX: x, translation: moved, width: 390, isRightToLeft: isRightToLeft)
    }

    @Test func aTapSteps() {
        #expect(outcome(0.08) == .step(1))
        #expect(outcome(0.08, x: 40) == .step(-1))
        #expect(outcome(0.08, x: 40, isRightToLeft: true) == .step(1))
        #expect(outcome(0.08, x: 380, isRightToLeft: true) == .step(-1))
    }

    @Test func aHoldNeverSteps() {
        for seconds in [0.25, 0.4, 3, 60] {
            #expect(outcome(seconds) == .resume)
            #expect(outcome(seconds, x: 40) == .resume)
            // A finger drifts while it holds.
            #expect(outcome(seconds, moved: CGSize(width: 18, height: 30)) == .resume)
        }
    }

    @Test func aTouchThatSlidIsNotATap() {
        #expect(outcome(0.1, moved: CGSize(width: 60, height: 4)) == .resume)
        #expect(outcome(0.1, moved: CGSize(width: 2, height: -40)) == .resume)
    }

    @Test func aSwipeDownCloses() {
        #expect(outcome(0.2, moved: CGSize(width: 10, height: 160)) == .close)
        #expect(outcome(2, moved: CGSize(width: 10, height: 160)) == .close)
        #expect(outcome(0.2, moved: CGSize(width: 200, height: 160)) == .resume)
    }
}

@Suite("Story stage")
struct StoryStageLayoutTests {
    private func layout(_ width: CGFloat, _ height: CGFloat, top: CGFloat = 133, bottom: CGFloat = 118, large: Bool = false) -> StoryStageLayout {
        StoryStageLayout(size: CGSize(width: width, height: height),
                         insets: EdgeInsets(top: top, leading: 0, bottom: bottom, trailing: 0), isLargeText: large)
    }

    @Test func theFloorKeepsItsShareOfTheRoom() {
        let large = layout(440, 956), small = layout(375, 667, top: 91, bottom: 84)
        #expect(abs((large.floor - 133) / (956 - 133 - 118) - StoryStageMetrics.floor) < 0.001)
        #expect(abs((small.floor - 91) / (667 - 91 - 84) - StoryStageMetrics.floor) < 0.001)
        #expect(small.scale < large.scale)
        #expect(large.scale > 0.95 && large.scale < 1.05)
    }

    @Test func theLargestTextGetsALongerCaption() {
        #expect(layout(440, 956, large: true).floor < layout(440, 956).floor)
    }

    @Test func aWideScreenKeepsAColumn() {
        #expect(layout(1032, 1376).contentWidth == StoryStageMetrics.widest)
        #expect(layout(1032, 1376).scale <= StoryStageMetrics.scales.upperBound)
    }

    @Test func aLongNumberShrinksToTheWidth() {
        let short = StoryStageType.fitted(196, text: "191", unit: nil, width: 392)
        let hours = StoryStageType.fitted(196, text: "1,224", unit: "h", width: 392)
        #expect(short == 196)
        #expect(hours < 160)
        #expect(StoryStageType.fitted(196, text: "", unit: nil, width: 392) == 196)
    }
}
