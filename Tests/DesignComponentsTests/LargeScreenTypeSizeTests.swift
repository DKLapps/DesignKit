import SwiftUI
import Testing
import DesignTokens

/// `.largeScreenTypeSize()`'s steps (vNext).
@Suite("Larger type on a large screen")
struct LargeScreenTypeSizeTests {
    @Test func movesUpBySteps() {
        #expect(LargeScreenTypeSize.size(.large, steps: 1) == .xLarge)
        #expect(LargeScreenTypeSize.size(.large, steps: 2) == .xxLarge)
    }

    @Test func noStepsKeepsTheSize() {
        #expect(LargeScreenTypeSize.size(.large, steps: 0) == .large)
        #expect(LargeScreenTypeSize.size(.small, steps: -1) == .small)
    }

    @Test func stopsAtTheLargestSize() {
        #expect(LargeScreenTypeSize.size(.accessibility4, steps: 2) == .accessibility5)
        #expect(LargeScreenTypeSize.size(.accessibility5, steps: 1) == .accessibility5)
    }
}
