//
//  TrophyModel.swift
//  DesignKit
//
//  The medal and the cup as real 3D objects (`TrophyRendering.model`, 2026-12-17): RealityKit
//  meshes built from `TrophyModelGeometry`, physically based metal lit by a studio picture made
//  in code, the symbol a decal on the front. No model files: the package grows by this code
//  alone and RealityKit is part of iOS. The drawn objects (`.drawn`) stay the default; the
//  Gallery measures the two side by side.
//

import SwiftUI
import UIKit
import RealityKit
import Observation
import DesignTokens
import DesignSupport

/// How `UnlockMedal` and `TrophyCup` are drawn.
public enum TrophyRendering: String, CaseIterable, Hashable, Sendable {
    /// Drawn in 2D (SwiftUI shapes and `Canvas`): layers that shift as the object turns. Light,
    /// sharp at any size, the right choice for a shelf of many.
    case drawn
    /// A real 3D object (RealityKit): a mesh with physically based metal reflecting a studio,
    /// so the light, the edges and the inside of the cup are right at every angle. For one hero
    /// at a time; it takes a moment to build the first time.
    case model
}

/// What building the 3D objects cost, for measuring them against the drawn ones (the Gallery's
/// "Drawn vs 3D" sheet reads it).
@MainActor @Observable
public final class TrophyModelStats {
    public static let shared = TrophyModelStats()

    /// How long the last object took from the start of building its scene to its first frame
    /// being ready, and whether its meshes and light were already built by an earlier one.
    public private(set) var lastLoad: Duration?
    public private(set) var lastLoadWasCached = false
    /// Objects built so far.
    public private(set) var loads = 0
    /// Triangles of the last object.
    public private(set) var triangles = 0

    func record(_ duration: Duration, cached: Bool, triangles: Int) {
        lastLoad = duration
        lastLoadWasCached = cached
        self.triangles = triangles
        loads += 1
    }
}

/// The medal or the cup as a RealityKit object at a turn. Animatable, so a spring between two
/// turns passes every angle, as the drawn ones do.
struct TrophyModel: View, Animatable {
    enum Kind: Hashable {
        case coin, cup
    }

    let kind: Kind
    /// Round the upright axis and round the level axis, in degrees.
    var yaw: Double
    var pitch: Double
    let systemImage: String?
    let tier: UnlockMedal.Tier
    /// The object's box: `size` wide (the cup `TrophyCupMetrics.widthRatio` of it) and high.
    let size: CGFloat

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(yaw, pitch) }
        set { yaw = newValue.first; pitch = newValue.second }
    }

    @State private var pivot = TrophyModelPivot()

    var body: some View {
        let yaw = yaw
        let pitch = pitch
        let kind = kind
        RealityView { content in
            content.camera = .virtual
            let started = ContinuousClock.now
            guard let scene = await TrophyModelScene.make(kind: kind, tier: tier, systemImage: systemImage) else { return }
            content.add(scene.root)
            pivot.entity = scene.pivot
            pivot.entity?.orientation = TrophyModelScene.orientation(kind: kind, yaw: yaw, pitch: pitch)
            TrophyModelStats.shared.record(ContinuousClock.now - started, cached: scene.wasCached,
                                           triangles: scene.triangles)
        } update: { _ in
            pivot.entity?.orientation = TrophyModelScene.orientation(kind: kind, yaw: yaw, pitch: pitch)
        }
        // A new object when what it is changes.
        .id("\(kind)\(tier)\(systemImage ?? "")")
        .allowsHitTesting(false)
        // The scene is drawn in a larger box than the object, so a near handle or a tilted rim
        // is never cut at the edge; the layout keeps the object's own box.
        .frame(width: size * TrophyModelScene.canvasScale, height: size * TrophyModelScene.canvasScale)
        .frame(width: size * (kind == .cup ? TrophyCupMetrics.widthRatio : 1), height: size)
    }
}

/// The entity an object turns, kept across updates.
@MainActor
final class TrophyModelPivot {
    var entity: Entity?
}

