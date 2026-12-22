//
//  TrophyLiveRenderer.swift
//  DesignKit
//
//  The live 3D medal and cup drawn by DesignKit's own small Metal renderer (9.11.3), in place of
//  RealityKit: builds 221 to 225 showed RealityKit's live view as an opaque black square on a
//  device whatever was taken away around it, and each `RealityView` started a whole engine. Here
//  one device, one queue and one pipeline serve every object; the view is an `MTKView` with a
//  clear, non-opaque layer that draws a frame only when the object turns (a spring, a drag, the
//  phone's lean), and none at all while it rests. The meshes, the studio maps and the symbol's
//  mask are the ones the still pictures use, so live and still look the same.
//

import UIKit
import Metal
import MetalKit
import simd

/// Matches `TrophyUniforms` in Shaders/Trophy.metal.
struct TrophyLiveUniforms {
    var model: simd_float4x4
    var projection: simd_float4x4
    var metal: SIMD4<Float>
    var struck: SIMD4<Float>
    var lacquer: SIMD4<Float>
    var exposure: Float
    var surface: Int32
    var hasSymbol: Int32
    /// The medal's grain (`TrophyStillRenderer.grain(for:)`); 0: polished.
    var grain: Float = 0
}

/// One object's GPU side: its meshes, the studio maps of its roughness, its symbol, its colours.
@MainActor
final class TrophyLiveScene {
    struct Mesh {
        let positions: MTLBuffer
        let normals: MTLBuffer
        let uvs: MTLBuffer
        let indices: MTLBuffer
        let indexCount: Int
        /// 0 metal, 1 the struck symbol, 2 lacquer, 3 the glowing orb, 4 the symbol glowing on it
        /// (the shader's `surface`); 1 and 4 are decals.
        let surface: Int32
    }

    let kind: TrophyModel.Kind
    let meshes: [Mesh]
    let studio: [MTLTexture]
    let symbol: MTLTexture?
    let look: TrophyStillLook
    let triangles: Int
    let wasCached: Bool

    init(kind: TrophyModel.Kind, meshes: [Mesh], studio: [MTLTexture], symbol: MTLTexture?,
         look: TrophyStillLook, triangles: Int, wasCached: Bool) {
        self.kind = kind
        self.meshes = meshes
        self.studio = studio
        self.symbol = symbol
        self.look = look
        self.triangles = triangles
        self.wasCached = wasCached
    }
}

/// The device, the pipeline and what the objects share on the GPU, made once.
@MainActor
final class TrophyLiveRenderer {
    /// `nil` where there is no Metal device or the compiled shaders are missing; the objects
    /// then show their still picture.
    static let shared: TrophyLiveRenderer? = TrophyLiveRenderer()

    static let colorFormat = MTLPixelFormat.bgra8Unorm
    static let depthFormat = MTLPixelFormat.depth32Float
    static let sampleCount = 4

    let device: MTLDevice
    let queue: MTLCommandQueue
    private let opaque: MTLRenderPipelineState
    private let decal: MTLRenderPipelineState
    private let writesDepth: MTLDepthStencilState
    private let readsDepth: MTLDepthStencilState
    private let blank: MTLTexture

    private var meshes: [TrophyModel.Kind: [String: TrophyLiveScene.Mesh]] = [:]
    private var studios: [Float: [MTLTexture]] = [:]
    private var symbols: [String: MTLTexture] = [:]

