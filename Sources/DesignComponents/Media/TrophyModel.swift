//
//  TrophyModel.swift
//  DesignKit
//
//  The medal and the cup as real 3D objects (9.9.0; the only way they are drawn since the owner
//  chose 3D on 2026-12-20): meshes built from `TrophyModelGeometry`, metal lit by a studio
//  picture made in code, the symbol a decal on the front. No model files: the package grows by
//  this code alone.
//
//  A live object (`TrophyModel`) is drawn by DesignKit's own Metal renderer
//  (`TrophyLiveRenderer`, 9.11.3; RealityKit before, whose view showed as a black square on a
//  device): one pipeline for every object, a frame only when the object turns, none while it
//  rests; the tilt sensor's updates turn it, so SwiftUI does no work while it leans. A still one
//  (`TrophyStill`, a shelf of many) is a picture of the same meshes drawn once on the CPU
//  (`TrophyStillRenderer`) and kept in a cache. Both read the same meshes, studio and symbol, so
//  they look the same.
//

import SwiftUI
import UIKit
import Observation
import simd
import DesignTokens
import DesignSupport

/// How `UnlockMedal` and `TrophyCup` were drawn before they became 3D only.
@available(*, deprecated, message: "UnlockMedal and TrophyCup are 3D only: a live one is drawn in 3D, a still one is a picture rendered from it. Drop rendering:.")
public enum TrophyRendering: String, CaseIterable, Hashable, Sendable {
    case drawn
    case model
}

/// Work done ahead for the 3D medal and cup.
public enum TrophyModels {
    /// Works out what every medal and cup shares (both kinds' meshes, the studio light for each
    /// tier, the symbols' masks) away from the main thread, so the first object only uploads them.
    /// Call it where one may soon appear (a game's screen before an unlock, the shelf's page).
    /// Cheap when already done.
    @MainActor
    public static func prepare(systemImages: [String] = []) async {
        await TrophyModelScene.prepare(systemImages: systemImages)
    }
}

/// What building the 3D objects cost (the Gallery's "Measure 3D" sheet reads it).
@MainActor @Observable
public final class TrophyModelStats {
    public static let shared = TrophyModelStats()

    /// How long the last live object took from the start of building its scene to being ready
    /// to draw, and whether its meshes and light were already built by an earlier one.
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


/// The medal or the cup as a live 3D object at a turn. Animatable, so a spring between two turns
/// passes every angle. While `tilt` is above 0 it leans with the phone by up to that many
/// degrees, turned by the tilt sensor's updates. Where Metal is not there, its still picture.
struct TrophyModel: View, Animatable {
    enum Kind: Hashable, Sendable {
        /// The medal; the cup; the platinum cup, an orb held by blades.
        case coin, cup, orb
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

    /// Called once the object is ready to draw.
    var onReady: (@MainActor () -> Void)?

    private struct Key: Hashable {
        let kind: Kind
        let tier: UnlockMedal.Tier
        let systemImage: String?
    }

    @State private var pivot = TrophyModelPivot()
    @State private var scene: TrophyLiveScene?
    @State private var unavailable = false

    var body: some View {
        let canvas = size * TrophyModelScene.canvasScale
        ZStack {
            if let scene {
                TrophyLiveView(scene: scene, pivot: pivot, yaw: yaw, pitch: pitch, tilt: tilt)
            } else if unavailable {
                TrophyStill(kind: kind, systemImage: systemImage, tier: tier, size: size)
            }
        }
        // The scene is drawn in a larger box than the object, so a near handle or a tilted rim
        // is never cut at the edge; the layout keeps the object's own box.
        .frame(width: canvas, height: canvas)
        .allowsHitTesting(false)
        .task(id: Key(kind: kind, tier: tier, systemImage: systemImage)) {
            let started = ContinuousClock.now
            let built = await TrophyModelScene.live(kind: kind, tier: tier, systemImage: systemImage)
            guard !Task.isCancelled else { return }
            scene = built
            unavailable = built == nil
            if let built {
                TrophyModelStats.shared.record(ContinuousClock.now - started, cached: built.wasCached,
                                               triangles: built.triangles)
            }
            onReady?()
        }
        .onDisappear { pivot.stopFollowing() }
        .frame(width: size * (kind == .coin ? 1 : TrophyCupMetrics.widthRatio), height: size)
    }
}

/// The Metal view of a live object; SwiftUI passes it the turn, the pivot draws it.
private struct TrophyLiveView: UIViewRepresentable {
    let scene: TrophyLiveScene
    let pivot: TrophyModelPivot
    let yaw: Double
    let pitch: Double
    let tilt: Double

