//
//  DropView.swift
//  DesignKit Gallery
//
//  The glass "Drop" probe and its skins on screen: a Metal layer for the glass and the swarm, a layer of
//  vectors over it for the face, the finger, and the still picture small sizes and Reduce Motion
//  use.
//

import SwiftUI
import MetalKit

/// What of the glass can be made cheaper, to see what each part costs.
struct DropQuality: Hashable {
    /// Pixels per point of the glass (the face is always as sharp as the screen).
    var resolution: Double = 2
    /// The rainbow edge: three rays behind each pixel, or one.
    var splitsLight = true
    /// How much of the skin's swarm there is.
    var swarm = 1.0
    /// Half the frames while nothing is going on.
    var restsAt30 = false

    func summary(for skin: DropSkin) -> String {
        var parts = ["\(resolution.formatted())x"]
        if skin == .drop { parts.append(splitsLight ? "3 rays" : "1 ray") }
        parts.append("\(Int((swarm * 100).rounded())) % of the swarm")
        if restsAt30 { parts.append("30 fps at rest") }
        return parts.joined(separator: ", ")
    }
}

struct DropView: UIViewRepresentable {
    var skin = DropSkin.drop
    let mood: DropMood
    /// A new number drops a coin in.
    var coins = 0
    var quality = DropQuality()
    var meter: DropMeter?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeUIView(context: Context) -> DropBodyView {
        let view = DropBodyView(skin: skin)
        view.coins = coins
        return view
    }

    func updateUIView(_ view: DropBodyView, context: Context) {
        view.meter = meter
        view.isDark = colorScheme == .dark
        view.quality = quality
        view.setStill(reduceMotion)
        view.show(mood)
        view.feed(upTo: coins)
        view.refresh()
    }

    static func dismantleUIView(_ view: DropBodyView, coordinator: ()) {
        view.stop()
    }
}

/// The Metal view with its frame loop, the face over it, and the touches of both.
final class DropBodyView: UIView {
    let model: DropModel
    var coins = 0
    var isDark = false
    var quality = DropQuality()
    var meter: DropMeter?

    private let renderer: DropRenderer?
    private var glass: MTKView?
    private let faceView = DropFaceView()
    private let failure = UILabel()
    private var frames: DropFrames?
    private var shownMood: DropMood = .idle
    private var touchStart = CGPoint.zero
    private var touchLast = CGPoint.zero
    private var touchTime: TimeInterval = 0
    private var startedOnGlass = false
    private var lastTouch: CFTimeInterval = 0
    private var lastChange: CFTimeInterval = 0

    init(skin: DropSkin) {
        model = DropModel(skin: skin)
        var renderer: DropRenderer?
        var problem = ""
        do {
            let shared = try DropRenderer.shared.get()
            _ = try shared.body(of: skin)
            renderer = shared
        } catch {
            problem = String(describing: error)
        }
        self.renderer = renderer
        super.init(frame: .zero)
        isMultipleTouchEnabled = false
        backgroundColor = .clear
        if let renderer, let frames = DropFrames(renderer: renderer, owner: self) {
            let glass = MTKView(frame: .zero, device: renderer.device)
            glass.colorPixelFormat = DropRenderer.colourFormat
            glass.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
            glass.isOpaque = false
            glass.layer.isOpaque = false
            glass.backgroundColor = .clear
            glass.autoResizeDrawable = false
            glass.isUserInteractionEnabled = false
            glass.preferredFramesPerSecond = 60
            glass.delegate = frames
            self.frames = frames
            self.glass = glass
            addSubview(glass)
        } else {
            failure.text = problem
            failure.numberOfLines = 0
            failure.font = .preferredFont(forTextStyle: .footnote)
            addSubview(failure)
        }
        faceView.model = model
        addSubview(faceView)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        glass?.frame = bounds
        faceView.frame = bounds
        failure.frame = bounds
        refresh()
    }

    func show(_ mood: DropMood) {
        guard mood != shownMood else { return }
        shownMood = mood
        lastChange = CACurrentMediaTime()
        model.show(mood)
    }

    func feed(upTo count: Int) {
        guard count != coins else { return }
        coins = count
        lastChange = CACurrentMediaTime()
        model.feed()
    }

    func setStill(_ still: Bool) {
        if model.isStill != still { model.isStill = still }
    }

