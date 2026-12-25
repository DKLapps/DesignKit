//
//  PagePaletteTests.swift
//  DesignKit
//
//  A page in a picture's colour (9.23.0): which picture makes which page, the contrast of every
//  text and accent on it, and what follows the palette in the environment.
//

import SwiftUI
import UIKit
import Testing
@testable import DesignTokens
@testable import DesignComponents

@Suite("PagePalette")
struct PagePaletteTests {
    private typealias Math = PagePaletteMath
    private typealias RGB = PagePaletteMath.RGB

    /// A picture of a few colours, each with its share of 100 pixels.
    private static func pixels(_ parts: [(RGB, Int)]) -> [RGB] {
        parts.flatMap { Array(repeating: $0.0, count: $0.1) }
    }

    private static let night = pixels([(RGB(0.05, 0.07, 0.16), 70), (RGB(0.25, 0.2, 0.45), 20), (RGB(0.98, 0.6, 0.15), 10)])
    private static let meadow = pixels([(RGB(0.75, 0.93, 0.78), 60), (RGB(0.95, 0.97, 0.9), 30), (RGB(0.2, 0.55, 0.25), 10)])

    /// Pictures at the edges: one flat colour, black, white, greys, every hue at once.
    private static let pictures: [(name: String, pixels: [RGB])] = [
        ("night", night),
        ("meadow", meadow),
        ("black", pixels([(.black, 100)])),
        ("white", pixels([(.white, 100)])),
        ("grey", pixels([(RGB(0.5, 0.5, 0.5), 100)])),
        ("red", pixels([(RGB(1, 0, 0), 100)])),
        ("yellow", pixels([(RGB(1, 0.95, 0), 100)])),
        ("blue", pixels([(RGB(0, 0, 1), 100)])),
        ("black and white", pixels([(.black, 50), (.white, 50)])),
        ("every hue", (0..<360).map { Math.OKLCH(lightness: 0.6, chroma: 0.2, hue: Double($0) * .pi / 180).rgb }),
    ]

    @Test("A dark picture makes a dark page in both modes, deeper in dark mode")
    func darkPicture() throws {
        let light = try #require(Math.values(pixels: Self.night, isDarkMode: false))
        let dark = try #require(Math.values(pixels: Self.night, isDarkMode: true))
        #expect(light.isDark)
        #expect(dark.isDark)
        #expect(dark.page.luminance < light.page.luminance)
    }

    @Test("A light picture makes a light page in light mode, a dark one in dark mode")
    func lightPicture() throws {
        let light = try #require(Math.values(pixels: Self.meadow, isDarkMode: false))
        let dark = try #require(Math.values(pixels: Self.meadow, isDarkMode: true))
        #expect(!light.isDark)
        #expect(dark.isDark)
    }

    @Test("Text, the accent and the label on it read on every page")
    func contrast() throws {
        for picture in Self.pictures {
            for isDarkMode in [false, true] {
                let values = try #require(Math.values(pixels: picture.pixels, isDarkMode: isDarkMode))
                let name = "\(picture.name), dark mode \(isDarkMode)"
                let card = Math.surface(values.page, depth: 1, dark: values.isDark)
                let container = Math.container(on: card, dark: values.isDark)
                #expect(Math.primaryContrast(page: values.page, dark: values.isDark) >= 7, "main text: \(name)")
                // The system's grey is 3.4:1 on white, the most a light page can give.
                #expect(Math.secondaryContrast(page: values.page, dark: values.isDark) >= (values.isDark ? 4.5 : 3), "secondary text: \(name)")
                for ground in [values.page, card, container] {
                    #expect(Math.contrast(values.accent, ground) >= 4.5, "accent: \(name)")
                }
                #expect(Math.contrast(values.onAccent, values.accent) >= 4.5, "label: \(name)")
            }
        }
    }

    @Test("The accent is the picture's most vivid colour, the page its main one")
    func hues() throws {
        let values = try #require(Math.values(pixels: Self.night, isDarkMode: false))
        #expect(values.accent.red > values.accent.blue)
        #expect(values.page.blue > values.page.red)
    }

    @Test("A picture without colour makes a page and an accent without colour")
    func greyStaysGrey() throws {
        let values = try #require(Math.values(pixels: Array(repeating: RGB(0.5, 0.5, 0.5), count: 50), isDarkMode: false))
        #expect(Math.OKLCH(values.page).chroma < 0.01)
        #expect(Math.OKLCH(values.accent).chroma < 0.01)
    }

