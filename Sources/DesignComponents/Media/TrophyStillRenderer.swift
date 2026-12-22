//
//  TrophyStillRenderer.swift
//  DesignKit
//
//  The still medal and cup (a shelf of many) drawn from the same meshes as the live 3D object,
//  by a small renderer on the CPU, away from the main thread: the meshes rasterised with a depth
//  buffer, the metal reflecting the same studio, tone mapped as a camera would. It needs no GPU
//  and runs anywhere, the tests included; the live renderer's shader (Shaders/Trophy.metal)
//  lights the same way, so live and still look the same.
//

import Foundation
import simd

/// What a still is drawn with: linear colours, the metal's roughness, the symbol's mask.
struct TrophyStillLook: Sendable {
    /// The metal's colour (the live material's base colour), linear.
    var metal: SIMD3<Float>
    /// The struck symbol's dark metal, linear.
    var struck: SIMD3<Float>
    /// The plinth's lacquer, linear.
    var lacquer: SIMD3<Float>
    var roughness: Float
    /// The symbol's coverage, row by row from the top, `symbolSide` square; empty: no symbol.
    var symbol: [UInt8] = []
    var symbolSide = 0
}

enum TrophyStillRenderer {
    /// The studio's brightness, for the live and the still objects: two to the 0.8 (1.7 was set
    /// for RealityKit's darker light and burnt the highlights out in build 227).
    static let exposure: Float = pow(2, 0.8)
    static let studioWidth = 128
    /// The medal's grain: how much its metal's light varies, grain to grain (±12%), and how many
    /// grains fit across the medal (240): a fine sandblasted satin, seen up close. The cup's
    /// metal stays polished.
    static let grain: Float = 0.12
    static let grainScale: Float = 240

    static func grain(for kind: TrophyModel.Kind) -> Float { kind == .coin ? grain : 0 }

    /// The object resting, facing the viewer, `pixels` square: premultiplied RGBA, sRGB, rows from
    /// the top. Drawn at `supersampling` times the size and averaged down, for smooth edges.
    /// `parts` and `studio` are what `TrophyModelGeometry.parts(of:)` and `Studio(width:roughness:)`
    /// give; the scene builds each once and keeps it, so a shelf pays for them once.
    static func render(
        kind: TrophyModel.Kind,
        look: TrophyStillLook,
        pixels: Int,
        supersampling: Int = 2,
        parts: [String: TrophyMeshData]? = nil,
        studio: Studio? = nil
    ) -> [UInt8] {
        let side = pixels * supersampling
        guard side > 0 else { return [] }
        let studio = studio ?? Studio(width: studioWidth, roughness: look.roughness)
        var canvas = Canvas(side: side)
        let parts = parts ?? TrophyModelGeometry.parts(of: kind)
        let transform = Transform(kind: kind)
        let grain = Self.grain(for: kind)

        // Opaque parts first, then the decal over them.
        let opaque: [(String, Surface)]
        let decal: (key: String, surface: Surface)
        switch kind {
        case .coin:
            opaque = [("coin", .metal)]
            decal = ("coin.symbol", .struck)
        case .cup:
            opaque = [("cup.metal", .metal), ("cup.plinth", .lacquer), ("cup.plaque", .metal)]
            decal = ("cup.symbol", .struck)
        case .orb:
            opaque = [("orb.metal", .metal), ("orb.glass", .glass)]
            decal = ("orb.symbol", .glow)
        }
        for (key, surface) in opaque {
            guard let mesh = parts[key] else { continue }
            canvas.draw(mesh, transform: transform) { normal, view, _, local in
                (shade(surface, normal: normal, view: view, look: look, studio: studio,
                       grain: grain, local: local), 1)
            }
        }
        if look.symbolSide > 0, let mesh = parts[decal.key] {
            canvas.draw(mesh, transform: transform, blends: true) { normal, view, uv, _ in
                let coverage = sampleSymbol(look, uv: uv)
                guard coverage > 0.004 else { return nil }
                return (shade(decal.surface, normal: normal, view: view, look: look, studio: studio), coverage)
            }
        }
        return canvas.output(pixels: pixels, supersampling: supersampling)
    }

