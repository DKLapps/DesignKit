//
//  TrophyModelGeometry.swift
//  DesignKit
//
//  The meshes of the 3D medal and cup (the owner's ask of 2026-12-17, the only way they are
//  drawn since 2026-12-20). They are built in code, so the package carries no model files: a
//  coin turned on a lathe, the cup's outline from `TrophyCupGeometry` turned round its axis with
//  flutes cut into the bowl, its handles swept along `TrophyCupGeometry.handleCurve`. Plain
//  arrays here, so the tests can check them; the live renderer and the still one draw them.
//

import Foundation
import simd

/// A triangle mesh as plain arrays: positions, normals, texture coordinates, indices.
struct TrophyMeshData {
    var positions: [SIMD3<Float>] = []
    var normals: [SIMD3<Float>] = []
    var uvs: [SIMD2<Float>] = []
    var indices: [UInt32] = []

    var triangleCount: Int { indices.count / 3 }

    mutating func append(_ other: TrophyMeshData) {
        let base = UInt32(positions.count)
        positions += other.positions
        normals += other.normals
        uvs += other.uvs
        indices += other.indices.map { $0 + base }
    }

    /// A grid of `rows` × `columns` points joined into triangles. Normals come from `normal`, or
    /// from the neighbouring points (the cross of the step down the rows and the step along the
    /// columns); a point where the grid closes to a single point, such as on a lathe's axis, takes
    /// the mean normal of the next row. `wraps`: the last column repeats the first (a lathe's
    /// seam), so its neighbours run round. Texture coordinates run 0…1 left to right and 1…0
    /// down the rows.
    static func grid(
        rows: Int,
        columns: Int,
        wraps: Bool,
        point: (Int, Int) -> SIMD3<Float>,
        normal: ((Int, Int) -> SIMD3<Float>)? = nil,
        shading: ((Int, Int) -> SIMD3<Float>)? = nil
    ) -> TrophyMeshData {
        precondition(rows >= 2 && columns >= 2)
        var mesh = TrophyMeshData()
        mesh.positions.reserveCapacity(rows * columns)
        for i in 0..<rows {
            for j in 0..<columns {
                mesh.positions.append(point(i, j))
            }
        }
        // The surface the normals come from: the mesh itself, or a finer one (`shading`) whose
        // detail only the light shows, as flutes cut into a bowl that stays round at its edge.
        var surface = mesh.positions
        if let shading {
            surface = []
            surface.reserveCapacity(rows * columns)
            for i in 0..<rows {
                for j in 0..<columns {
                    surface.append(shading(i, j))
                }
            }
        }
        func at(_ i: Int, _ j: Int) -> SIMD3<Float> { surface[i * columns + j] }

        var normals = [SIMD3<Float>](repeating: .zero, count: rows * columns)
        var degenerate = Set<Int>()
        for i in 0..<rows {
            for j in 0..<columns {
                let index = i * columns + j
                if let normal {
                    normals[index] = simd_normalize(normal(i, j))
                    continue
                }
                let down = at(min(i + 1, rows - 1), j) - at(max(i - 1, 0), j)
                let previous = wraps ? (j == 0 ? columns - 2 : j - 1) : max(j - 1, 0)
                let next = wraps ? (j == columns - 1 ? 1 : j + 1) : min(j + 1, columns - 1)
                let along = at(i, next) - at(i, previous)
                let cross = simd_cross(down, along)
                let length = simd_length(cross)
                if length > 1e-10 {
                    normals[index] = cross / length
                } else {
                    degenerate.insert(i)
                }
            }
        }
        for i in degenerate {
            let neighbour = i + 1 < rows && !degenerate.contains(i + 1) ? i + 1 : i - 1
            guard neighbour >= 0, neighbour < rows else { continue }
            var sum = SIMD3<Float>.zero
            for j in 0..<columns { sum += normals[neighbour * columns + j] }
            let mean = simd_length(sum) > 1e-6 ? simd_normalize(sum) : SIMD3<Float>(0, 1, 0)
            for j in 0..<columns { normals[i * columns + j] = mean }
        }
        mesh.normals = normals

        mesh.uvs.reserveCapacity(rows * columns)
        for i in 0..<rows {
            for j in 0..<columns {
                mesh.uvs.append(SIMD2(Float(j) / Float(columns - 1), 1 - Float(i) / Float(rows - 1)))
            }
        }

        mesh.indices.reserveCapacity((rows - 1) * (columns - 1) * 6)
        for i in 0..<(rows - 1) {
            for j in 0..<(columns - 1) {
                let a = UInt32(i * columns + j)
                let b = UInt32((i + 1) * columns + j)
                let c = b + 1
                let d = a + 1
                mesh.indices += [a, b, c, a, c, d]
            }
        }
        return mesh
    }

