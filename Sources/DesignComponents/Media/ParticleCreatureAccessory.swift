//
//  ParticleCreatureAccessory.swift
//  DesignKit
//
//  What the creature wears (4.12.0): a party hat, a crown, a winter beanie, a taqiya (the Kazakh
//  skullcap, for Nauryz), headphones, round glasses, sunglasses or a sleep mask. Drawn in its own
//  light, as the hand of a gesture is: a soft fill and a thin outline of the mood's colours, ink
//  on a light page, with dots of light along the outline. Put on, the dots leave the sphere and
//  gather into the outline, then the outline and the fill come; taken off, they scatter. A hat
//  sits on the top of the sphere and moves with it (a hop, a tilt, a squash); glasses and masks
//  sit on the eyes and follow the gaze. The compact sphere wears hats only, as a silhouette.
//
//  That is the sphere of particles. A body of glass wears the same things in the round (9.21.0):
//  paper, gold, wool, velvet, plastic, satin, made for each body: CreatureGlassWear.swift. There
//  the avatar wears all eight.
//
//  Seven more and a place for each (9.22.0): a top hat, a scholar's cap, star glasses, a scarf, a
//  bow tie, a cape, a piggy bank beside it. One in each place at once: `accessories:`.
//

import SwiftUI

/// Something `ParticleCreature` wears (4.12.0): `ParticleCreature(accessory: .partyHat)`.
public enum CreatureAccessory: String, CaseIterable, Hashable, Sendable {
    /// A cone with stripes and a pompom, a little askew: a celebration, the New Year.
    case partyHat
    /// Five points with a gem on three: a goal reached.
    case crown
    /// A knitted cap with a turned-up band and a pompom: winter.
    case beanie
    /// A taqiya, the Kazakh skullcap, with an ornament: Nauryz.
    case taqiya
    /// A band over the head and two cups: music, listening.
    case headphones
    /// Round glasses: reading, analysing.
    case glasses
    /// Dark lenses with a glint: summer, cool.
    case sunglasses
    /// A mask over the eyes with closed eyes drawn on it: sleep.
    case sleepMask
    /// A silk hat with a ribbon, a little askew (9.22.0): a month well spent.
    case topHat
    /// A square board with a tassel (9.22.0): learning.
    case scholarCap
    /// Star-shaped glasses (9.22.0): a party, a long streak.
    case starGlasses
    /// A knitted scarf with its ends to the side (9.22.0): winter, with the beanie.
    case scarf
    /// A dotted bow tie (9.22.0): dressed up.
    case bowTie
    /// A cape on a ribbon with a clasp (9.22.0): a hero.
    case cape
    /// A piggy bank that stands beside it (9.22.0): saving. In a body of glass it is alive (9.24.0): it
    /// looks about, takes up the creature's mood, is glad to be petted and catches a coin.
    case piggyBank

    /// Where a thing goes (9.22.0): one in each at once, in the order they are drawn.
    public enum Place: String, CaseIterable, Hashable, Sendable {
        /// Behind it: a cape.
        case back
        /// On the floor beside it; not in the compact style.
        case beside
        /// Under the mouth.
        case neck
        /// On the eyes.
        case face
        /// On the head.
        case head
    }

    public var place: Place { traits.place }

    /// What it brings with it (9.24.0): a movement the creature does by itself while it wears it, and on
    /// `.creatureGesture(.habit(_:), trigger:)`; `nil`: none.
    public var habit: CreatureHabit? { traits.habit }

    /// A hat sits on the head; the rest does not.
    public var isOnHead: Bool { place == .head }

    /// Neither a hat nor on the eyes.
    var isOnBody: Bool { place != .head && place != .face }

    /// What is worn of `things` (9.22.0): one in each place, the later of two, in the order they
    /// are drawn.
    public static func outfit(_ things: [CreatureAccessory]) -> [CreatureAccessory] {
        Place.allCases.compactMap { place in things.last { $0.place == place } }
    }
}