    enum Surface {
        case metal, struck, lacquer
        /// The platinum cup's orb: glass lit from inside, blue at its edge, bright in its middle,
        /// with stars; and the symbol glowing on it.
        case glass, glow
    }

    /// The orb's light, as the shader's: a deep blue edge, a bright cyan middle, a white rim.
    static let orbDeep = SIMD3<Float>(0.004, 0.03, 0.22)
    static let orbCore = SIMD3<Float>(0.3, 0.72, 1.0)
    static let orbRim = SIMD3<Float>(0.55, 0.85, 1.0)
    static let orbGlow = SIMD3<Float>(0.85, 0.95, 1.0)
    static let orbStars: Float = 26

    static func fract(_ x: Float) -> Float { x - floor(x) }

    /// Light off a surface at `normal`, seen along `view` (towards the eye), before tone mapping.
    /// `grain` and `local` (the point in the model's own frame, so the grain turns with it): the
    /// medal's grain, as the shader's.
    static func shade(_ surface: Surface, normal: SIMD3<Float>, view: SIMD3<Float>, look: TrophyStillLook,
                      studio: Studio, grain: Float = 0, local: SIMD3<Float> = .zero) -> SIMD3<Float> {
        var n = normal
        if simd_dot(n, view) < 0 { n = -n }
        let cosine = max(simd_dot(n, view), 0)
        let reflected = 2 * cosine * n - view
        let fresnel = pow(1 - cosine, 5)
        switch surface {
        case .metal, .struck:
            let tint = surface == .metal ? look.metal : look.struck
            let rough = surface == .metal ? studio.glossy : studio.rough
            let f = tint + (SIMD3<Float>(repeating: 1) - tint) * fresnel
            var level = studio.sample(rough, direction: reflected)
            if grain > 0 && surface == .metal {
                level *= 1 + grain * (noise(local * grainScale) - 0.5) * 2
            }
            return f * level * exposure
        case .lacquer:
            let diffuse = look.lacquer * studio.sample(studio.diffuse, direction: n) * exposure
            let coat = (0.04 + 0.96 * fresnel) * studio.sample(studio.sharp, direction: reflected) * exposure
            return diffuse + SIMD3<Float>(repeating: coat)
        case .glass:
            // A slow nebula in the glass.
            let nebula = 0.5 + 0.5 * sin(n.x * 7 + sin(n.y * 5) * 2) * sin(n.y * 6 + n.z * 4)
            let inner = (orbDeep + (orbCore - orbDeep) * pow(cosine, 2.2)) * (0.75 + 0.5 * nebula)
            let cell = n * orbStars
            let floored = SIMD3<Float>(floor(cell.x), floor(cell.y), floor(cell.z))
            let hash = fract(sin(simd_dot(floored, SIMD3<Float>(12.9898, 78.233, 37.719))) * 43758.5453)
            let offset = cell - floored - SIMD3<Float>(repeating: 0.5)
            let star: Float = hash > 0.965 ? max(0, 1 - simd_length(offset) * 4) : 0
            let rim = orbRim * (pow(1 - cosine, 4) * 3)
            let gloss = (0.04 + 0.96 * fresnel) * studio.sample(studio.sharp, direction: reflected) * exposure * 0.35
            return inner * 0.85 + SIMD3<Float>(repeating: star * 3 + gloss) + rim
        case .glow:
            return orbGlow * 3
        }
    }

