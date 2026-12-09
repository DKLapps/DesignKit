//
//  AppColors+Data.swift
//  DesignKit
//
//  Colours for data (8.21.0): the colour of anything with a name (Tenra's categories, Platina's
//  games, Dalada's place types, a letter avatar) and the colours of a chart's series. Before
//  8.21.0 the first was `CategoryColors`, named for one app's categories. 8.27.0: a chart's
//  colours by the job they do (`categorical(_:)`, `sequential(_:step:of:)`, `neutral`),
//  docs/charts.md, "Colours for data".
//

import SwiftUI

public extension AppColors {
    /// Colours for data: things with a name, and a chart's series.
    ///
    /// ```swift
    /// Circle().fill(AppColors.Data.color(for: game.title))
    /// UniversalRow("Colour", accessory: .colors($hex, palette: AppColors.Data.pickerPalette))
    /// ChartSeries(name: "Dalada", points: trips, color: AppColors.Data.categorical(1))
    /// ```
    enum Data {
        /// The colour of a name that has none stored, hashed into the 14 palette colours: a
        /// category before the user picks one, an insight's item, a letter avatar. The same on
        /// every launch and device.
        public nonisolated static func color(for name: String, opacity: Double = 1.0) -> Color {
            palette[paletteIndex(for: name)].opacity(opacity)
        }

        /// The palette slot of a name: FNV-1a over its UTF-8 bytes, modulo 14.
        public nonisolated static func paletteIndex(for name: String) -> Int {
            var hash: UInt64 = 0xcbf2_9ce4_8422_2325
            for byte in name.utf8 {
                hash ^= UInt64(byte)
                hash = hash &* 0x0000_0100_0000_01b3
            }
            return Int(hash % UInt64(PaletteTable.hashed.count))
        }

        /// The 14 colours names hash into, in order. Size and order are frozen: growing or
        /// reordering it would re-colour every name that relies on the hash.
        public nonisolated static var palette: [Color] { hashedColors }

        /// The colours a person can pick (`UniversalRow(accessory: .colors)`'s default), as the
        /// lowercase `#rrggbb` strings apps store: the 14 palette colours first, then 16 deeper
        /// and neutral shades.
        public nonisolated static let pickerPalette: [String] = (PaletteTable.hashed + PaletteTable.pickerExtra).map { rgb in
            let digits = String(rgb, radix: 16)
            return "#" + String(repeating: "0", count: max(0, 6 - digits.count)) + digits
        }

        /// Eight colours for a chart's series, in a fixed order (8.27.0): blue, orange, pink,
        /// yellow, cyan, green, violet, rose. Each is told from its neighbours with colour
        /// blindness too (protanopia and deuteranopia), and the first three from each other, so a
        /// scatter of up to three series reads; each stands 3:1 off a white, grey or dark card.
        /// Dark mode takes its own steps of the same hues. Read it through `categorical(_:)`.
        public nonisolated static let series: [Color] = zip(PaletteTable.series, PaletteTable.seriesDark).map { light, dark in
            AppColors.dynamic(light: PaletteTable.uiColor(light), dark: PaletteTable.uiColor(dark))
        }

        /// The colour of series `index` (from 0) in a chart with several: `series` in its order,
        /// never cycled. A ninth series and on is `neutral`: fold it into "Other" rather than
        /// give it a hue nobody can tell from the first. Colour follows the series, not its rank:
        /// a series keeps its index when a filter hides the others.
        public nonisolated static func categorical(_ index: Int) -> Color {
            series.indices.contains(index) ? series[index] : neutral
        }

        /// Step `step` of a scale of one colour for an amount (a heatmap's days, ordered buckets,
        /// a map's areas), from 0, the faintest, to `steps - 1`, the colour itself. The steps are
        /// the colour's opacity over the surface, so the faintest stays nearest the card in both
        /// themes; nothing at all is `Background.containerStrong`, not step 0. `CalendarHeatmap`
        /// draws its days with it.
        public nonisolated static func sequential(_ color: Color, step: Int, of steps: Int = 5) -> Color {
            let count = max(steps, 1)
            let clamped = min(max(step, 0), count - 1)
            return color.opacity(Double(clamped + 1) / Double(count))
        }

        /// The colour of what is no series: "Other", the rest of a total, a target line. A grey
        /// that reads as no hue in both themes (`Text.tertiary`).
        public nonisolated static var neutral: Color { AppColors.Text.tertiary }

        private nonisolated static let hashedColors: [Color] = PaletteTable.hashed.map(PaletteTable.color)
    }
}