    func makeUIView(context: Context) -> TrophyMetalView {
        // `scene` exists only when the renderer does.
        let view = TrophyMetalView(renderer: TrophyLiveRenderer.shared!)
        view.scene = scene
        pivot.view = view
        pivot.kind = scene.kind
        pivot.set(yaw: yaw, pitch: pitch, tilt: tilt)
        view.setNeedsDisplay()
        return view
    }

    func updateUIView(_ view: TrophyMetalView, context: Context) {
        if view.scene !== scene {
            view.scene = scene
            pivot.kind = scene.kind
            pivot.redraw()
        }
        pivot.view = view
        pivot.set(yaw: yaw, pitch: pitch, tilt: tilt)
    }
}

/// Where a live object is turned to, and its view. While it leans with the phone, the tilt
/// sensor's own updates (30 a second, on the main thread) turn it: SwiftUI does no work while
/// it leans. A frame is drawn only when the turn changes.
@MainActor
final class TrophyModelPivot {
    weak var view: TrophyMetalView?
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

    /// Draws again at the same turn (a new scene).
    func redraw() {
        applied = nil
        apply()
    }

    /// Turns the object to the turn plus the phone's lean and draws a frame; nothing when it
    /// did not move.
    func apply() {
        guard let view else { return }
        var yaw = yaw
        var pitch = pitch
        if tilt > 0, let gaze = CreatureTilt.shared.gaze {
            yaw += gaze.x * tilt
            if kind == .coin { pitch -= gaze.y * tilt }
        }
        let turn = TrophyModelScene.orientation(kind: kind, yaw: yaw, pitch: pitch)
        guard turn.vector != applied else { return }
        applied = turn.vector
        view.orientation = turn
        view.setNeedsDisplay()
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
    /// Who waits, in `TrophyModelScene.awaited`.
    @State private var id = UUID()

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
        .onAppear {
            if shown == nil { TrophyModelScene.awaited[id] = key }
        }
        .onDisappear { TrophyModelScene.awaited[id] = nil }
        .task(id: key) {
            // One already in the cache is taken too: it may have come after the body was drawn
            // without it, and nothing else would draw the body again.
            let picture = await TrophyModelScene.still(key)
            guard !Task.isCancelled else { return }
            image = picture
            if picture != nil { TrophyModelScene.awaited[id] = nil }
        }
        .allowsHitTesting(false)
        .frame(width: size * (kind == .coin ? 1 : TrophyCupMetrics.widthRatio), height: size)
    }
}

/// Keeps what the objects share: the meshes' points, the studio blurred for each roughness, the
/// symbols' masks, the still pictures; makes a live object's GPU side from them.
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

    struct StillKey: Hashable, Sendable {
        var kind: TrophyModel.Kind
        var tier: UnlockMedal.Tier
        var systemImage: String?
        var pixels: Int
    }

    /// The stills on the screen whose picture is not there yet, for a snapshot to wait for.
    static var awaited: [UUID: StillKey] = [:]
    /// Holds each picture back this long: a test's slow machine.
    static var stillDelay: Duration = .zero

    private static var stills: [StillKey: CGImage] = [:]
    private static var stillOrder: [StillKey] = []
    private static var stillTasks: [StillKey: Task<CGImage?, Never>] = [:]
    private static var stillParts: [TrophyModel.Kind: Task<[String: TrophyMeshData], Never>] = [:]
    private static var stillStudios: [Float: Task<TrophyStillRenderer.Studio, Never>] = [:]
    private static var symbolMasks: [String: [UInt8]] = [:]
    /// The symbol's mask: a still's, and the live object's, which is seen larger.
    static let symbolMaskSide = 128
    static let liveSymbolMaskSide = 256

    /// The turn of the object: round the upright axis, then (the coin) round the level one.
    static func orientation(kind: TrophyModel.Kind, yaw: Double, pitch: Double) -> simd_quatf {
        let turn = simd_quatf(angle: Float(yaw * .pi / 180), axis: [0, 1, 0])
        guard kind == .coin else { return turn }
        return simd_quatf(angle: Float(pitch * .pi / 180), axis: [1, 0, 0]) * turn
    }

