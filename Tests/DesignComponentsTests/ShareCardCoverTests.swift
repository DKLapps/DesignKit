//
//  ShareCardCoverTests.swift
//  DesignKit
//
//  A share card led by a picture (9.27.0): which picture leads it, that its text reads on any of
//  them, that the blur has no dark rim and is the right way up, and the size of the drawn card.
//

import SwiftUI
import UIKit
import Testing
@testable import DesignTokens
@testable import DesignComponents

@Suite("Share card cover")
@MainActor
struct ShareCardCoverTests {
    /// A picture of colours side by side, or one over another.
    private static func picture(_ colors: [UIColor], width: CGFloat, height: CGFloat, stacked: Bool = false) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            for (index, color) in colors.enumerated() {
                color.setFill()
                let part = (stacked ? height : width) / CGFloat(colors.count)
                context.fill(stacked
                    ? CGRect(x: 0, y: CGFloat(index) * part, width: width, height: part)
                    : CGRect(x: CGFloat(index) * part, y: 0, width: part, height: height))
            }
        }
    }

    private static let samples: [(name: String, colors: [UIColor])] = [
        ("white", [.white]),
        ("black", [.black]),
        ("snow with leaves", [.white, UIColor(white: 0.9, alpha: 1), .orange, .white]),
        ("night", [.black, .blue, .purple, .orange]),
        ("every hue", [.red, .yellow, .green, .cyan, .blue, .magenta]),
        ("grey", [.gray]),
        ("black and white", [.black, .white]),
    ]

    /// An image's pixels, row by row from the top.
    private static func pixels(_ image: CGImage) -> [PagePaletteMath.RGB] {
        let width = image.width, height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let context = CGContext(
            data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
        context?.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return stride(from: 0, to: bytes.count, by: 4).map {
            PagePaletteMath.RGB(Double(bytes[$0]) / 255, Double(bytes[$0 + 1]) / 255, Double(bytes[$0 + 2]) / 255)
        }
    }

    @Test("Wide art leads the card; a poster only colours a square cover; no picture leaves the stand-in")
    func kinds() async {
        let wide = Self.picture([.black, .blue], width: 320, height: 180)
        let poster = Self.picture([.black, .blue], width: 200, height: 300)
        let square = Self.picture([.white], width: 100, height: 100)

        if case .art = await ShareCard.Cover.make(art: wide, picture: square).kind {} else { Issue.record("wide art does not lead") }
        if case .picture(let shown, _) = await ShareCard.Cover.make(art: poster, picture: square).kind {
            #expect(shown === square)
        } else {
            Issue.record("a poster leads the card")
        }
        if case .picture = await ShareCard.Cover.make(art: nil, picture: square).kind {} else { Issue.record("no square cover") }
        let empty = await ShareCard.Cover.make(art: nil, picture: nil, standIn: square)
        if case .standIn(let image) = empty.kind { #expect(image === square) } else { Issue.record("no stand-in") }
        #expect(empty.palette == nil)
        #expect(empty.colorScheme == .dark)
    }

    @Test("The caption reads on every part of the blur, 4.5:1 and more")
    func contrast() throws {
        for sample in Self.samples {
            let image = try #require(Self.picture(sample.colors, width: 240, height: 240).cgImage)
            let palette = try #require(PagePalette.make(from: image, colorScheme: .light))
            let backdrop = try #require(ShareCardBackdrop.image(from: image, palette: palette))
            #expect(backdrop.width == ShareCardBackdrop.width)
            #expect(backdrop.height == ShareCardBackdrop.height)
            // Every 97th pixel: the blur has nothing smaller than that.
            let pixels = Self.pixels(backdrop)
            let some = stride(from: 0, to: pixels.count, by: 97).map { pixels[$0] }
            let least = ShareCardBackdrop.leastContrast(over: some, palette: palette, share: 0)
            #expect(least >= 4.5, "\(sample.name): \(least)")
        }
    }

    @Test("The caption reads on the page the art melts into, its shade at the foot included")
    func contrastOnPage() throws {
        for sample in Self.samples {
            let image = try #require(Self.picture(sample.colors, width: 320, height: 180).cgImage)
            let palette = try #require(PagePalette.make(from: image, colorScheme: .light))
            let page = palette.values.page
            let foot = PagePaletteMath.RGB.black.over(page, opacity: palette.isDark ? 0.22 : 0.06)
            let least = ShareCardBackdrop.leastContrast(over: [page, foot], palette: palette, share: 0)
            #expect(least >= 4.5, "\(sample.name): \(least)")
        }
    }

    @Test("The blur has no dark rim, and its top is the picture's top")
    func edges() throws {
        let flat = try #require(Self.picture([.white], width: 200, height: 200).cgImage)
        let palette = try #require(PagePalette.make(from: flat, colorScheme: .light))
        let pixels = Self.pixels(try #require(ShareCardBackdrop.image(from: flat, palette: palette)))
        let middle = pixels[ShareCardBackdrop.width * ShareCardBackdrop.height / 2 + ShareCardBackdrop.width / 2]
        for corner in [0, ShareCardBackdrop.width - 1, pixels.count - 1] {
            #expect(abs(pixels[corner].luminance - middle.luminance) < 0.02)
        }

        let split = try #require(Self.picture([.red, .blue], width: 200, height: 200, stacked: true).cgImage)
        let colours = try #require(PagePalette.make(from: split, colorScheme: .light))
        let parts = Self.pixels(try #require(ShareCardBackdrop.image(from: split, palette: colours)))
        let first = try #require(parts.first), last = try #require(parts.last)
        #expect(first.red > last.red)
        #expect(first.blue < last.blue)
    }

    @Test("The card is drawn at 1080 pixels, to the edges")
    func exportedSize() async throws {
        let cover = await ShareCard.Cover.make(art: Self.picture([.white, .orange], width: 1920, height: 1080), picture: nil)
        for format in ShareCard.Format.allCases {
            let renderer = ImageRenderer(content: ShareCardFrame(format: format, brand: "Platina", caption: "51 h", cover: cover) {
                Text(verbatim: "Platinum!")
            })
            renderer.scale = ShareCard.Format.scale
            let image = try #require(renderer.cgImage)
            #expect(image.width == 1080)
            #expect(image.height == Int(format.height * ShareCard.Format.scale))
            // White art from the top left corner: nothing dark or clear along the edge.
            let corner = try #require(Self.pixels(image).first)
            #expect(corner.luminance > 0.9)
        }
    }
}
