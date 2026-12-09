//
//  PhosphorSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  Foundations → Icons (docs/plans/2026-12-08-icon-set-design.md): the Phosphor custom symbols
//  of the Gallery's asset catalog next to Apple's in four styles. A symbol that fails to compile
//  or to load draws nothing, and the reference shows it.
//

import SwiftUI
import Testing
import DesignTokens
@testable import DesignKitGallery

extension ComponentSnapshots {
    @MainActor
    @Suite("Phosphor")
    struct PhosphorSnapshots {
        private struct Column {
            let title: String
            let weight: Font.Weight
            let fill: Bool
        }

        private static let columns = [
            Column(title: "Light", weight: .light, fill: false),
            Column(title: "Regular", weight: .regular, fill: false),
            Column(title: "Bold", weight: .bold, fill: false),
            Column(title: "Fill", weight: .regular, fill: true),
        ]

        /// Each style twice: Apple, then Phosphor.
        @Test func phosphorNextToApple() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.xs) {
                    HStack(spacing: 0) {
                        ForEach(Self.columns, id: \.title) { column in
                            Text(column.title)
                                .font(AppTypography.caption2.weight(.semibold))
                                .foregroundStyle(AppColors.Text.secondary)
                                .frame(width: 90)
                        }
                    }
                    ForEach(PhosphorIcons.names, id: \.self) { name in
                        HStack(spacing: 0) {
                            ForEach(Self.columns, id: \.title) { column in
                                ForEach([false, true], id: \.self) { phosphor in
                                    PhosphorIcons.image(name, phosphor: phosphor, fill: column.fill)
                                        .font(.system(size: 22, weight: column.weight))
                                        .foregroundStyle(AppColors.Text.primary)
                                        .frame(width: 45, height: 34)
                                }
                            }
                        }
                    }
                }
            )
        }
    }
}