    /// A whole number's hash, 0 up to 1: as the shader's `trophyHash`.
    static func hash(_ x: Int32, _ y: Int32, _ z: Int32) -> Float {
        var h = UInt32(bitPattern: x) &* 73_856_093 ^ UInt32(bitPattern: y) &* 19_349_663
            ^ UInt32(bitPattern: z) &* 83_492_791
        h = (h ^ (h >> 13)) &* 1_274_126_177
        h ^= h >> 16
        return Float(h & 0xFF_FFFF) / 16_777_216
    }

    /// Smooth value noise, 0 up to 1, one cell per unit: as the shader's `trophyNoise`.
    static func noise(_ p: SIMD3<Float>) -> Float {
        let cell = SIMD3<Float>(floor(p.x), floor(p.y), floor(p.z))
        var f = p - cell
        f = f * f * (SIMD3<Float>(repeating: 3) - 2 * f)
        let x = Int32(cell.x), y = Int32(cell.y), z = Int32(cell.z)
        func corner(_ a: Int32, _ b: Int32, _ c: Int32) -> Float { hash(x + a, y + b, z + c) }
        let x00 = corner(0, 0, 0) + (corner(1, 0, 0) - corner(0, 0, 0)) * f.x
        let x10 = corner(0, 1, 0) + (corner(1, 1, 0) - corner(0, 1, 0)) * f.x
        let x01 = corner(0, 0, 1) + (corner(1, 0, 1) - corner(0, 0, 1)) * f.x
        let x11 = corner(0, 1, 1) + (corner(1, 1, 1) - corner(0, 1, 1)) * f.x
        let y0 = x00 + (x10 - x00) * f.y
        let y1 = x01 + (x11 - x01) * f.y
        return y0 + (y1 - y0) * f.z
    }

    static func sampleSymbol(_ look: TrophyStillLook, uv: SIMD2<Float>) -> Float {
        let side = look.symbolSide
        let x = min(max(uv.x, 0), 1) * Float(side - 1)
        let y = min(max(1 - uv.y, 0), 1) * Float(side - 1)
        let x0 = Int(x), y0 = Int(y)
        let x1 = min(x0 + 1, side - 1), y1 = min(y0 + 1, side - 1)
        let fx = x - Float(x0), fy = y - Float(y0)
        func at(_ px: Int, _ py: Int) -> Float { Float(look.symbol[py * side + px]) / 255 }
        let top = at(x0, y0) * (1 - fx) + at(x1, y0) * fx
        let bottom = at(x0, y1) * (1 - fx) + at(x1, y1) * fx
        return top * (1 - fy) + bottom * fy
    }