    /// A profile turned round the upright axis. Each point is (distance from the axis, height);
    /// walked with the solid on its left (down the outside, inwards along a bottom), the normals
    /// face out. `shading` reshapes a point at a turn for the light only (flutes): (distance,
    /// height, angle) → distance; the mesh keeps the profile. Angle 0 faces +z, the viewer.
    static func lathe(
        _ profile: [SIMD2<Float>],
        segments: Int,
        shading: ((Float, Float, Float) -> Float)? = nil
    ) -> TrophyMeshData {
        func point(_ i: Int, _ j: Int, _ radius: ((Float, Float, Float) -> Float)?) -> SIMD3<Float> {
            let angle = 2 * Float.pi * Float(j) / Float(segments)
            let p = profile[i]
            let r = radius?(p.x, p.y, angle) ?? p.x
            return SIMD3(r * sin(angle), p.y, r * cos(angle))
        }
        return grid(rows: profile.count, columns: segments + 1, wraps: true,
                    point: { point($0, $1, nil) },
                    shading: shading.map { radius -> (Int, Int) -> SIMD3<Float> in { i, j in point(i, j, radius) } })
    }

    /// A piece of a surface of revolution facing the viewer, for a decal: `halfAngle` either side
    /// of the front, from height `top` down to `bottom`, at `radius(height)` from the axis.
    static func patch(
        rows: Int,
        columns: Int,
        halfAngle: Float,
        top: Float,
        bottom: Float,
        radius: (Float) -> Float
    ) -> TrophyMeshData {
        grid(rows: rows, columns: columns, wraps: false) { i, j in
            let y = top + (bottom - top) * Float(i) / Float(rows - 1)
            let angle = -halfAngle + 2 * halfAngle * Float(j) / Float(columns - 1)
            let r = radius(y)
            return SIMD3(r * sin(angle), y, r * cos(angle))
        }
    }

    /// A round tube along a curve that lies in the x-y plane.
    static func tube(along curve: [SIMD3<Float>], radius: Float, sides: Int) -> TrophyMeshData {
        let binormal = SIMD3<Float>(0, 0, 1)
        let frames: [SIMD3<Float>] = curve.indices.map { i in
            let tangent = simd_normalize(curve[min(i + 1, curve.count - 1)] - curve[max(i - 1, 0)])
            return simd_normalize(simd_cross(binormal, tangent))
        }
        func direction(_ i: Int, _ j: Int) -> SIMD3<Float> {
            let phi = 2 * Float.pi * Float(j) / Float(sides)
            return cos(phi) * frames[i] + sin(phi) * binormal
        }
        return grid(rows: curve.count, columns: sides + 1, wraps: true,
                    point: { i, j in curve[i] + radius * direction(i, j) },
                    normal: { i, j in direction(i, j) })
    }
}

/// The two objects' shapes in model units: each fits a box one unit high and wide, centred on
/// the origin, y up, the front facing +z.
enum TrophyModelGeometry {
    // MARK: Coin

    /// The coin's half thickness, the face's recess under the rim, the face's and the rim's
    /// inner radius; the coin's radius is 0.5.
    static let coinHalfThickness: Float = Float(UnlockMedalMetrics.thickness) / 2
    static let coinRecess: Float = 0.012
    static let coinField: Float = 0.40
    static let coinRimInner: Float = 0.5 - Float(UnlockMedalMetrics.rimWidth)
    /// Turns round the coin's axis: smooth enough for its rim's light.
    static let coinSegments = 48

