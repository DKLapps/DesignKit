//
//  CreatureGlyph.swift
//  DesignKit
//
//  ParticleCreature as a still glyph (4.8.0), in one colour. For where the live creature cannot
//  go: a tab bar item (CreatureTabLabel; a tab item takes only an image and a text) and sizes
//  under the compact style's 24 pt.
//  5.2.0 (the owner's variant B): a filled core in a ring of twelve dots, the two capsule eyes
//  cut out of the core. The ring and the eyes alone were too light beside a tab bar's filled
//  symbols.
//  9.18.0: it follows the creature's body: a ball of glass with a glint for the Drop, a dome of
//  jelly for the Slime, the core in its ring for the sphere of particles; since 9.24.0 a bowl with a
//  rim for the Aquarium and a flame for the Spark.
//

import SwiftUI
import UIKit
import DesignTokens

/// ParticleCreature as a still, one-colour glyph with two capsule eyes cut out of it: a ball with a
/// glint, a dome for the Slime, a bowl for the Aquarium, a flame for the Spark (9.24.0), or a core in a
/// ring of twelve dots for the sphere of particles
/// (9.18.0: by the app's `DesignKitTheme.creature`; the ring only before).
///
/// ```swift
/// CreatureGlyph()
///     .fill(AppColors.accent)
///     .frame(width: 22, height: 22)
/// CreatureGlyph.symbol                              // a tab or a label: sized like a symbol
/// ```
public struct CreatureGlyph: Shape {
    let creature: CreatureBody

    /// - Parameter body: Whose glyph; the app's (`DesignKitTheme.creature`) by default (9.18.0).
    public init(body: CreatureBody = DesignKitTheme.creature) {
        creature = body
    }

    public func path(in rect: CGRect) -> Path {
        switch creature {
        case .particles: Self.particles(in: rect)
        case .slime: Self.slime(in: rect)
        case .drop: Self.drop(in: rect)
        case .aquarium: Self.aquarium(in: rect)
        case .spark: Self.spark(in: rect)
        }
    }

    private static func eyes(center: CGPoint, side: CGFloat, width: CGFloat, height: CGFloat, offset: CGFloat) -> Path {
        var eyes = Path()
        for sign in [-1.0, 1.0] {
            let eye = CGRect(x: center.x + sign * side * offset - side * width / 2, y: center.y - side * height / 2,
                             width: side * width, height: side * height)
            eyes.addRoundedRect(in: eye, cornerSize: CGSize(width: side * width / 2, height: side * width / 2))
        }
        return eyes
    }

    /// The Drop: a ball, its eyes and a glint cut out.
    private static func drop(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let ball = side * CreatureGlyphMetrics.dropDiameter
        var path = Path()
        path.addEllipse(in: CGRect(x: center.x - ball / 2, y: center.y - ball / 2, width: ball, height: ball))
        let cut = eyes(center: CGPoint(x: center.x, y: center.y + side * CreatureGlyphMetrics.dropEyeDrop), side: side,
                       width: CreatureGlyphMetrics.dropEyeWidth, height: CreatureGlyphMetrics.dropEyeHeight,
                       offset: CreatureGlyphMetrics.dropEyeOffset)
        // A short stroke along the edge, at the upper left.
        let long = side * CreatureGlyphMetrics.glintLength
        let thick = side * CreatureGlyphMetrics.glintWidth
        let reach = side * CreatureGlyphMetrics.glintRadius
        let glint = Path(roundedRect: CGRect(x: -long / 2, y: -thick / 2, width: long, height: thick), cornerRadius: thick / 2)
            .applying(CGAffineTransform(rotationAngle: -.pi / 4))
            .applying(CGAffineTransform(translationX: center.x - reach * 0.5.squareRoot(), y: center.y - reach * 0.5.squareRoot()))
        return path.subtracting(cut).subtracting(glint)
    }

    /// A closed outline of cubic curves: a start, then two controls and an end each, x and y in turn
    /// as fractions of the square.
    private static func outline(_ points: [CGFloat], in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let origin = CGPoint(x: rect.midX - side / 2, y: rect.midY - side / 2)
        func at(_ i: Int) -> CGPoint {
            CGPoint(x: origin.x + points[i * 2] * side, y: origin.y + points[i * 2 + 1] * side)
        }
        var path = Path()
        path.move(to: at(0))
        for k in stride(from: 1, to: points.count / 2, by: 3) {
            path.addCurve(to: at(k + 2), control1: at(k), control2: at(k + 1))
        }
        path.closeSubpath()
        return path
    }

