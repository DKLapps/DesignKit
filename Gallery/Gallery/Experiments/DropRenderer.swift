//
//  DropRenderer.swift
//  DesignKit Gallery
//
//  The glass "Drop" probe: its Metal side. One device, one queue, and for each skin two
//  pipelines (the body, the particles over it), made at its first use from its own source. It draws a frame into a view or
//  into a picture, and says how long the GPU worked on it.
//

import UIKit
import Metal
import MetalKit
import simd

/// Matches `DropUniforms` in DropShader.swift: vectors of four only, so the layouts agree.
struct DropUniforms {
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

/// Matches `DropParticle` in DropShader.swift.
struct DropParticle {
    var place: SIMD4<Float>
    var colour: SIMD4<Float>
    var stretch: SIMD4<Float>
}

@MainActor
final class DropRenderer {
    enum Failure: Error, CustomStringConvertible {
        case noDevice
        case shader(String)

        var description: String {
            switch self {
            case .noDevice: return "No Metal device."
            case .shader(let message): return message
            }
        }
    }

    /// Made at the first use; what went wrong if it could not be.
    static let shared: Result<DropRenderer, Failure> = {
        do {
            return .success(try DropRenderer())
        } catch let failure as Failure {
            return .failure(failure)
        } catch {
            return .failure(.shader(String(describing: error)))
        }
    }()

    static let colourFormat = MTLPixelFormat.bgra8Unorm
    static let mostParticles = 1000

    let device: MTLDevice
    let queue: MTLCommandQueue

    /// What draws one skin.
    struct Body {
        let glass: MTLRenderPipelineState
        let sparks: MTLRenderPipelineState
        /// How long its shader took to compile on this device, seconds.
        let compileTime: Double
    }

    private var bodies: [DropSkin: Body] = [:]

    private init() throws {
        guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else {
            throw Failure.noDevice
        }
        self.device = device
        self.queue = queue
    }

    func body(of skin: DropSkin) throws -> Body {
        if let body = bodies[skin] { return body }
        let start = CACurrentMediaTime()
        let library = try device.makeLibrary(source: DropShader.source(for: skin), options: nil)
        func pipeline(_ vertex: String, _ fragment: String) throws -> MTLRenderPipelineState {
            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = library.makeFunction(name: vertex)
            descriptor.fragmentFunction = library.makeFunction(name: fragment)
            let colour = descriptor.colorAttachments[0]!
            colour.pixelFormat = Self.colourFormat
            // Premultiplied over what is there.
            colour.isBlendingEnabled = true
            colour.sourceRGBBlendFactor = .one
            colour.sourceAlphaBlendFactor = .one
            colour.destinationRGBBlendFactor = .oneMinusSourceAlpha
            colour.destinationAlphaBlendFactor = .oneMinusSourceAlpha
            return try device.makeRenderPipelineState(descriptor: descriptor)
        }
        let body = Body(glass: try pipeline("dropVertex", "dropFragment"),
                        sparks: try pipeline("sparkVertex", "sparkFragment"),
                        compileTime: CACurrentMediaTime() - start)
        bodies[skin] = body
        return body
    }

    func makeParticleBuffer() -> MTLBuffer? {
        device.makeBuffer(length: Self.mostParticles * MemoryLayout<DropParticle>.stride, options: .storageModeShared)
    }

    /// The body, then the swarm over it. Nothing when the skin's shader does not compile.
    func encode(_ model: DropModel, width: Int, height: Int, isDark: Bool, rays: Int, particles: MTLBuffer,
                into encoder: MTLRenderCommandEncoder) {
        guard let body = try? body(of: model.skin) else { return }
        var uniforms = model.uniforms(width: Float(width), height: Float(height), isDark: isDark, rays: rays)
        let size = MemoryLayout<DropUniforms>.stride
        encoder.setRenderPipelineState(body.glass)
        encoder.setFragmentBytes(&uniforms, length: size, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)

        let count = min(model.particles, Self.mostParticles)
        let room = particles.contents().bindMemory(to: DropParticle.self, capacity: count)
        model.write(particles: UnsafeMutableBufferPointer(start: room, count: count), isDark: isDark)
        encoder.setRenderPipelineState(body.sparks)
        encoder.setVertexBuffer(particles, offset: 0, index: 0)
        encoder.setVertexBytes(&uniforms, length: size, index: 1)
        encoder.drawPrimitives(type: .point, vertexStart: 0, vertexCount: count)
    }

    // MARK: A picture

    /// The Drop as a still picture of `size` points, its face over it.
    func image(_ model: DropModel, size: CGSize, scale: CGFloat, isDark: Bool, rays: Int = 3, hero: Bool = true,
               grow: Double = 1) -> UIImage? {
        guard let picture = picture(model, size: size, scale: scale, isDark: isDark, rays: rays) else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false
        format.preferredRange = .standard
        return UIGraphicsImageRenderer(size: size, format: format).image { drawing in
            UIImage(cgImage: picture).draw(in: CGRect(origin: .zero, size: size))
            DropFacePainter.draw(model.livingFace, in: drawing.cgContext,
                                 radius: Double(DropModel.radius(in: size.height)), build: model.build,
                                 isDark: isDark, hero: hero, grow: grow, time: Double(model.time)) { x, y in
                model.spot(x, y, in: size)
            }
        }
    }

    private func picture(_ model: DropModel, size: CGSize, scale: CGFloat, isDark: Bool, rays: Int) -> CGImage? {
        let width = Int((size.width * scale).rounded())
        let height = Int((size.height * scale).rounded())
        guard width > 0, height > 0 else { return nil }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: Self.colourFormat, width: width,
                                                                  height: height, mipmapped: false)
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .private
        let rowBytes = (width * 4 + 255) / 256 * 256
        let pass = MTLRenderPassDescriptor()
        guard let texture = device.makeTexture(descriptor: descriptor),
              let pixels = device.makeBuffer(length: rowBytes * height, options: .storageModeShared),
              let particles = makeParticleBuffer(),
              let commands = queue.makeCommandBuffer()
        else { return nil }
        pass.colorAttachments[0].texture = texture
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].storeAction = .store
        pass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        guard let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else { return nil }
        encode(model, width: width, height: height, isDark: isDark, rays: rays, particles: particles, into: encoder)
        encoder.endEncoding()
        guard let blit = commands.makeBlitCommandEncoder() else { return nil }
        blit.copy(from: texture, sourceSlice: 0, sourceLevel: 0, sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
                  sourceSize: MTLSize(width: width, height: height, depth: 1), to: pixels, destinationOffset: 0,
                  destinationBytesPerRow: rowBytes, destinationBytesPerImage: rowBytes * height)
        blit.endEncoding()
        commands.commit()
        commands.waitUntilCompleted()
        guard commands.status == .completed, let space = CGColorSpace(name: CGColorSpace.sRGB),
              let provider = CGDataProvider(data: Data(bytes: pixels.contents(), count: rowBytes * height) as CFData)
        else { return nil }
        let info = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: rowBytes,
                       space: space, bitmapInfo: CGBitmapInfo(rawValue: info), provider: provider, decode: nil,
                       shouldInterpolate: true, intent: .defaultIntent)
    }
}