    /// The coin turned round its own axis (y here; the model stands it up to face the viewer),
    /// in sections that meet at an edge: the face, the bevel to the rim, the rounded rim and
    /// milled edge, the back's bevel, the back with rings turned into it.
    static func coinSections() -> [[SIMD2<Float>]] {
        let h = coinHalfThickness
        let face = h - coinRecess
        let rim = coinRimInner
        let back: [SIMD2<Float>] = (0...30).map { step in
            let r = coinField * (1 - Float(step) / 30)
            // Five rings turned into the metal, every 0.08.
            let ring = pow(max(0, cos(r * 2 * .pi / 0.08)), 2)
            return SIMD2(r, -face + 0.0025 * ring)
        }
        return [
            [SIMD2(0, face), SIMD2(coinField / 2, face), SIMD2(coinField, face)],
            [SIMD2(coinField, face), SIMD2(rim, h)],
            [
                SIMD2(rim, h), SIMD2(0.47, h), SIMD2(0.488, h - 0.006), SIMD2(0.498, h - 0.018), SIMD2(0.5, h - 0.03),
                SIMD2(0.5, -h + 0.03), SIMD2(0.498, -h + 0.018), SIMD2(0.488, -h + 0.006), SIMD2(0.47, -h), SIMD2(rim, -h),
            ],
            [SIMD2(rim, -h), SIMD2(coinField, -face)],
            back,
        ]
    }

    static func coin() -> TrophyMeshData {
        var mesh = TrophyMeshData()
        for section in coinSections() {
            mesh.append(.lathe(section, segments: coinSegments))
        }
        return mesh
    }

    /// The square the symbol is struck in, on the face just above the metal, in the coin's own
    /// frame (its axis y, the symbol's top towards -z, which faces up once the coin stands).
    static func coinSymbol() -> TrophyMeshData {
        let half = Float(UnlockMedalMetrics.symbolScale) / 2
        let y = coinHalfThickness - coinRecess + 0.002
        return .grid(rows: 2, columns: 2, wraps: false, point: { i, j in
            SIMD3(j == 0 ? -half : half, y, i == 0 ? -half : half)
        }, normal: { _, _ in SIMD3(0, 1, 0) })
    }

    // MARK: Cup

    /// Turns round the cup's axis: four to a flute. The flutes are in the light only (the
    /// normals), not the mesh, so the cup is about 10 000 triangles (111 000 in build 215).
    static let cupSegments = TrophyCupMetrics.flutes * 4
    /// Steps down the outline and the inside, in fractions of the cup's height.
    static let cupStep: Double = 0.014
    static let cupInsideStep: Double = 0.02
    /// Where the outline jumps: the knot, the foot's steps, the plinth.
    static let cupBreaks: [Double] = [0.50, 0.56, 0.70, 0.75, TrophyCupGeometry.plinthTop, 0.83]
    /// How deep a flute is cut, against the bowl's radius.
    static let fluteDepth: Float = 0.035

    /// A height in `TrophyCupGeometry`'s fractions (0 the top, 1 the foot) as a model height.
    static func modelY(_ y: Double) -> Float { Float(0.5 - y) }

    /// The bowl's inside: round, open at the rim, a little inside the outside.
    static func innerRadius(at y: Double) -> Double {
        let top = 0.10
        guard y > top else { return 0.28 }
        let t = (y - top) / 0.32
        return 0.28 * max(0, 1 - t * t).squareRoot()
    }

    struct CupSections {
        /// Up the inside of the bowl and over its lip.
        var inside: [[SIMD2<Float>]]
        /// Down the outside to the plinth: the bowl (fluted), the knot, the stem, the foot.
        var outside: [[SIMD2<Float>]]
        /// The plinth's top, its sides and its bottom.
        var plinth: [[SIMD2<Float>]]
    }