/// Builds the scenes and keeps what they share: the meshes, the studio light, the symbols.
@MainActor
enum TrophyModelScene {
    /// The scene's box against the object's.
    static let canvasScale: CGFloat = 1.3
    static let fieldOfView: Float = 30
    /// The cup is seen a little from above, as the drawn one is (`TrophyCupGeometry.ellipseRatio`).
    static let cupElevation: Float = asin(Float(TrophyCupGeometry.ellipseRatio))

    struct Built {
        var root: Entity
        var pivot: Entity
        var wasCached: Bool
        var triangles: Int
    }

    private static var meshes: [String: (MeshResource, Int)] = [:]
    private static var kinds: Set<TrophyModel.Kind> = []
    private static var studio: EnvironmentResource?
    private static var symbols: [String: TextureResource] = [:]

    /// The turn of the object: round the upright axis, then (the coin) round the level one.
    static func orientation(kind: TrophyModel.Kind, yaw: Double, pitch: Double) -> simd_quatf {
        let turn = simd_quatf(angle: Float(yaw * .pi / 180), axis: [0, 1, 0])
        guard kind == .coin else { return turn }
        return simd_quatf(angle: Float(pitch * .pi / 180), axis: [1, 0, 0]) * turn
    }

    static func make(kind: TrophyModel.Kind, tier: UnlockMedal.Tier, systemImage: String?) async -> Built? {
        let wasCached = studio != nil
        guard let light = await studioLight() else { return nil }

        // The camera at the origin looking down -z, as RealityView's own virtual camera stands;
        // the object in front of it, at the distance that fits the scene's box.
        let root = Entity()
        let camera = PerspectiveCamera()
        camera.camera.fieldOfViewInDegrees = fieldOfView
        root.addChild(camera)
        let distance = Float(canvasScale) / 2 / tan(fieldOfView / 2 * .pi / 180)

        let lightEntity = Entity()
        lightEntity.components.set(ImageBasedLightComponent(source: .single(light), intensityExponent: TrophyModelLook.lightExponent))
        root.addChild(lightEntity)

        let stand = Entity()
        stand.position = [0, 0, -distance]
        if kind == .cup {
            stand.orientation = simd_quatf(angle: cupElevation, axis: [1, 0, 0])
        }
        root.addChild(stand)
        let pivot = Entity()
        stand.addChild(pivot)

        // The meshes' points are worked out away from the main thread, once per kind.
        if !kinds.contains(kind) {
            let parts = await Task.detached(priority: .userInitiated) { TrophyModelGeometry.parts(of: kind) }.value
            for (key, data) in parts where meshes[key] == nil {
                guard let mesh = meshResource(key, data) else { continue }
                meshes[key] = (mesh, data.triangleCount)
            }
            kinds.insert(kind)
        }

        var triangles = 0
        func add(_ key: String, material: any RealityKit.Material, to parent: Entity) {
            guard let built = meshes[key] else { return }
            let (mesh, count) = built
            let model = ModelEntity(mesh: mesh, materials: [material])
            model.components.set(ImageBasedLightReceiverComponent(imageBasedLight: lightEntity))
            parent.addChild(model)
            triangles += count
        }

        var symbol: TextureResource?
        if let systemImage {
            symbol = await symbolTexture(systemImage)
        }
        switch kind {
        case .coin:
            // The coin is turned on its own axis (y); stood up, it faces the viewer.
            let coin = Entity()
            coin.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
            pivot.addChild(coin)
            add("coin", material: TrophyModelLook.metal(tier), to: coin)
            if let symbol {
                add("coin.symbol", material: TrophyModelLook.struck(tier, symbol), to: coin)
            }
        case .cup:
            add("cup.metal", material: TrophyModelLook.metal(tier), to: pivot)
            add("cup.plinth", material: TrophyModelLook.plinth(), to: pivot)
            add("cup.plaque", material: TrophyModelLook.metal(tier), to: pivot)
            if let symbol {
                add("cup.symbol", material: TrophyModelLook.struck(tier, symbol), to: pivot)
            }
        }
        return Built(root: root, pivot: pivot, wasCached: wasCached, triangles: triangles)
    }

