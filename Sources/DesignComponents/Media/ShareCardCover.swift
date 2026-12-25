//
//  ShareCardCover.swift
//  DesignKit
//
//  What a share card led by a picture is made of (9.27.0): the wide art that opens it, or a square
//  cover on its own blur, and the colours the card takes from them (`PagePalette`). Platina: a
//  game's art over its trophies. Everything heavy is done once, off the main thread, by `make`;
//  `ShareCardFrame(cover:)` only draws.
//

import SwiftUI
import UIKit
import CoreImage
import DesignTokens
import DesignSupport

public extension ShareCard {
    /// The picture a share card opens with, ready to draw (9.27.0).
    ///
    /// ```swift
    /// let cover = await ShareCard.Cover.make(art: art, picture: icon, standIn: cup)
    /// ```
    struct Cover: Sendable {
        /// What the card shows, best first.
        package enum Kind: Sendable {
            /// Wide art from edge to edge at the top, melting into the page of its colour.
            case art(UIImage)
            /// A square cover, sharp, on a blurred copy of the picture.
            case picture(UIImage, backdrop: UIImage)
            /// No picture: a cut-out image in a soft light on the style's gradient.
            case standIn(UIImage?)
        }

        package let kind: Kind
        /// The colours of the picture; nil without one: the style's gradient and white text.
        public let palette: PagePalette?

        /// The scheme the card is drawn in: black text on a light picture's page, white on a dark
        /// one's, whatever the app's mode (the picture leaves the app).
        public var colorScheme: ColorScheme { palette?.colorScheme ?? .dark }

        /// Art this much wider than tall can open the card; a poster or a square cannot, its sides
        /// would be cut or its title doubled.
        package static let wideArt: CGFloat = 1.2

        /// Works out the card's picture and colours off the main thread.
        ///
        /// - Parameters:
        ///   - art: Wide art with no text on it (16:9 is best). Narrower than 1.2:1, it only
        ///     colours the card.
        ///   - picture: The square cover, for when there is no wide art.
        ///   - standIn: A cut-out image (a cup, a logo) for when there is no picture at all.
        public static func make(art: UIImage?, picture: UIImage?, standIn: UIImage? = nil) async -> Cover {
            let sources = Sources(art: art, picture: picture)
            let made = await Task.detached(priority: .userInitiated) { sources.cover() }.value
            return made ?? Cover(kind: .standIn(standIn), palette: nil)
        }
    }
}

/// The pictures `make` was given, handed to the background.
private struct Sources: Sendable {
    let art: UIImage?
    let picture: UIImage?

    func cover() -> ShareCard.Cover? {
        if let art, art.size.height > 0, art.size.width / art.size.height >= ShareCard.Cover.wideArt,
           let image = art.cgImage, let palette = PagePalette.make(from: image, colorScheme: .light) {
            return ShareCard.Cover(kind: .art(art), palette: palette)
        }
        guard let shown = picture ?? art, let image = (art ?? shown).cgImage,
              let palette = PagePalette.make(from: image, colorScheme: .light),
              let backdrop = ShareCardBackdrop.image(from: image, palette: palette)
        else { return nil }
        return ShareCard.Cover(kind: .picture(shown, backdrop: UIImage(cgImage: backdrop)), palette: palette)
    }
}

// MARK: - The blurred backdrop