extension CreatureAccessory {
    /// All a thing is besides its two drawings: a new thing is a case, a line here, its shape in
    /// Shaders/CreatureWear.h (`number`) and its outline in `CreatureAccessoryDrawing`.
    struct Traits {
        var place: Place
        /// Its number in Shaders/CreatureWear.h.
        var number: Int
        /// What it sits on.
        var seat: Seat
        /// What it brings the creature to do.
        var habit: CreatureHabit?
        /// How much it swings when the body moves: aside, and up.
        var looseness: SIMD2<Float> = [0, 0]
        /// What it does to the flame's tongue: presses it down, and keeps it to the middle.
        var flamePress: SIMD2<Float> = [0, 0]
        /// What it costs the GPU: 1, or 2.
        var weight = 1
        /// Nothing of the eyes is seen through it.
        var coversEyes = false
        /// How high its top stands over the head it is on, in that head's radius: the words go over it.
        var top: Float = 1
        /// It lives (CreatureCompanion.swift).
        var isAlive = false
    }

    /// Where it sits, and the ball round all of it, in what it sits on: the middle's height and the
    /// radius, so a pixel beside it costs nothing.
    enum Seat {
        /// On the head: which of the body's balls (`CreatureGlassKind.Fit`), and the ball round it.
        case cone(middle: Float, reach: Float)
        case crown(middle: Float, reach: Float)
        case skullcap(middle: Float, reach: Float)
        case hat(middle: Float, reach: Float)
        case cap(middle: Float, reach: Float)
        /// Over the head and at its sides.
        case ears
        /// Round the eyes: how far past the face's ball it reaches.
        case eyes(past: Float)
        /// Under the mouth: how far under the neck its middle is, and how far it reaches past it.
        case neck(under: Float, past: Float)
        case back
        /// On the floor beside it.
        case floor
    }

    var traits: Traits {
        let presses: SIMD2<Float> = [1, 1]
        switch self {
        case .partyHat:
            return Traits(place: .head, number: 0, seat: .cone(middle: 1.12, reach: 0.82), habit: .bounce,
                          looseness: [1.2, 1], flamePress: presses, top: 1.60)
        case .crown:
            return Traits(place: .head, number: 1, seat: .crown(middle: 1.12, reach: 0.82), habit: .pose,
                          looseness: [0.9, 1], flamePress: [0, 0.8], top: 1.36)
        case .beanie:
            return Traits(place: .head, number: 2, seat: .cap(middle: 0.92, reach: 1.16), habit: .shiver,
                          looseness: [0.35, 0.3], flamePress: presses, top: 1.52)
        case .taqiya:
            return Traits(place: .head, number: 3, seat: .skullcap(middle: 1.12, reach: 0.82), habit: .bow,
                          looseness: [0.7, 0.8], flamePress: presses, top: 1.24)
        case .headphones:
            return Traits(place: .head, number: 4, seat: .ears, habit: .groove,
                          looseness: [0.3, 0.35], flamePress: [0.75, 0.8])
        case .glasses:
            return Traits(place: .face, number: 5, seat: .eyes(past: 0.16), habit: .peer, looseness: [0, 0.35])
        case .sunglasses:
            return Traits(place: .face, number: 6, seat: .eyes(past: 0.16), habit: .pose, looseness: [0, 0.35],
                          coversEyes: true)
        case .sleepMask:
            return Traits(place: .face, number: 7, seat: .eyes(past: 0.16), coversEyes: true)
        case .topHat:
            return Traits(place: .head, number: 8, seat: .hat(middle: 1.16, reach: 0.92), habit: .doff,
                          looseness: [1, 1], flamePress: presses, top: 1.58)
        case .scholarCap:
            return Traits(place: .head, number: 9, seat: .skullcap(middle: 0.98, reach: 1.13), habit: .peer,
                          looseness: [0.7, 0.8], flamePress: presses, top: 1.22)
        case .starGlasses:
            // The stars' tips go a little further out than round frames.
            return Traits(place: .face, number: 10, seat: .eyes(past: 0.20), habit: .pose, looseness: [0, 0.35])
        case .scarf:
            return Traits(place: .neck, number: 11, seat: .neck(under: 0.12, past: 0.40), habit: .shiver)
        case .bowTie:
            return Traits(place: .neck, number: 12, seat: .neck(under: 0, past: 0.26), habit: .bow, looseness: [0.6, 0])
        case .cape:
            return Traits(place: .back, number: 13, seat: .back, habit: .pose, looseness: [0.8, 0.2], weight: 2)
        case .piggyBank:
            return Traits(place: .beside, number: 14, seat: .floor, habit: .glance, isAlive: true)
        }
    }

