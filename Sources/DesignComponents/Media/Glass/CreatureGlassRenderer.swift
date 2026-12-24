//
//  CreatureGlassRenderer.swift
//  DesignKit
//
//  The Metal side of `ParticleCreature`'s bodies (9.18.0). One device, one queue, and for each body
//  three pipelines (the body, the particles over it, what it wears) from the shaders the package ships compiled
//  (Shaders/Creature*.metal). It draws a frame into a layer or a picture into an image, says when
//  a body can be drawn, and watches how long the GPU works: on a phone that is slow at it, hot or
//  in Low Power Mode the bodies are drawn at a lower resolution and with one ray of light.
//

import DesignSupport
import Metal
import Observation
import UIKit
import simd

/// Matches `GlassUniforms` in Shaders/CreatureGlassHead.h: vectors of four only, so the layouts
/// agree.
struct CreatureGlassUniforms {
    var view: SIMD4<Float>
    var camera: SIMD4<Float>
    var cameraX: SIMD4<Float>
    var cameraY: SIMD4<Float>
    var cameraZ: SIMD4<Float>
    var tone0: SIMD4<Float>
    var tone1: SIMD4<Float>
    var tone2: SIMD4<Float>
    var tone3: SIMD4<Float>
    var base: SIMD4<Float>
    var shape: SIMD4<Float>
    var wobble: SIMD4<Float>
    var dent: SIMD4<Float>
    var ripple: SIMD4<Float>
    var coin: SIMD4<Float>
    var coinNormal: SIMD4<Float>
    var touch: SIMD4<Float>
    var gold: SIMD4<Float>
    var options: SIMD4<Float>
    var lights: (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>, SIMD4<Float>)
}

/// Matches `GlassParticle` in Shaders/CreatureGlassTail.h.
struct CreatureGlassParticle {
    var place: SIMD4<Float>
    var colour: SIMD4<Float>
    var stretch: SIMD4<Float>
}

/// What the Gallery's cost screen reads: how long the GPU worked on each frame, seconds, called
/// from Metal's thread. Not for apps.
@_spi(Gallery)
public enum CreatureGlassMeter {
    nonisolated(unsafe) public static var onFrame: (@Sendable (_ gpuTime: Double) -> Void)?
    /// The same of what it wears, drawn in a layer of its own (9.22.0).
    nonisolated(unsafe) public static var onWear: (@Sendable (_ gpuTime: Double) -> Void)?
}

/// How finely a frame is drawn.
struct CreatureGlassQuality: Equatable {
    /// Pixels per point of the body; the face is always as sharp as the screen.
    var resolution: CGFloat
    /// Three rays behind each pixel, the rainbow edge, or one.
    var rays: Int

    /// - Parameters:
    ///   - side: The picture's, points. A small body has no room for a rainbow, but needs its edge.
    ///   - load: `CreatureGlassLoad.level`.
    static func live(side: CGFloat, load: Int) -> CreatureGlassQuality {
        if side < 90 { return CreatureGlassQuality(resolution: load == 0 ? 3 : 2, rays: 1) }
        switch load {
        case 0: return CreatureGlassQuality(resolution: 2, rays: 3)
        case 1: return CreatureGlassQuality(resolution: 1.5, rays: 1)
        default: return CreatureGlassQuality(resolution: 1.2, rays: 1)
        }
    }
}

/// How much of the GPU's time all the live bodies on screen take, and how finely they are drawn
/// for it.
final class CreatureGlassLoad: @unchecked Sendable {
    static let shared = CreatureGlassLoad()

    /// The share of the GPU's time they may take together: over it they are drawn more cheaply.
    static let most = 0.36
    /// Under it, for `calm` windows in a row, finer again: a step finer costs about four times as
    /// much.
    static let least = 0.06
    static let calm = 4
    static let window = 1.0

    private let lock = NSLock()
    private var sum = 0.0
    private var from: Double?
    private var quiet = 0
    private var slowness = 0

    /// 0: everything; 1 and 2: cheaper.
    var level: Int {
        lock.lock()
        let slowness = slowness
        lock.unlock()
        let process = ProcessInfo.processInfo
        let isHot = process.thermalState == .serious || process.thermalState == .critical
        return max(slowness, process.isLowPowerModeEnabled || isHot ? 1 : 0)
    }