    static func cupSections() -> CupSections {
        func point(_ r: Double, _ y: Double) -> SIMD2<Float> { SIMD2(Float(r), modelY(y)) }
        let rimTop = TrophyCupGeometry.rimTop
        let bottom = TrophyCupGeometry.bottom

        // The inside, from its floor up to the lip, then over the lip to the outside.
        let floor = 0.42
        var inside: [SIMD2<Float>] = stride(from: floor, to: rimTop, by: -cupInsideStep).map { point(innerRadius(at: $0), $0) }
        inside.append(point(innerRadius(at: rimTop), rimTop))
        let lipOuter = TrophyCupGeometry.radius(at: rimTop)
        let lip = [point(innerRadius(at: rimTop), rimTop), point(0.29, rimTop - 0.008),
                   point(0.302, rimTop - 0.008), point(lipOuter, rimTop)]

        // The outside, in sections split where the outline jumps.
        var sections: [[SIMD2<Float>]] = []
        var current: [SIMD2<Float>] = []
        var ys = Array(stride(from: rimTop, to: bottom, by: cupStep)).filter { y in
            !cupBreaks.contains { abs($0 - y) < cupStep / 2 }
        }
        ys += cupBreaks + [bottom]
        ys.sort()
        for y in ys {
            if cupBreaks.contains(y) {
                let before = TrophyCupGeometry.radius(at: y - 1e-7)
                let after = TrophyCupGeometry.radius(at: y)
                if abs(before - after) > 0.002 {
                    current.append(point(before, y))
                    sections.append(current)
                    sections.append([point(before, y), point(after, y)])
                    current = [point(after, y)]
                    continue
                }
            }
            current.append(point(TrophyCupGeometry.radius(at: y), y))
        }
        sections.append(current)
        sections.append([point(TrophyCupGeometry.radius(at: bottom), bottom), point(0, bottom)])

        // The plinth is everything from its top down.
        let plinthTop = modelY(TrophyCupGeometry.plinthTop)
        let isPlinth: ([SIMD2<Float>]) -> Bool = { section in
            let mean = section.map(\.y).reduce(0, +) / Float(section.count)
            return mean <= plinthTop + 1e-4
        }
        return CupSections(inside: [inside, lip],
                           outside: sections.filter { !isPlinth($0) },
                           plinth: sections.filter(isPlinth))
    }

    /// The flutes cut down the bowl: shallow grooves between `fluteTop` and `fluteBottom`,
    /// deepest halfway down.
    static func fluted(radius: Float, y: Float, angle: Float) -> Float {
        let top = modelY(TrophyCupMetrics.fluteTop)
        let bottom = modelY(TrophyCupMetrics.fluteBottom)
        guard y <= top, y >= bottom else { return radius }
        let along = sin(.pi * (top - y) / (top - bottom))
        let groove = pow(max(0, cos(Float(TrophyCupMetrics.flutes) * angle)), 2)
        return radius * (1 - fluteDepth * along * groove)
    }

    /// The cup's metal: inside, lip, outside with flutes, handles.
    static func cupMetal() -> TrophyMeshData {
        let sections = cupSections()
        var mesh = TrophyMeshData()
        for section in sections.inside {
            mesh.append(.lathe(section, segments: cupSegments))
        }
        for section in sections.outside {
            mesh.append(.lathe(section, segments: cupSegments, shading: fluted))
        }
        for side in [Float(1), -1] {
            let curve = TrophyCupGeometry.handleCurve(steps: 16).map { SIMD3(side * Float($0.rho), modelY($0.y), 0) }
            mesh.append(.tube(along: curve, radius: Float(TrophyCupMetrics.handleWidth) / 2, sides: 8))
        }
        return mesh
    }

    static func cupPlinth() -> TrophyMeshData {
        var mesh = TrophyMeshData()
        for section in cupSections().plinth {
            mesh.append(.lathe(section, segments: cupSegments))
        }
        return mesh
    }

    /// The symbol's place on the bowl's front, just off the metal.
    static func cupSymbol() -> TrophyMeshData {
        let half = Double(TrophyCupMetrics.symbolScale) / 2
        let centre = TrophyCupMetrics.symbolY
        let r = TrophyCupGeometry.radius(at: centre)
        return .patch(rows: 6, columns: 8, halfAngle: Float(half / r),
                      top: modelY(centre - half), bottom: modelY(centre + half)) { y in
            Float(TrophyCupGeometry.radius(at: 0.5 - Double(y))) + 0.004
        }
    }

    /// The plaque on the plinth's front.
    static func cupPlaque() -> TrophyMeshData {
        let y = TrophyCupMetrics.plaqueY
        let halfHeight = Double(TrophyCupMetrics.plaqueHeight) / 2
        let r = TrophyCupGeometry.radius(at: y)
        return .patch(rows: 2, columns: 8, halfAngle: Float(Double(TrophyCupMetrics.plaqueWidth) / 2 / r),
                      top: modelY(y - halfHeight), bottom: modelY(y + halfHeight)) { _ in Float(r) + 0.003 }
    }