    private init?() {
        #if targetEnvironment(simulator)
        let name = "DesignKitShaders-iphonesimulator"
        #else
        let name = "DesignKitShaders-iphoneos"
        #endif
        guard let device = MTLCreateSystemDefaultDevice(),
              let queue = device.makeCommandQueue(),
              let url = Bundle.module.url(forResource: name, withExtension: "metallib", subdirectory: "Shaders"),
              let library = try? device.makeLibrary(URL: url),
              let vertex = library.makeFunction(name: "trophyVertex"),
              let fragment = library.makeFunction(name: "trophyFragment")
        else { return nil }

        func pipeline(blends: Bool) -> MTLRenderPipelineState? {
            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = vertex
            descriptor.fragmentFunction = fragment
            descriptor.rasterSampleCount = Self.sampleCount
            descriptor.depthAttachmentPixelFormat = Self.depthFormat
            let colour = descriptor.colorAttachments[0]!
            colour.pixelFormat = Self.colorFormat
            if blends {
                // Premultiplied over what is there.
                colour.isBlendingEnabled = true
                colour.rgbBlendOperation = .add
                colour.alphaBlendOperation = .add
                colour.sourceRGBBlendFactor = .one
                colour.sourceAlphaBlendFactor = .one
                colour.destinationRGBBlendFactor = .oneMinusSourceAlpha
                colour.destinationAlphaBlendFactor = .oneMinusSourceAlpha
            }
            return try? device.makeRenderPipelineState(descriptor: descriptor)
        }

        let write = MTLDepthStencilDescriptor()
        write.depthCompareFunction = .less
        write.isDepthWriteEnabled = true
        let read = MTLDepthStencilDescriptor()
        read.depthCompareFunction = .lessEqual
        read.isDepthWriteEnabled = false

        let blankDescriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r8Unorm, width: 1, height: 1,
                                                                       mipmapped: false)
        guard let opaque = pipeline(blends: false),
              let decal = pipeline(blends: true),
              let writesDepth = device.makeDepthStencilState(descriptor: write),
              let readsDepth = device.makeDepthStencilState(descriptor: read),
              let blank = device.makeTexture(descriptor: blankDescriptor)
        else { return nil }
        self.device = device
        self.queue = queue
        self.opaque = opaque
        self.decal = decal
        self.writesDepth = writesDepth
        self.readsDepth = readsDepth
        self.blank = blank
    }

    // MARK: - Resources

    /// An object's GPU side from what the stills use; meshes, studio maps and symbols are made
    /// once and shared.
    func scene(kind: TrophyModel.Kind, look: TrophyStillLook, symbolName: String?,
               parts: [String: TrophyMeshData], studio: TrophyStillRenderer.Studio) -> TrophyLiveScene? {
        let wasCached = meshes[kind] != nil && studios[look.roughness] != nil
        let kindMeshes = meshes[kind] ?? makeMeshes(parts)
        meshes[kind] = kindMeshes
        let maps = studios[look.roughness] ?? makeStudio(studio)
        guard maps.count == 4 else { return nil }
        studios[look.roughness] = maps

        var symbol: MTLTexture?
        if let symbolName, look.symbolSide > 0 {
            symbol = symbols[symbolName] ?? makeSymbol(look)
            symbols[symbolName] = symbol
        }

        let order: [String]
        switch kind {
        case .coin: order = ["coin", "coin.symbol"]
        case .cup: order = ["cup.metal", "cup.plinth", "cup.plaque", "cup.symbol"]
        case .orb: order = ["orb.metal", "orb.glass", "orb.symbol"]
        }
        let ordered = order.compactMap { kindMeshes[$0] }
        let triangles = ordered.reduce(0) { $0 + $1.indexCount / 3 }
        return TrophyLiveScene(kind: kind, meshes: ordered, studio: maps, symbol: symbol, look: look,
                               triangles: triangles, wasCached: wasCached)
    }

    private func makeMeshes(_ parts: [String: TrophyMeshData]) -> [String: TrophyLiveScene.Mesh] {
        var made: [String: TrophyLiveScene.Mesh] = [:]
        for (key, data) in parts where !data.indices.isEmpty {
            let surface: Int32 = key == "orb.symbol" ? 4
                : key.hasSuffix("symbol") ? 1
                : key == "cup.plinth" ? 2
                : key == "orb.glass" ? 3 : 0
            guard let positions = buffer(data.positions),
                  let normals = buffer(data.normals),
                  let uvs = buffer(data.uvs),
                  let indices = buffer(data.indices)
            else { continue }
            made[key] = .init(positions: positions, normals: normals, uvs: uvs, indices: indices,
                              indexCount: data.indices.count, surface: surface)
        }
        return made
    }

    private func buffer<T>(_ array: [T]) -> MTLBuffer? {
        guard !array.isEmpty else { return nil }
        return array.withUnsafeBytes { bytes in
            device.makeBuffer(bytes: bytes.baseAddress!, length: bytes.count, options: .storageModeShared)
        }
    }

    /// The studio maps (sharp, glossy, rough, diffuse) as 32-bit float textures.
    private func makeStudio(_ studio: TrophyStillRenderer.Studio) -> [MTLTexture] {
        [studio.sharp, studio.glossy, studio.rough, studio.diffuse].compactMap { map in
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r32Float, width: studio.width,
                                                                      height: studio.height, mipmapped: false)
            descriptor.usage = .shaderRead
            guard let texture = device.makeTexture(descriptor: descriptor) else { return nil }
            map.withUnsafeBytes { bytes in
                texture.replace(region: MTLRegionMake2D(0, 0, studio.width, studio.height), mipmapLevel: 0,
                                withBytes: bytes.baseAddress!, bytesPerRow: studio.width * MemoryLayout<Float>.stride)
            }
            return texture
        }
    }

    /// The symbol's coverage, rows from the top.
    private func makeSymbol(_ look: TrophyStillLook) -> MTLTexture? {
        let side = look.symbolSide
        guard side > 0, look.symbol.count == side * side else { return nil }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .r8Unorm, width: side, height: side,
                                                                  mipmapped: false)
        descriptor.usage = .shaderRead
        guard let texture = device.makeTexture(descriptor: descriptor) else { return nil }
        look.symbol.withUnsafeBytes { bytes in
            texture.replace(region: MTLRegionMake2D(0, 0, side, side), mipmapLevel: 0,
                            withBytes: bytes.baseAddress!, bytesPerRow: side)
        }
        return texture
    }

    // MARK: - Drawing

    /// Draws the object turned to `orientation` into `encoder`: the opaque parts, then the
    /// symbol over them.
    func encode(_ scene: TrophyLiveScene, orientation: simd_quatf, into encoder: MTLRenderCommandEncoder) {
        var uniforms = TrophyLiveUniforms(
            model: Self.model(kind: scene.kind, orientation: orientation),
            projection: Self.projection,
            metal: SIMD4(scene.look.metal, 1),
            struck: SIMD4(scene.look.struck, 1),
            lacquer: SIMD4(scene.look.lacquer, 1),
            exposure: TrophyStillRenderer.exposure,
            surface: 0,
            hasSymbol: scene.symbol == nil ? 0 : 1,
            grain: TrophyStillRenderer.grain(for: scene.kind)
        )
        encoder.setCullMode(.none)
        for (index, texture) in scene.studio.enumerated() {
            encoder.setFragmentTexture(texture, index: index)
        }
        encoder.setFragmentTexture(scene.symbol ?? blank, index: 4)

        for decals in [false, true] {
            encoder.setRenderPipelineState(decals ? decal : opaque)
            encoder.setDepthStencilState(decals ? readsDepth : writesDepth)
            for mesh in scene.meshes where (mesh.surface == 1 || mesh.surface == 4) == decals {
                if decals && scene.symbol == nil { continue }
                uniforms.surface = mesh.surface
                encoder.setVertexBuffer(mesh.positions, offset: 0, index: 0)
                encoder.setVertexBuffer(mesh.normals, offset: 0, index: 1)
                encoder.setVertexBuffer(mesh.uvs, offset: 0, index: 2)
                encoder.setVertexBytes(&uniforms, length: MemoryLayout<TrophyLiveUniforms>.stride, index: 3)
                encoder.setFragmentBytes(&uniforms, length: MemoryLayout<TrophyLiveUniforms>.stride, index: 0)
                encoder.drawIndexedPrimitives(type: .triangle, indexCount: mesh.indexCount, indexType: .uint32,
                                              indexBuffer: mesh.indices, indexBufferOffset: 0)
            }
        }
    }

    /// The object in front of the eye (at the origin, looking down -z), at the distance that
    /// fits the scene's box: as `TrophyStillRenderer.Transform`, plus the turn.
    static func model(kind: TrophyModel.Kind, orientation: simd_quatf) -> simd_float4x4 {
        let focal = 1 / tan(TrophyModelScene.fieldOfView / 2 * .pi / 180)
        let distance = Float(TrophyModelScene.canvasScale) / 2 * focal
        var translation = matrix_identity_float4x4
        translation.columns.3 = SIMD4(0, 0, -distance, 1)
        let stand = kind != .coin
            ? simd_quatf(angle: TrophyModelScene.cupElevation, axis: [1, 0, 0])
            : simd_quatf(angle: 0, axis: [0, 1, 0])
        // The coin is turned on its own axis (y); stood up, it faces the viewer.
        let base = kind == .coin
            ? simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
            : simd_quatf(angle: 0, axis: [0, 1, 0])
        return translation * simd_float4x4(stand * orientation * base)
    }

    /// A perspective of `TrophyModelScene.fieldOfView` on a square, Metal's depth 0 to 1.
    static let projection: simd_float4x4 = {
        let focal = 1 / tan(TrophyModelScene.fieldOfView / 2 * .pi / 180)
        let near: Float = 0.05
        let far: Float = 20
        return simd_float4x4(columns: (
            SIMD4(focal, 0, 0, 0),
            SIMD4(0, focal, 0, 0),
            SIMD4(0, 0, far / (near - far), -1),
            SIMD4(0, 0, near * far / (near - far), 0)
        ))
    }()
}