    /// A live object's GPU side, or `nil` where Metal or the shaders are not there.
    static func live(kind: TrophyModel.Kind, tier: UnlockMedal.Tier, systemImage: String?) async -> TrophyLiveScene? {
        guard let renderer = TrophyLiveRenderer.shared else { return nil }
        var look = TrophyModelLook.still(tier)
        if let systemImage {
            look.symbol = symbolMask(systemImage, side: liveSymbolMaskSide)
            look.symbolSide = look.symbol.isEmpty ? 0 : liveSymbolMaskSide
        }
        let parts = await stillMeshes(kind)
        let studio = await stillStudio(look.roughness)
        return renderer.scene(kind: kind, look: look, symbolName: systemImage, parts: parts, studio: studio)
    }

    /// The work ahead, all of it away from the main thread but the symbols' masks.
    static func prepare(systemImages: [String]) async {
        _ = await stillMeshes(.coin)
        _ = await stillMeshes(.cup)
        _ = await stillMeshes(.orb)
        for tier in [UnlockMedal.Tier.bronze, .silver, .gold, .platinum] {
            _ = await stillStudio(TrophyModelLook.roughness(tier))
        }
        for systemImage in systemImages {
            _ = symbolMask(systemImage, side: liveSymbolMaskSide)
        }
    }

    /// The symbol's glyph as it is drawn on the objects: white on clear, through `Icon` (so
    /// Phosphor when the app draws Phosphor), `pixels` square.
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

    /// The symbol's coverage, `side` square.
    private static func symbolMask(_ systemImage: String, side: Int = symbolMaskSide) -> [UInt8] {
        let cacheKey = "\(systemImage)@\(side)"
        if let cached = symbolMasks[cacheKey] { return cached }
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
        symbolMasks[cacheKey] = mask
        return mask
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
        if let image { keep(image, for: key) }
        return image
    }

    /// Into the cache, the oldest out of it.
    static func keep(_ image: CGImage, for key: StillKey) {
        guard stills[key] == nil else { return }
        stills[key] = image
        stillOrder.append(key)
        if stillOrder.count > stillCacheLimit {
            stills[stillOrder.removeFirst()] = nil
        }
    }

    /// A kind's meshes (live and still), built once away from the main thread.
    static func stillMeshes(_ kind: TrophyModel.Kind) async -> [String: TrophyMeshData] {
        if let task = stillParts[kind] { return await task.value }
        let task = Task.detached(priority: .userInitiated) { TrophyModelGeometry.parts(of: kind) }
        stillParts[kind] = task
        return await task.value
    }

    /// The studio blurred for a roughness (live and still), built once away from the main thread.
    static func stillStudio(_ roughness: Float) async -> TrophyStillRenderer.Studio {
        if let task = stillStudios[roughness] { return await task.value }
        let task = Task.detached(priority: .userInitiated) {
            TrophyStillRenderer.Studio(width: TrophyStillRenderer.studioWidth, roughness: roughness)
        }
        stillStudios[roughness] = task
        return await task.value
    }

    private static func renderStill(_ key: StillKey) async -> CGImage? {
        guard key.pixels > 0 else { return nil }
        if stillDelay > .zero { try? await Task.sleep(for: stillDelay) }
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
        let bytes = await Task.detached(priority: .utility) {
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

/// The objects' colours and roughness, shared by the live and the still ones.
@MainActor
enum TrophyModelLook {
    /// The symbol's glyph size in points, drawn under 44 pt so it is a glyph with no plate
    /// (build 215 drew a 204 pt icon, a tile on its plate, and the decal came out a dark disc).
    static let symbolPoints: CGFloat = 40

    /// How rough the metal is: polished gold and platinum the least.
    static func roughness(_ tier: UnlockMedal.Tier) -> Float {
        switch tier {
        case .bronze: 0.38
        case .silver: 0.24
        case .gold: 0.2
        case .platinum: 0.16
        }
    }

    /// The colours, linear: the metal between the tier's light and middle tones (metal shows its
    /// colour only in what it reflects, so the middle tone alone made it dim), the symbol the
    /// tier's dark metal, the plinth's lacquer.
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
}