    /// - Parameters:
    ///   - seconds: How long the GPU worked on a frame of one body.
    ///   - time: When it was done, seconds.
    func add(_ seconds: Double, at time: Double) {
        guard seconds > 0, seconds < 1 else { return }
        lock.lock()
        defer { lock.unlock() }
        guard let from, time - from < Self.window * 3 else {
            // The first frame, or the first after a pause.
            from = time
            sum = 0
            quiet = 0
            return
        }
        sum += seconds
        let passed = time - from
        guard passed >= Self.window else { return }
        let share = sum / passed
        if share > Self.most {
            slowness = min(2, slowness + 1)
            quiet = 0
        } else if share < Self.least, slowness > 0 {
            quiet += 1
            if quiet >= Self.calm {
                slowness -= 1
                quiet = 0
            }
        } else {
            quiet = 0
        }
        self.from = time
        sum = 0
    }
}

@MainActor
final class CreatureGlassRenderer {
    /// `nil` where there is no Metal device or the compiled shaders are missing: the character is
    /// then the sphere of particles.
    static let shared: CreatureGlassRenderer? = CreatureGlassRenderer()

    static let colourFormat = MTLPixelFormat.bgra8Unorm

    /// Which bodies can be drawn, for the views to watch.
    @Observable
    final class Bodies {
        fileprivate(set) var ready: Set<CreatureGlassKind> = []
        /// Their pipelines could not be made on this device.
        fileprivate(set) var refused: Set<CreatureGlassKind> = []
    }

    private struct Pipelines: @unchecked Sendable {
        let glass: MTLRenderPipelineState
        let swarm: MTLRenderPipelineState
        let wear: MTLRenderPipelineState
    }

    let device: MTLDevice
    let queue: MTLCommandQueue
    let bodies = Bodies()
    private let library: MTLLibrary
    private var pipelines: [CreatureGlassKind: Pipelines] = [:]
    private var asked: Set<CreatureGlassKind> = []
    private let pictures = NSCache<PictureKey, UIImage>()
    /// How long the GPU worked on the last picture, seconds: the tests compare what things cost.
    private(set) var pictureTime: Double = 0

    private init?() {
        #if targetEnvironment(simulator)
        let name = "DesignKitShaders-iphonesimulator"
        #else
        let name = "DesignKitShaders-iphoneos"
        #endif
        guard let device = MTLCreateSystemDefaultDevice(),
              let queue = device.makeCommandQueue(),
              let url = Bundle.module.url(forResource: name, withExtension: "metallib", subdirectory: "Shaders"),
              let library = try? device.makeLibrary(URL: url)
        else { return nil }
        self.device = device
        self.queue = queue
        self.library = library
        pictures.totalCostLimit = 32 * 1024 * 1024
    }

    // MARK: Pipelines

    private func descriptor(_ kind: CreatureGlassKind, _ vertex: String, _ fragment: String) -> MTLRenderPipelineDescriptor? {
        let descriptor = MTLRenderPipelineDescriptor()
        guard let first = library.makeFunction(name: kind.shaderName + vertex),
              let second = library.makeFunction(name: kind.shaderName + fragment)
        else { return nil }
        descriptor.vertexFunction = first
        descriptor.fragmentFunction = second
        let colour = descriptor.colorAttachments[0]!
        colour.pixelFormat = Self.colourFormat
        // Premultiplied over what is there.
        colour.isBlendingEnabled = true
        colour.sourceRGBBlendFactor = .one
        colour.sourceAlphaBlendFactor = .one
        colour.destinationRGBBlendFactor = .oneMinusSourceAlpha
        colour.destinationAlphaBlendFactor = .oneMinusSourceAlpha
        return descriptor
    }

    /// Makes the body's pipelines away from the main thread, once; `bodies.ready` says when.
    func prepare(_ kind: CreatureGlassKind) {
        guard pipelines[kind] == nil else {
            // A picture made them first.
            if !bodies.ready.contains(kind) { bodies.ready.insert(kind) }
            return
        }
        guard !asked.contains(kind) else { return }
        asked.insert(kind)
        guard let work = work(kind) else {
            bodies.refused.insert(kind)
            return
        }
        Task.detached(priority: .userInitiated) { [weak self] in
            let made = work.make()
            await self?.finish(made, for: kind)
        }
    }