    @Test("The same picture gives the same palette; no pixels give none")
    func determinism() {
        #expect(Math.values(pixels: Self.night, isDarkMode: false) == Math.values(pixels: Self.night, isDarkMode: false))
        #expect(Math.values(pixels: [], isDarkMode: false) == nil)
    }

    // MARK: - From a picture

    private static func picture(size: CGSize = CGSize(width: 120, height: 160), draw: (CGContext, CGSize) -> Void) throws -> CGImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: size, format: format).image { draw($0.cgContext, size) }
        return try #require(image.cgImage)
    }

    @Test("A drawn picture gives its page; the top of the picture is read from its top")
    func fromImage() throws {
        // Light above, dark below: more dark than light.
        let image = try Self.picture { context, size in
            context.setFillColor(red: 0.08, green: 0.1, blue: 0.3, alpha: 1)
            context.fill(CGRect(origin: .zero, size: size))
            context.setFillColor(red: 1, green: 1, blue: 0.95, alpha: 1)
            context.fill(CGRect(x: 0, y: 0, width: size.width, height: size.height * 0.3))
        }
        let palette = try #require(PagePalette.make(from: image, colorScheme: .light))
        #expect(palette.isDark)
        #expect(palette.colorScheme == .dark)
        #expect(palette.isPictureTopLight)
        #expect(PagePalette.make(from: image, colorScheme: .light) == palette)
    }

    @Test("An empty cut-out gives no palette; a white logo reads on a dark page, not on a light one")
    func logos() throws {
        let clear = try Self.picture { _, _ in }
        #expect(PagePalette.make(from: clear, colorScheme: .light) == nil)
        let logo = try Self.picture { context, size in
            context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
            context.fill(CGRect(x: 0, y: size.height * 0.4, width: size.width, height: size.height * 0.2))
        }
        let dark = PagePalette(values: try #require(Math.values(pixels: Self.night, isDarkMode: true)), isPictureTopLight: false)
        let light = PagePalette(values: try #require(Math.values(pixels: Self.meadow, isDarkMode: false)), isPictureTopLight: true)
        #expect(dark.reads(logo))
        #expect(!light.reads(logo))
        #expect(!dark.reads(clear))
    }

    // MARK: - On the page

    @Test("The page's accent and knockouts follow the palette, and only then")
    func environment() throws {
        let palette = PagePalette(values: try #require(Math.values(pixels: Self.night, isDarkMode: true)), isPictureTopLight: false)
        var environment = EnvironmentValues()
        // A new dynamic colour on each read: compare what they draw.
        #expect(AccentOnPage().resolve(in: environment).resolve(in: environment) == AppColors.Text.action.resolve(in: environment))
        environment.pagePalette = palette
        #expect(AccentOnPage().resolve(in: environment) == palette.accent)
        #expect(environment.surfaceBackground == palette.page)
        #expect(PagePalette.accent(AppColors.accent, on: palette) == palette.accent)
        #expect(PagePalette.accent(AppColors.accent, on: nil) == AppColors.accent)
        #expect(PagePalette.accent(AppColors.Status.negative, on: palette) == AppColors.Status.negative)
    }

    @Test("Readable secondary text is 4.5:1 on the page and a card, on a light page of a picture's colour too")
    func readableSecondary() throws {
        let tone = AppColors.Text.readableSecondary
        #expect(AppColors.contrastRatio(tone, .white) >= 4.5)
        let meadow = PagePalette(values: try #require(Math.values(pixels: Self.meadow, isDarkMode: false)), isPictureTopLight: true)
        for depth in 0...1 {
            #expect(AppColors.contrastRatio(tone, meadow.surface(depth: depth)) >= 4.5)
        }
        #expect(DesignKitTheme.secondaryText == .system)
        #expect(AppColors.Text.secondary == Color.secondary)
    }

    @Test("The wash over a hero's picture only grows, inside the picture, and ends nearly whole")
    func wash() throws {
        for (height, clearEnd) in [(700.0, 350.0), (400.0, 90.0), (300.0, 420.0)] {
            let stops = HeroPictureMetrics.washStops(.red, height: height, clearEnd: clearEnd)
            let locations = stops.map(\.location)
            #expect(locations == locations.sorted())
            #expect(locations.allSatisfy { (0...1).contains($0) })
            #expect(stops.first?.color == Color.red.opacity(0))
            #expect(stops.last?.color == Color.red.opacity(HeroPictureMetrics.wash))
        }
        #expect(HeroPictureMetrics.washStops(.red, height: 0, clearEnd: 100).count == 1)
    }
}
