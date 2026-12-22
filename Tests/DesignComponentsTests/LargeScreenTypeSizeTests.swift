import SwiftUI
import Testing
import DesignTokens

/// `.largeScreenTypeSize()`'s steps (9.4.0).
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

/// `DesignKitTheme.macTextScale` (9.14.0): a phone and an iPad keep a style's size.
@Suite("Text on a Mac")
struct MacTextScaleTests {
    @Test func onlyAMacReadsTheScale() {
        let before = DesignKitTheme.macTextScale
        defer { DesignKitTheme.macTextScale = before }
        DesignKitTheme.macTextScale = 1.25
        let expected: CGFloat = LargeScreenTypeSize.isOnMac ? 22.5 : 18
        #expect(AppTypography.scaled(18) == expected)
    }

    @Test func noStepsOnAMac() {
        #expect(LargeScreenTypeSize.macSteps == 0)
    }
}