    private func work(_ kind: CreatureGlassKind) -> PipelineWork? {
        guard let glass = descriptor(kind, "Vertex", "Fragment"),
              let swarm = descriptor(kind, "SwarmVertex", "SwarmFragment"),
              let wear = descriptor(kind, "Vertex", "WearFragment")
        else { return nil }
        return PipelineWork(device: device, glass: glass, swarm: swarm, wear: wear)
    }

    /// The descriptors on their way to another thread; nothing else holds them.
    private struct PipelineWork: @unchecked Sendable {
        let device: MTLDevice
        let glass: MTLRenderPipelineDescriptor
        let swarm: MTLRenderPipelineDescriptor
        let wear: MTLRenderPipelineDescriptor

        func make() -> Pipelines? {
            guard let first = try? device.makeRenderPipelineState(descriptor: glass),
                  let second = try? device.makeRenderPipelineState(descriptor: swarm),
                  let third = try? device.makeRenderPipelineState(descriptor: wear)
            else { return nil }
            return Pipelines(glass: first, swarm: second, wear: third)
        }
    }

    private func finish(_ made: Pipelines?, for kind: CreatureGlassKind) {
        if let made = pipelines[kind] ?? made {
            keep(made, for: kind)
        } else {
            bodies.refused.insert(kind)
        }
    }

    private func keep(_ made: Pipelines, for kind: CreatureGlassKind) {
        pipelines[kind] = made
        if !bodies.ready.contains(kind) { bodies.ready.insert(kind) }
    }

    /// The body's pipelines now, for a picture.
    private func pipelinesNow(_ kind: CreatureGlassKind) -> Pipelines? {
        if let made = pipelines[kind] { return made }
        guard let made = work(kind)?.make() else { return nil }
        pipelines[kind] = made
        return made
    }

    // MARK: A frame

    func makeParticleBuffer(_ count: Int) -> MTLBuffer? {
        device.makeBuffer(length: count * MemoryLayout<CreatureGlassParticle>.stride, options: .storageModeShared)
    }

    /// The body, then the swarm over it.
    /// - Returns: Whether the body's pipelines are there.
    @discardableResult
    func encode(_ model: CreatureGlassModel, width: Int, height: Int, isDark: Bool, isStrong: Bool, rays: Int,
                particles: MTLBuffer, into encoder: MTLRenderCommandEncoder) -> Bool {
        guard let body = pipelines[model.kind] else { return false }
        var uniforms = model.uniforms(width: Float(width), height: Float(height), isDark: isDark, isStrong: isStrong, rays: rays)
        let size = MemoryLayout<CreatureGlassUniforms>.stride
        encoder.setRenderPipelineState(body.glass)
        encoder.setFragmentBytes(&uniforms, length: size, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)

        let count = min(model.count, particles.length / MemoryLayout<CreatureGlassParticle>.stride)
        let room = particles.contents().bindMemory(to: CreatureGlassParticle.self, capacity: count)
        model.write(particles: UnsafeMutableBufferPointer(start: room, count: count), isDark: isDark)
        encoder.setRenderPipelineState(body.swarm)
        encoder.setVertexBuffer(particles, offset: 0, index: 0)
        encoder.setVertexBytes(&uniforms, length: size, index: 1)
        encoder.drawPrimitives(type: .point, vertexStart: 0, vertexCount: count)
        return true
    }