    private static func meshResource(_ key: String, _ data: TrophyMeshData) -> MeshResource? {
        var descriptor = MeshDescriptor(name: key)
        descriptor.positions = MeshBuffers.Positions(data.positions)
        descriptor.normals = MeshBuffers.Normals(data.normals)
        descriptor.textureCoordinates = MeshBuffers.TextureCoordinates(data.uvs)
        descriptor.primitives = .triangles(data.indices)
        return try? MeshResource.generate(from: [descriptor])
    }

    /// The studio the metal reflects, built once.
    private static func studioLight() async -> EnvironmentResource? {
        if let studio { return studio }
        let width = 512
        let bytes = await Task.detached(priority: .userInitiated) { TrophyModelGeometry.studio(width: width) }.value
        guard let provider = CGDataProvider(data: Data(bytes) as CFData),
              let image = CGImage(width: width, height: width / 2, bitsPerComponent: 8, bitsPerPixel: 32,
                                  bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
                                  provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent),
              let resource = try? await EnvironmentResource(equirectangular: image)
        else { return nil }
        studio = resource
        return resource
    }

    /// The symbol as a white mask on clear, drawn through `Icon` (so Phosphor when the app
    /// draws Phosphor).
    private static func symbolTexture(_ systemImage: String) async -> TextureResource? {
        if let cached = symbols[systemImage] { return cached }
        // A glyph (under 44 pt, so no plate: build 215 drew a 204 pt icon, a tile on its plate,
        // and the decal came out a dark disc), drawn at a scale that makes it 256 pixels.
        let side = TrophyModelLook.symbolPoints
        let renderer = ImageRenderer(content:
            Icon(source: .sfSymbol(systemImage), style: .glyph(side * 0.84, tint: .monochrome(.white)))
                .frame(width: side, height: side)
                .environment(\.dynamicTypeSize, .large)
        )
        renderer.scale = TrophyModelLook.symbolPixels / side
        guard let image = renderer.cgImage,
              let texture = try? await TextureResource(image: image, options: .init(semantic: .color))
        else { return nil }
        symbols[systemImage] = texture
        return texture
    }
}

/// The objects' materials.
@MainActor
enum TrophyModelLook {
    static let symbolPixels: CGFloat = 256
    static let symbolPoints: CGFloat = 40
    /// The studio's brightness, as a power of two (9.9.1's 1.0 still read dark on a device).
    static let lightExponent: Float = 1.7

    /// How rough the metal is: polished gold and platinum the least.
    static func roughness(_ tier: UnlockMedal.Tier) -> Float {
        switch tier {
        case .bronze: 0.38
        case .silver: 0.24
        case .gold: 0.2
        case .platinum: 0.16
        }
    }

    static func metal(_ tier: UnlockMedal.Tier) -> PhysicallyBasedMaterial {
        var material = PhysicallyBasedMaterial()
        // Between the metal's light and middle tones: metal shows its colour only in what it
        // reflects, so the middle tone alone made it dim.
        material.baseColor = .init(tint: UIColor(tier.metal[0].mix(with: tier.metal[1], by: 0.45)))
        material.metallic = 1.0
        material.roughness = .init(floatLiteral: roughness(tier))
        material.faceCulling = .none
        return material
    }

    /// The symbol struck into the metal: the tier's dark metal, a little rougher.
    static func struck(_ tier: UnlockMedal.Tier, _ symbol: TextureResource) -> PhysicallyBasedMaterial {
        var material = PhysicallyBasedMaterial()
        material.baseColor = .init(tint: UIColor(tier.metal[2]), texture: .init(symbol))
        material.metallic = 1.0
        material.roughness = .init(floatLiteral: roughness(tier) + 0.2)
        material.blending = .transparent(opacity: .init(scale: 1, texture: .init(symbol)))
        material.faceCulling = .none
        return material
    }

    /// The plinth's dark lacquer under a clear coat.
    static func plinth() -> PhysicallyBasedMaterial {
        var material = PhysicallyBasedMaterial()
        material.baseColor = .init(tint: UIColor(TrophyCupMetrics.plinth[1]))
        material.metallic = 0.0
        material.roughness = 0.3
        material.clearcoat = .init(floatLiteral: 1)
        material.clearcoatRoughness = .init(floatLiteral: 0.08)
        material.faceCulling = .none
        return material
    }
}