    // MARK: Orb (the platinum cup)

    /// The platinum cup: a glowing glass orb held by four curved blades on a round stepped base
    /// (the owner's ask of 2026-12-22, after the trophies of game consoles: platinum should not
    /// look like silver). DesignKit's own shape.
    static let orbCentre: Float = 0.13
    static let orbRadius: Float = 0.29
    static let orbSegments = 48
    /// The blades' turns round the axis: two in front, two behind.
    static let orbBladeAngles: [Float] = [50, -50, 130, -130].map { $0 * .pi / 180 }

    static func orbBase() -> [[SIMD2<Float>]] {
        [
            [SIMD2(0, -0.33), SIMD2(0.13, -0.33)],
            [SIMD2(0.13, -0.33), SIMD2(0.15, -0.345)],
            [SIMD2(0.15, -0.345), SIMD2(0.15, -0.37)],
            [SIMD2(0.15, -0.37), SIMD2(0.2, -0.38)],
            [SIMD2(0.2, -0.38), SIMD2(0.21, -0.395), SIMD2(0.21, -0.44), SIMD2(0.2, -0.455)],
            [SIMD2(0.2, -0.455), SIMD2(0, -0.455)],
            // The collar the orb sits in, and its stem.
            [SIMD2(0, -0.125), SIMD2(0.10, -0.125)],
            [SIMD2(0.10, -0.125), SIMD2(0.12, -0.14), SIMD2(0.085, -0.19), SIMD2(0.062, -0.25),
             SIMD2(0.07, -0.30), SIMD2(0.095, -0.33)],
        ]
    }

    /// One blade: a flat, tapering ribbon of elliptic section, rising from the collar, bulging out
    /// round the orb and curling in above its middle, at `angle` round the axis.
    static func orbBlade(angle: Float) -> TrophyMeshData {
        let rows = 24
        let sides = 10
        let p0 = SIMD2<Float>(0.09, -0.29), p1 = SIMD2<Float>(0.37, -0.22)
        let p2 = SIMD2<Float>(0.40, 0.14), p3 = SIMD2<Float>(0.235, 0.33)
        func curve(_ t: Float) -> SIMD2<Float> {
            let u = 1 - t
            return u * u * u * p0 + 3 * u * u * t * p1 + 3 * u * t * t * p2 + t * t * t * p3
        }
        func slope(_ t: Float) -> SIMD2<Float> {
            let u = 1 - t
            return simd_normalize(3 * u * u * (p1 - p0) + 6 * u * t * (p2 - p1) + 3 * t * t * (p3 - p2))
        }
        let out = SIMD3<Float>(sin(angle), 0, cos(angle))
        let across = SIMD3<Float>(cos(angle), 0, -sin(angle))
        return .grid(rows: rows, columns: sides + 1, wraps: true) { i, j in
            let t = Float(i) / Float(rows - 1)
            let c = curve(t)
            let tangent = slope(t)
            // Square to the curve in the blade's plane (away from the orb).
            let side = tangent.y * out + SIMD3(0, -tangent.x, 0)
            let width = 0.17 * pow(1 - t, 1.5) + 0.01
            let thickness = 0.03 * (1 - 0.6 * t) + 0.004
            let phi = 2 * Float.pi * Float(j) / Float(sides)
            return c.x * out + SIMD3(0, c.y, 0) + cos(phi) * width / 2 * across + sin(phi) * thickness / 2 * side
        }
    }

    static func orbMetal() -> TrophyMeshData {
        var mesh = TrophyMeshData()
        for section in orbBase() {
            mesh.append(.lathe(section, segments: orbSegments))
        }
        for angle in orbBladeAngles {
            mesh.append(orbBlade(angle: angle))
        }
        return mesh
    }

    /// The orb, from its top down round its front.
    static func orbGlass() -> TrophyMeshData {
        let rows = 32
        let profile: [SIMD2<Float>] = (0..<rows).map { i in
            let a = Float.pi * Float(i) / Float(rows - 1)
            return SIMD2(orbRadius * sin(a), orbCentre + orbRadius * cos(a))
        }
        return .lathe(profile, segments: orbSegments)
    }

