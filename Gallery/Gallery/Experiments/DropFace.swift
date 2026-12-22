//
//  DropFace.swift
//  DesignKit Gallery
//
//  The glass "Drop" probe: Ten's face. The numbers, the shapes and the life of it are those of
//  ParticleCreatureFace.swift, copied because they are internal to DesignComponents and a probe
//  opens no API for itself. It is drawn as vectors over the glass, so the eyes stay sharp at any
//  resolution of the body. A body that becomes a component draws with the original, and this
//  copy goes.
//

import SwiftUI
import UIKit
import simd

struct DropFace: Equatable {
    struct Eye: Equatable {
        enum Form: Equatable { case lens, arc, chevron, heart, spiral }

        var form: Form = .lens
        var x: Double = 0.25
        var y: Double = 0
        var width: Double = 0.26
        var height: Double = 0.30
        var roundness: Double = 0.6
        var lid: Double = 0
        var lidAngle: Double = 0
        var cheek: Double = 0
        var colour: SIMD3<Double> = DropFace.cyan
    }

    struct Mouth: Equatable {
        enum Form: Equatable { case none, smile, frown, open }

        var form: Form = .none
        var y: Double = 0.26
        var width: Double = 0.12
        var open: Double = 0.8
    }

    var left: Eye
    var right: Eye
    var mouth = Mouth()

    static let cyan: SIMD3<Double> = [90, 215, 255]
    static let pink: SIMD3<Double> = [255, 105, 150]
    static let dimCyan: SIMD3<Double> = [70, 140, 200]
    static let scale: Double = 1.3

    private static func pair(_ eye: Eye, mouth: Mouth = Mouth()) -> DropFace {
        var left = eye
        left.x = -abs(eye.x)
        return DropFace(left: left, right: eye, mouth: mouth)
    }

    static func of(_ mood: DropMood) -> DropFace {
        switch mood {
        case .idle:
            return pair(Eye())
        case .listening:
            return pair(Eye(width: 0.28, height: 0.36, roundness: 0.7))
        case .thinking:
            var face = pair(Eye(y: -0.06, height: 0.24, lid: 0.18, lidAngle: -0.12))
            face.right.lid = 0.38
            face.right.lidAngle = 0.18
            return face
        case .answering:
            return pair(Eye(cheek: 0.3), mouth: Mouth(form: .open, width: 0.1))
        case .happy:
            return pair(Eye(form: .arc, y: -0.02, width: 0.24, height: 0.16), mouth: Mouth(form: .smile))
        case .celebrating:
            return pair(Eye(form: .chevron, x: 0.24, width: 0.17, height: 0.2), mouth: Mouth(form: .open, width: 0.1))
        case .surprised:
            return pair(Eye(y: -0.06, width: 0.27, height: 0.31, roundness: 1), mouth: Mouth(form: .open, width: 0.07))
        case .love:
            return pair(Eye(form: .heart, width: 0.27, height: 0.25, colour: pink), mouth: Mouth(form: .smile, width: 0.1))
        case .proud:
            return pair(Eye(width: 0.27, height: 0.28, lid: 0.12, cheek: 0.42), mouth: Mouth(form: .smile))
        case .worried:
            return pair(Eye(y: 0.02, width: 0.24, height: 0.28, lid: 0.28, lidAngle: -0.45), mouth: Mouth(form: .frown, width: 0.08))
        case .sad:
            return pair(Eye(y: 0.05, width: 0.24, height: 0.26, lid: 0.34, lidAngle: -0.55), mouth: Mouth(form: .frown, width: 0.1))
        case .asleep:
            return pair(Eye(y: 0.04, width: 0.26, height: 0.035, roundness: 1, colour: dimCyan))
        case .dizzy:
            return pair(Eye(form: .spiral, width: 0.24, height: 0.24), mouth: Mouth(form: .open, width: 0.06))
        case .glyph:
            // Under the sign the swarm draws.
            return pair(Eye(form: .arc, x: 0.2, y: -0.40, width: 0.16, height: 0.12))
        }
    }

    // MARK: Blending

    static func blend(_ a: DropFace, _ b: DropFace, _ e: Double) -> DropFace {
        DropFace(left: blend(a.left, b.left, e), right: blend(a.right, b.right, e), mouth: blend(a.mouth, b.mouth, e))
    }