/// A picture blurred for a card's background: more vivid than the picture, moved towards its
/// palette's page just as far as the card's quietest text needs, and dithered, so neither the blur
/// nor the page shows bands.
package enum ShareCardBackdrop {
    /// Its size: a Stories frame (a post crops it), at half the card's pixels. There is no detail
    /// in it to lose.
    package static let width = 540
    package static let height = 960
    /// In the backdrop's pixels: 46 pt on the card.
    private static let blurRadius = 69.0
    private static let saturation: Float = 2
    /// The caption's contrast is kept above this.
    package static let textContrast = 5.0
    /// The caption is the text's colour at this opacity.
    package static let captionOpacity = 0.78
    private static let leastPage = 0.25

    package static func image(from picture: CGImage, palette: PagePalette) -> CGImage? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        let context = CIContext(options: [.workingColorSpace: space, .cacheIntermediates: false])
        let frame = CGRect(x: 0, y: 0, width: width, height: height)
        let blurred = blurred(picture, frame: frame)

        // How much of the page to lay over it, counted on a small copy.
        let small = CGSize(width: 27, height: 48)
        let sample = pixels(
            of: blurred.transformed(by: CGAffineTransform(scaleX: small.width / frame.width, y: small.height / frame.height)),
            width: Int(small.width), height: Int(small.height), context: context, space: space
        )
        let share = pageShare(over: sample, palette: palette)
        return dithered(blurred, page: palette.values.page, share: share, context: context, space: space)
    }

    /// The least share of the page over `pixels` that keeps the caption readable on all of them.
    package static func pageShare(over pixels: [PagePaletteMath.RGB], palette: PagePalette) -> Double {
        var share = leastPage
        while share < 1, leastContrast(over: pixels, palette: palette, share: share) < textContrast {
            share += 0.05
        }
        return min(share, 1)
    }

    /// The caption's least contrast on `pixels` under `share` of the page.
    package static func leastContrast(over pixels: [PagePaletteMath.RGB], palette: PagePalette, share: Double) -> Double {
        let ink: PagePaletteMath.RGB = palette.isDark ? .white : .black
        return pixels.map { pixel in
            let ground = palette.values.page.over(pixel, opacity: share)
            return PagePaletteMath.contrast(ink.over(ground, opacity: captionOpacity), ground)
        }.min() ?? 1
    }

    private static func blurred(_ picture: CGImage, frame: CGRect) -> CIImage {
        let source = CIImage(cgImage: picture)
        let scale = max(frame.width / source.extent.width, frame.height / source.extent.height)
        let filled = source.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        let centred = filled.transformed(by: CGAffineTransform(
            translationX: frame.midX - filled.extent.midX, y: frame.midY - filled.extent.midY
        ))
        // The edge pixels go on past the frame, or the blur would draw a dark rim along it.
        return centred
            .cropped(to: frame)
            .applyingFilter("CIColorControls", parameters: [kCIInputSaturationKey: saturation])
            .applyingFilter("CIColorClamp")
            .clampedToExtent()
            .applyingGaussianBlur(sigma: blurRadius)
            .cropped(to: frame)
    }

    private static func pixels(
        of image: CIImage, width: Int, height: Int, context: CIContext, space: CGColorSpace
    ) -> [PagePaletteMath.RGB] {
        let values = render(image, width: width, height: height, context: context, space: space)
        return stride(from: 0, to: values.count, by: 4).map { index in
            PagePaletteMath.RGB(
                Double(values[index]) / 65_535, Double(values[index + 1]) / 65_535, Double(values[index + 2]) / 65_535
            )
        }
    }

    /// 16 bits a channel: what is left to round is rounded once, with noise.
    private static func render(
        _ image: CIImage, width: Int, height: Int, context: CIContext, space: CGColorSpace
    ) -> [UInt16] {
        var values = [UInt16](repeating: 0, count: width * height * 4)
        values.withUnsafeMutableBytes { buffer in
            guard let base = buffer.baseAddress else { return }
            context.render(
                image, toBitmap: base, rowBytes: width * 8,
                bounds: CGRect(x: 0, y: 0, width: width, height: height), format: .RGBA16, colorSpace: space
            )
        }
        return values
    }

    private static func dithered(
        _ image: CIImage, page: PagePaletteMath.RGB, share: Double, context: CIContext, space: CGColorSpace
    ) -> CGImage? {
        let values = render(image, width: width, height: height, context: context, space: space)
        let keep = Float(1 - share) * 255 / 65_535
        let red = Float(page.red * share * 255), green = Float(page.green * share * 255), blue = Float(page.blue * share * 255)
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        // The same noise every time: the same picture gives the same card.
        var state: UInt32 = 0x9E37_79B9
        values.withUnsafeBufferPointer { source in
            bytes.withUnsafeMutableBufferPointer { target in
                for index in stride(from: 0, to: source.count, by: 4) {
                    state ^= state << 13
                    state ^= state >> 17
                    state ^= state << 5
                    let noise = Float(state & 0xFFFF) / 65_536
                    target[index] = UInt8(max(0, min(255, Float(source[index]) * keep + red + noise)))
                    target[index + 1] = UInt8(max(0, min(255, Float(source[index + 1]) * keep + green + noise)))
                    target[index + 2] = UInt8(max(0, min(255, Float(source[index + 2]) * keep + blue + noise)))
                }
            }
        }
        guard let provider = CGDataProvider(data: Data(bytes) as CFData) else { return nil }
        return CGImage(
            width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
            space: space, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
            provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent
        )
    }
}