    /// The symbol glowing on the orb's front, just off the glass.
    static func orbSymbol() -> TrophyMeshData {
        let half = Float(TrophyCupMetrics.orbSymbolScale) / 2
        return .patch(rows: 8, columns: 8, halfAngle: half / orbRadius,
                      top: orbCentre + half, bottom: orbCentre - half) { y in
            (orbRadius * orbRadius - (y - orbCentre) * (y - orbCentre)).squareRoot() + 0.004
        }
    }

    // MARK: Light

    /// A photo studio as an equirectangular picture (`width` × `width / 2`, RGBA bytes, sRGB): a
    /// light grey room, a big soft box up front-left, strip lights at the sides and behind, a
    /// bright ceiling, two dark flags that give the metal its contrast, and behind the camera a
    /// soft light that falls from the upper left to a shade at the lower right, so a face that
    /// looks at the viewer goes from bright to dark across it (as Apple Fitness's medals do)
    /// instead of one flat grey. The metal reflects it, so
    /// it is what the medal and the cup shine with. The room is light because the picture is
    /// read as sRGB: a mid grey is a dark light (build 215's room of 0.3 left the metal black).
    static func studio(width: Int) -> [UInt8] {
        let height = width / 2
        struct Panel { var u: Float; var v: Float; var w: Float; var h: Float; var level: Float }
        let panels = [
            // Dark flags first, so the lights stay bright where they cross.
            Panel(u: 0.27, v: 0.45, w: 0.08, h: 0.5, level: 0.12),
            Panel(u: 0.74, v: 0.42, w: 0.06, h: 0.45, level: 0.16),
            Panel(u: 0.42, v: 0.28, w: 0.16, h: 0.18, level: 1.0),
            Panel(u: 0.62, v: 0.40, w: 0.03, h: 0.36, level: 1.0),
            Panel(u: 0.12, v: 0.34, w: 0.10, h: 0.20, level: 0.95),
            Panel(u: 0.90, v: 0.30, w: 0.05, h: 0.30, level: 1.0),
        ]
        let soft: Float = 0.025
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        for row in 0..<height {
            let v = (Float(row) + 0.5) / Float(height)
            // Ceiling, walls, floor.
            let room: Float = v < 0.1 ? 0.95 : v < 0.5 ? 0.78 - (v - 0.1) * 0.2 : max(0.4, 0.66 - (v - 0.5) * 0.6)
            for column in 0..<width {
                let u = (Float(column) + 0.5) / Float(width)
                var level = room
                // The light behind the camera: within about 50 degrees of straight back (+z),
                // bright up and left, dark down and right.
                let theta = (u - 0.5) * 2 * .pi, phi = v * .pi
                let x = sin(phi) * sin(theta), y = cos(phi), z = -sin(phi) * cos(theta)
                var behind = min(1, max(0, (z - 0.55) / 0.3))
                behind = behind * behind * (3 - 2 * behind)
                let slope = min(1, max(0, 0.55 - 2.2 * x + 2.2 * y))
                level += (0.22 + 0.73 * slope - level) * behind
                for panel in panels {
                    let dx = max(0, abs(u - panel.u) - panel.w / 2)
                    let dy = max(0, abs(v - panel.v) - panel.h / 2)
                    let fade = max(0, 1 - (dx * dx + dy * dy).squareRoot() / soft)
                    level += (panel.level - level) * fade * fade
                }
                let value = UInt8(min(255, max(0, level * 255)))
                let index = (row * width + column) * 4
                bytes[index] = value
                bytes[index + 1] = value
                bytes[index + 2] = value
            }
        }
        return bytes
    }

    /// Everything an object is made of, by the key its mesh is kept under. Pure, so the scene
    /// builds it away from the main thread.
    static func parts(of kind: TrophyModel.Kind) -> [String: TrophyMeshData] {
        switch kind {
        case .coin:
            return ["coin": coin(), "coin.symbol": coinSymbol()]
        case .cup:
            return ["cup.metal": cupMetal(), "cup.plinth": cupPlinth(), "cup.plaque": cupPlaque(), "cup.symbol": cupSymbol()]
        case .orb:
            return ["orb.metal": orbMetal(), "orb.glass": orbGlass(), "orb.symbol": orbSymbol()]
        }
    }
}