    /// The loop, the resolution and the swarm as the settings have them.
    func refresh() {
        model.particles = max(60, Int(Double(model.build.particles) * quality.swarm))
        guard let glass, bounds.width > 0, bounds.height > 0 else { return }
        let size = CGSize(width: (bounds.width * quality.resolution).rounded(),
                          height: (bounds.height * quality.resolution).rounded())
        if glass.drawableSize != size { glass.drawableSize = size }
        glass.enableSetNeedsDisplay = model.isStill
        glass.isPaused = model.isStill
        if model.isStill { glass.setNeedsDisplay() }
    }

    func stop() {
        glass?.isPaused = true
        glass?.delegate = nil
    }

    /// Called by the frame loop after a frame.
    fileprivate func drewFrame() {
        faceView.isDark = isDark
        faceView.setNeedsDisplay()
        guard let glass, !model.isStill else { return }
        let now = CACurrentMediaTime()
        let lively: Set<DropMood> = [.celebrating, .thinking, .listening, .answering, .glyph, .dizzy]
        let isRecent = min(now - lastTouch, now - lastChange) < 3
        let hasCoin = model.coin.stage != .none || model.water.sinking != nil
        let isBusy = model.isHeld || hasCoin || isRecent || lively.contains(model.mood)
        let wanted = quality.restsAt30 && !isBusy ? 30 : 60
        if glass.preferredFramesPerSecond != wanted { glass.preferredFramesPerSecond = wanted }
    }

    // MARK: Touch

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let point = touch.location(in: self)
        touchStart = point
        touchLast = point
        touchTime = touch.timestamp
        lastTouch = CACurrentMediaTime()
        model.look = model.gaze(at: point, in: bounds.size)
        let direction = model.direction(at: point, in: bounds.size)
        startedOnGlass = direction != nil
        if let direction { model.press(direction) }
        redrawIfStill()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let point = touch.location(in: self)
        lastTouch = CACurrentMediaTime()
        model.look = model.gaze(at: point, in: bounds.size)
        let went = hypot(point.x - touchStart.x, point.y - touchStart.y)
        // Off at once: it turns. Held in place first: the light follows the finger.
        if model.isDragging || (went > 7 && touch.timestamp - touchTime < 0.26) {
            model.drag(Float(point.x - touchLast.x) * 0.0105, Float(point.y - touchLast.y) * 0.004)
        } else if startedOnGlass, let direction = model.direction(at: point, in: bounds.size) {
            model.slide(to: direction)
        }
        touchLast = point
        redrawIfStill()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        let quick = (touches.first?.timestamp ?? 0) - touchTime < 0.35
        end(tap: quick && startedOnGlass && !model.isDragging)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        end(tap: false)
    }

    private func end(tap: Bool) {
        lastTouch = CACurrentMediaTime()
        model.look = nil
        if startedOnGlass || model.isDragging { model.release(tap: tap) }
        if model.isStill { model.yaw = 0 }
        redrawIfStill()
    }

    private func redrawIfStill() {
        if model.isStill { glass?.setNeedsDisplay() }
    }
}

/// The frame loop: steps the model, draws, and tells the meter.
@MainActor
private final class DropFrames: NSObject, MTKViewDelegate {
    private let renderer: DropRenderer
    private weak var owner: DropBodyView?
    private let buffers: [MTLBuffer]
    private let room = DispatchSemaphore(value: 3)
    private var turn = 0
    private var last: CFTimeInterval = 0

    init?(renderer: DropRenderer, owner: DropBodyView) {
        let buffers = (0..<3).compactMap { _ in renderer.makeParticleBuffer() }
        guard buffers.count == 3 else { return nil }
        self.renderer = renderer
        self.owner = owner
        self.buffers = buffers
        super.init()
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let owner else { return }
        let start = CACurrentMediaTime()
        let dt = last == 0 ? 1 / 60 : min(start - last, 0.1)
        last = start
        owner.model.step(Float(dt))
        let width = Int(view.drawableSize.width)
        let height = Int(view.drawableSize.height)
        guard width > 0, height > 0 else { return }
        room.wait()
        guard let pass = view.currentRenderPassDescriptor, let drawable = view.currentDrawable,
              let commands = renderer.queue.makeCommandBuffer(),
              let encoder = commands.makeRenderCommandEncoder(descriptor: pass)
        else {
            room.signal()
            return
        }
        turn = (turn + 1) % buffers.count
        renderer.encode(owner.model, width: width, height: height, isDark: owner.isDark,
                        rays: owner.quality.splitsLight ? 3 : 1, particles: buffers[turn], into: encoder)
        encoder.endEncoding()
        let room = self.room
        let meter = owner.meter
        commands.addCompletedHandler { finished in
            room.signal()
            meter?.add(gpu: finished.gpuEndTime - finished.gpuStartTime)
        }
        commands.present(drawable)
        commands.commit()
        owner.drewFrame()
        meter?.add(cpu: CACurrentMediaTime() - start)
    }
}