    /// Two eyes with their middle at `height`, a fraction of the square.
    private static func eyes(at height: CGFloat, offset: CGFloat, in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        return eyes(center: CGPoint(x: rect.midX, y: rect.midY + side * (height - 0.5)), side: side,
                    width: CreatureGlyphMetrics.eyeWidth, height: CreatureGlyphMetrics.eyeHeight, offset: offset)
    }

    /// The Slime: a dome on a soft foot, its eyes cut out.
    private static func slime(in rect: CGRect) -> Path {
        outline(CreatureGlyphMetrics.slimeOutline, in: rect)
            .subtracting(eyes(at: CreatureGlyphMetrics.slimeEyeHeightAt, offset: CreatureGlyphMetrics.slimeEyeOffset, in: rect))
    }

    /// The Aquarium: a bowl under its rim, its eyes cut out (9.24.0).
    private static func aquarium(in rect: CGRect) -> Path {
        outline(CreatureGlyphMetrics.aquariumOutline, in: rect)
            .subtracting(eyes(at: CreatureGlyphMetrics.aquariumEyeHeightAt, offset: CreatureGlyphMetrics.aquariumEyeOffset, in: rect))
    }

    /// The Spark: a flame, its eyes cut out (9.24.0).
    private static func spark(in rect: CGRect) -> Path {
        outline(CreatureGlyphMetrics.sparkOutline, in: rect)
            .subtracting(eyes(at: CreatureGlyphMetrics.sparkEyeHeightAt, offset: CreatureGlyphMetrics.sparkEyeOffset, in: rect))
    }

    /// The sphere of particles: a core with its eyes cut out, in a ring of dots (5.2.0).
    private static func particles(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let center = CGPoint(x: rect.midX, y: rect.midY)
        var path = Path()

        let core = side * CreatureGlyphMetrics.coreDiameter
        path.addEllipse(in: CGRect(x: center.x - core / 2, y: center.y - core / 2, width: core, height: core))

        let ring = side * CreatureGlyphMetrics.ringRadius
        let dot = side * CreatureGlyphMetrics.dotDiameter
        for index in 0..<CreatureGlyphMetrics.dotCount {
            let angle = Double(index) / Double(CreatureGlyphMetrics.dotCount) * 2 * .pi
            let point = CGPoint(x: center.x + ring * cos(angle), y: center.y + ring * sin(angle))
            path.addEllipse(in: CGRect(x: point.x - dot / 2, y: point.y - dot / 2, width: dot, height: dot))
        }

        // Cut out, so a plain `.fill()` and the template image show the eyes as holes.
        return path.subtracting(eyes(
            center: CGPoint(x: center.x, y: center.y - side * CreatureGlyphMetrics.eyeLift), side: side,
            width: CreatureGlyphMetrics.eyeWidth, height: CreatureGlyphMetrics.eyeHeight, offset: CreatureGlyphMetrics.eyeOffset
        ))
    }

    /// The glyph as a symbol (9.4.0): sized and placed by the text, a tab bar or a sidebar like
    /// Apple's symbols, and tinted like them. Generated from this shape by
    /// scripts/build_creature_symbol.py (CI checks it is up to date).
    public static var symbol: Image { symbol(of: DesignKitTheme.creature) }

    /// The symbol of a body of your choice (9.18.0).
    public static func symbol(of body: CreatureBody) -> Image {
        switch body {
        case .particles: Image("designkit.creature", bundle: .module)
        case .slime: Image("designkit.creature.slime", bundle: .module)
        case .drop: Image("designkit.creature.drop", bundle: .module)
        case .aquarium: Image("designkit.creature.aquarium", bundle: .module)
        case .spark: Image("designkit.creature.spark", bundle: .module)
        }
    }

    /// The glyph as a template image of a fixed size, which the bar or the button holding it
    /// tints. A tab uses `symbol`, which the sidebar lines up with the other tabs.
    public static func templateImage(size: CGFloat = CreatureGlyphMetrics.tabIconSize,
                                     body: CreatureBody = DesignKitTheme.creature) -> UIImage {
        let bounds = CGRect(x: 0, y: 0, width: size, height: size)
        let image = UIGraphicsImageRenderer(size: bounds.size).image { _ in
            // A mask: only the alpha counts, the template rendering gives the colour.
            UIColor.black.setFill()
            UIBezierPath(cgPath: CreatureGlyph(body: body).path(in: bounds).cgPath).fill()
        }
        return image.withRenderingMode(.alwaysTemplate)
    }
}

