//
//  ExperimentsSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  The Gallery's experiments, not components: Ten as a drop of glass (Gallery/Experiments). The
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
        /// The shader compiles from its source, and says why when it does not.
        @Test func glassTenCompiles() {
            if case .failure(let reason) = DropRenderer.shared {
                Issue.record("The shader did not compile: \(reason)")
            }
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
    let mood: DropMood
    var side: CGFloat = 116
    var isTurned = false

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if let image = DropAvatarPictures.portrait(mood: mood, side: side, scale: 2, isDark: colorScheme == .dark,
                                                   after: { if isTurned { $0.yaw = 0.5 } }) {
            Image(uiImage: image)
        } else {
            Text("No picture")
        }
    }
}
