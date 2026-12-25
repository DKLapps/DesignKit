//
//  WalletCardTests.swift
//  DesignKit
//
//  A WalletCard's text reads on every colour a logo can give it (9.25.0).
//

import SwiftUI
import UIKit
import Testing
import DesignTokens
@testable import DesignComponents

@Suite("WalletCard")
struct WalletCardTests {
    @Test("The text is 4.5:1 on any of the palette's colours, a light one under black")
    func inkReadsOnTheCard() {
        let tints = AppColors.Data.palette + [.yellow, .mint, .cyan, .white, .black, .red, .green, .orange]
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            for (index, tint) in tints.enumerated() {
                let palette = WalletCardPalette(tint)
                let ratio = AppColors.contrastRatio(palette.ink, palette.fill, in: traits)
                #expect(ratio >= 4.5, "tint \(index): \(ratio)")
            }
        }
    }

    @Test("A yellow keeps its colour under black text, a red is under white")
    func lightTintsStay() {
        #expect(WalletCardPalette(.yellow).ink == AppColors.Text.primaryOnLight)
        #expect(WalletCardPalette(.red).ink == AppColors.Text.primaryOnDark)
    }
}