public enum CreatureGlyphMetrics {
    public static let dotCount = 12
    /// Fractions of the square's side (5.2.0: the core, the ring out to the edge, smaller eyes
    /// cut out of the core; 4.8.0's ring was at 0.42 with 0.075 dots and 0.13 × 0.26 eyes).
    public static let coreDiameter: CGFloat = 0.70
    public static let ringRadius: CGFloat = 0.455
    public static let dotDiameter: CGFloat = 0.085
    public static let eyeWidth: CGFloat = 0.11
    public static let eyeHeight: CGFloat = 0.22
    public static let eyeOffset: CGFloat = 0.11
    public static let eyeLift: CGFloat = 0.02
    /// The Drop's (9.18.0): the ball, its eyes a little under the middle, the glint along its edge.
    static let dropDiameter: CGFloat = 0.92
    static let dropEyeWidth: CGFloat = 0.13
    static let dropEyeHeight: CGFloat = 0.27
    static let dropEyeOffset: CGFloat = 0.15
    static let dropEyeDrop: CGFloat = 0.03
    static let glintLength: CGFloat = 0.15
    static let glintWidth: CGFloat = 0.06
    static let glintRadius: CGFloat = 0.35
    /// The Slime's (9.18.0): its outline as a start and cubic curves (two controls and an end),
    /// x and y in turn from the top left, and its eyes' middle.
    static let slimeOutline: [CGFloat] = [
        0.05, 0.79,
        0.05, 0.73, 0.085, 0.72, 0.09, 0.62,
        0.11, 0.34, 0.27, 0.16, 0.50, 0.16,
        0.73, 0.16, 0.89, 0.34, 0.91, 0.62,
        0.915, 0.72, 0.95, 0.73, 0.95, 0.79,
        0.95, 0.86, 0.88, 0.87, 0.79, 0.87,
        0.60, 0.87, 0.40, 0.87, 0.21, 0.87,
        0.12, 0.87, 0.05, 0.86, 0.05, 0.79,
    ]
    static let slimeEyeOffset: CGFloat = 0.15
    static let slimeEyeHeightAt: CGFloat = 0.56
    /// The Aquarium's bowl with its rim (9.24.0), as the Slime's outline.
    static let aquariumOutline: [CGFloat] = [
        0.23, 0.08,
        0.41, 0.08, 0.59, 0.08, 0.77, 0.08,
        0.84, 0.08, 0.84, 0.17, 0.77, 0.17,
        0.75, 0.17, 0.75, 0.20, 0.77, 0.22,
        0.89, 0.30, 0.96, 0.43, 0.96, 0.58,
        0.96, 0.81, 0.78, 0.96, 0.50, 0.96,
        0.22, 0.96, 0.04, 0.81, 0.04, 0.58,
        0.04, 0.43, 0.11, 0.30, 0.23, 0.22,
        0.25, 0.20, 0.25, 0.17, 0.23, 0.17,
        0.16, 0.17, 0.16, 0.08, 0.23, 0.08,
    ]
    static let aquariumEyeOffset: CGFloat = 0.15
    static let aquariumEyeHeightAt: CGFloat = 0.59
    /// The Spark's flame (9.24.0), as the Slime's outline.
    static let sparkOutline: [CGFloat] = [
        0.57, 0.03,
        0.60, 0.21, 0.89, 0.34, 0.89, 0.62,
        0.89, 0.84, 0.72, 0.97, 0.50, 0.97,
        0.28, 0.97, 0.11, 0.84, 0.11, 0.62,
        0.11, 0.45, 0.22, 0.37, 0.25, 0.21,
        0.32, 0.25, 0.36, 0.30, 0.38, 0.36,
        0.49, 0.29, 0.56, 0.17, 0.57, 0.03,
    ]
    static let sparkEyeOffset: CGFloat = 0.14
    static let sparkEyeHeightAt: CGFloat = 0.65
    /// A tab bar item's image.
    public static let tabIconSize: CGFloat = 26
}