    private static func blend(_ a: Eye, _ b: Eye, _ e: Double) -> Eye {
        guard a.form == b.form else {
            // Close the old form, open the new one.
            let t = min(max(e, 0), 1)
            var eye = t < 0.5 ? a : b
            eye.height *= t < 0.5 ? 1 - t * 2 : t * 2 - 1
            eye.x = mix(a.x, b.x, t)
            eye.y = mix(a.y, b.y, t)
            return eye
        }
        var eye = b
        eye.x = mix(a.x, b.x, e)
        eye.y = mix(a.y, b.y, e)
        eye.width = mix(a.width, b.width, e)
        eye.height = max(0, mix(a.height, b.height, e))
        eye.roundness = min(max(mix(a.roundness, b.roundness, e), 0), 1)
        eye.lid = min(max(mix(a.lid, b.lid, e), 0), 0.95)
        eye.lidAngle = mix(a.lidAngle, b.lidAngle, e)
        eye.cheek = min(max(mix(a.cheek, b.cheek, e), 0), 0.95)
        eye.colour = a.colour + (b.colour - a.colour) * min(max(e, 0), 1)
        return eye
    }

    private static func blend(_ a: Mouth, _ b: Mouth, _ e: Double) -> Mouth {
        let t = min(max(e, 0), 1)
        guard a.form == b.form else {
            var mouth = t < 0.5 ? a : b
            mouth.width *= t < 0.5 ? 1 - t * 2 : t * 2 - 1
            return mouth
        }
        var mouth = b
        mouth.y = mix(a.y, b.y, t)
        mouth.width = mix(a.width, b.width, t)
        mouth.open = mix(a.open, b.open, t)
        return mouth
    }

    private static func mix(_ a: Double, _ b: Double, _ e: Double) -> Double { a + (b - a) * e }

    // MARK: Life

    /// The eyes jump from place to place, as eyes do: 0.14 s to get there, then still.
    static func glance(_ t: Double) -> SIMD2<Double> {
        let k = (t / 1.7).rounded(.down)
        let s = min(max((t - k * 1.7) / 0.14, 0), 1)
        let before = saccade(k - 1)
        return before + (saccade(k) - before) * (s * s * (3 - 2 * s))
    }

    private static func saccade(_ k: Double) -> SIMD2<Double> {
        let a = fraction(sin(k * 91.7 + 3.1) * 43758.5453)
        let b = fraction(sin(k * 57.3 + 1.7) * 24634.6345)
        return a < 0.25 ? .zero : SIMD2((a - 0.5) * 1.5, (b - 0.5) * 0.9)
    }

    private static func fraction(_ x: Double) -> Double { x - x.rounded(.down) }

    /// How far the eyes are shut: a blink every 4.3 s, now and then two, and one at a tap.
    private static func blink(_ t: Double, poke: Double) -> Double {
        if t >= poke, t - poke < 0.3 { return 1 }
        let within = t.truncatingRemainder(dividingBy: 4.3)
        func shut(_ start: Double) -> Double {
            within >= start && within < start + 0.14 ? sin((within - start) / 0.14 * .pi) : 0
        }
        let twice = Int(t / 4.3) % 3 == 2
        return max(shut(0), twice ? shut(0.22) : 0)
    }

    private static func talk(_ t: Double) -> Double {
        let c = t.truncatingRemainder(dividingBy: 1.95)
        return c > 1.6 ? 0 : 0.15 + 0.85 * abs(sin(c * 5.5) * sin(c * 3.1 + 0.6))
    }