    /// Lifted by `CreatureHabit.doff`: a hat, not headphones.
    var isHat: Bool {
        if case .ears = traits.seat { return false }
        return place == .head
    }
}

enum CreatureAccessoryMetrics {
    /// Putting it on: the dots gather over `wear`, the last leaving `spread` after the first;
    /// taking it off: the dots scatter over `shed`.
    static let wear: Double = 0.9
    static let spread: Double = 0.35
    static let flight: Double = 0.45
    static let shed: Double = 0.6
    /// About one dot this far apart along the outline, in the sphere's radius.
    static let dotSpacing: Double = 0.085
    /// The fill once formed (as the hand's), and the solid parts': a pompom, the gems, the cups.
    static let inkFill: Double = 0.26
    static let lightFill: Double = 0.16
    static let inkSolid: Double = 0.6
    /// A hand's fill on a body of glass (9.18.0): solid.
    static let clothFill: Double = 0.96
    static let lightSolid: Double = 0.42
    /// A hat's brim, in the outline's radius above the centre, and the avatar's hat's size.
    static let brim: Double = 0.86
    static let compactHat: Double = 0.8
}

/// The drawing of an accessory: polylines in its own units round its origin, y down. A hat's
/// units are the sphere's outline radius, its origin the sphere's centre, and so are those of what
/// is round the neck, behind and beside; a face piece's are the
/// face's radius, its origin the face's anchor, so it follows the eyes.
struct CreatureAccessoryDrawing {
    /// Outlined, with a soft fill when closed.
    var shapes: [[CGPoint]] = []
    /// Lines with no fill.
    var lines: [[CGPoint]] = []
    /// Filled strongly: pompoms, gems, ear cups, dark lenses, the mask.
    var solids: [[CGPoint]] = []
    /// Lines drawn over the solids: the closed eyes on the mask, a glint.
    var marks: [[CGPoint]] = []

