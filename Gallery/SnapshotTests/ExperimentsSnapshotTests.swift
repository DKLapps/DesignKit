//
//  ExperimentsSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  The Gallery's experiments, not components: Ten as a drop of glass, an aquarium, a slime
//  and a flame (Gallery/Experiments). The
//  pictures are what the compiled shader draws, so a source that no longer compiles or a body
//  that lost its light shows here.
//

import SwiftUI
import Testing
import DesignTokens
@testable import DesignKitGallery

extension ComponentSnapshots {
    @MainActor
    struct Experiments {
        /// Every body's shader compiles from its source, and says why when it does not.
        @Test(arguments: DropSkin.allCases) func glassTenCompiles(skin: DropSkin) {
            do {
                _ = try DropRenderer.shared.get().body(of: skin)
            } catch {
                Issue.record("The shader of \(skin.title) did not compile: \(error)")
            }
        }

        @Test func aquariumMoods() async { await assertMoods(.tank) }
        @Test func slimeMoods() async { await assertMoods(.slime) }
        @Test func sparkMoods() async { await assertMoods(.spark) }

        /// The skins' own moments: a finger on it, the coin's sign, the coins on the sand; the
        /// avatars of 64, 48 and 24 pt.
        @Test func skinsTouchCoinSizes() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.md) {
                    ForEach([DropSkin.tank, .slime, .spark]) { skin in
                        HStack(spacing: 0) {
                            GlassTenPortrait(skin: skin, mood: .idle, side: 150, isTurned: true, coins: 4)
                            GlassTenPortrait(skin: skin, mood: .glyph, side: 150, coins: 1)
                        }
                        HStack(spacing: AppSpacing.lg) {
                            ForEach([64, 48, 24], id: \.self) { DropAvatar(skin: skin, mood: .idle, side: CGFloat($0)) }
                            ForEach([64, 48, 24], id: \.self) { DropAvatar(skin: skin, mood: .happy, side: CGFloat($0)) }
                        }
                    }
                }
            )
        }

        private func assertMoods(_ skin: DropSkin, function: String = #function) async {
            await assertComponentSnapshot(
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(116), spacing: 0), count: 3), spacing: 0) {
                    ForEach(DropMood.offered) { GlassTenPortrait(skin: skin, mood: $0) }
                },
                width: 348,
                testName: function
            )
        }

        /// Every mood the screen offers, standing still.
        @Test func glassTenMoods() async {
            await assertComponentSnapshot(
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(116), spacing: 0), count: 3), spacing: 0) {
                    ForEach(DropMood.offered) { GlassTenPortrait(mood: $0) }
                },
                width: 348
            )
        }

        /// Held by a finger; the coin's sign; the avatars of 64, 48 and 24 pt.
        @Test func glassTenTouchCoinSizes() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.md) {
                    HStack(spacing: 0) {
                        GlassTenPortrait(mood: .idle, side: 170, isTurned: true)
                        GlassTenPortrait(mood: .glyph, side: 170)
                    }
                    HStack(spacing: AppSpacing.lg) {
                        ForEach([64, 48, 24], id: \.self) { DropAvatar(mood: .idle, side: CGFloat($0)) }
                        ForEach([64, 48, 24], id: \.self) { DropAvatar(mood: .happy, side: CGFloat($0)) }
                    }
                }
            )
        }
    }
}

private struct GlassTenPortrait: View {
    var skin = DropSkin.drop
    let mood: DropMood
    var side: CGFloat = 116
    var isTurned = false
    /// Coins that lie in the bowl.
    var coins = 0

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if let image = DropAvatarPictures.portrait(skin: skin, mood: mood, side: side, scale: 2,
                                                   isDark: colorScheme == .dark, after: prepare) {
            Image(uiImage: image)
        } else {
            Text("No picture")
        }
    }

    private func prepare(_ model: DropModel) {
        if isTurned { model.yaw = 0.5 }
        if skin == .tank { (0..<coins).forEach { _ in model.water.layCoin() } }
    }
}
