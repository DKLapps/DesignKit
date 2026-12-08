//
//  IconProbeSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  The icon-set probe (docs/plans/2026-12-08-icon-set-design.md): the 20 Phosphor custom
//  symbols next to Apple's in four styles, and sheets of the Apple symbols that the set
//  comparison shows beside Phosphor, Tabler, Lucide and Material (64 icons, 9 cells each:
//  light, regular, bold × outline, fill, two tones; 40 pt cells, the symbol at 30 pt, smaller
//  where it is wider or taller than 36 pt, as every set fits its icons into a square).
//

import SwiftUI
import UIKit
import Testing
import DesignTokens
@testable import DesignKitGallery

extension ComponentSnapshots {
    @MainActor
    @Suite("Icon probe")
    struct IconProbeSnapshots {
        private struct Column {
            let title: String
            let weight: Font.Weight
            let fill: Bool
        }

        private static let probeColumns = [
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
                        ForEach(Self.probeColumns, id: \.title) { column in
                            Text(column.title)
                                .font(AppTypography.caption2.weight(.semibold))
                                .foregroundStyle(AppColors.Text.secondary)
                                .frame(width: 90)
                        }
                    }
                    ForEach(IconProbe.names, id: \.self) { name in
                        HStack(spacing: 0) {
                            ForEach(Self.probeColumns, id: \.title) { column in
                                ForEach([false, true], id: \.self) { phosphor in
                                    IconProbe.image(name, phosphor: phosphor, fill: column.fill)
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

        /// The Apple names of the comparison's 64 icons; "" where the apps use none.
        private static let appleNames = [
            "house", "magnifyingglass", "plus", "trash", "pencil", "xmark", "checkmark", "calendar",
            "bell", "gearshape", "square.and.arrow.up", "heart", "star", "sparkles", "person.2", "link",
            "clock", "exclamationmark.triangle", "photo", "bubble.left", "mic", "mappin", "arrow.clockwise", "ellipsis",
            "wallet.pass", "creditcard", "banknote", "building.columns", "chart.line.uptrend.xyaxis", "chart.pie", "percent", "receipt",
            "", "dollarsign.circle", "storefront", "fork.knife", "cart", "car", "target", "tag",
            "fish", "tent", "flame", "mountain.2", "safari", "map", "binoculars", "backpack",
            "sailboat", "sun.max", "cloud.rain", "wind", "flag.checkered", "point.topleft.down.to.point.bottomright.curvepath", "trophy", "gamecontroller",
            "medal", "crown", "", "bolt", "checklist", "book", "eye.slash", "play",
        ]

        private static let sheetWeights: [Font.Weight] = [.light, .regular, .bold]

        /// Black on white, no labels: the comparison page cuts the cells out of these PNGs.
        private func sheet(_ names: ArraySlice<String>) -> some View {
            VStack(spacing: 0) {
                ForEach(Array(names.enumerated()), id: \.offset) { _, name in
                    let size = Self.fittingSize(name)
                    HStack(spacing: 0) {
                        ForEach(0..<3, id: \.self) { style in
                            ForEach(Self.sheetWeights.indices, id: \.self) { index in
                                cell(name, style: style, weight: Self.sheetWeights[index], size: size)
                            }
                        }
                    }
                }
            }
            .background(Color.white)
        }

        /// 30 pt, or less for a symbol whose widest drawing (bold, outline or fill) is over 36 pt
        /// wide or tall at 30 pt: the same size for the whole row, so its weights compare.
        private static func fittingSize(_ name: String) -> CGFloat {
            let configuration = UIImage.SymbolConfiguration(pointSize: 30, weight: .bold)
            let sides = [name, name + ".fill"].compactMap {
                UIImage(systemName: $0, withConfiguration: configuration)?.size
            }.map { max($0.width, $0.height) }
            guard let side = sides.max(), side > 36 else { return 30 }
            return (30 * 36 / side).rounded(.down)
        }

        @ViewBuilder
        private func cell(_ name: String, style: Int, weight: Font.Weight, size: CGFloat) -> some View {
            Group {
                if name.isEmpty {
                    Color.clear
                } else if style == 0 {
                    Image(systemName: name)
                } else if style == 1 {
                    Image(systemName: name).symbolVariant(.fill)
                } else {
                    Image(systemName: name).symbolVariant(.fill).symbolRenderingMode(.hierarchical)
                }
            }
            .font(.system(size: size, weight: weight))
            .foregroundStyle(Color.black)
            .frame(width: 40, height: 40)
        }

        @Test func appleSymbolSheets() async {
            for part in 0..<4 {
                let names = Self.appleNames[(part * 16)..<(part * 16 + 16)]
                await assertComponentSnapshot(sheet(names), named: "part\(part + 1)", appearances: [.light])
            }
        }
    }
}