    /// ACES filmic curve (Narkowicz's fit), then sRGB.
    static func display(_ linear: Float) -> Float {
        let x = max(linear, 0)
        let mapped = min(max((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0), 1)
        return mapped <= 0.0031308 ? mapped * 12.92 : 1.055 * pow(mapped, 1 / 2.4) - 0.055
    }

    /// Where the live scene puts the object: the coin stood up to face the viewer, the cup seen
    /// a little from above, both at the distance that fits the scene's box.
    struct Transform {
        let rotation: simd_quatf
        let offset: SIMD3<Float>
        let focal: Float

        init(kind: TrophyModel.Kind) {
            let fieldOfView = Float(30) * .pi / 180
            focal = 1 / tan(fieldOfView / 2)
            let canvas: Float = 1.3
            offset = SIMD3(0, 0, -canvas / 2 * focal)
            switch kind {
            case .coin: rotation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
            case .cup, .orb: rotation = simd_quatf(angle: asin(0.16), axis: [1, 0, 0])
            }
        }
    }

    /// The studio the metal reflects, as linear light, blurred for each roughness it is read at.
    struct Studio {
        let width: Int
        let height: Int
        let sharp: [Float]
        let glossy: [Float]
        let rough: [Float]
        let diffuse: [Float]

        init(width: Int, roughness: Float) {
            self.width = width
            height = width / 2
            let bytes = TrophyModelGeometry.studio(width: width)
            var light = [Float](repeating: 0, count: width * height)
            for index in 0..<(width * height) {
                let value = Float(bytes[index * 4]) / 255
                light[index] = value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
            }
            sharp = Self.blur(light, width: width, height: height, radius: 1)
            glossy = Self.blur(light, width: width, height: height, radius: max(1, Int(roughness * 14)))
            rough = Self.blur(light, width: width, height: height, radius: max(2, Int((roughness + 0.2) * 14)))
            diffuse = Self.blur(light, width: width, height: height, radius: width / 6)
        }

        func sample(_ map: [Float], direction: SIMD3<Float>) -> Float {
            let d = simd_normalize(direction)
            let u = 0.5 + atan2(d.x, -d.z) / (2 * .pi)
            let v = acos(min(max(d.y, -1), 1)) / .pi
            // Between the four nearest pixels, as the shader reads it: the light behind the
            // camera changes within a few pixels, and the nearest one alone showed as squares.
            let x = u * Float(width) - 0.5
            let y = min(max(v * Float(height) - 0.5, 0), Float(height - 1))
            let x0 = floor(x), y0 = floor(y)
            let fx = x - x0, fy = y - y0
            let ix0 = (Int(x0) % width + width) % width, ix1 = (ix0 + 1) % width
            let iy0 = Int(y0), iy1 = min(iy0 + 1, height - 1)
            let top = map[iy0 * width + ix0] * (1 - fx) + map[iy0 * width + ix1] * fx
            let bottom = map[iy1 * width + ix0] * (1 - fx) + map[iy1 * width + ix1] * fx
            return top * (1 - fy) + bottom * fy
        }

        /// Three box blurs (close to a Gaussian), wrapping round the sides, clamped at the poles.
        static func blur(_ source: [Float], width: Int, height: Int, radius: Int) -> [Float] {
            var image = source
            var scratch = source
            for _ in 0..<3 {
                for y in 0..<height {
                    for x in 0..<width {
                        var sum: Float = 0
                        for k in -radius...radius {
                            sum += image[y * width + ((x + k) % width + width) % width]
                        }
                        scratch[y * width + x] = sum / Float(2 * radius + 1)
                    }
                }
                for y in 0..<height {
                    for x in 0..<width {
                        var sum: Float = 0
                        for k in -radius...radius {
                            sum += scratch[min(max(y + k, 0), height - 1) * width + x]
                        }
                        image[y * width + x] = sum / Float(2 * radius + 1)
                    }
                }
            }
            return image
        }
    }

    /// A colour and depth buffer the meshes are rasterised into.
    struct Canvas {
        let side: Int
        var colour: [SIMD4<Float>]
        var depth: [Float]

        init(side: Int) {
            self.side = side
            colour = [SIMD4<Float>](repeating: .zero, count: side * side)
            depth = [Float](repeating: .infinity, count: side * side)
        }

        /// Draws `mesh`; `shade` gives a pixel's light and coverage from its normal, the way to
        /// the eye, its texture coordinates and its point in the mesh's own frame, or nothing. `blends`: over what is there, without
        /// writing depth (a decal).
        mutating func draw(
            _ mesh: TrophyMeshData,
            transform: Transform,
            blends: Bool = false,
            shade: (SIMD3<Float>, SIMD3<Float>, SIMD2<Float>, SIMD3<Float>) -> (SIMD3<Float>, Float)?
        ) {
            let size = Float(side)
            let positions = mesh.positions.map { transform.rotation.act($0) + transform.offset }
            let normals = mesh.normals.map { transform.rotation.act($0) }
            // Whether each point faces the eye: a triangle facing away at all three is behind the
            // object's front and is skipped (half the work on a closed surface).
            let facing = zip(positions, normals).map { simd_dot($0.1, -$0.0) > 0 }
            let screen = positions.map { p -> SIMD3<Float> in
                let w = -p.z
                return SIMD3((transform.focal * p.x / w + 1) / 2 * size, (1 - transform.focal * p.y / w) / 2 * size, w)
            }
            var triangle = 0
            while triangle + 2 < mesh.indices.count {
                let i0 = Int(mesh.indices[triangle]), i1 = Int(mesh.indices[triangle + 1]), i2 = Int(mesh.indices[triangle + 2])
                triangle += 3
                guard facing[i0] || facing[i1] || facing[i2] else { continue }
                let a = screen[i0], b = screen[i1], c = screen[i2]
                let area = (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
                guard abs(area) > 1e-9 else { continue }
                let minX = max(Int(floor(min(a.x, b.x, c.x))), 0), maxX = min(Int(ceil(max(a.x, b.x, c.x))), side - 1)
                let minY = max(Int(floor(min(a.y, b.y, c.y))), 0), maxY = min(Int(ceil(max(a.y, b.y, c.y))), side - 1)
                guard minX <= maxX, minY <= maxY else { continue }
                for y in minY...maxY {
                    let py = Float(y) + 0.5
                    for x in minX...maxX {
                        let px = Float(x) + 0.5
                        let w0 = ((b.x - px) * (c.y - py) - (b.y - py) * (c.x - px)) / area
                        let w1 = ((c.x - px) * (a.y - py) - (c.y - py) * (a.x - px)) / area
                        let w2 = 1 - w0 - w1
                        guard w0 >= 0, w1 >= 0, w2 >= 0 else { continue }
                        let z = w0 * a.z + w1 * b.z + w2 * c.z
                        let index = y * side + x
                        if blends {
                            guard z <= depth[index] + 0.004 else { continue }
                        } else {
                            guard z < depth[index] else { continue }
                        }
                        let point = w0 * positions[i0] + w1 * positions[i1] + w2 * positions[i2]
                        let normal = simd_normalize(w0 * normals[i0] + w1 * normals[i1] + w2 * normals[i2])
                        let uv = w0 * mesh.uvs[i0] + w1 * mesh.uvs[i1] + w2 * mesh.uvs[i2]
                        let local = w0 * mesh.positions[i0] + w1 * mesh.positions[i1] + w2 * mesh.positions[i2]
                        guard let shaded = shade(normal, simd_normalize(-point), uv, local) else { continue }
                        let (light, coverage) = shaded
                        let shown = SIMD4(TrophyStillRenderer.display(light.x), TrophyStillRenderer.display(light.y),
                                          TrophyStillRenderer.display(light.z), 1)
                        if blends {
                            colour[index] = colour[index] * (1 - coverage) + shown * coverage
                        } else {
                            colour[index] = shown
                            depth[index] = z
                        }
                    }
                }
            }
        }

        /// Averages `supersampling`² pixels into one: premultiplied RGBA bytes.
        func output(pixels: Int, supersampling: Int) -> [UInt8] {
            var bytes = [UInt8](repeating: 0, count: pixels * pixels * 4)
            let count = Float(supersampling * supersampling)
            for y in 0..<pixels {
                for x in 0..<pixels {
                    var sum = SIMD4<Float>.zero
                    for dy in 0..<supersampling {
                        for dx in 0..<supersampling {
                            sum += colour[(y * supersampling + dy) * side + x * supersampling + dx]
                        }
                    }
                    let mean = sum / count
                    let index = (y * pixels + x) * 4
                    // Colour is stored with alpha 1 where covered, so the mean is premultiplied.
                    bytes[index] = UInt8(min(max(mean.x * 255, 0), 255).rounded())
                    bytes[index + 1] = UInt8(min(max(mean.y * 255, 0), 255).rounded())
                    bytes[index + 2] = UInt8(min(max(mean.z * 255, 0), 255).rounded())
                    bytes[index + 3] = UInt8(min(max(mean.w * 255, 0), 255).rounded())
                }
            }
            return bytes
        }
    }
}