/// The face, vectors over the glass.
private final class DropFaceView: UIView {
    weak var model: DropModel?
    var isDark = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = false
        backgroundColor = .clear
        isUserInteractionEnabled = false
        contentMode = .redraw
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override func draw(_ rect: CGRect) {
        guard let model, let context = UIGraphicsGetCurrentContext() else { return }
        let size = bounds.size
        DropFacePainter.draw(model.livingFace, in: context, radius: Double(DropModel.radius(in: size.height)),
                             build: model.build, isDark: isDark, time: Double(model.time)) { x, y in
            model.spot(x, y, in: size)
        }
    }
}

// MARK: - Still

/// The Drop as an avatar: a still picture of the glass with the face, cut to a circle that
/// fades at its edge.
struct DropAvatar: View {
    var skin = DropSkin.drop
    let mood: DropMood
    let side: CGFloat

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        if let image = DropAvatarPictures.image(skin: skin, mood: mood, side: side, scale: displayScale,
                                                isDark: colorScheme == .dark) {
            Image(uiImage: image)
                .resizable()
                .frame(width: side, height: side)
                .accessibilityHidden(true)
        }
    }
}

@MainActor
enum DropAvatarPictures {
    private struct Key: Hashable {
        let skin: DropSkin
        let mood: DropMood
        let side: CGFloat
        let scale: CGFloat
        let isDark: Bool
    }

    private static var made: [Key: UIImage] = [:]

    static func image(skin: DropSkin, mood: DropMood, side: CGFloat, scale: CGFloat, isDark: Bool) -> UIImage? {
        let key = Key(skin: skin, mood: mood, side: side, scale: scale, isDark: isDark)
        if let image = made[key] { return image }
        guard let renderer = try? DropRenderer.shared.get() else { return nil }
        let model = DropModel(skin: skin, particles: min(260, skin.build.particles))
        model.isStill = true
        model.show(mood)
        // The body takes 0.404 of the side, as today's avatar does.
        let build = model.build
        let height = (side * 0.404 / DropModel.radius(in: 1) / CGFloat(build.avatarRoom)).rounded()
        let grow = side > 50 ? 1 : (side > 30 ? 1.12 : 1.3)
        guard let whole = renderer.image(model, size: CGSize(width: height, height: height), scale: scale,
                                         isDark: isDark, hero: false, grow: grow) else { return nil }
        var lift: CGFloat = CGFloat(model.y) * DropModel.radius(in: height)
        if skin != .drop { lift = -height * CGFloat(build.avatarDrop) }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false
        let picture = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { drawing in
            whole.draw(at: CGPoint(x: (side - height) / 2, y: (side - height) / 2 + lift))
            let colours = [UIColor.black.cgColor, UIColor.black.cgColor, UIColor.clear.cgColor] as CFArray
            guard let fade = CGGradient(colorsSpace: nil, colors: colours, locations: [0, 0.83, 1]) else { return }
            let centre = CGPoint(x: side / 2, y: side / 2)
            drawing.cgContext.setBlendMode(.destinationIn)
            drawing.cgContext.drawRadialGradient(fade, startCenter: centre, startRadius: 0, endCenter: centre,
                                                 endRadius: side / 2, options: .drawsAfterEndLocation)
        }
        made[key] = picture
        return picture
    }

    /// A skin in `mood` as a still picture, for the snapshot tests.
    static func portrait(skin: DropSkin = .drop, mood: DropMood, side: CGFloat, scale: CGFloat, isDark: Bool,
                         after prepare: (DropModel) -> Void = { _ in }) -> UIImage? {
        guard let renderer = try? DropRenderer.shared.get() else { return nil }
        let model = DropModel(skin: skin)
        model.isStill = true
        model.show(mood)
        prepare(model)
        return renderer.image(model, size: CGSize(width: side, height: side), scale: scale, isDark: isDark)
    }
}
