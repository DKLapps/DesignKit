//
//  PagePalette.swift
//  DesignKit
//
//  A whole page in a picture's colour (9.23.0), as an album's page in Apple Music: the page takes the
//  picture's own colour, muted, the accent its most vivid one, and the text is white or black by
//  contrast. The numbers are `PagePaletteMath`'s; here they are read from an image and handed to the
//  views below (`.pagePalette(_:)`), where DesignKit's cards, buttons, chips and picture hero follow.
//

import SwiftUI
import CoreGraphics

/// The colours a page takes from a picture (9.23.0): a game's cover, an album's, a place's photo.
///
/// ```swift
/// ScrollView { … }
///     .heroScrollEdge()
///     .background(.surfaceBackground)      // the palette's page, or the app's without one
///     .pagePalette(palette)
///     .task(id: colorScheme) {
///         palette = await PagePalette.load(key: "art-\(game.id)", url: game.artURL, colorScheme: colorScheme)
///     }
/// ```
///
/// A light picture makes a light page in light mode and a dark one in dark mode, so it does not
/// glare at night; a dark picture makes a dark page in both, a step darker in dark mode. Text keeps
/// DesignKit's tokens; the page's lightness is moved until they read on it and on a grey card: main
/// text at least 7:1, secondary text 4.5:1 on a dark page and, on a light one, what the system's grey
/// gives on white less a tenth (3.1:1). The accent and the label on it are at least 4.5:1.
public struct PagePalette: Hashable, Sendable {
    package let values: PagePaletteMath.Values
    /// The top of the picture, behind the status bar and the bar's buttons, is light.
    public let isPictureTopLight: Bool

    package init(values: PagePaletteMath.Values, isPictureTopLight: Bool) {
        self.values = values
        self.isPictureTopLight = isPictureTopLight
    }

    /// The page.
    public var page: Color { Color(values.page) }
    /// Buttons, progress, links, the chosen one: 4.5:1 on the page, on a card and on a container.
    public var accent: Color { Color(values.accent) }
    /// A label or a symbol on a fill of `accent`.
    public var onAccent: Color { Color(values.onAccent) }
    /// White text on the page, or black.
    public var isDark: Bool { values.isDark }
    /// The scheme everything on the page is drawn in, whatever the app's.
    public var colorScheme: ColorScheme { isDark ? .dark : .light }

    /// The page under `depth` grey cards, for a knockout and a frosted card.
    package func surface(depth: Int) -> Color {
        Color(PagePaletteMath.surface(values.page, depth: depth, dark: isDark))
    }

    /// The accent of a view on this page: the palette's in place of the app's own, any other colour
    /// (a status, a category, a metal) as it is.
    package static func accent(_ color: Color, on palette: PagePalette?) -> Color {
        guard let palette, color == AppColors.accent else { return color }
        return palette.accent
    }
}

private extension Color {
    init(_ rgb: PagePaletteMath.RGB) {
        self.init(.sRGB, red: rgb.red, green: rgb.green, blue: rgb.blue, opacity: 1)
    }
}

// MARK: - From a picture

public extension PagePalette {
    /// The palette of a picture in light or dark mode; nil when the picture cannot be read. It looks
    /// at the picture 48 pixels a side, about a millisecond's work. For a photo shown by key,
    /// `PagePalette.load(key:url:colorScheme:)` keeps the answer.
    static func make(from picture: CGImage, colorScheme: ColorScheme) -> PagePalette? {
        guard let sample = PictureSample(picture),
              let values = PagePaletteMath.values(pixels: sample.opaque, isDarkMode: colorScheme == .dark)
        else { return nil }
        return PagePalette(values: values, isPictureTopLight: sample.isTopLight)
    }

    /// Whether a cut-out picture (a title logo on a transparent background) reads on this page: at
    /// least 3:1 over most of it. Logos are often white, which a light page loses: show the name as
    /// text there.
    func reads(_ cutout: CGImage) -> Bool {
        guard let sample = PictureSample(cutout), !sample.opaque.isEmpty else { return false }
        let clear = sample.opaque.filter { PagePaletteMath.contrast($0, values.page) >= 3 }
        return Double(clear.count) >= Double(sample.opaque.count) * 0.7
    }
}