    /// The shape of `accessory`; a face piece is fitted to `face`'s eyes (in face units).
    static func of(_ accessory: CreatureAccessory, face: CreatureFace) -> CreatureAccessoryDrawing {
        var d = CreatureAccessoryDrawing()
        switch accessory {
        case .partyHat:
            // A cone askew on the top of the head, two stripes, a pompom on its tip.
            let pivot = CGPoint(x: 0, y: -0.86)
            let turn = -0.16
            let left = CGPoint(x: -0.4, y: -0.84)
            let right = CGPoint(x: 0.4, y: -0.84)
            let apex = CGPoint(x: 0.06, y: -1.3)
            var cone = [left, apex, right]
            cone += arc(center: CGPoint(x: 0, y: -0.84), rx: 0.4, ry: 0.07, from: 0, to: .pi, steps: 10)
            d.shapes = [rotate(cone, by: turn, around: pivot)]
            for s in [0.3, 0.6] {
                let a = lerp(left, apex, s)
                let b = lerp(right, apex, s - 0.08)
                d.lines.append(rotate([a, b], by: turn, around: pivot))
            }
            let tip = rotate([apex], by: turn, around: pivot)[0]
            d.solids = [circle(center: tip, radius: 0.075)]
        case .crown:
            let base = arc(center: CGPoint(x: 0, y: -0.86), rx: 0.44, ry: 0.05, from: 0, to: .pi, steps: 8)
            let top: [CGPoint] = [
                CGPoint(x: -0.44, y: -0.86), CGPoint(x: -0.46, y: -1.26), CGPoint(x: -0.23, y: -1.06),
                CGPoint(x: 0, y: -1.32), CGPoint(x: 0.23, y: -1.06), CGPoint(x: 0.46, y: -1.26),
                CGPoint(x: 0.44, y: -0.86),
            ]
            d.shapes = [top + base]
            d.lines = [[CGPoint(x: -0.44, y: -0.97), CGPoint(x: 0.44, y: -0.97)]]
            d.solids = [
                circle(center: CGPoint(x: -0.46, y: -1.26), radius: 0.045),
                circle(center: CGPoint(x: 0, y: -1.32), radius: 0.05),
                circle(center: CGPoint(x: 0.46, y: -1.26), radius: 0.045),
            ]
        case .beanie:
            var dome = arc(center: CGPoint(x: 0, y: -0.8), rx: 0.64, ry: 0.42, from: .pi, to: 2 * .pi, steps: 18)
            dome.append(CGPoint(x: 0.64, y: -0.8))
            d.shapes = [
                dome,
                roundedRect(CGRect(x: -0.7, y: -0.9, width: 1.4, height: 0.2), radius: 0.08),
            ]
            d.lines = [-0.36, 0, 0.36].map { [CGPoint(x: $0, y: -0.87), CGPoint(x: $0, y: -0.73)] }
            d.solids = [circle(center: CGPoint(x: 0, y: -1.27), radius: 0.09)]
        case .taqiya:
            // A round skullcap on the crown of the head: a low dome, a zigzag ornament round it
            // and a small four-pointed star in front.
            var cap = arc(center: CGPoint(x: 0, y: -0.86), rx: 0.52, ry: 0.34, from: .pi, to: 2 * .pi, steps: 18)
            cap += arc(center: CGPoint(x: 0, y: -0.86), rx: 0.52, ry: 0.05, from: 0, to: .pi, steps: 10)
            d.shapes = [cap]
            d.lines = [(0...8).map { k in
                let x = -0.4 + Double(k) * 0.1
                let rim = -0.86 - 0.34 * (1 - (x / 0.52) * (x / 0.52)).squareRoot()
                return CGPoint(x: x, y: rim + (k.isMultiple(of: 2) ? 0.1 : 0.17))
            }]
            d.solids = [[
                CGPoint(x: 0, y: -1.1), CGPoint(x: 0.02, y: -1.07), CGPoint(x: 0.05, y: -1.05), CGPoint(x: 0.02, y: -1.03),
                CGPoint(x: 0, y: -1.0), CGPoint(x: -0.02, y: -1.03), CGPoint(x: -0.05, y: -1.05), CGPoint(x: -0.02, y: -1.07),
            ]]
        case .headphones:
            let outer = arc(center: .zero, rx: 1.1, ry: 1.1, from: -.pi * 0.9, to: -.pi * 0.1, steps: 24)
            let inner = arc(center: .zero, rx: 1.03, ry: 1.03, from: -.pi * 0.1, to: -.pi * 0.9, steps: 24)
            d.shapes = [outer + inner]
            d.solids = [-1.0, 1.0].map { side in
                rotate(roundedRect(CGRect(x: side - 0.12, y: -0.5, width: 0.24, height: 0.44), radius: 0.1),
                       by: 0.22 * side, around: CGPoint(x: side, y: -0.28))
            }
        case .glasses:
            let l = CGPoint(x: face.left.x, y: face.left.y)
            let r = CGPoint(x: face.right.x, y: face.right.y)
            let lens = 0.2
            d.shapes = [circle(center: l, radius: lens), circle(center: r, radius: lens)]
            d.lines = [
                arc(center: CGPoint(x: (l.x + r.x) / 2, y: (l.y + r.y) / 2 - 0.01), rx: (r.x - l.x) / 2 - lens, ry: 0.05,
                    from: .pi, to: 2 * .pi, steps: 8),
                [CGPoint(x: l.x - lens, y: l.y - 0.03), CGPoint(x: l.x - lens - 0.2, y: l.y - 0.07)],
                [CGPoint(x: r.x + lens, y: r.y - 0.03), CGPoint(x: r.x + lens + 0.2, y: r.y - 0.07)],
            ]
        case .sunglasses:
            let lenses = [face.left, face.right].map { eye -> [CGPoint] in
                let c = CGPoint(x: eye.x, y: eye.y + 0.01)
                return [
                    CGPoint(x: c.x - 0.22, y: c.y - 0.13), CGPoint(x: c.x + 0.22, y: c.y - 0.13),
                    CGPoint(x: c.x + 0.17, y: c.y + 0.11), CGPoint(x: c.x - 0.17, y: c.y + 0.11),
                ]
            }
            d.solids = lenses
            d.lines = [[lenses[0][0], lenses[1][1]]]
            d.marks = lenses.map { lens in
                [lerp(lens[0], lens[3], 0.25).offset(0.08, 0), lerp(lens[0], lens[3], 0.6).offset(0.03, 0)]
            }
        case .sleepMask:
            let y = (face.left.y + face.right.y) / 2
            let half = max(face.right.x - face.left.x, 0.3) / 2 + 0.2
            let cx = (face.left.x + face.right.x) / 2
            var mask = arc(center: CGPoint(x: cx, y: y), rx: half, ry: 0.19, from: .pi, to: 2 * .pi, steps: 16)
            mask += [CGPoint(x: cx + half * 0.55, y: y + 0.16), CGPoint(x: cx, y: y + 0.09), CGPoint(x: cx - half * 0.55, y: y + 0.16)]
            d.solids = [mask]
            d.lines = [
                [CGPoint(x: cx - half, y: y - 0.02), CGPoint(x: cx - half - 0.22, y: y - 0.08)],
                [CGPoint(x: cx + half, y: y - 0.02), CGPoint(x: cx + half + 0.22, y: y - 0.08)],
            ]
            // Closed eyes drawn on it, with lashes.
            for eye in [face.left, face.right] {
                let c = CGPoint(x: eye.x, y: y + 0.01)
                d.marks.append(arc(center: c, rx: 0.1, ry: 0.06, from: 0, to: .pi, steps: 8))
                for k in [-1.0, 0, 1] {
                    let foot = CGPoint(x: c.x + k * 0.065, y: c.y + 0.05)
                    d.marks.append([foot, foot.offset(k * 0.03, 0.05)])
                }
            }
        case .topHat:
            let pivot = CGPoint(x: 0, y: -0.88)
            let turn = 0.12
            var tall = [CGPoint(x: -0.29, y: -0.9), CGPoint(x: -0.32, y: -1.34)]
            tall += arc(center: CGPoint(x: 0, y: -1.34), rx: 0.32, ry: 0.04, from: .pi, to: 2 * .pi, steps: 8)
            tall.append(CGPoint(x: 0.29, y: -0.9))
            let brim = arc(center: CGPoint(x: 0, y: -0.88), rx: 0.5, ry: 0.075, from: 0, to: 2 * .pi, steps: 24)
            d.shapes = [rotate(tall, by: turn, around: pivot), rotate(Array(brim.dropLast()), by: turn, around: pivot)]
            d.solids = [rotate([
                CGPoint(x: -0.29, y: -0.94), CGPoint(x: -0.3, y: -1.04), CGPoint(x: 0.3, y: -1.04), CGPoint(x: 0.29, y: -0.94),
            ], by: turn, around: pivot)]
        case .scholarCap:
            let board = [
                CGPoint(x: 0, y: -1.3), CGPoint(x: 0.66, y: -1.14), CGPoint(x: 0, y: -0.98), CGPoint(x: -0.66, y: -1.14),
            ]
            var cap = [CGPoint(x: -0.42, y: -1.08), CGPoint(x: 0, y: -0.98), CGPoint(x: 0.42, y: -1.08)]
            cap += arc(center: CGPoint(x: 0, y: -0.84), rx: 0.42, ry: 0.06, from: 0, to: .pi, steps: 10)
            d.shapes = [board, cap]
            d.lines = [[CGPoint(x: 0, y: -1.14), CGPoint(x: 0.5, y: -1.1), CGPoint(x: 0.5, y: -0.88)]]
            d.solids = [roundedRect(CGRect(x: 0.46, y: -0.9, width: 0.08, height: 0.14), radius: 0.03)]
        case .starGlasses:
            let l = CGPoint(x: face.left.x, y: face.left.y)
            let r = CGPoint(x: face.right.x, y: face.right.y)
            let reach = 0.25
            d.shapes = [star(center: l, radius: reach), star(center: r, radius: reach)]
            d.lines = [
                [CGPoint(x: l.x + reach * 0.62, y: l.y - 0.03), CGPoint(x: r.x - reach * 0.62, y: r.y - 0.03)],
                [CGPoint(x: l.x - reach * 0.95, y: l.y - 0.07), CGPoint(x: l.x - reach - 0.18, y: l.y - 0.09)],
                [CGPoint(x: r.x + reach * 0.95, y: r.y - 0.07), CGPoint(x: r.x + reach + 0.18, y: r.y - 0.09)],
            ]
        case .scarf:
            var band = arc(center: CGPoint(x: 0, y: 0.5), rx: 0.86, ry: 0.13, from: .pi, to: 0, steps: 18)
            band += arc(center: CGPoint(x: 0, y: 0.68), rx: 0.78, ry: 0.16, from: 0, to: .pi, steps: 18)
            let knot = CGPoint(x: -0.42, y: 0.72)
            func end(_ size: CGSize, _ turn: Double) -> [CGPoint] {
                let strip = CGRect(x: knot.x - size.width / 2, y: knot.y, width: size.width, height: size.height)
                return rotate(roundedRect(strip, radius: 0.03), by: turn, around: knot)
            }
            d.shapes = [band, end(CGSize(width: 0.2, height: 0.44), 0.2), end(CGSize(width: 0.2, height: 0.34), -0.2)]
            d.solids = [circle(center: knot, radius: 0.1)]
        case .bowTie:
            let y = 0.7
            d.shapes = [-1.0, 1.0].map { (side: Double) -> [CGPoint] in
                [CGPoint(x: side * 0.03, y: y - 0.04), CGPoint(x: side * 0.32, y: y - 0.17),
                 CGPoint(x: side * 0.36, y: y), CGPoint(x: side * 0.32, y: y + 0.17), CGPoint(x: side * 0.03, y: y + 0.04)]
            }
            d.lines = [
                arc(center: CGPoint(x: 0, y: 0.58), rx: 0.8, ry: 0.12, from: .pi, to: .pi * 0.64, steps: 6),
                arc(center: CGPoint(x: 0, y: 0.58), rx: 0.8, ry: 0.12, from: .pi * 0.36, to: 0, steps: 6),
            ]
            d.solids = [circle(center: CGPoint(x: 0, y: y), radius: 0.06)]
        case .cape:
            let wing: [(Double, Double)] = [
                (0.86, -0.52), (1.02, -0.2), (1.14, 0.3), (1.34, 0.98), (1.18, 0.88), (1.04, 0.96), (0.88, 0.84),
                (0.62, 0.86), (0.82, 0.6), (0.97, 0.26), (1.0, -0.06),
            ]
            d.shapes = [-1.0, 1.0].map { (side: Double) -> [CGPoint] in wing.map { CGPoint(x: side * $0.0, y: $0.1) } }
            d.lines = [arc(center: CGPoint(x: 0, y: 0.6), rx: 0.8, ry: 0.13, from: .pi, to: 0, steps: 18)]
            d.solids = [circle(center: CGPoint(x: 0, y: 0.73), radius: 0.06)]
        case .piggyBank:
            let c = CGPoint(x: 1.14, y: 0.78)
            let legs = [-0.1, 0.1].map { roundedRect(CGRect(x: c.x + $0 - 0.035, y: c.y + 0.13, width: 0.07, height: 0.1), radius: 0.03) }
            let ears = [-1.0, 1.0].map { (side: Double) -> [CGPoint] in
                [CGPoint(x: c.x + side * 0.15, y: c.y - 0.13), CGPoint(x: c.x + side * 0.17, y: c.y - 0.25),
                 CGPoint(x: c.x + side * 0.06, y: c.y - 0.17)]
            }
            d.shapes = [oval(center: c, rx: 0.21, ry: 0.18)] + legs + ears
            d.lines = [[CGPoint(x: c.x, y: c.y - 0.2), CGPoint(x: c.x, y: c.y - 0.31)]]
            d.solids = [
                oval(center: CGPoint(x: c.x, y: c.y + 0.03), rx: 0.075, ry: 0.055),
                circle(center: CGPoint(x: c.x - 0.1, y: c.y - 0.04), radius: 0.018),
                circle(center: CGPoint(x: c.x + 0.1, y: c.y - 0.04), radius: 0.018),
            ]
        }
        return d
    }

