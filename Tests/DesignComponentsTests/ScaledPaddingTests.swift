//
//  ScaledPaddingTests.swift
//  DesignKit
//
//  8.26.0: rows and cards pad their top and bottom more at a large text size, never less than at
//  the default size and never more than half as much again.
//

import CoreGraphics
import Testing
import DesignTokens

@Suite("Padding that grows with the text size")
struct ScaledPaddingTests {
    @Test("At the default text size a padding is its own length")
    func defaultSize() {
        #expect(AppSpacing.scaledPadding(AppSpacing.md, scaled: AppSpacing.md) == AppSpacing.md)
    }

    @Test("A larger text grows it in step")
    func grows() {
        #expect(AppSpacing.scaledPadding(12, scaled: 14) == 14)
    }

    @Test("A smaller text keeps the default room")
    func neverShrinks() {
        #expect(AppSpacing.scaledPadding(12, scaled: 9) == 12)
    }

    @Test("The accessibility sizes stop at half as much again")
    func capped() {
        #expect(AppSpacing.scaledPadding(12, scaled: 37) == 18)
        // Typed first: given a call on one side and a product on the other, `#expect` printed
        // 24.0 == 24.0 and failed (docs/gotchas.md, "Code Hygiene").
        let padding: CGFloat = AppSpacing.scaledPadding(AppSpacing.lg, scaled: 50)
        let limit: CGFloat = AppSpacing.lg * AppSpacing.scaledPaddingLimit
        #expect(padding == limit)
    }
}
