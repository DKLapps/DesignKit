//
//  AvatarLettersSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  The initials of `Avatar` and the "+N" of `AvatarGroup` (9.26.1): two letters show in every size of
//  the circle at every text size, the widest pairs too.
//

import SwiftUI
import Testing
import DesignTokens
import DesignComponents

extension ComponentSnapshots {
    @MainActor
    @Suite("Avatar letters")
    struct AvatarLetters {
        private struct TextSize {
            let size: DynamicTypeSize
            let label: String
        }

        private static let textSizes = [
            TextSize(size: .xSmall, label: "xS"), TextSize(size: .large, label: "L"), TextSize(size: .xxxLarge, label: "XXXL"),
            TextSize(size: .accessibility2, label: "AX2"), TextSize(size: .accessibility5, label: "AX5"),
        ]
        private static let circles: [CGFloat] = [24, 32, 40, 56, 80]

        @Test(arguments: ["usual", "wide"]) func avatarLetters(pair: String) async {
            let name = pair == "wide" ? "Жанна Шарипова" : "Ayan Seitkali"
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    ForEach(Self.textSizes, id: \.label) { text in
                        HStack(spacing: AppSpacing.md) {
                            Text(verbatim: text.label).font(.system(size: 12)).frame(width: 40, alignment: .leading)
                            ForEach(Self.circles, id: \.self) { side in
                                Avatar(name: name, size: side)
                            }
                        }
                        .dynamicTypeSize(text.size)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading),
                named: pair,
                appearances: [.light]
            )
        }

        @Test func groupLetters() async {
            let people: [String?] = ["Ayan Seitkali", "Dana Omarova", "Marat", "Aru"]
            let names = Array(repeating: people, count: 4).flatMap { $0 }
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    ForEach(Self.textSizes, id: \.label) { text in
                        HStack(spacing: AppSpacing.md) {
                            Text(verbatim: text.label).font(.system(size: 12)).frame(width: 40, alignment: .leading)
                            AvatarGroup(names: Array(names.prefix(6)), size: 32)
                            AvatarGroup(names: names, maxVisible: 2, size: 44)
                        }
                        .dynamicTypeSize(text.size)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading),
                appearances: [.light]
            )
        }

        /// The whole "+N" beside the avatar before it: one, two and three digits, in both layout
        /// directions.
        @Test(arguments: [LayoutDirection.leftToRight, .rightToLeft]) func groupCounts(direction: LayoutDirection) async {
            let people: [String?] = ["Ayan Seitkali", "Dana Omarova", "Marat", "Aru"]
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    ForEach([24, 32, 44] as [CGFloat], id: \.self) { side in
                        HStack(spacing: AppSpacing.lg) {
                            ForEach([2, 14, 142], id: \.self) { more in
                                AvatarGroup(names: people + Array(repeating: nil, count: more - 2), maxVisible: 2, size: side)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .environment(\.layoutDirection, direction),
                named: direction == .rightToLeft ? "rtl" : "ltr",
                // One count of nine is under half a percent of the picture.
                precision: 0.999
            )
        }
    }
}
