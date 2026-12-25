//
//  PagePaletteMath.swift
//  DesignKit
//
//  The arithmetic of `PagePalette` (9.23.0): from a picture's pixels to the page's colour, the accent
//  on it and the label on the accent. OKLCH, so a colour keeps its hue while its lightness moves
//  until text on it reads. Foundation only: it runs, and is tested, with no screen and no UIKit.
//

import Foundation

/// A picture's colours as a page: clusters of its pixels, then a page and an accent whose contrast
/// (WCAG 2.x) is counted, not guessed.
package enum PagePaletteMath {
    /// An opaque sRGB colour, 0…1 a channel.
    package struct RGB: Hashable, Sendable {
        package var red: Double
        package var green: Double
        package var blue: Double

        package init(_ red: Double, _ green: Double, _ blue: Double) {
            self.red = red
            self.green = green
            self.blue = blue
        }

        package static let white = RGB(1, 1, 1)
        package static let black = RGB(0, 0, 0)

        /// Laid over `base` at `opacity`.
        package func over(_ base: RGB, opacity: Double) -> RGB {
            RGB(base.red + (red - base.red) * opacity,
                base.green + (green - base.green) * opacity,
                base.blue + (blue - base.blue) * opacity)
        }

        /// WCAG relative luminance.
        package var luminance: Double {
            0.2126 * RGB.linear(red) + 0.7152 * RGB.linear(green) + 0.0722 * RGB.linear(blue)
        }

        static func linear(_ value: Double) -> Double {
            value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }

        static func gamma(_ value: Double) -> Double {
            let clamped = min(1, max(0, value))
            return clamped <= 0.0031308 ? clamped * 12.92 : 1.055 * pow(clamped, 1 / 2.4) - 0.055
        }
    }

    /// The WCAG contrast ratio, from 1 to 21.
    package static func contrast(_ first: RGB, _ second: RGB) -> Double {
        let a = first.luminance, b = second.luminance
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    /// What a page takes from a picture.
    package struct Values: Hashable, Sendable {
        package var page: RGB
        package var accent: RGB
        package var onAccent: RGB
        /// White text on it, or black.
        package var isDark: Bool
    }

    // MARK: - What text lies on

    /// The system's colours a page's text is made of, which a page cannot change: `Color.primary` is
    /// black or white, `Color.secondary` this grey at 60%. So the page moves, not the text.
    private static func primary(_ dark: Bool) -> RGB { dark ? .white : .black }
    private static func secondary(_ dark: Bool) -> RGB {
        dark ? RGB(235 / 255, 235 / 255, 245 / 255) : RGB(60 / 255, 60 / 255, 67 / 255)
    }
    private static let secondaryOpacity = 0.6

    /// A page under `depth` grey cards (`FillLayer`): 8% in light, 20% in dark.
    package static func surface(_ page: RGB, depth: Int, dark: Bool) -> RGB {
        let grey = dark ? RGB(118 / 255, 118 / 255, 128 / 255) : RGB(116 / 255, 116 / 255, 128 / 255)
        return (0..<max(depth, 0)).reduce(page) { base, _ in grey.over(base, opacity: dark ? 0.2 : 0.08) }
    }

    /// A container inside a card (`tertiarySystemFill`).
    package static func container(on card: RGB, dark: Bool) -> RGB {
        RGB(118 / 255, 118 / 255, 128 / 255).over(card, opacity: dark ? 0.24 : 0.12)
    }

    /// The least contrast of secondary text on the page and on a card.
    package static func secondaryContrast(page: RGB, dark: Bool) -> Double {
        [page, surface(page, depth: 1, dark: dark)].map { ground in
            contrast(secondary(dark).over(ground, opacity: secondaryOpacity), ground)
        }.min() ?? 1
    }

    /// The least contrast of main text on the page and on a card.
    package static func primaryContrast(page: RGB, dark: Bool) -> Double {
        [page, surface(page, depth: 1, dark: dark)].map { contrast(primary(dark), $0) }.min() ?? 1
    }

    // MARK: - The palette

    /// A picture whose mean OKLab lightness is above this makes a light page in light mode.
    package static let lightPicture = 0.68
    private static let text = 4.5
    private static let mainText = 7.0
    /// Secondary text in light: the system's grey is 3.4:1 on white, the most a light page can give.
    private static let secondaryOnLight = 3.0

    /// The page of a picture made of `pixels`, in light or dark mode; nil without pixels.
    ///
    /// The page's hue is the colour that covers most of the picture, with a push for a coloured one;
    /// its lightness is the mode's own. A light picture makes a light page in light mode and a dark
    /// one in dark mode, so it does not glare at night; a dark picture a dark page in both, a step
    /// darker in dark mode.
    package static func values(pixels: [RGB], isDarkMode: Bool) -> Values? {
        let clusters = clusters(of: pixels)
        guard !clusters.isEmpty else { return nil }
        let total = Double(clusters.reduce(0) { $0 + $1.count })
        let isLight = clusters.reduce(0) { $0 + $1.color.lightness * Double($1.count) } / total > lightPicture
        let dark = isDarkMode || !isLight

        let base = clusters.max {
            Double($0.count) * (0.25 + min($0.color.chroma, 0.12) * 8)
                < Double($1.count) * (0.25 + min($1.color.chroma, 0.12) * 8)
        }!.color
        let start: (lightness: Double, chroma: Double) = switch (isLight, isDarkMode) {
        case (true, false): (0.945, 0.045)
        case (true, true): (0.27, 0.05)
        case (false, false): (0.3, 0.1)
        case (false, true): (0.21, 0.075)
        }
        let page = readablePage(OKLCH(lightness: start.lightness, chroma: min(base.chroma, start.chroma), hue: base.hue), dark: dark)

        let card = surface(page, depth: 1, dark: dark)
        let grounds = [page, card, container(on: card, dark: dark)]
        func vividness(_ cluster: Cluster) -> Double {
            (cluster.color.chroma + 0.02) * pow(Double(cluster.count) / total, 0.25)
                * (dark && cluster.color.lightness > 0.55 ? 1.5 : 1)
        }
        let vivid = clusters.max { vividness($0) < vividness($1) }!.color
        let accent = moved(
            OKLCH(lightness: dark ? 0.72 : 0.55, chroma: min(vivid.chroma, 0.17), hue: vivid.hue),
            lighter: dark, until: text, on: grounds
        )
        let deep = OKLCH(lightness: 0.17, chroma: min(vivid.chroma, 0.03), hue: vivid.hue).rgb
        let onAccent = contrast(.white, accent) >= text ? RGB.white : (contrast(deep, accent) >= text ? deep : .black)
        return Values(page: page, accent: accent, onAccent: onAccent, isDark: dark)
    }

    /// The page's lightness moved away from its text until both greys of text read.
    private static func readablePage(_ start: OKLCH, dark: Bool) -> RGB {
        var color = start
        let need = dark ? text : secondaryOnLight
        while primaryContrast(page: color.rgb, dark: dark) < mainText
            || secondaryContrast(page: color.rgb, dark: dark) < need {
            color.lightness += dark ? -0.01 : 0.005
            guard color.lightness > 0.05, color.lightness < 0.995 else { break }
        }
        return color.rgb
    }

    /// `start` a step lighter or deeper at a time until it is `minimum`:1 on every ground.
    private static func moved(_ start: OKLCH, lighter: Bool, until minimum: Double, on grounds: [RGB]) -> RGB {
        var color = start
        while grounds.contains(where: { contrast(color.rgb, $0) < minimum }) {
            color.lightness += lighter ? 0.01 : -0.01
            guard color.lightness > 0, color.lightness < 1 else { break }
        }
        return color.rgb
    }

    // MARK: - OKLCH

    package struct OKLCH: Hashable, Sendable {
        package var lightness: Double
        package var chroma: Double
        package var hue: Double

        package init(lightness: Double, chroma: Double, hue: Double) {
            self.lightness = lightness
            self.chroma = chroma
            self.hue = hue
        }

        package init(_ color: RGB) {
            self.init(lab: OKLCH.lab(color))
        }

        init(lab: SIMD3<Double>) {
            self.init(lightness: lab.x, chroma: (lab.y * lab.y + lab.z * lab.z).squareRoot(), hue: atan2(lab.z, lab.y))
        }

        static func lab(_ color: RGB) -> SIMD3<Double> {
            let r = RGB.linear(color.red), g = RGB.linear(color.green), b = RGB.linear(color.blue)
            let l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
            let m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
            let s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
            return SIMD3(
                0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
                1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
                0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
            )
        }

        /// The colour in sRGB; one outside it loses chroma, not hue.
        package var rgb: RGB {
            var chroma = max(0, self.chroma)
            while true {
                let a = chroma * cos(hue), b = chroma * sin(hue)
                let l = pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3)
                let m = pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3)
                let s = pow(lightness - 0.0894841775 * a - 1.2914855480 * b, 3)
                let red = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
                let green = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
                let blue = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
                let fits = [red, green, blue].allSatisfy { $0 > -0.002 && $0 < 1.002 }
                if fits || chroma < 0.002 {
                    return RGB(RGB.gamma(red), RGB.gamma(green), RGB.gamma(blue))
                }
                chroma -= 0.004
            }
        }
    }

    // MARK: - Clusters

    struct Cluster {
        var color: OKLCH
        var count: Int
    }

    private static let clusterCount = 6
    private static let rounds = 8

    /// The picture's colours, up to six (k-means in OKLab). The first centres are the picture's mean
    /// and then, one by one, the pixel farthest from every centre so far, so the same picture gives
    /// the same colours every time.
    static func clusters(of pixels: [RGB]) -> [Cluster] {
        guard !pixels.isEmpty else { return [] }
        let points = pixels.map(OKLCH.lab)
        func distance(_ a: SIMD3<Double>, _ b: SIMD3<Double>) -> Double {
            let d = a - b
            return (d * d).sum()
        }
        var centres = [points.reduce(SIMD3<Double>(), +) / Double(points.count)]
        var nearest = points.map { distance($0, centres[0]) }
        while centres.count < clusterCount {
            guard let far = nearest.indices.max(by: { nearest[$0] < nearest[$1] }), nearest[far] > 0.0004 else { break }
            centres.append(points[far])
            for index in points.indices {
                nearest[index] = min(nearest[index], distance(points[index], points[far]))
            }
        }
        var sums = centres
        var counts = [Int](repeating: 0, count: centres.count)
        for _ in 0..<rounds {
            sums = [SIMD3<Double>](repeating: SIMD3<Double>(), count: centres.count)
            counts = [Int](repeating: 0, count: centres.count)
            for point in points {
                var best = 0
                var least = Double.infinity
                for index in centres.indices {
                    let d = distance(point, centres[index])
                    if d < least { least = d; best = index }
                }
                sums[best] += point
                counts[best] += 1
            }
            for index in centres.indices where counts[index] > 0 {
                centres[index] = sums[index] / Double(counts[index])
            }
        }
        return centres.indices.filter { counts[$0] > 0 }.map { Cluster(color: OKLCH(lab: centres[$0]), count: counts[$0]) }
    }
}
