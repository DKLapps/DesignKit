//
//  ShaderLibraryTests.swift
//  DesignKit
//
//  The package ships its Metal shaders compiled (Shaders/build.sh). These pin that the
//  library for this platform is in the bundle and that the GPU accepts each shader, so a
//  missing or broken .metallib fails here instead of leaving `.ripple` silently off.
//

import Testing
import SwiftUI
import Metal
import simd
@testable import DesignComponents

@MainActor
@Suite("Shader library")
struct ShaderLibraryTests {
    @Test("the compiled library is in the bundle")
    func libraryIsBundled() {
        #expect(DesignKitShaders.library != nil)
    }

    @Test("Ripple compiles as a layer effect")
    func rippleCompiles() async throws {
        let library = try #require(DesignKitShaders.library)
        let shader = library.Ripple(
            .float2(CGPoint.zero),
            .float(0),
            .float(RippleMetrics.amplitude),
            .float(RippleMetrics.frequency),
            .float(RippleMetrics.decay),
            .float(RippleMetrics.speed)
        )
        try await shader.compile(as: .layerEffect)
    }

    @Test("EdgeGlow compiles as a colour effect")
    func edgeGlowCompiles() async throws {
        let library = try #require(DesignKitShaders.library)
        let shader = library.EdgeGlow(
            .float2(CGSize(width: 390, height: 844)),
            .float(EdgeGlowMetrics.screenCornerRadius),
            .float(0),
            .float(0.5),
            .float(0),
            .float(EdgeGlowMetrics.thickness),
            .colorArray(VoiceWave.defaultColors)
        )
        try await shader.compile(as: .colorEffect)
    }

    @Test("Grain compiles as a colour effect")
    func grainCompiles() async throws {
        let library = try #require(DesignKitShaders.library)
        try await library.Grain(.float(GrainMetrics.amount)).compile(as: .colorEffect)
    }

    @Test("Holographic compiles as a colour effect")
    func holographicCompiles() async throws {
        let library = try #require(DesignKitShaders.library)
        let shader = library.Holographic(
            .float2(CGSize(width: 120, height: 120)),
            .float2(CGPoint.zero),
            .float(HolographicMetrics.strength)
        )
        try await shader.compile(as: .colorEffect)
    }

    @Test("Dissolve compiles as a layer effect")
    func dissolveCompiles() async throws {
        let library = try #require(DesignKitShaders.library)
        let shader = library.Dissolve(
            .float2(CGSize(width: 320, height: 64)),
            .float(0.5),
            .color(.orange)
        )
        try await shader.compile(as: .layerEffect)
    }

    @Test("The live 3D medal and cup draw on a clear background", arguments: [TrophyModel.Kind.coin, .cup, .orb])
    func trophyDrawsOnClear(kind: TrophyModel.Kind) async throws {
        let renderer = try #require(TrophyLiveRenderer.shared)
        let scene = try #require(await TrophyModelScene.live(kind: kind, tier: .gold, systemImage: "star.fill"))
        let side = 96
        let device = renderer.device

        func texture(_ format: MTLPixelFormat, samples: Int, usage: MTLTextureUsage) -> MTLTexture? {
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: format, width: side, height: side,
                                                                      mipmapped: false)
            descriptor.textureType = samples > 1 ? .type2DMultisample : .type2D
            descriptor.sampleCount = samples
            descriptor.usage = usage
            descriptor.storageMode = samples > 1 || format == TrophyLiveRenderer.depthFormat ? .private : .shared
            return device.makeTexture(descriptor: descriptor)
        }
        let samples = TrophyLiveRenderer.sampleCount
        let colour = try #require(texture(TrophyLiveRenderer.colorFormat, samples: samples, usage: .renderTarget))
        let resolved = try #require(texture(TrophyLiveRenderer.colorFormat, samples: 1, usage: [.renderTarget, .shaderRead]))
        let depth = try #require(texture(TrophyLiveRenderer.depthFormat, samples: samples, usage: .renderTarget))

        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = colour
        pass.colorAttachments[0].resolveTexture = resolved
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        pass.colorAttachments[0].storeAction = .multisampleResolve
        pass.depthAttachment.texture = depth
        pass.depthAttachment.loadAction = .clear
        pass.depthAttachment.clearDepth = 1
        pass.depthAttachment.storeAction = .dontCare

        let buffer = try #require(renderer.queue.makeCommandBuffer())
        let encoder = try #require(buffer.makeRenderCommandEncoder(descriptor: pass))
        renderer.encode(scene, orientation: simd_quatf(angle: 0, axis: [0, 1, 0]), into: encoder)
        encoder.endEncoding()
        buffer.commit()
        buffer.waitUntilCompleted()
        #expect(buffer.status == .completed)

        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        pixels.withUnsafeMutableBytes { bytes in
            resolved.getBytes(bytes.baseAddress!, bytesPerRow: side * 4,
                              from: MTLRegionMake2D(0, 0, side, side), mipmapLevel: 0)
        }
        func pixel(_ x: Int, _ y: Int) -> (blue: Int, green: Int, red: Int, alpha: Int) {
            let index = (y * side + x) * 4
            return (Int(pixels[index]), Int(pixels[index + 1]), Int(pixels[index + 2]), Int(pixels[index + 3]))
        }
        // The object covers the middle, lit (not black); the corners are clear.
        let middle = pixel(side / 2, side * 2 / 5)
        #expect(middle.alpha == 255)
        #expect(middle.red + middle.green + middle.blue > 150)
        for corner in [pixel(0, 0), pixel(side - 1, 0), pixel(0, side - 1), pixel(side - 1, side - 1)] {
            #expect(corner.alpha == 0)
        }
    }
}