    func living(mood: DropMood, time t: Double, gaze: SIMD2<Double>, poke: Double, voice: Double,
                squint: Double) -> DropFace {
        var look = gaze
        if mood == .thinking { look = SIMD2(0.45 + 0.15 * sin(t * 0.9), -0.6) }
        if mood == .asleep || mood == .dizzy || mood == .answering { look = .zero }
        var face = self
        let shut = Self.blink(t, poke: poke)
        var beat = 1.0
        if mood == .love {
            beat += 0.1 * (pow(max(0, sin(t * 7)), 8) + 0.6 * pow(max(0, sin(t * 7 - 0.9)), 8))
        }
        func enliven(_ eye: inout Eye, side: Double) {
            eye.x += look.x * 0.1
            eye.y += look.y * 0.07
            eye.width *= (1 + 0.08 * look.x * side) * beat
            eye.height *= (1 + 0.05 * look.x * side) * beat
            if eye.form == .lens { eye.height *= 1 - 0.92 * shut }
            if squint > 0 { eye.lid = min(eye.lid + 0.3 * squint, 0.9) }
            if mood == .listening { eye.height *= 1 + 0.1 * voice }
        }
        enliven(&face.left, side: 1)
        enliven(&face.right, side: -1)
        if mood == .answering { face.mouth.open = Self.talk(t) }
        return face
    }
}

// MARK: - Drawing

enum DropFacePainter {
    private static let inkGlowCut = 0.7

    /// Draws `face` where `spot` puts each of its points.
    /// - Parameters:
    ///   - radius: The body's radius, points.
    ///   - build: The skin's: how large its face is, and whether its eyes are always ink.
    ///   - hero: `false` for an avatar: no mouth, a closer glow.
    ///   - grow: A small face is drawn larger than its numbers.
    static func draw(_ face: DropFace, in context: CGContext, radius: Double, build: DropSkin.Build, isDark: Bool, hero: Bool = true,
                     grow: Double = 1, time: Double, spot: (Double, Double) -> DropModel.Spot) {
        let ink = isDark && build.inkDepth == nil ? 0.0 : 1.0
        let inkDepth = build.inkDepth ?? 0.45
        let unit = radius * Double(build.faceSize) / 1.2
        let r = unit * DropFace.scale * grow
        let blur = unit * (hero ? 0.09 : 0.06) * 2
        let glow = 1 - inkGlowCut * ink
        for (eye, isRight) in [(face.left, false), (face.right, true)] where eye.height > 0.001 && eye.width > 0.001 {
            let colour = eye.colour * (1 - inkDepth * ink)
            layer(at: spot(eye.x * grow, eye.y * grow), in: context, colour: colour, glow: 0.9 * glow, blur: blur) {
                paint(eye, isRight: isRight, r: r, time: time, in: context)
            }
        }
        guard hero, face.mouth.form != .none, face.mouth.width > 0.001 else { return }
        let colour = face.left.colour * (1 - inkDepth * ink)
        layer(at: spot(0, face.mouth.y * grow), in: context, colour: colour, glow: 0.8 * glow, blur: blur * 0.7) {
            paint(face.mouth, r: r, in: context)
        }
    }

    /// Everything `paint` draws, as one shape with its own light round it.
    private static func layer(at spot: DropModel.Spot, in context: CGContext, colour: SIMD3<Double>, glow: Double,
                              blur: Double, paint: () -> Void) {
        guard spot.opacity > 0.02, spot.scale.width > 0.03 else { return }
        context.saveGState()
        context.setAlpha(spot.opacity)
        context.setShadow(offset: .zero, blur: blur, color: cgColor(colour, glow))
        context.beginTransparencyLayer(auxiliaryInfo: nil)
        context.translateBy(x: spot.point.x, y: spot.point.y)
        context.concatenate(CGAffineTransform(a: 1, b: spot.skew, c: 0, d: 1, tx: 0, ty: 0))
        context.scaleBy(x: spot.scale.width, y: spot.scale.height)
        context.setLineCap(.round)
        context.setLineJoin(.round)
        context.setFillColor(cgColor(colour, 1))
        context.setStrokeColor(cgColor(colour, 1))
        paint()
        context.endTransparencyLayer()
        context.restoreGState()
    }

