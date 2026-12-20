//
//  TrophyModel.swift
//  DesignKit
//
//  The medal and the cup as real 3D objects (9.9.0; the only way they are drawn since the owner
//  chose 3D on 2026-12-20): RealityKit meshes built from `TrophyModelGeometry`, physically based
//  metal lit by a studio picture made in code, the symbol a decal on the front. No model files:
//  the package grows by this code alone and RealityKit is part of iOS.
//
//  A live object (`TrophyModel`) is a `RealityView` that turns its pivot itself, once a frame,
//  from RealityKit's own update: SwiftUI does no work while it leans with the phone. A still one
//  (`TrophyStill`, a shelf of many) is the same scene rendered once off screen into a picture,
//  kept in a cache: a shelf costs pictures, not running 3D views.
//

import SwiftUI
import UIKit
import Metal
import RealityKit
import Observation
import DesignTokens
import DesignSupport

/// How `UnlockMedal` and `TrophyCup` were drawn before they became 3D only.
@available(*, deprecated, message: "UnlockMedal and TrophyCup are 3D only: a live one is a RealityKit object, a still one a picture rendered from it. Drop rendering:.")
public enum TrophyRendering: String, CaseIterable, Hashable, Sendable {
    case drawn
    case model
}

/// Work done ahead for the 3D medal and cup.
public enum TrophyModels {
    /// Builds what every medal and cup shares (the studio light, the meshes, the symbols' decals)
    /// and renders one of each off screen, so RealityKit has compiled their materials. Call it
    /// where one may soon appear (a game's screen before an unlock, the shelf's page): the first
    /// object then opens without a pause. Cheap when already done.
    @MainActor
    public static func prepare(systemImages: [String] = []) async {
        for systemImage in systemImages {
            _ = await TrophyModelScene.symbolTexture(systemImage)
        }
        let symbol = systemImages.first ?? "trophy.fill"
        _ = await TrophyModelScene.still(.init(kind: .coin, tier: .gold, systemImage: symbol, pixels: TrophyModelScene.warmUpPixels))
        _ = await TrophyModelScene.still(.init(kind: .cup, tier: .gold, systemImage: symbol, pixels: TrophyModelScene.warmUpPixels))
    }
}

/// What building the 3D objects cost (the Gallery's "Measure 3D" sheet reads it).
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
    /// Still pictures rendered so far, and how long the last one took.
    public private(set) var stills = 0
    public private(set) var lastStill: Duration?

    func record(_ duration: Duration, cached: Bool, triangles: Int) {
        lastLoad = duration
        lastLoadWasCached = cached
        self.triangles = triangles
        loads += 1
    }

    func recordStill(_ duration: Duration) {
        lastStill = duration
        stills += 1
    }
}

/// The medal or the cup as a live RealityKit object at a turn. Animatable, so a spring between
/// two turns passes every angle. While `tilt` is above 0 it leans with the phone by up to that
/// many degrees, turned by RealityKit's own frame update.
struct TrophyModel: View, Animatable {
    enum Kind: Hashable, Sendable {
        case coin, cup
    }

