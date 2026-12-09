//
//  DataColorsTests.swift
//  DesignKit
//
//  Pins the colours of named things (`AppColors.Data`, `CategoryColors` before 8.21.0): the
//  palette slot must not change between launches (it did while it was based on
//  `String.hashValue`, which is seeded per process), the hash palette is frozen, and the chart
//  series keeps the values that passed the categorical checks (8.27.0, docs/charts.md).
//

import SwiftUI
import UIKit
import Testing
import DesignTokens

@Suite("Data colours")
struct DataColorsTests {

    @Test("Palette slot is a fixed FNV-1a hash of the name")
    func paletteIndexIsStable() {
        #expect(AppColors.Data.paletteIndex(for: "Food") == 5)
        #expect(AppColors.Data.paletteIndex(for: "Еда") == 0)
        #expect(AppColors.Data.paletteIndex(for: "Транспорт") == 6)
        #expect(AppColors.Data.paletteIndex(for: "Netflix") == 5)
        #expect(AppColors.Data.paletteIndex(for: "") == 9)
    }

    /// 8.21.0: the new name gives every name the colour it had, or every category re-colours.
    @available(*, deprecated)
    @Test("AppColors.Data gives every name the slot CategoryColors gave it")
    func sameAsCategoryColors() {
        let names = (0..<200).map { "name\($0)" } + ["Food", "Транспорт", "🍕", ""]
        for name in names {
            #expect(AppColors.Data.paletteIndex(for: name) == CategoryColors.paletteIndex(for: name), "\(name)")
        }
        #expect(AppColors.Data.pickerPalette == CategoryColors.pickerPalette)
    }

    @Test("The hash palette keeps its 14 colours: growing it would re-colour every hashed category")
    func hashPaletteFrozen() {
        #expect(AppColors.Data.palette.count == 14)
    }

    @Test("The picker offers the 14 palette colours first, in order, then 16 more")
    func pickerPaletteStartsWithTheHashPalette() {
        let picker = AppColors.Data.pickerPalette
        #expect(picker.count == 30)
        #expect(Array(picker.prefix(14)) == [
            "#3b82f6", "#8b5cf6", "#ec4899", "#f97316", "#eab308",
            "#22c55e", "#14b8a6", "#06b6d4", "#6366f1", "#d946ef",
            "#f43f5e", "#a855f7", "#10b981", "#f59e0b"
        ])
        #expect(Array(picker.suffix(16)) == [
            "#0ea5e9", "#0e7490", "#0f766e", "#15803d", "#65a30d", "#4d7c0f",
            "#a16207", "#9a3412", "#b91c1c", "#be185d", "#a21caf", "#6d28d9",
            "#a78bfa", "#1d4ed8", "#64748b", "#78716c"
        ])
    }

    @Test("Picker colours are unique lowercase #rrggbb strings, as apps store them")
    func pickerPaletteFormat() {
        let picker = AppColors.Data.pickerPalette
        #expect(Set(picker).count == picker.count)
        let hexDigits = Set("0123456789abcdef")
        for hex in picker {
            #expect(hex.count == 7 && hex.hasPrefix("#"), "\(hex)")
            #expect(hex.dropFirst().allSatisfy { hexDigits.contains($0) }, "\(hex)")
        }
    }

    /// The map palette (3.7.0) reads the same table and keeps its values.
    @Test("AppColors.Palette keeps its 13 deep values")
    func deepPaletteUnchanged() {
        #expect(AppColors.Palette.allCases.map(\.rgb) == [
            0x2563EB, 0x4F46E5, 0x7C3AED, 0x9333EA, 0xDB2777, 0xDC2626, 0xEA580C,
            0xA16207, 0x15803D, 0x047857, 0x0F766E, 0x0E7490, 0x64748B,
        ])
    }

    /// 8.27.0: the order and steps that pass the categorical checks (lightness band, chroma, CVD
    /// separation of neighbours, 3:1 off white, grey and dark cards; docs/charts.md). A change
    /// is a decision: re-run the checks, then change these.
    @Test("Chart series: the validated values, light and dark")
    func seriesValues() {
        #expect(AppColors.Data.series.map { Self.rgb($0, .light) } == [
            0x3B82F6, 0xEA580C, 0xEC4899, 0xA16207, 0x0891B2, 0x15803D, 0x8B5CF6, 0xF43F5E,
        ])
        #expect(AppColors.Data.series.map { Self.rgb($0, .dark) } == [
            0x3B82F6, 0xEA580C, 0xEC4899, 0xCA8A04, 0x0891B2, 0x16A34A, 0x8B5CF6, 0xF43F5E,
        ])
    }

    @Test("categorical(_:) follows the series in order and folds a ninth into neutral, never cycling")
    func categoricalFoldsIntoNeutral() {
        for index in AppColors.Data.series.indices {
            #expect(Self.rgb(AppColors.Data.categorical(index), .light) == Self.rgb(AppColors.Data.series[index], .light))
        }
        #expect(AppColors.Data.categorical(8) == AppColors.Data.neutral)
        #expect(AppColors.Data.categorical(42) == AppColors.Data.neutral)
        #expect(AppColors.Data.categorical(-1) == AppColors.Data.neutral)
    }

    @Test("sequential(_:step:of:) runs from faint to the colour itself, clamped; CalendarHeatmap's four steps")
    func sequentialSteps() {
        let opacity = { (step: Int, steps: Int) -> Double in
            AppColors.Data.sequential(.black, step: step, of: steps).resolve(in: EnvironmentValues()).opacity.rounded(toPlaces: 3)
        }
        #expect((0..<5).map { opacity($0, 5) } == [0.2, 0.4, 0.6, 0.8, 1.0])
        #expect((0..<4).map { opacity($0, 4) } == [0.25, 0.5, 0.75, 1.0])
        #expect(opacity(-3, 5) == 0.2)
        #expect(opacity(9, 5) == 1.0)
        #expect(opacity(0, 0) == 1.0)
    }

    private static func rgb(_ color: Color, _ style: UIUserInterfaceStyle) -> UInt32 {
        let resolved = UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        let byte = { (value: CGFloat) in UInt32((value * 255).rounded()) }
        return byte(red) << 16 | byte(green) << 8 | byte(blue)
    }
}

private extension Float {
    func rounded(toPlaces places: Int) -> Double {
        let scale = pow(10, Double(places))
        return (Double(self) * scale).rounded() / scale
    }
}