/// The live object's view: a clear Metal layer that draws only when asked (`setNeedsDisplay`).
final class TrophyMetalView: MTKView {
    var scene: TrophyLiveScene?
    var orientation = simd_quatf(angle: 0, axis: [0, 1, 0])

    init(renderer: TrophyLiveRenderer) {
        super.init(frame: .zero, device: renderer.device)
        colorPixelFormat = TrophyLiveRenderer.colorFormat
        depthStencilPixelFormat = TrophyLiveRenderer.depthFormat
        sampleCount = TrophyLiveRenderer.sampleCount
        clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        // A clear background: neither the view nor its Metal layer is opaque.
        isOpaque = false
        layer.isOpaque = false
        backgroundColor = .clear
        framebufferOnly = true
        // No frame loop: a frame is drawn when the object turns, and none while it rests.
        isPaused = true
        enableSetNeedsDisplay = true
        isUserInteractionEnabled = false
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        MainActor.assumeIsolated {
            guard let scene,
                  let renderer = TrophyLiveRenderer.shared,
                  drawableSize.width > 0, drawableSize.height > 0,
                  let pass = currentRenderPassDescriptor,
                  let drawable = currentDrawable,
                  let buffer = renderer.queue.makeCommandBuffer(),
                  let encoder = buffer.makeRenderCommandEncoder(descriptor: pass)
            else { return }
            renderer.encode(scene, orientation: orientation, into: encoder)
            encoder.endEncoding()
            buffer.present(drawable)
            buffer.commit()
        }
    }
}