    /// Points along the outlines and lines about `spacing` apart, for the dots of light.
    func dots(spacing: Double) -> [CGPoint] {
        var points: [CGPoint] = []
        for path in shapes.map({ $0 + [$0[0]] }) + lines {
            var carry = 0.0
            for (a, b) in zip(path, path.dropFirst()) {
                let length = hypot(b.x - a.x, b.y - a.y)
                var s = carry
                while s < length {
                    points.append(Self.lerp(a, b, s / length))
                    s += spacing
                }
                carry = s - length
            }
        }
        return points
    }

    // MARK: Geometry helpers

    static func lerp(_ a: CGPoint, _ b: CGPoint, _ s: Double) -> CGPoint {
        CGPoint(x: a.x + (b.x - a.x) * s, y: a.y + (b.y - a.y) * s)
    }

    private static func arc(center: CGPoint, rx: Double, ry: Double, from: Double, to: Double, steps: Int) -> [CGPoint] {
        (0...steps).map { k in
            let a = from + (to - from) * Double(k) / Double(steps)
            return CGPoint(x: center.x + rx * cos(a), y: center.y + ry * sin(a))
        }
    }

    private static func circle(center: CGPoint, radius: Double) -> [CGPoint] {
        Array(arc(center: center, rx: radius, ry: radius, from: 0, to: 2 * .pi, steps: 20).dropLast())
    }