    let kind: Kind
    /// Round the upright axis and round the level axis, in degrees.
    var yaw: Double
    var pitch: Double
    /// The largest lean with the phone, in degrees; 0 holds it still.
    let tilt: Double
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
        let pivot = pivot
        let kind = kind
        let tier = tier
        let systemImage = systemImage
        let (yaw, pitch, tilt) = (yaw, pitch, tilt)
        RealityView { content in
            content.camera = .virtual
            let started = ContinuousClock.now
            guard let scene = await TrophyModelScene.make(kind: kind, tier: tier, systemImage: systemImage) else { return }
            content.add(scene.root)
            pivot.kind = kind
            pivot.entity = scene.pivot
            pivot.set(yaw: yaw, pitch: pitch, tilt: tilt)
            // The lean with the phone, once a frame, inside RealityKit.
            pivot.subscription = content.subscribe(to: SceneEvents.Update.self) { _ in
                MainActor.assumeIsolated { pivot.apply() }
            }
            TrophyModelStats.shared.record(ContinuousClock.now - started, cached: scene.wasCached,
                                           triangles: scene.triangles)
        } update: { _ in
            pivot.set(yaw: yaw, pitch: pitch, tilt: tilt)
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

/// The entity an object turns and where it is turned to, kept across updates.
@MainActor
final class TrophyModelPivot {
    var entity: Entity?
    var kind: TrophyModel.Kind = .coin
    var subscription: EventSubscription?
    private var yaw = 0.0
    private var pitch = 0.0
    private var tilt = 0.0
    private var applied: SIMD4<Float>?

    func set(yaw: Double, pitch: Double, tilt: Double) {
        self.yaw = yaw
        self.pitch = pitch
        self.tilt = tilt
        apply()
    }

    /// Turns the entity to the turn plus the phone's lean; leaves it alone when nothing moved.
    func apply() {
        guard let entity else { return }
        var yaw = yaw
        var pitch = pitch
        if tilt > 0, let gaze = CreatureTilt.shared.gaze {
            yaw += gaze.x * tilt
            if kind == .coin { pitch -= gaze.y * tilt }
        }
        let turn = TrophyModelScene.orientation(kind: kind, yaw: yaw, pitch: pitch)
        guard turn.vector != applied else { return }
        applied = turn.vector
        entity.orientation = turn
    }
}

/// The medal or the cup still, as a picture rendered once from the 3D object (a shelf of many).
/// Until the picture is ready (the first one of a kind takes a moment), the box stays empty.
struct TrophyStill: View {
    let kind: TrophyModel.Kind
    let systemImage: String?
    let tier: UnlockMedal.Tier
    let size: CGFloat

    @Environment(\.displayScale) private var displayScale
    @State private var image: CGImage?

    var body: some View {
        let canvas = size * TrophyModelScene.canvasScale
        let key = TrophyModelScene.StillKey(kind: kind, tier: tier, systemImage: systemImage,
                                            pixels: Int((canvas * displayScale).rounded(.up)))
        let shown = image ?? TrophyModelScene.cachedStill(key)
        ZStack {
            if let shown {
                Image(decorative: shown, scale: displayScale)
                    .resizable()
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: shown != nil)
        .frame(width: canvas, height: canvas)
        .task(id: key) {
            if TrophyModelScene.cachedStill(key) == nil {
                image = await TrophyModelScene.still(key)
            }
        }
        .allowsHitTesting(false)
        .frame(width: size * (kind == .cup ? TrophyCupMetrics.widthRatio : 1), height: size)
    }
}

/// Builds the scenes and keeps what they share: the meshes, the studio light, the symbols, the
/// still pictures.
@MainActor
enum TrophyModelScene {
    /// The scene's box against the object's.
    static let canvasScale: CGFloat = 1.3
    static let fieldOfView: Float = 30
    /// The cup is seen a little from above (`TrophyCupGeometry.ellipseRatio`).
    static let cupElevation: Float = asin(Float(TrophyCupGeometry.ellipseRatio))
    /// A still is rendered this many times larger and scaled down: smooth edges.
    static let stillSupersampling = 2
    /// How many still pictures are kept.
    static let stillCacheLimit = 40
    /// The side of `TrophyModels.prepare`'s warm-up renders, in pixels.
    static let warmUpPixels = 64

    struct Built {
        var root: Entity
        var camera: Entity
        var pivot: Entity
        var wasCached: Bool
        var triangles: Int
    }

    struct StillKey: Hashable, Sendable {
        var kind: TrophyModel.Kind
        var tier: UnlockMedal.Tier
        var systemImage: String?
        var pixels: Int
    }

    private static var meshes: [String: (MeshResource, Int)] = [:]
    private static var building: [TrophyModel.Kind: Task<Void, Never>] = [:]
    private static var studio: EnvironmentResource?
    private static var studioTask: Task<EnvironmentResource?, Never>?
    private static var symbols: [String: TextureResource] = [:]
    private static var stills: [StillKey: CGImage] = [:]
    private static var stillOrder: [StillKey] = []
    private static var stillTasks: [StillKey: Task<CGImage?, Never>] = [:]
    private static var lastStillTask: Task<CGImage?, Never>?
    private static var stillRenderer: RealityRenderer?
    private static let stillHolder = Entity()

    /// The turn of the object: round the upright axis, then (the coin) round the level one.
    static func orientation(kind: TrophyModel.Kind, yaw: Double, pitch: Double) -> simd_quatf {
        let turn = simd_quatf(angle: Float(yaw * .pi / 180), axis: [0, 1, 0])
        guard kind == .coin else { return turn }
        return simd_quatf(angle: Float(pitch * .pi / 180), axis: [1, 0, 0]) * turn
    }

    static func make(kind: TrophyModel.Kind, tier: UnlockMedal.Tier, systemImage: String?) async -> Built? {
        let wasCached = studio != nil && building[kind] != nil
        guard let light = await studioLight() else { return nil }
        await buildMeshes(kind)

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
        return Built(root: root, camera: camera, pivot: pivot, wasCached: wasCached, triangles: triangles)
    }

    /// The meshes of a kind, built once: their points away from the main thread, the meshes
    /// themselves by RealityKit's asynchronous initialiser. Objects that open together wait for
    /// the same build.
    private static func buildMeshes(_ kind: TrophyModel.Kind) async {
        if let task = building[kind] {
            await task.value
            return
        }
        let task = Task { @MainActor in
            let parts = await Task.detached(priority: .userInitiated) { TrophyModelGeometry.parts(of: kind) }.value
            for (key, data) in parts where meshes[key] == nil {
                guard let mesh = await meshResource(key, data) else { continue }
                meshes[key] = (mesh, data.triangleCount)
            }
        }
        building[kind] = task
        await task.value
    }

    private static func meshResource(_ key: String, _ data: TrophyMeshData) async -> MeshResource? {
        var descriptor = MeshDescriptor(name: key)
        descriptor.positions = MeshBuffers.Positions(data.positions)
        descriptor.normals = MeshBuffers.Normals(data.normals)
        descriptor.textureCoordinates = MeshBuffers.TextureCoordinates(data.uvs)
        descriptor.primitives = .triangles(data.indices)
        return try? await MeshResource(from: [descriptor])
    }

    /// The studio the metal reflects, built once.
    private static func studioLight() async -> EnvironmentResource? {
        if let studio { return studio }
        if let studioTask { return await studioTask.value }
        let task = Task { @MainActor () -> EnvironmentResource? in
            let width = 512
            let bytes = await Task.detached(priority: .userInitiated) { TrophyModelGeometry.studio(width: width) }.value
            guard let provider = CGDataProvider(data: Data(bytes) as CFData),
                  let image = CGImage(width: width, height: width / 2, bitsPerComponent: 8, bitsPerPixel: 32,
                                      bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
                                      provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
            else { return nil }
            return try? await EnvironmentResource(equirectangular: image)
        }
        studioTask = task
        let resource = await task.value
        studio = resource
        if resource == nil { studioTask = nil }
        return resource
    }

    /// The symbol as a white mask on clear, drawn through `Icon` (so Phosphor when the app
    /// draws Phosphor).
    static func symbolTexture(_ systemImage: String) async -> TextureResource? {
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

    // MARK: - Stills

    static func cachedStill(_ key: StillKey) -> CGImage? {
        stills[key]
    }

    /// The object resting, facing the viewer, as a picture `key.pixels` square. One is rendered
    /// at a time; asking again for one being rendered waits for it.
    static func still(_ key: StillKey) async -> CGImage? {
        if let image = stills[key] { return image }
        if let task = stillTasks[key] { return await task.value }
        let previous = lastStillTask
        let task = Task { @MainActor () -> CGImage? in
            _ = await previous?.value
            let started = ContinuousClock.now
            let image = await renderStill(key)
            TrophyModelStats.shared.recordStill(ContinuousClock.now - started)
            return image
        }
        stillTasks[key] = task
        lastStillTask = task
        let image = await task.value
        stillTasks[key] = nil
        if let image, stills[key] == nil {
            stills[key] = image
            stillOrder.append(key)
            if stillOrder.count > stillCacheLimit {
                stills[stillOrder.removeFirst()] = nil
            }
        }
        return image
    }

    private static func renderStill(_ key: StillKey) async -> CGImage? {
        guard key.pixels > 0,
              let scene = await make(kind: key.kind, tier: key.tier, systemImage: key.systemImage),
              let device = MTLCreateSystemDefaultDevice()
        else { return nil }
        scene.pivot.orientation = orientation(kind: key.kind, yaw: 0, pitch: 0)
        let side = key.pixels * stillSupersampling
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm_srgb, width: side, height: side,
                                                                  mipmapped: false)
        descriptor.usage = [.renderTarget, .shaderRead, .shaderWrite]
        descriptor.storageMode = .shared
        guard let texture = device.makeTexture(descriptor: descriptor) else { return nil }
        let region = MTLRegionMake2D(0, 0, side, side)
        let clear = [UInt8](repeating: 0, count: side * side * 4)

        stillHolder.addChild(scene.root)
        defer { scene.root.removeFromParent() }
        do {
            let renderer: RealityRenderer
            if let stillRenderer {
                renderer = stillRenderer
            } else {
                renderer = try RealityRenderer()
                renderer.entities.append(stillHolder)
                stillRenderer = renderer
            }
            renderer.activeCamera = scene.camera
            // Drawn over the texture as it is, cleared: the picture is clear round the object.
            renderer.cameraSettings.colorBackground = .outputTexture()
            let output = try RealityRenderer.CameraOutput(.singleProjection(colorTexture: texture))
            // Twice: the first frame may still be taking in the scene's resources.
            for _ in 0..<2 {
                texture.replace(region: region, mipmapLevel: 0, withBytes: clear, bytesPerRow: side * 4)
                try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
                    do {
                        try renderer.updateAndRender(deltaTime: 1.0 / 60, cameraOutput: output,
                                                     onComplete: { _ in continuation.resume() })
                    } catch {
                        continuation.resume(throwing: error)
                    }
                }
            }
        } catch {
            return nil
        }

        var bytes = [UInt8](repeating: 0, count: side * side * 4)
        texture.getBytes(&bytes, bytesPerRow: side * 4, from: region, mipmapLevel: 0)
        let space = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        let info = CGBitmapInfo(rawValue: CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue)
        guard let provider = CGDataProvider(data: Data(bytes) as CFData),
              let full = CGImage(width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: side * 4,
                                 space: space, bitmapInfo: info, provider: provider, decode: nil,
                                 shouldInterpolate: true, intent: .defaultIntent)
        else { return nil }
        guard let context = CGContext(data: nil, width: key.pixels, height: key.pixels, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: space, bitmapInfo: info.rawValue)
        else { return full }
        context.interpolationQuality = .high
        context.draw(full, in: CGRect(x: 0, y: 0, width: key.pixels, height: key.pixels))
        return context.makeImage() ?? full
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