    private static func paint(_ eye: DropFace.Eye, isRight: Bool, r: Double, time: Double, in context: CGContext) {
        let w = eye.width * r
        let h = eye.height * r
        switch eye.form {
        case .lens:
            let rect = CGRect(x: -w / 2, y: -h / 2, width: w, height: h)
            if eye.lid > 0.001 {
                context.addPath(belowLid(eye, w: w, h: h, isRight: isRight))
                context.clip()
            }
            if eye.cheek > 0.001 {
                let top = h / 2 - eye.cheek * h
                context.addRect(rect.insetBy(dx: -w * 3, dy: -h * 3))
                context.addEllipse(in: CGRect(x: -w * 0.75, y: top, width: w * 1.5, height: h * 1.2))
                context.clip(using: .evenOdd)
            }
            let corner = eye.roundness * min(w, h) / 2
            context.addPath(Path(roundedRect: rect, cornerRadius: corner, style: .continuous).cgPath)
            context.fillPath()
        case .arc:
            context.setLineWidth(max(h * 0.5, 0.5))
            context.addArc(center: CGPoint(x: 0, y: h * 0.45), radius: w / 2, startAngle: .pi, endAngle: 2 * .pi, clockwise: false)
            context.strokePath()
        case .chevron:
            // Pointing inwards: ">" on the left, "<" on the right.
            let tip = isRight ? -1.0 : 1.0
            context.setLineWidth(max(r * 0.065, 0.5))
            context.move(to: CGPoint(x: -tip * w / 2, y: -h / 2))
            context.addLine(to: CGPoint(x: tip * w / 2, y: 0))
            context.addLine(to: CGPoint(x: -tip * w / 2, y: h / 2))
            context.strokePath()
        case .heart:
            context.addPath(heart(w: w, h: h))
            context.fillPath()
        case .spiral:
            let direction = isRight ? -1.0 : 1.0
            context.setLineWidth(max(r * 0.04, 0.5))
            for k in 0...48 {
                let u = Double(k) / 48
                let a = (u * 2.2 * 2 * .pi + time * 6) * direction
                let p = CGPoint(x: cos(a) * w / 2 * u, y: sin(a) * h / 2 * u)
                if k == 0 { context.move(to: p) } else { context.addLine(to: p) }
            }
            context.strokePath()
        }
    }

    /// What a slanted lid leaves to see.
    private static func belowLid(_ eye: DropFace.Eye, w: Double, h: Double, isRight: Bool) -> CGPath {
        let line = -h / 2 + eye.lid * h
        let drop = tan(eye.lidAngle) * w / 2
        let left = isRight ? line + drop : line - drop
        let right = isRight ? line - drop : line + drop
        let slope = (right - left) / w
        let far = w * 3
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -far, y: left + slope * (w / 2 - far)))
        path.addLine(to: CGPoint(x: far, y: left + slope * (w / 2 + far)))
        path.addLine(to: CGPoint(x: far, y: far + h * 3))
        path.addLine(to: CGPoint(x: -far, y: far + h * 3))
        path.closeSubpath()
        return path
    }

    private static func heart(w: Double, h: Double) -> CGPath {
        let path = CGMutablePath()
        for k in 0...40 {
            let a = Double(k) / 40 * 2 * .pi
            let s = sin(a)
            let x = 16 * s * s * s / 32 * w
            let large: Double = 13 * cos(a) - 5 * cos(2 * a)
            let small: Double = 2 * cos(3 * a) + cos(4 * a)
            let up = large - small
            let p = CGPoint(x: x, y: -up / 30 * h + h * 0.05)
            if k == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }

    private static func paint(_ mouth: DropFace.Mouth, r: Double, in context: CGContext) {
        let w = mouth.width * r
        context.setLineWidth(max(r * 0.04, 0.5))
        switch mouth.form {
        case .none:
            break
        case .smile:
            context.move(to: CGPoint(x: -w / 2, y: 0))
            context.addQuadCurve(to: CGPoint(x: w / 2, y: 0), control: CGPoint(x: 0, y: w * 0.55))
            context.strokePath()
        case .frown:
            context.move(to: CGPoint(x: -w / 2, y: w * 0.2))
            context.addQuadCurve(to: CGPoint(x: w / 2, y: w * 0.2), control: CGPoint(x: 0, y: -w * 0.3))
            context.strokePath()
        case .open:
            let h = max(w * mouth.open, w * 0.1)
            context.fillEllipse(in: CGRect(x: -w / 2, y: -h / 2, width: w, height: h))
        }
    }

    private static func cgColor(_ rgb: SIMD3<Double>, _ alpha: Double) -> CGColor {
        CGColor(srgbRed: rgb.x / 255, green: rgb.y / 255, blue: rgb.z / 255, alpha: alpha)
    }
}