    private static func oval(center: CGPoint, rx: Double, ry: Double) -> [CGPoint] {
        Array(arc(center: center, rx: rx, ry: ry, from: 0, to: 2 * .pi, steps: 20).dropLast())
    }

    private static func star(center: CGPoint, radius: Double) -> [CGPoint] {
        (0..<10).map { k in
            let a = -Double.pi / 2 + Double(k) * .pi / 5
            let r = k.isMultiple(of: 2) ? radius : radius * 0.6
            return CGPoint(x: center.x + r * cos(a), y: center.y + r * sin(a))
        }
    }

    private static func roundedRect(_ rect: CGRect, radius: Double) -> [CGPoint] {
        let r = min(radius, Double(min(rect.width, rect.height)) / 2)
        let corners: [(CGPoint, Double)] = [
            (CGPoint(x: rect.maxX - r, y: rect.minY + r), -.pi / 2),
            (CGPoint(x: rect.maxX - r, y: rect.maxY - r), 0),
            (CGPoint(x: rect.minX + r, y: rect.maxY - r), .pi / 2),
            (CGPoint(x: rect.minX + r, y: rect.minY + r), .pi),
        ]
        return corners.flatMap { corner, start in
            arc(center: corner, rx: r, ry: r, from: start, to: start + .pi / 2, steps: 4)
        }
    }

    private static func rotate(_ points: [CGPoint], by angle: Double, around pivot: CGPoint) -> [CGPoint] {
        let c = cos(angle)
        let s = sin(angle)
        return points.map { p in
            let x = p.x - pivot.x
            let y = p.y - pivot.y
            return CGPoint(x: pivot.x + x * c - y * s, y: pivot.y + x * s + y * c)
        }
    }
}

private extension CGPoint {
    func offset(_ dx: Double, _ dy: Double) -> CGPoint {
        CGPoint(x: x + dx, y: y + dy)
    }
}