    /// What it wears, in a picture `room` larger than the body's.
    @discardableResult
    func encodeWear(_ pieces: [CreatureWearUniforms], on model: CreatureGlassModel, width: Int, height: Int, isDark: Bool,
                    isStrong: Bool, room: CGFloat, into encoder: MTLRenderCommandEncoder) -> Bool {
        guard let body = pipelines[model.kind] else { return false }
        var uniforms = model.uniforms(width: Float(width), height: Float(height), isDark: isDark, isStrong: isStrong,
                                      rays: 1, room: Float(room))
        encoder.setRenderPipelineState(body.wear)
        encoder.setFragmentBytes(&uniforms, length: MemoryLayout<CreatureGlassUniforms>.stride, index: 0)
        for var piece in pieces {
            // Only the square it is in: the rest of the picture costs nothing.
            let frame = model.square(round: piece.bound, side: CGFloat(width), room: room)
                .intersection(CGRect(x: 0, y: 0, width: width, height: height)).integral
            guard frame.width >= 1, frame.height >= 1 else { continue }
            encoder.setScissorRect(MTLScissorRect(x: Int(frame.minX), y: Int(frame.minY), width: Int(frame.width),
                                                  height: Int(frame.height)))
            encoder.setFragmentBytes(&piece, length: MemoryLayout<CreatureWearUniforms>.stride, index: 1)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        }
        return true
    }

    // MARK: A picture

    /// What a still body looks like: the same key gives the same picture.
    final class PictureKey: NSObject {
        private let words: [AnyHashable]

        init(_ words: [AnyHashable]) {
            self.words = words
        }

        override var hash: Int { words.hashValue }
        override func isEqual(_ object: Any?) -> Bool { (object as? PictureKey)?.words == words }
    }

    /// A still body as a picture `side` points square, without its face; `nil` where the GPU will
    /// not draw now (a widget, an app in the background).
    /// - Parameter wear: What it wears, alone, instead of the body; `side` is then that picture's.
    func picture(_ model: CreatureGlassModel, side: CGFloat, scale: CGFloat, isDark: Bool, isStrong: Bool = false,
                 wear: [CreatureWearUniforms]? = nil, key: PictureKey) -> UIImage? {
        if let made = pictures.object(forKey: key) { return made }
        guard pipelinesNow(model.kind) != nil else { return nil }
        let pixels = Int((side * scale).rounded())
        guard pixels > 0, pixels <= 4096, let image = render(model, pixels: pixels, isDark: isDark, isStrong: isStrong, wear: wear)
        else { return nil }
        let picture = UIImage(cgImage: image, scale: scale, orientation: .up)
        pictures.setObject(picture, forKey: key, cost: pixels * pixels * 4)
        return picture
    }

    private func render(_ model: CreatureGlassModel, pixels side: Int, isDark: Bool, isStrong: Bool,
                        wear: [CreatureWearUniforms]?) -> CGImage? {
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: Self.colourFormat, width: side,
                                                                  height: side, mipmapped: false)
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .private
        let rowBytes = (side * 4 + 255) / 256 * 256
        let pass = MTLRenderPassDescriptor()
        guard let texture = device.makeTexture(descriptor: descriptor),
              let pixels = device.makeBuffer(length: rowBytes * side, options: .storageModeShared),
              let particles = makeParticleBuffer(model.count),
              let commands = queue.makeCommandBuffer()
        else { return nil }
        pass.colorAttachments[0].texture = texture
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].storeAction = .store
        pass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        guard let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else { return nil }
        if let wear {
            encodeWear(wear, on: model, width: side, height: side, isDark: isDark, isStrong: isStrong,
                       room: CreatureWearMetrics.room, into: encoder)
        } else {
            encode(model, width: side, height: side, isDark: isDark, isStrong: isStrong, rays: 3, particles: particles,
                   into: encoder)
        }
        encoder.endEncoding()
        guard let blit = commands.makeBlitCommandEncoder() else { return nil }
        blit.copy(from: texture, sourceSlice: 0, sourceLevel: 0, sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
                  sourceSize: MTLSize(width: side, height: side, depth: 1), to: pixels, destinationOffset: 0,
                  destinationBytesPerRow: rowBytes, destinationBytesPerImage: rowBytes * side)
        blit.endEncoding()
        commands.commit()
        commands.waitUntilCompleted()
        pictureTime = commands.gpuEndTime - commands.gpuStartTime
        guard commands.status == .completed, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let provider = CGDataProvider(data: Data(bytes: pixels.contents(), count: rowBytes * side) as CFData)
        else { return nil }
        let info = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        return CGImage(width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: rowBytes,
                       space: space, bitmapInfo: CGBitmapInfo(rawValue: info), provider: provider, decode: nil,
                       shouldInterpolate: true, intent: .defaultIntent)
    }
}