/// A picture 48 pixels a side.
private struct PictureSample {
    static let side = 48
    /// Its opaque pixels, row by row from the top.
    var opaque: [PagePaletteMath.RGB] = []
    var isTopLight = false

    init?(_ picture: CGImage) {
        let side = Self.side
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(
                  data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                  space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              )
        else { return nil }
        context.interpolationQuality = .medium
        context.draw(picture, in: CGRect(x: 0, y: 0, width: side, height: side))
        guard let data = context.data else { return nil }
        let bytes = data.bindMemory(to: UInt8.self, capacity: side * side * 4)
        var top: [Double] = []
        for row in 0..<side {
            for column in 0..<side {
                let offset = (row * side + column) * 4
                let alpha = Double(bytes[offset + 3]) / 255
                guard alpha > 0.5 else { continue }
                let color = PagePaletteMath.RGB(
                    min(Double(bytes[offset]) / 255 / alpha, 1),
                    min(Double(bytes[offset + 1]) / 255 / alpha, 1),
                    min(Double(bytes[offset + 2]) / 255 / alpha, 1)
                )
                opaque.append(color)
                // The bars' part, in the middle of a wide cover: what a phone's crop shows.
                if row < side / 4, (side / 4..<side * 3 / 4).contains(column) {
                    top.append(PagePaletteMath.OKLCH(color).lightness)
                }
            }
        }
        isTopLight = !top.isEmpty && top.reduce(0, +) / Double(top.count) > PagePaletteMath.lightPicture
    }
}

// MARK: - On the page

public extension EnvironmentValues {
    /// The palette of the page a view is on (9.23.0), from `.pagePalette(_:)`; nil on the app's own.
    @Entry var pagePalette: PagePalette? = nil
}

public extension View {
    /// Draws a screen in a picture's colours (9.23.0). Below it, in light and dark mode alike:
    ///
    /// - everything is in the palette's scheme (white text on a dark page, black on a light one), the
    ///   tab bar too, and the navigation bar with `.heroScrollEdge()` on the scroll view;
    /// - `.surfaceBackground` is the palette's page: put `.background(.surfaceBackground)` on the
    ///   scroll view, inside this modifier; grey cards are translucent, so they take its colour;
    /// - `DSButton`, `.filterChipStyle()` and `ChipPicker`, `LinearProgressBar`, `SectionHeader`, an
    ///   `Icon` in the accent and `.accentOnPage` draw in the palette's accent;
    /// - `.heroBackground(picture:)` flows into the palette's page instead of black.
    ///
    /// nil changes nothing, so a screen keeps this modifier from its first frame and gets the palette
    /// when its picture has loaded (animate it with `.animation(_:value:)`). Attach the screen's
    /// sheets outside it: a sheet is a page of its own.
    func pagePalette(_ palette: PagePalette?) -> some View {
        modifier(PagePaletteModifier(palette: palette))
    }
}

private struct PagePaletteModifier: ViewModifier {
    let palette: PagePalette?
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .environment(\.pagePalette, palette)
            // One view with and without a palette: a screen does not start over when it arrives.
            .environment(\.colorScheme, palette?.colorScheme ?? colorScheme)
            .toolbarColorScheme(palette?.colorScheme, for: .tabBar)
    }
}

/// The accent where a view may lie on a page of a picture's colour (9.23.0): the palette's accent
/// under `.pagePalette(_:)`, `AppColors.Text.action` on the app's own page. Text, icons, outlines
/// and fills alike; a label on a fill of it is `PagePalette.onAccent`.
///
/// ```swift
/// Text("See all").foregroundStyle(.accentOnPage)
/// ```
public struct AccentOnPage: ShapeStyle {
    public init() {}

    public func resolve(in environment: EnvironmentValues) -> Color {
        environment.pagePalette?.accent ?? AppColors.Text.action
    }
}

public extension ShapeStyle where Self == AccentOnPage {
    /// The page's accent: a picture's (`.pagePalette(_:)`) or the app's own (`AccentOnPage`).
    static var accentOnPage: AccentOnPage { AccentOnPage() }
}
