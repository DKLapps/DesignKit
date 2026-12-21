//
//  TrophyModel.swift
//  DesignKit
//
//  The medal and the cup as real 3D objects (9.9.0; the only way they are drawn since the owner
//  chose 3D on 2026-12-20): RealityKit meshes built from `TrophyModelGeometry`, physically based
//  metal lit by a studio picture made in code, the symbol a decal on the front. No model files:
//  the package grows by this code alone and RealityKit is part of iOS.
//
//  A live object (`TrophyModel`) is a `RealityView` whose pivot the tilt sensor's updates turn:
//  SwiftUI does no work while it leans with the phone. Its RealityKit resources (meshes, light,
//  decals) are made inside a `RealityView` only; `TrophyModels.prepare` does the CPU work ahead.
//  A still one (`TrophyStill`, a shelf of many) is a picture of the same meshes drawn once on
//  the CPU (`TrophyStillRenderer`), kept in a cache: a shelf costs pictures, not running 3D
//  views, and nothing but the live object uses RealityKit.
//

import SwiftUI
import UIKit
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
    /// Works out what every medal and cup shares (the studio's pixels, both kinds' mesh points,
    /// the symbols' pictures), so the first object only makes its RealityKit resources. Call it where one may
    /// soon appear (a game's screen before an unlock, the shelf's page). Cheap when already done.
    @MainActor
    public static func prepare(systemImages: [String] = []) async {
        await TrophyModelScene.prepare(systemImages: systemImages)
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
/// many degrees, turned by the tilt sensor's updates.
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

    /// Called once the scene is built and showing.
    var onReady: (@MainActor () -> Void)?

    @State private var pivot = TrophyModelPivot()

    var body: some View {
        let pivot = pivot
        let kind = kind
        let tier = tier
        let systemImage = systemImage
        let (yaw, pitch, tilt) = (yaw, pitch, tilt)
        let onReady = onReady
        // Nothing but the scene in the view: no RealityKit event subscription and no opacity on
        // the view (build 223 showed the live object as a black square with both).
        RealityView { content in
            content.camera = .virtual
            let started = ContinuousClock.now
            guard let scene = await TrophyModelScene.make(kind: kind, tier: tier, systemImage: systemImage) else { return }
            content.add(scene.root)
            pivot.kind = kind
            pivot.entity = scene.pivot
            pivot.set(yaw: yaw, pitch: pitch, tilt: tilt)
            TrophyModelStats.shared.record(ContinuousClock.now - started, cached: scene.wasCached,
                                           triangles: scene.triangles)
            onReady?()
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
        .onDisappear { pivot.stopFollowing() }
    }
}

/// The entity an object turns and where it is turned to, kept across updates. While it leans
/// with the phone, the tilt sensor's own updates turn it (30 a second, on the main thread):
/// SwiftUI does no work while it leans.
@MainActor
final class TrophyModelPivot {
    var entity: Entity?
    var kind: TrophyModel.Kind = .coin
    private var yaw = 0.0
    private var pitch = 0.0
    private var tilt = 0.0
    private var applied: SIMD4<Float>?
    private var following = false

    func set(yaw: Double, pitch: Double, tilt: Double) {
        self.yaw = yaw
        self.pitch = pitch
        self.tilt = tilt
        if tilt > 0, !following {
            following = true
            CreatureTilt.shared.observe(self) { [weak self] in
                MainActor.assumeIsolated { self?.apply() }
            }
        } else if tilt == 0, following {
            stopFollowing()
        }
        apply()
    }

    func stopFollowing() {
        guard following else { return }
        following = false
        CreatureTilt.shared.forget(self)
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
    /// A still is drawn this many times larger and averaged down: smooth edges.
    static let stillSupersampling = 2
    /// How many still pictures are kept.
    static let stillCacheLimit = 40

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
    private static var stillParts: [TrophyModel.Kind: Task<[String: TrophyMeshData], Never>] = [:]
    private static var stillStudios: [Float: Task<TrophyStillRenderer.Studio, Never>] = [:]
    private static var symbolMasks: [String: [UInt8]] = [:]
    static let symbolMaskSide = 128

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
            let parts = await stillMeshes(kind)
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
        return try? MeshResource.generate(from: [descriptor])
    }

    /// The studio the metal reflects, built once.
    private static func studioLight() async -> EnvironmentResource? {
        if let studio { return studio }
        if let studioTask { return await studioTask.value }
        let task = Task { @MainActor () -> EnvironmentResource? in
            let width = studioWidth
            let bytes = await studioBytes()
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

    private static let studioWidth = 512
    private static var studioBytesTask: Task<[UInt8], Never>?

    /// The studio picture's pixels, worked out once away from the main thread.
    private static func studioBytes() async -> [UInt8] {
        if let studioBytesTask { return await studioBytesTask.value }
        let width = studioWidth
        let task = Task.detached(priority: .userInitiated) { TrophyModelGeometry.studio(width: width) }
        studioBytesTask = task
        return await task.value
    }

    /// The work ahead: only what the CPU computes (the meshes' points, the studio's pixels, the
    /// symbols' pictures). The RealityKit resources themselves are made the first time a
    /// `RealityView` builds its scene, never outside one.
    static func prepare(systemImages: [String]) async {
        _ = await studioBytes()
        _ = await stillMeshes(.coin)
        _ = await stillMeshes(.cup)
        for systemImage in systemImages {
            _ = symbolPicture(systemImage)
        }
    }

    private static var symbolPictures: [String: CGImage] = [:]

    /// The decal's picture, drawn once.
    private static func symbolPicture(_ systemImage: String) -> CGImage? {
        if let cached = symbolPictures[systemImage] { return cached }
        let image = symbolImage(systemImage, pixels: TrophyModelLook.symbolPixels)
        symbolPictures[systemImage] = image
        return image
    }

    /// The symbol's glyph as it is drawn on the objects: white on clear, through `Icon` (so
    /// Phosphor when the app draws Phosphor), `TrophyModelLook.symbolPixels` square.
    private static func symbolImage(_ systemImage: String, pixels: CGFloat) -> CGImage? {
        let side = TrophyModelLook.symbolPoints
        let renderer = ImageRenderer(content:
            Icon(source: .sfSymbol(systemImage), style: .glyph(side * 0.84, tint: .monochrome(.white)))
                .frame(width: side, height: side)
                .environment(\.dynamicTypeSize, .large)
        )
        renderer.scale = pixels / side
        return renderer.cgImage
    }

    /// The symbol's coverage for a still, `symbolMaskSide` square.
    private static func symbolMask(_ systemImage: String) -> [UInt8] {
        if let cached = symbolMasks[systemImage] { return cached }
        let side = symbolMaskSide
        guard let image = symbolImage(systemImage, pixels: CGFloat(side)),
              let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)
        else { return [] }
        // The white glyph over black: the grey is its coverage.
        context.setFillColor(gray: 0, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: side, height: side))
        context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
        guard let data = context.data else { return [] }
        let mask = Array(UnsafeBufferPointer(start: data.assumingMemoryBound(to: UInt8.self), count: side * side))
        symbolMasks[systemImage] = mask
        return mask
    }

    /// The symbol as a white mask on clear, drawn through `Icon` (so Phosphor when the app
    /// draws Phosphor).
    static func symbolTexture(_ systemImage: String) async -> TextureResource? {
        if let cached = symbols[systemImage] { return cached }
        // A glyph (under 44 pt, so no plate: build 215 drew a 204 pt icon, a tile on its plate,
        // and the decal came out a dark disc), drawn at a scale that makes it 256 pixels.
        guard let image = symbolPicture(systemImage),
              let texture = try? await TextureResource(image: image, options: .init(semantic: .color))
        else { return nil }
        symbols[systemImage] = texture
        return texture
    }

    // MARK: - Stills

    static func cachedStill(_ key: StillKey) -> CGImage? {
        stills[key]
    }

    /// The object resting, facing the viewer, as a picture `key.pixels` square, drawn away from
    /// the main thread; asking again for one being drawn waits for it.
    static func still(_ key: StillKey) async -> CGImage? {
        if let image = stills[key] { return image }
        if let task = stillTasks[key] { return await task.value }
        let task = Task { @MainActor () -> CGImage? in
            let started = ContinuousClock.now
            let image = await renderStill(key)
            TrophyModelStats.shared.recordStill(ContinuousClock.now - started)
            return image
        }
        stillTasks[key] = task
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

    /// A kind's meshes for the stills, built once away from the main thread.
    private static func stillMeshes(_ kind: TrophyModel.Kind) async -> [String: TrophyMeshData] {
        if let task = stillParts[kind] { return await task.value }
        let task = Task.detached(priority: .userInitiated) { TrophyModelGeometry.parts(of: kind) }
        stillParts[kind] = task
        return await task.value
    }

    /// The studio blurred for a roughness, built once away from the main thread.
    private static func stillStudio(_ roughness: Float) async -> TrophyStillRenderer.Studio {
        if let task = stillStudios[roughness] { return await task.value }
        let task = Task.detached(priority: .userInitiated) {
            TrophyStillRenderer.Studio(width: TrophyStillRenderer.studioWidth, roughness: roughness)
        }
        stillStudios[roughness] = task
        return await task.value
    }

    private static func renderStill(_ key: StillKey) async -> CGImage? {
        guard key.pixels > 0 else { return nil }
        var look = TrophyModelLook.still(key.tier)
        if let systemImage = key.systemImage {
            look.symbol = symbolMask(systemImage)
            look.symbolSide = look.symbol.isEmpty ? 0 : symbolMaskSide
        }
        let kind = key.kind
        let pixels = key.pixels
        let supersampling = stillSupersampling
        let parts = await stillMeshes(kind)
        let studio = await stillStudio(look.roughness)
        let bytes = await Task.detached(priority: .userInitiated) {
            TrophyStillRenderer.render(kind: kind, look: look, pixels: pixels, supersampling: supersampling,
                                       parts: parts, studio: studio)
        }.value
        guard !bytes.isEmpty,
              let provider = CGDataProvider(data: Data(bytes) as CFData),
              let space = CGColorSpace(name: CGColorSpace.sRGB)
        else { return nil }
        return CGImage(width: pixels, height: pixels, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: pixels * 4,
                       space: space, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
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

    /// The live materials' colours for the CPU still, linear.
    static func still(_ tier: UnlockMedal.Tier) -> TrophyStillLook {
        func linear(_ color: Color) -> SIMD3<Float> {
            let resolved = color.resolve(in: EnvironmentValues())
            return SIMD3(resolved.linearRed, resolved.linearGreen, resolved.linearBlue)
        }
        return TrophyStillLook(metal: linear(metalTone(tier)), struck: linear(tier.metal[2]),
                               lacquer: linear(TrophyCupMetrics.plinth[1]), roughness: roughness(tier))
    }

    static func metalTone(_ tier: UnlockMedal.Tier) -> Color {
        tier.metal[0].mix(with: tier.metal[1], by: 0.45)
    }

    static func metal(_ tier: UnlockMedal.Tier) -> PhysicallyBasedMaterial {
        var material = PhysicallyBasedMaterial()
        // Between the metal's light and middle tones: metal shows its colour only in what it
        // reflects, so the middle tone alone made it dim.
        material.baseColor = .init(tint: UIColor(metalTone(tier)))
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
