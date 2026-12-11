//
//  SymbolSetSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  DesignKitTheme.symbols = .phosphor (8.29.0): the components draw Phosphor's pair for each
//  symbol name, in light, dark and large text, and `.symbolVariant(.fill)` finds a custom
//  symbol's filled set as it finds Apple's, which a tab bar's selected tab relies on.
//

import SwiftUI
import Testing
import DesignTokens
import DesignSupport
import DesignComponents
@testable import DesignKitGallery

extension ComponentSnapshots {
    @MainActor
    @Suite("Symbol set")
    struct SymbolSetSnapshots {
        /// A row, a button, a stat, a section header and a tile, all in Phosphor.
        @Test func componentsInPhosphor() async {
            let saved = DesignKitTheme.symbols
            DesignKitTheme.symbols = .phosphor
            defer { DesignKitTheme.symbols = saved }

            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    SectionHeader("Accounts", systemImage: "creditcard")
                    UniversalRow("Notifications", icon: "bell", accessory: .toggle(.constant(true)))
                    HStack(spacing: AppSpacing.lg) {
                        StatTile(title: "Distance", value: "12.4 km", systemImage: "figure.hiking")
                        Icon(
                            source: .sfSymbol("fork.knife"),
                            style: .categoryIcon(size: AppIconSize.Tile.sm, backgroundColor: AppColors.accent.opacity(0.15))
                        )
                    }
                    DSButton("Share", systemImage: "square.and.arrow.up", fullWidth: true) {}
                }
                .padding(AppSpacing.lg)
                .cardStyle(),
                appearances: SnapshotAppearance.allCases,
                symbols: .phosphor
            )
        }

        /// `.symbolVariant(.fill)` on `ph.heart` draws `ph.heart.fill`, and the two differ.
        @Test func fillVariantFindsTheFillSet() {
            func png(_ image: some View) -> Data? {
                let renderer = ImageRenderer(
                    content: image
                        .font(.system(size: 40))
                        .foregroundStyle(.black)
                        .frame(width: 60, height: 60)
                )
                renderer.scale = 2
                return renderer.uiImage?.pngData()
            }

            let outline = png(Image(symbol: "heart", in: .phosphor))
            let variant = png(Image(symbol: "heart", in: .phosphor).symbolVariant(.fill))
            let named = png(Image(symbol: "heart.fill", in: .phosphor))

            #expect(outline != nil)
            #expect(named != nil)
            #expect(outline != named, "the outline and the fill draw the same")
            #expect(variant == named, "symbolVariant(.fill) does not find ph.heart.fill")
        }
    }
}
