//
//  CreatureGlassView.swift
//  DesignKit
//
//  A live body of `ParticleCreature` on screen (9.18.0): a Metal layer that draws the model's frame
//  when SwiftUI's timeline brings a new one, in the same transaction as the face over it, so the
//  eyes never slide on the glass. It has no loop of its own: no timeline, no frames.
//

import SwiftUI
import Metal
import QuartzCore

struct CreatureGlassLayer: UIViewRepresentable {
    let model: CreatureGlassModel
    /// The frame's number: a new one draws.
    let frame: Int
    let isDark: Bool
    let isStrong: Bool
    let quality: CreatureGlassQuality
    /// What it wears, alone, instead of the body.
    var wear: [CreatureWearUniforms]?

    func makeUIView(context: Context) -> CreatureGlassUIView { CreatureGlassUIView() }

    func updateUIView(_ view: CreatureGlassUIView, context: Context) {
        view.show(model, isDark: isDark, isStrong: isStrong, quality: quality, wear: wear)
    }
}

final class CreatureGlassUIView: UIView {
    override class var layerClass: AnyClass { CAMetalLayer.self }
    private var metalLayer: CAMetalLayer { layer as! CAMetalLayer }

    private var model: CreatureGlassModel?
    private var isDark = false
    private var isStrong = false
    private var quality = CreatureGlassQuality.live(side: 200, load: 0)
    private var wear: [CreatureWearUniforms]?
    private var buffers: [MTLBuffer] = []
    private var turn = 0
    private let room = DispatchSemaphore(value: 3)
    private var isInBackground = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        metalLayer.isOpaque = false
        metalLayer.device = CreatureGlassRenderer.shared?.device
        metalLayer.pixelFormat = CreatureGlassRenderer.colourFormat
        metalLayer.framebufferOnly = true
        metalLayer.presentsWithTransaction = true
        metalLayer.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
        // The GPU is not an app's in the background: iOS stops one that goes on.
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(wentAway), name: UIApplication.didEnterBackgroundNotification, object: nil)
        center.addObserver(self, selector: #selector(cameBack), name: UIApplication.willEnterForegroundNotification, object: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    @objc private func wentAway() { isInBackground = true }

    @objc private func cameBack() {
        isInBackground = false
        setNeedsLayout()
    }

    func show(_ model: CreatureGlassModel, isDark: Bool, isStrong: Bool, quality: CreatureGlassQuality,
              wear: [CreatureWearUniforms]?) {
        if self.model?.count != model.count { buffers = [] }
        self.model = model
        self.isDark = isDark
        self.isStrong = isStrong
        self.quality = quality
        self.wear = wear
        setNeedsLayout()
    }

    /// The one place that draws: once for a new frame and a new size together, in the transaction
    /// SwiftUI is about to commit.
    override func layoutSubviews() {
        super.layoutSubviews()
        draw()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        setNeedsLayout()
    }

    private func draw() {
        guard let model, let renderer = CreatureGlassRenderer.shared, window != nil, !isInBackground else { return }
        let width = (bounds.width * quality.resolution).rounded()
        let height = (bounds.height * quality.resolution).rounded()
        guard width > 0, height > 0, width <= 4096, height <= 4096 else { return }
        if metalLayer.drawableSize != CGSize(width: width, height: height) {
            metalLayer.contentsScale = quality.resolution
            metalLayer.drawableSize = CGSize(width: width, height: height)
        }
        if buffers.isEmpty { buffers = (0..<3).compactMap { _ in renderer.makeParticleBuffer(model.count) } }
        // The GPU is three frames behind: this one is left out.
        guard buffers.count == 3, room.wait(timeout: .now()) == .success else { return }
        guard let drawable = metalLayer.nextDrawable(), let commands = renderer.queue.makeCommandBuffer() else {
            room.signal()
            return
        }
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = drawable.texture
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].storeAction = .store
        pass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        guard let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else {
            room.signal()
            return
        }
        turn = (turn + 1) % buffers.count
        let isBody = wear == nil
        if let wear {
            renderer.encodeWear(wear, on: model, width: Int(width), height: Int(height), isDark: isDark, isStrong: isStrong,
                                room: CreatureWearMetrics.liveRoom, into: encoder)
        } else {
            renderer.encode(model, width: Int(width), height: Int(height), isDark: isDark, isStrong: isStrong,
                            rays: quality.rays, particles: buffers[turn], into: encoder)
        }
        encoder.endEncoding()
        let gate = room
        commands.addCompletedHandler { @Sendable finished in
            gate.signal()
            let time = finished.gpuEndTime - finished.gpuStartTime
            CreatureGlassLoad.shared.add(time, at: finished.gpuEndTime)
            if isBody { CreatureGlassMeter.onFrame?(time) } else { CreatureGlassMeter.onWear?(time) }
        }
        commands.commit()
        // With the face's own drawing, in one transaction.
        commands.waitUntilScheduled()
        drawable.present()
    }
}
