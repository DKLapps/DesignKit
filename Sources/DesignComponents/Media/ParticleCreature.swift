//
//  ParticleCreature.swift
//  DesignKit
//
//  A character with one face and many bodies. Since 9.18.0 its body is the app's choice
//  (`DesignKitTheme.creature`): a drop of glass, a slime, an aquarium or a flame, drawn in Metal
//  (Glass/), with the moods, the gaze, the gestures, the words and the clothes of this file's
//  engine; or the sphere of particles below, which is also what is drawn where Metal cannot.
//
//  The sphere, a character made of light (4.6.0): a swarm of particles in the shape of a sphere, its outline
//  a thin rim of light with a glow round it (4.7.0; a dark glass sphere held it before), a soft
//  core of its colours inside that breathes with it (4.9.1), and a face in the manner of a
//  desk robot's screen: two glowing eyes drawn as solid shapes (a rounded lens
//  with a top lid and a cheek, an arc, a chevron, a heart, a spiral) and, for some moods, a small
//  mouth (ParticleCreatureFace.swift). The swarm's moods are shapes: listening, it ripples with
//  the voice; thinking, it gathers into a small core with three rings that spin in their own
//  planes while the planes turn round the centre, like a gyroscope; answering (5.3.0), a third of
//  it flows in a tilted ring round the sphere while it talks and waves of light leave its rim
//  with each phrase (a bar chart until 5.2.0); working (5.3.0), the sphere fills with light from
//  the bottom up as the work goes; `.glyph("₸")`, it draws a sign in a ring like a coin. The face carries the rest: ^ ^ for happy, > < for a celebration, hearts, slanted lids
//  for cross, worried and sad, half-closed lids for sleepy, a wink with a tongue, a tear.
//
//  Two styles: `.hero`, the full creature with its glow, the links between the nearest
//  particles and its extras (z's, hearts, sparkles, a question mark); `.compact`, a small
//  sphere for an avatar or a tab icon, with fewer particles kept inside the sphere, the coin and
//  burst moods shown as happy and an answer only talking (no ring, no waves).
//
//  Interactive (`isInteractive:`, hero): the eyes follow the finger and squint when it comes
//  close, the particles move out of its way, a tap scatters them and cheers the creature up,
//  three quick taps make it dizzy.
//
//  Light: one Canvas at 30 fps (60 while a finger is on it), positions computed from the time.
//  A change of mood carries every particle from where it was to the new shape in about 0.7 s,
//  each a little after the other, with a small overshoot. The particles are bucketed by colour
//  and depth, so a few hundred dots are a few dozen fills per frame. Under Reduce Motion,
//  `.designKitMotion(false)` or while the system saves resources it is one still frame of the
//  mood.
//
//  Light mode (4.6.1; all of it since 4.7.0, when the glass went): light added to a white page
//  is lost, so the swarm, its links, the rim, the face and the extras are drawn in ink, their
//  colours deepened with normal blending; the core is a ball of colour, the glow a faint haze,
//  and a soft shadow grounds the sphere instead of a light under it. On a dark surface in light
//  mode, give it `.environment(\.colorScheme, .dark)`.
//
//  Tenra's assistant is the first user; which mood each of its states shows stays in the app.
//

import SwiftUI
import UIKit
import DesignTokens
import DesignSupport

/// The assistant's character: a face with moods in a body of glass, jelly, water or fire, or in a
/// sphere of particles; the app chooses (`DesignKitTheme.creature`, 9.18.0; a drop of glass by
/// default).
///
/// ```swift
/// ParticleCreature(mood: isThinking ? .thinking : .idle)          // hero
///     .frame(width: 260, height: 260)
/// ParticleCreature(mood: .happy, style: .compact)                 // avatar, tab icon
///     .frame(width: 40, height: 40)
/// ParticleCreature(mood: .listening, level: voice.level, isInteractive: true)
/// ParticleCreature(mood: .happy).creatureBody(.slime)               // another body here (9.18.0)
/// ParticleCreature(mood: .happy, speech: CreatureSpeech("Hi!"))      // says a line (4.10.0)
///     .creatureGesture(.wave, trigger: greetedAt)                   // and waves
///     .creatureAmbience(CreatureAmbience(dozesAfter: 40))           // a life of its own (4.11.0)
/// ```
///
/// Give it a square: the hero looks right from about 160 pt, the compact style from 24 pt.
/// The hero's sphere takes about 70% of the square; the rest is room for the burst, the answer's
/// ring and waves, and the extras. Decorative: hidden from VoiceOver, say what it is doing in
/// text. A line it says (`speech:`) is the exception: its words are read like any text.
///
/// It follows the colour scheme (4.6.1): light on a dark page, in deeper colours (ink) on a light
/// one; on a dark surface in light mode, set `.environment(\.colorScheme, .dark)` on it.
public struct ParticleCreature: View {
    /// What the creature feels or does.
    public enum Mood: Hashable, Sendable {
        /// At rest: the sphere breathes, the eyes glance around and blink.
        case idle
        /// Listening: the swarm ripples with the voice (`level:`), the eyes open wide and pulse.
        case listening
        /// Thinking: a small core inside three gyroscope rings, the eyes look up and aside.
        case thinking
        /// Answering (5.3.0): it talks, a third of the swarm flows in a tilted ring round the
        /// sphere and waves of light leave its rim with each phrase (a bar chart until 5.2.0).
        case answering
        /// A long piece of work (5.3.0): the sphere fills with light from the bottom up as
        /// `progress` (0…1) grows, the eyes on the rising light. For an import, a sync.
        case working(progress: Double)
        /// Looking something up (8.22.0): a beam of light sweeps round the sphere like a radar's,
        /// the particles it reaches swell and light up, then fade behind it; the eyes follow the
        /// beam. For a search, a lookup.
        case searching
        /// Working something out (8.22.0): the sphere's bands turn a quarter at a time, three turns
        /// and three back, then a click of light when it comes out right; the eyes on the band
        /// that turns. For sums, a forecast, a check.
        case calculating
        /// Reaching another service (8.22.0): nodes on the sphere linked by lines of light, pulses
        /// hopping from node to node; the eyes follow a pulse. For a sync, a tool, a change being
        /// made.
        case connecting
        /// Writing (8.22.0): a ribbon of light runs round the sphere behind a pen point, its line
        /// staying where it was written and fading behind; the eyes on the pen. For a reply on
        /// its way.
        case writing
        /// Pleased: ^ ^ eyes and a smile, the sphere bounces.
        case happy
        /// A goal reached: the swarm bursts out and gathers back, > < eyes and an open mouth.
        case celebrating
        /// Something unexpected: round eyes and an "o", the sphere swells for a moment.
        case surprised
        /// Thanked: heart eyes, the sphere beats like a heart, hearts rise.
        case love
        /// Proud of the person: smiling eyes, a smile and sparkles.
        case proud
        /// A joke or a secret: one eye winks, a tongue out, the head tilts.
        case wink
        /// Did not understand: one lid lower, the head tilts, a question mark.
        case confused
        /// Working hard: lids slanted down to the middle, the swarm turns faster.
        case determined
        /// Concerned: lids slanted up, a small frown, amber; the sphere shrinks a little.
        case worried
        /// Sad: lids slanted up, a frown and a tear.
        case sad
        /// Late in the day: half-closed lids, slow blinks, a yawn.
        case sleepy
        /// Asleep: closed eyes, dim and slow, z's rise.
        case asleep
        /// The swarm draws `text` (one character, a currency sign) inside a ring, like a coin.
        case glyph(String)
    }

    /// How much of the creature is drawn.
    public enum Style: Hashable, Sendable {
        /// The full creature: a few hundred particles, glow, links and extras.
        case hero
        /// A small sphere for an avatar or a tab icon.
        case compact
    }

    let mood: Mood
    let style: Style
    let level: Double?
    let isInteractive: Bool
    let speech: CreatureSpeech?
    /// What it wears, one in each place, in the order they are drawn.
    let accessories: [CreatureAccessory]

    @Environment(\.designKitMotion) private var designKitMotion
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.creatureGestureRequest) private var gestureRequest
    @Environment(\.creatureGestureFrame) private var gestureFrame
    @Environment(\.creatureAmbience) private var ambience
    @Environment(\.creatureFollowsTilt) private var followsTilt
    @Environment(\.creatureBody) private var chosenBody
    @Environment(\.creatureEvents) private var events
    @Environment(\.displayScale) private var displayScale
    @State private var engine = ParticleCreatureEngine()
    /// Whether this creature holds the shared tilt sensor (5.3.0).
    @State private var holdsTilt = false
    @State private var isTouching = false
    /// SwiftUI's own word that a finger is there: it ends too when a scroll takes the finger over.
    @GestureState private var hasFinger = false
    /// Something is going on: a body of glass is drawn 60 times a second (9.18.0).
    @State private var isLively = false
    /// Counts what makes it lively, so each one starts the time again.
    @State private var stirs = 0
    @State private var shownSpeech: CreatureSpeech?
    @State private var shownEmotion: CreatureSpeech.Emotion = .calm
    @State private var speechStart = Date.distantPast

    /// - Parameters:
    ///   - mood: What the creature shows. A change moves the swarm into the new shape.
    ///   - style: `.hero` or `.compact`.
    ///   - level: The voice level, 0…1, for `.listening`; `nil` ripples on its own.
    ///   - isInteractive: Follows and reacts to touches (hero only).
    ///   - speech: A line it says (4.10.0, hero only): the letters fly out of its mouth while
    ///     it talks, in its mood's colour, and move the way it feels. A new line replaces the
    ///     one on screen; `nil` takes it away.
    ///   - accessory: What it wears (4.12.0), drawn in its own light: a change puts the new one
    ///     on (its dots gather from the sphere) and takes the old one off (they scatter). The
    ///     compact sphere of particles wears hats only. Several at once: `accessories:`.
    public init(
        mood: Mood = .idle,
        style: Style = .hero,
        level: Double? = nil,
        isInteractive: Bool = false,
        speech: CreatureSpeech? = nil,
        accessory: CreatureAccessory? = nil
    ) {
        self.init(mood: mood, style: style, level: level, isInteractive: isInteractive, speech: speech,
                  accessories: accessory.map { [$0] } ?? [])
    }

    /// Dressed in several things at once (9.22.0): `ParticleCreature(accessories: [.beanie, .scarf])`.
    /// - Parameter accessories: What it wears, one in each `CreatureAccessory.Place`: of two in one
    ///   place the later stays. A change puts on what is new and takes off what is gone; the rest
    ///   stays as it is. What stands beside it is left out of the compact style: an avatar has no
    ///   room for it. The other parameters are as above.
    public init(
        mood: Mood = .idle,
        style: Style = .hero,
        level: Double? = nil,
        isInteractive: Bool = false,
        speech: CreatureSpeech? = nil,
        accessories: [CreatureAccessory]
    ) {
        self.mood = mood
        self.style = style
        self.level = level.map { min(max($0, 0), 1) }
        self.isInteractive = isInteractive
        self.speech = speech
        self.accessories = CreatureAccessory.outfit(accessories).filter { style == .hero || $0.place != .beside }
    }

    /// The creature as a still picture (5.3.0), for where a view cannot move or live: a
    /// widget, a notification's attachment, a share image, an app's launch screen. The still
    /// frame of `mood`, as Reduce Motion shows it, `side` points square.
    ///
    /// ```swift
    /// let picture = ParticleCreature.image(mood: .happy, side: 120, colorScheme: .dark)
    /// ```
    ///
    /// In a widget the view itself draws the same frame: `ParticleCreature(mood:)` with
    /// `.designKitMotion(false)`.
    @MainActor
    public static func image(
        mood: Mood = .idle,
        style: Style = .hero,
        accessory: CreatureAccessory? = nil,
        side: CGFloat,
        colorScheme: ColorScheme = .light,
        scale: CGFloat = 3,
        body: CreatureBody = DesignKitTheme.creature
    ) -> UIImage? {
        image(mood: mood, style: style, accessories: accessory.map { [$0] } ?? [], side: side, colorScheme: colorScheme,
              scale: scale, body: body)
    }

    /// The still picture of a creature that wears several things (9.22.0).
    @MainActor
    public static func image(
        mood: Mood = .idle,
        style: Style = .hero,
        accessories: [CreatureAccessory],
        side: CGFloat,
        colorScheme: ColorScheme = .light,
        scale: CGFloat = 3,
        body: CreatureBody = DesignKitTheme.creature
    ) -> UIImage? {
        let renderer = ImageRenderer(content:
            ParticleCreature(mood: mood, style: style, accessories: accessories)
                .frame(width: side, height: side)
                .designKitMotion(false)
                .creatureBody(body)
                .environment(\.colorScheme, colorScheme)
        )
        renderer.scale = scale
        renderer.isOpaque = false
        return renderer.uiImage
    }

    /// Who lives beside the body, drawn past the right edge of its frame.
    private var companion: CreatureAccessory? {
        glassKind == nil ? nil : accessories.last { $0.traits.isAlive }
    }

    /// Motion of its own: off under Reduce Motion and `.designKitMotion(false)`.
    private var moves: Bool { designKitMotion && !reduceMotion }

    public var body: some View {
        AmbientMotionGate { allowsAmbientMotion in
            if let glassKind {
                glassBody(glassKind, runs: allowsAmbientMotion && designKitMotion)
            } else if allowsAmbientMotion && designKitMotion {
                TimelineView(.animation(minimumInterval: isTouching
                    ? ParticleCreatureMetrics.touchFrameInterval
                    : ParticleCreatureMetrics.frameInterval)) { timeline in
                    canvas(time: timeline.date.timeIntervalSinceReferenceDate)
                }
            } else {
                canvas(time: nil)
            }
        }
        .contentShape(CreatureTouchArea(hasCompanion: companion != nil))
        .gesture(touchGesture, including: isInteractive && style == .hero ? .all : .none)
        .accessibilityHidden(true)
        .overlay {
            if style == .hero {
                GeometryReader { proxy in
                    if let shownSpeech {
                        speechWords(shownSpeech, in: proxy.size)
                    }
                }
                // The words are placed by the creature's own sides; their text keeps the app's
                // direction.
                .environment(\.layoutDirection, .leftToRight)
            }
        }
        .onChange(of: speech, initial: true) { _, line in say(line) }
        .onChange(of: wantsTilt) { _, wants in holdTilt(wants) }
        .onAppear { holdTilt(wantsTilt) }
        .onDisappear { holdTilt(false) }
        .onChange(of: gestureRequest) { _, request in
            guard let request else { return }
            if moves {
                engine.perform(request.gesture, date: Date())
            } else if case .coin = request.gesture, let companion {
                // Nothing falls, but the app still hears that it got the coin.
                events?.action(.caughtCoin(companion))
            }
            stirs += 1
            // Not motion: it plays under Reduce Motion too (5.3.0).
            if request.haptic { HapticManager.play(request.gesture.hapticCue) }
        }
        .onChange(of: mood) { stirs += 1 }
        .onChange(of: hasFinger) { _, has in
            guard !has, isTouching else { return }
            // A scroll took the finger, and `onEnded` will not come. One that ends as it should
            // comes in this turn, so look after it.
            Task { if isTouching, !hasFinger { liftFinger() } }
        }
        .task(id: stirs) {
            guard glassKind != nil, stirs > 0 else { return }
            isLively = true
            try? await Task.sleep(for: .seconds(CreatureGlassMetrics.livelyFor))
            if !Task.isCancelled { isLively = false }
        }
        .task(id: shownSpeech?.id) { await dismissSpeechWhenDone() }
        .task(id: musings) { await daydream() }
    }

    // MARK: Glass

    /// The body to draw in Metal (9.18.0); `nil`: the sphere of particles, chosen or because Metal
    /// cannot draw the other here.
    private var glassKind: CreatureGlassKind? {
        guard let kind = CreatureGlassKind(chosenBody), let renderer = CreatureGlassRenderer.shared,
              !renderer.bodies.refused.contains(kind)
        else { return nil }
        return kind
    }

    /// The body in Metal and the face over it in one Canvas, both from one frame of the engine.
    private func glassBody(_ kind: CreatureGlassKind, runs: Bool) -> some View {
        GeometryReader { proxy in
            if moves {
                let load = CreatureGlassLoad.shared.level
                TimelineView(.animation(minimumInterval: glassInterval(load: load), paused: !runs)) { timeline in
                    liveGlass(kind, size: proxy.size, time: timeline.date.timeIntervalSinceReferenceDate, runs: runs)
                }
            } else {
                stillGlass(kind, size: proxy.size)
            }
        }
    }

    private func glassInterval(load: Int) -> Double {
        if isTouching { return CreatureGlassMetrics.livelyInterval }
        if load > 0 { return CreatureGlassMetrics.savingInterval }
        let isFestive = mood == .celebrating && style == .hero
        return isLively || isFestive ? CreatureGlassMetrics.livelyInterval : CreatureGlassMetrics.restInterval
    }

    private func glassStage(_ kind: CreatureGlassKind, size: CGSize, time: Double?, runs: Bool) -> CreatureGlassStage? {
        engine.tilt = holdsTilt && time != nil ? CreatureTilt.shared.gaze : nil
        engine.onEvent = events?.action
        return engine.glassStage(
            kind: kind, size: size, mood: mood, style: style, level: level, time: time, runs: runs,
            onLight: colorScheme == .light, still: time == nil ? gestureFrame : nil,
            isRTL: layoutDirection == .rightToLeft, ambience: moves ? ambience : .still, accessories: accessories,
            ink: isStrong ? .increased : .standard
        )
    }

    private var isStrong: Bool { colorSchemeContrast == .increased }

    @ViewBuilder
    private func liveGlass(_ kind: CreatureGlassKind, size: CGSize, time: Double, runs: Bool) -> some View {
        let isReady = CreatureGlassRenderer.shared?.bodies.ready.contains(kind) ?? false
        if let stage = glassStage(kind, size: size, time: time, runs: runs) {
            let side = stage.placement.side
            let load = CreatureGlassLoad.shared.level
            ZStack {
                CreatureGlassLayer(model: stage.model, frame: stage.number, isDark: colorScheme == .dark, isStrong: isStrong,
                                   quality: .live(side: side, load: load))
                    .frame(width: side, height: side)
                    .position(stage.placement.center)
                    .modifier(CreatureAvatarEdge(isOn: style == .compact))
                overGlass(stage)
                if !stage.wear.isEmpty {
                    let room = side * CreatureWearMetrics.liveRoom
                    CreatureGlassLayer(model: stage.model, frame: stage.number, isDark: colorScheme == .dark, isStrong: isStrong,
                                       quality: CreatureGlassQuality(
                                           resolution: CreatureWearMetrics.resolution(of: accessories, side: side, load: load), rays: 1),
                                       wear: stage.wear)
                        .frame(width: room, height: room)
                        .position(stage.placement.center)
                }
            }
            // The first body of an app waits for its shaders a moment.
            .opacity(isReady ? 1 : 0)
            .animation(AppAnimation.motion(AppAnimation.smooth, reduceMotion: reduceMotion, isEnabled: designKitMotion),
                       value: isReady)
            .onChange(of: kind, initial: true) { CreatureGlassRenderer.shared?.prepare(kind) }
        }
    }

    @ViewBuilder
    private func stillGlass(_ kind: CreatureGlassKind, size: CGSize) -> some View {
        if let stage = glassStage(kind, size: size, time: nil, runs: false) {
            let side = stage.placement.side
            if let picture = CreatureGlassRenderer.shared?.picture(
                stage.model, side: side, scale: displayScale, isDark: colorScheme == .dark, isStrong: isStrong,
                key: glassPictureKey(kind, side: side)
            ) {
                ZStack {
                    Image(uiImage: picture)
                        .resizable()
                        .frame(width: side, height: side)
                        .position(stage.placement.center)
                        .modifier(CreatureAvatarEdge(isOn: style == .compact))
                    overGlass(stage)
                    let room = side * CreatureWearMetrics.room
                    if !stage.wear.isEmpty, let worn = CreatureGlassRenderer.shared?.picture(
                        stage.model, side: room, scale: displayScale, isDark: colorScheme == .dark, isStrong: isStrong,
                        wear: stage.wear, key: glassPictureKey(kind, side: room, isWear: true)
                    ) {
                        Image(uiImage: worn)
                            .resizable()
                            .frame(width: room, height: room)
                            .position(stage.placement.center)
                    }
                }
            } else {
                canvas(time: nil)
            }
        }
    }

    private func overGlass(_ stage: CreatureGlassStage) -> some View {
        let engine = engine
        let room = min(stage.size.width, stage.size.height) * CreatureGlassMetrics.overflow
        return Canvas { context, _ in
            context.translateBy(x: room, y: room)
            engine.drawOver(stage, in: &context)
        }
        .padding(-room)
    }

    /// What a still body's picture depends on.
    private func glassPictureKey(_ kind: CreatureGlassKind, side: CGFloat, isWear: Bool = false) -> CreatureGlassRenderer.PictureKey {
        var shown: ParticleCreature.Mood = mood
        // The work in fiftieths: a picture for every percent would fill the memory.
        if case .working(let progress) = mood { shown = .working(progress: (progress * 50).rounded() / 50) }
        let frame = gestureFrame.map { "\($0.gesture) \($0.progress)" } ?? ""
        // A hat presses the flame down; the other bodies are the same under it.
        let worn = isWear || kind == .spark ? accessories : []
        return CreatureGlassRenderer.PictureKey([kind, shown, style, side, displayScale, colorScheme == .dark, isStrong, frame, isWear,
                                                 worn])
    }

    // MARK: Tilt

    /// The eyes follow the phone's tilt (5.3.0): while it moves, in the hero style.
    private var wantsTilt: Bool { followsTilt && moves && style == .hero }

    private func holdTilt(_ holds: Bool) {
        guard holds != holdsTilt else { return }
        holdsTilt = holds
        if holds { CreatureTilt.shared.start() } else { CreatureTilt.shared.stop() }
    }

    // MARK: Speech

    /// A new line, or `nil`. `stirs`: it ends the quiet (a daydream does not).
    private func say(_ line: CreatureSpeech?, stirs: Bool = true) {
        guard style == .hero else { return }
        let now = Date()
        let emotion = line.map { Self.emotion(of: $0, mood: mood) } ?? .calm
        speechStart = now
        engine.speak(moves ? line : nil, emotion: emotion, date: now, look: line.map { lookAtWords($0) }, stirs: stirs)
        shownEmotion = emotion
        withAnimation(AppAnimation.motion(AppAnimation.smooth, reduceMotion: reduceMotion, isEnabled: designKitMotion)) {
            shownSpeech = line
        }
    }

    /// The line's emotion, `.automatic` taken from the mood.
    static func emotion(of line: CreatureSpeech, mood: Mood) -> CreatureSpeech.Emotion {
        guard line.emotion == .automatic else { return line.emotion }
        switch mood {
        case .happy, .celebrating, .proud, .love: return .joy
        case .thinking: return .thought
        case .worried: return .worry
        case .sad: return .sad
        case .sleepy, .asleep: return .whisper
        default: return .calm
        }
    }

    /// Where the eyes go while the creature thinks a line or a picture: at it.
    private func lookAtWords(_ line: CreatureSpeech) -> (x: Double, y: Double) {
        switch line.placement {
        case .above: return (0.2, -0.85)
        case .trailing, .leading:
            let onRight = (line.placement == .trailing) != (layoutDirection == .rightToLeft)
            return (onRight ? 0.7 : -0.7, -0.5)
        }
    }

    /// What it may think of by itself now (4.11.0; words since 9.24.0): while it moves, idle, in the hero
    /// style.
    private var musings: [CreatureAmbience.Musing] {
        moves && style == .hero && mood == .idle ? ambience.musings : []
    }

    /// Now and then a picture or a line of its own, when nothing is said and it is awake.
    private func daydream() async {
        let musings = musings
        guard !musings.isEmpty else { return }
        var turn = 0
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(CreatureAmbienceMetrics.daydreamWait(turn)))
            guard !Task.isCancelled else { return }
            if shownSpeech == nil, !engine.isDozing(at: Date()) {
                say(CreatureSpeech(musing: musings[turn % musings.count], id: "daydream-\(turn)"), stirs: false)
            }
            turn += 1
        }
    }

    private func dismissSpeechWhenDone() async {
        guard let line = shownSpeech, var duration = line.visibleDuration else { return }
        if !moves, line.duration == .automatic, line.symbol == nil {
            duration -= CreatureSpeechTiming.typingDuration(of: line.text)
        }
        try? await Task.sleep(for: .seconds(duration))
        guard !Task.isCancelled, shownSpeech?.id == line.id else { return }
        engine.speak(nil, date: Date())
        withAnimation(AppAnimation.motion(AppAnimation.smooth, reduceMotion: reduceMotion, isEnabled: designKitMotion)) {
            shownSpeech = nil
        }
    }

    /// The words just off the sphere's rim, the letters flying to them from the mouth: over
    /// the creature, or beside it on the upper side.
    private func speechWords(_ line: CreatureSpeech, in size: CGSize) -> some View {
        let geo = CreatureGeometry(size: size, style: .hero)
        let rim = geo.radius * CreatureSpeechMetrics.rim + CreatureSpeechMetrics.gap
        let width = line.maxWidth
        let room = CreatureSpeechMetrics.room
        let alignment: Alignment
        let anchor: UnitPoint
        let tip: CGPoint
        let center: CGPoint
        // Words come out of the mouth; a thought out of the upper side of the head (4.11.0).
        let headward: Double
        switch line.placement {
        case .above:
            alignment = .bottom
            anchor = .bottom
            let bare = geo.restY - rim
            tip = CGPoint(x: geo.cx, y: hatTop(geo).map { min(bare, $0 - CreatureSpeechMetrics.overHat) } ?? bare)
            center = CGPoint(x: tip.x, y: tip.y - room / 2)
            headward = layoutDirection == .rightToLeft ? -1 : 1
        case .trailing, .leading:
            let onRight = (line.placement == .trailing) != (layoutDirection == .rightToLeft)
            let side: Double = onRight ? 1 : -1
            headward = side
            let angle = CreatureSpeechMetrics.sideAngle
            alignment = onRight ? .leading : .trailing
            anchor = onRight ? .leading : .trailing
            tip = CGPoint(x: geo.cx + side * rim * cos(angle), y: geo.restY + rim * sin(angle))
            center = CGPoint(x: tip.x + side * width / 2, y: tip.y)
        }
        let source: CGPoint
        if line.isThought(shownEmotion) {
            let angle = line.placement == .above
                ? -Double.pi / 2 + CreatureSpeechMetrics.headTurn
                : CreatureSpeechMetrics.sideAngle + CreatureSpeechMetrics.headDrop
            let reach = geo.radius * CreatureSpeechMetrics.head
            source = CGPoint(x: geo.cx + headward * reach * cos(angle), y: geo.restY + reach * sin(angle))
        } else {
            // The slime's and the flame's faces are lower on the body (9.18.0).
            let drop = -Double(glassKind?.build.faceLift ?? 0) * geo.radius * 1.2
            source = CGPoint(x: geo.cx, y: geo.restY + geo.radius * CreatureSpeechMetrics.mouth + drop)
        }
        let onLight = colorScheme == .light
        return CreatureSpeechWords(
            speech: line,
            emotion: shownEmotion,
            start: speechStart,
            moves: moves,
            color: Self.wordColor(mood, body: chosenBody, onLight: onLight),
            glows: !onLight,
            anchor: anchor,
            mouth: CGSize(width: source.x - tip.x, height: source.y - tip.y),
            textDirection: layoutDirection
        )
        .frame(width: width, height: line.placement == .above ? room : room * 2, alignment: alignment)
        .transition(.opacity)
        .position(center)
        .id(line.id)
    }

    /// Where the top of what it has on its head is, in the creature's square; `nil`: nothing there.
    private func hatTop(_ geo: CreatureGeometry) -> CGFloat? {
        guard let kind = glassKind, let hat = accessories.last(where: { $0.place == .head }),
              let head = kind.build.wear.head(of: hat)
        else { return nil }
        let radius = CGFloat(geo.radius) * 1.2
        let middle = CGFloat(geo.restY) - radius / CreatureGlassModel.radius(in: 1) * CGFloat(kind.build.heroDrop)
        return middle - CGFloat(head.x + hat.traits.top * head.y) * radius
    }

    /// The mood's four colours as the creature wears them (9.7.0), for a glow or an aurora
    /// around it: `VoiceConversation` lights the screen's edges with them.
    /// - Parameter body: Whose colours (9.18.0); the app's body by default.
    public static func glowColors(_ mood: Mood, body: CreatureBody = DesignKitTheme.creature) -> [Color] {
        tones(CreaturePose(mood), body: body).map { Color(.sRGB, red: $0.x / 255, green: $0.y / 255, blue: $0.z / 255) }
    }

    /// The four colours of a mood on a body, 0…255.
    private static func tones(_ pose: CreaturePose, body: CreatureBody) -> [SIMD3<Double>] {
        guard let kind = CreatureGlassKind(body) else { return CreaturePalette.of(pose) }
        return kind.tones(pose).map { SIMD3<Double>(Double($0.x), Double($0.y), Double($0.z)) * 255 }
    }

    /// The mood's colour for its words: its main hue in ink on a light page, lighter in the dark.
    static func wordColor(_ mood: Mood, body: CreatureBody, onLight: Bool) -> Color {
        let hue = tones(CreaturePose(mood), body: body)[0]
        let rgb = onLight
            ? hue * (1 - CreatureInk.faceDepth)
            : hue + (SIMD3<Double>(repeating: 255) - hue) * CreatureSpeechMetrics.lightWords
        return Color(.sRGB, red: rgb.x / 255, green: rgb.y / 255, blue: rgb.z / 255)
    }

    private func canvas(time: Double?) -> some View {
        let engine = engine
        let mood = mood
        let style = style
        let level = level
        let onLight = colorScheme == .light
        let ink: CreatureInkStrength = colorSchemeContrast == .increased ? .increased : .standard
        let still = time == nil ? gestureFrame : nil
        let isRTL = layoutDirection == .rightToLeft
        let ambience = moves ? ambience : .still
        let accessories = accessories
        let tilt = holdsTilt && time != nil ? CreatureTilt.shared.gaze : nil
        return Canvas { context, size in
            engine.tilt = tilt
            engine.render(in: &context, size: size, mood: mood, style: style, level: level, time: time,
                          onLight: onLight, ink: ink, still: still, isRTL: isRTL, ambience: ambience,
                          accessories: accessories)
        }
    }

    private var touchGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($hasFinger) { _, state, _ in state = true }
            .onChanged { value in
                if glassKind != nil {
                    if engine.touchLast == nil { engine.touchStart = value.time }
                    engine.touch(at: value.location, from: value.startLocation,
                                 since: value.time.timeIntervalSince(engine.touchStart))
                } else {
                    engine.pointer = value.location
                }
                if !isTouching { isTouching = true }
            }
            .onEnded { value in liftFinger(value) }
    }

    /// - Parameter value: How the drag ended; `nil`: something else took the finger.
    private func liftFinger(_ value: DragGesture.Value? = nil) {
        isTouching = false
        stirs += 1
        let moved = value.map { hypot($0.translation.width, $0.translation.height) } ?? .infinity
        let end: CreatureTouchEnd
        if glassKind != nil {
            end = engine.endTouch(moved: moved, after: value?.time.timeIntervalSince(engine.touchStart) ?? .infinity)
        } else {
            engine.pointer = nil
            end = moved < ParticleCreatureMetrics.tapSlop ? .tap : .none
        }
        switch end {
        case .none:
            break
        case .tap:
            if let value { engine.poke(at: value.location, date: Date()) }
            HapticManager.play(.tap)
            events?.action(.tapped)
        case .petted:
            // Whom, the companion tells itself.
            HapticManager.play(.tap)
        }
    }
}

/// Where a finger meets the creature: its frame, and past the frame's right edge who stands there.
private struct CreatureTouchArea: Shape {
    let hasCompanion: Bool

    /// The companion is on the right in every language.
    var layoutDirectionBehavior: LayoutDirectionBehavior { .fixed }

    func path(in rect: CGRect) -> Path {
        var path = Path(rect)
        if hasCompanion {
            let past = min(rect.width, rect.height) * CreatureCompanionMetrics.past
            path.addRect(CGRect(x: rect.maxX, y: rect.midY, width: past, height: rect.height / 2))
        }
        return path
    }
}

/// An avatar's body ends in a soft circle, without the light it throws on the floor (9.18.0).
private struct CreatureAvatarEdge: ViewModifier {
    let isOn: Bool

    func body(content: Content) -> some View {
        if isOn {
            content.mask {
                GeometryReader { proxy in
                    let radius = min(proxy.size.width, proxy.size.height) / 2
                    RadialGradient(stops: [
                        .init(color: .black, location: 0.83),
                        .init(color: .clear, location: 1),
                    ], center: .center, startRadius: 0, endRadius: radius)
                }
            }
        } else {
            content
        }
    }
}

enum ParticleCreatureMetrics {
    /// Ambient motion: 30 fps (docs/motion.md §9).
    static let frameInterval: Double = 1.0 / 30
    /// While a finger is on it the creature follows the finger: display rate.
    static let touchFrameInterval: Double = 1.0 / 60
    /// A touch that moved less than this is a tap.
    static let tapSlop: Double = 10
    /// How long a change of mood carries the particles, and how much later the last one starts.
    static let transition: Double = 0.5
    static let stagger: Double = 0.2
    /// How long a change of face takes: lids slide, an eye closes and opens in a new form.
    static let faceTransition: Double = 0.32
}

// MARK: - Engine

/// Builds the swarm and draws one frame of it. Positions come from the time; the only state is
/// what a change needs: the mood, when it began, where the particles were then, the last touch.
final class ParticleCreatureEngine {
    typealias RGB = SIMD3<Double>

    private struct Particle {
        let index: Int
        let tone: Int
        let ux: Double, uy: Double, uz: Double
        let theta: Double
        let phase: Double
        /// 0…1: when the particle starts moving in a change of mood.
        let delay: Double
    }

    /// The finger, in the view's coordinates; set by the gesture.
    var pointer: CGPoint?
    /// The phone's tilt for the eyes (5.3.0, `.creatureFollowsTilt()`), -1…1; set each frame.
    var tilt: (x: Double, y: Double)?

    /// Its body of glass (9.18.0, ParticleCreatureGlass.swift), the time it was taken to, where it
    /// stands, and the finger on it.
    var glass: CreatureGlassModel?
    var glassTime: Double?
    var glassFrames = 0
    /// How far on the thing being put on was a frame ago (CreatureGlassWear.swift).
    var wearOn: Double?
    var glassPlacement: CreatureGlassPlacement?
    var touchLast: CGPoint?
    var touchStart = Date.distantPast
    var touchesGlass = false
    /// Who lives beside it (9.24.0, CreatureCompanion.swift), whether the finger is on it, and whom to
    /// tell what happened.
    var companion: CreatureCompanion?
    var touchesCompanion = false
    var onEvent: (@MainActor (CreatureEvent) -> Void)?

    private var particles: [Particle] = []
    private var builtStyle: ParticleCreature.Style?
    private var builtCount = 0

    private var origin: Double?
    private var requested: ParticleCreature.Mood = .idle
    private(set) var pose: CreaturePose = .idle
    private var poseAt: Double = 0
    private var started = false
    /// The compact style has no room for a coin.
    private var builtForHero = true
    private var blending = false
    private(set) var glyphText = ""
    private var glyphPoints: [CGPoint] = [.zero]
    /// The points are the character's strokes, one for each particle (`CreatureSign`), in place of
    /// the whole letter.
    private var glyphIsLine = false
    /// Working (5.3.0): the work done that was asked for, and the light shown, which follows it.
    private var workTarget: Double = 0
    private(set) var workShown: Double = 0
    private var workClock: Double = 0
    /// The busy moods (8.22.0, ParticleCreatureBusy.swift): this frame's shape, where the eyes go,
    /// the click of a sum, and the network's links (shown while connecting, fading as it leaves).
    private(set) var search = CreatureSearch(t: 0)
    private(set) var sums = CreatureSums(t: 0)
    let network = CreatureNetwork()
    private(set) var ribbon = CreatureRibbon(t: 0, compact: false)
    /// The swarm as a globe of rows (CreatureGlobe), built with the swarm: searching and
    /// calculating stand on it.
    private var globe: [SIMD3<Double>] = []
    private var busyGaze: (x: Double, y: Double) = (0, 0)
    private(set) var busyFlare: Double = 0
    private(set) var linksShown: Double = 0
    private var fromPose: CreaturePose = .idle
    /// How strongly it is inked on a light page this frame (8.22.0): stronger under Increase
    /// Contrast.
    private var ink = CreatureInkStrength.standard

    private var fromParts: [CGPoint] = []
    private var fromDepth: [Double] = []
    private var fromFace: CreatureFace?
    private var fromPalette: [RGB] = CreaturePalette.idle
    private var fromShell: Double = 1
    private var fromCore: Double = 1
    private var lastParts: [CGPoint] = []
    private var lastDepth: [Double] = []
    private var lastFace: CreatureFace?
    private var lastPalette: [RGB] = CreaturePalette.idle
    private var lastShell: Double = 1
    private var lastCore: Double = 1

    private(set) var pokeAt: Double = -100
    private var pokePoint: CGPoint = .zero
    private var pokes: [Double] = []
    private var dizzyUntil: Double = -1

    /// A gesture playing (4.10.0) and a line being said, from their start (absolute time).
    private var gesture: CreatureGesture?
    private var gestureStart: Double = 0
    /// When a coin was given (9.18.0), in the creature's time, and its sign.
    private var coinAt: Double = -100
    private var coinSign = ""
    private var speechLetters: [Character] = []
    private var speechSchedule: [Double] = []
    private var speechStart: Double = 0
    private var speechEmotion: CreatureSpeech.Emotion = .calm
    private var speechLook: (x: Double, y: Double)?
    /// Its life of its own (4.11.0), and when the quiet began (the creature's time): a touch, a
    /// line, a gesture or a new mood ends it.
    private var ambience = CreatureAmbience.still
    private var quietSince: Double = 0

    // MARK: Events

    func poke(at point: CGPoint, date: Date) {
        guard let origin else { return }
        let t = date.timeIntervalSinceReferenceDate - origin
        pokeAt = t
        pokePoint = point
        quietSince = t
        pokes = pokes.filter { t - $0 < 2 } + [t]
        if pokes.count >= 3 {
            dizzyUntil = t + 2.4
            pokes = []
        }
    }

    /// The character the swarm draws.
    private func spell(_ text: String, again: Bool = false) {
        guard again || text != glyphText else { return }
        glyphText = text
        // Few particles cannot fill a letter: they stand along its strokes.
        let count = particles.count - Self.coinRing(of: particles.count)
        if count > 0, count <= CreatureSignMetrics.sphereLine {
            glyphIsLine = true
            glyphPoints = CreatureSign.line(text, count: count).map { CGPoint(x: Double($0.x), y: -Double($0.y)) }
        } else {
            glyphIsLine = false
            glyphPoints = GlyphSampler.points(for: text)
        }
    }

    /// How many particles draw the coin's rim, the rest its sign.
    private static func coinRing(of count: Int) -> Int { Int(Double(count) * 0.38) }

    /// Plays `gesture` from `date` (4.10.0).
    func perform(_ gesture: CreatureGesture, date: Date) {
        self.gesture = gesture
        gestureStart = date.timeIntervalSinceReferenceDate
        if case .coin(let sign) = gesture, let origin {
            coinAt = gestureStart - origin
            coinSign = sign
            companion?.give()
        }
        if gesture == .hop { companion?.hopAlong() }
        stir(date)
    }

    /// Tells the app after this frame: a view may not change while it is drawn.
    func tell(_ events: [CreatureEvent]) {
        guard !events.isEmpty, let onEvent else { return }
        Task { @MainActor in
            for event in events { onEvent(event) }
        }
    }

    /// Whether it has dozed off by `date` (4.11.0).
    func isDozing(at date: Date) -> Bool {
        guard let origin, let doze = ambience.dozesAfter else { return false }
        return date.timeIntervalSinceReferenceDate - origin - quietSince > doze
    }

    /// Something happened: the quiet starts again, and a dozing creature wakes.
    private func stir(_ date: Date) {
        if let origin { quietSince = date.timeIntervalSinceReferenceDate - origin }
    }

    /// Talks while the letters of `line` leave from `date` (4.10.0): wide for joy, barely for a
    /// whisper, not at all for a thought, when the eyes go to `look` instead. `nil` stops.
    func speak(_ line: CreatureSpeech?, emotion: CreatureSpeech.Emotion = .calm, date: Date,
               look: (x: Double, y: Double)? = nil, stirs: Bool = true) {
        let thinks = line?.isThought(emotion) ?? false
        let talks = line != nil && !thinks
        speechLetters = talks ? Array(line?.text ?? "") : []
        speechSchedule = talks ? CreatureSpeechTiming.schedule(line?.text ?? "") : []
        speechEmotion = emotion
        speechLook = thinks ? look : nil
        speechStart = date.timeIntervalSinceReferenceDate
        if line != nil, stirs { stir(date) }
    }

    // MARK: Frame

    /// The character of one frame, whatever its body: how it feels, where it looks, its face.
    struct Moment {
        let geo: CreatureGeometry
        let style: ParticleCreature.Style
        let animated: Bool
        let t: Double
        /// Since the mood began.
        let mt: Double
        let cy: Double
        let palette: [RGB]
        let shell: Double
        let core: Double
        let motion: CreatureMotion
        let face: CreatureFace
        /// Where the eyes look, -1…1.
        let gaze: (x: Double, y: Double)
        /// How far a tear has run, 0…1.
        let tear: Double?
        let ink: CreatureInkStrength
        let onLight: Bool
    }

    /// How many particles a busy mood's shape is for.
    private var swarmCount = 0
    /// Where the eyes looked this frame, -1…1.
    private var eyesAt: (x: Double, y: Double) = (0, 0)

    /// Takes the character to `time`: its mood or a short reaction, the gesture it plays, its own
    /// life, the face with the gaze, the blinks and the words.
    /// - Parameter swarm: The particles of a body of glass, which has a swarm of its own; `nil`
    ///   builds the sphere's.
    /// - Parameter settles: No frames will follow this one (a body held still): the mood shows at
    ///   once, as it ends up.
    func advance(
        size: CGSize,
        mood: ParticleCreature.Mood,
        style: ParticleCreature.Style,
        level: Double?,
        time: Double?,
        onLight: Bool = false,
        ink: CreatureInkStrength = .standard,
        still: CreatureGestureFrame? = nil,
        isRTL: Bool = false,
        ambience: CreatureAmbience = .still,
        accessories: [CreatureAccessory] = [],
        swarm: Int? = nil,
        settles: Bool = false,
        body: CreatureBody = .particles
    ) -> Moment? {
        let geo = CreatureGeometry(size: size, style: style)
        guard geo.radius > 1 else { return nil }
        self.ink = ink
        let animated = time != nil
        if let time, origin == nil { origin = time }
        let t = time.map { $0 - (origin ?? $0) } ?? 0
        if let swarm {
            swarmCount = swarm
        } else {
            build(style: style, radius: geo.radius)
            swarmCount = particles.count
        }
        self.ambience = style == .hero ? ambience : .still
        builtForHero = style == .hero
        dress(accessories, t: t, animated: animated)
        if pointer != nil { quietSince = t }

        let mapped = Self.map(mood, style: style)
        if case .working(let progress) = mapped { workTarget = clampValue(progress, 0, 1) }
        // The light rises to the work done in about a fifth of a second; a still frame shows it.
        let step = animated && !settles ? clampValue((t - workClock) * CreatureWork.follow, 0, 1) : 1
        workShown += (workTarget - workShown) * step
        workClock = t
        var forced = false
        if mapped != requested {
            requested = mapped
            quietSince = t
            if case .glyph(let text) = mapped, text != glyphText {
                spell(text)
                forced = true
            }
        }
        let shown = animated ? effectivePose(at: t) : CreaturePose(mapped)
        if shown != pose || forced || !started {
            begin(shown, at: t, animated: animated && started)
            // The sign of a coin it was given, not of its mood.
            if shown == .glyph, CreaturePose(mapped) != .glyph { spell(coinSign) }
        }
        started = true
        if settles {
            fromFace = nil
            blending = false
        }
        // A still frame shows the mood settled: bursts over, swells gone.
        let mt = animated ? t - poseAt : 10
        let cy = centerY(geo, t: t, mt: mt)
        let paletteMix = blending ? smoothStep(mt / 0.9) : 1
        let palette = (0..<4).map { fromPalette[$0] + (CreaturePalette.of(pose)[$0] - fromPalette[$0]) * paletteMix }
        let shellTarget: Double = 1
        let shell = blending ? fromShell + (shellTarget - fromShell) * smoothStep(mt / 0.6) : shellTarget
        let coreTarget = coreStrength(pose)
        let core = blending ? fromCore + (coreTarget - fromCore) * paletteMix : coreTarget
        let gaze = animated ? gazeDirection(geo, t: t) : (x: 0, y: 0)

        // A gesture (4.10.0): its moment while it plays, or the frame a still asks for.
        var motion = CreatureMotion.none
        if let time, let gesture {
            let shown = gesture.shown(in: style)
            let progress = (time - gestureStart) / shown.duration(on: body)
            if progress >= 1 {
                self.gesture = nil
            } else if progress >= 0 {
                motion = .of(shown, on: body, progress: progress, isRTL: isRTL)
            }
        } else if time == nil, let still {
            motion = .of(still.gesture.shown(in: style), on: body, progress: still.progress, isRTL: isRTL)
        }
        // Its own life (4.11.0): now and then a habit of its body or its things while it is idle and
        // quiet.
        if animated, self.ambience.fidgets, self.gesture == nil, pose == .idle, pointer == nil,
           let own = CreatureHabit.at(quiet: t - quietSince, from: CreatureHabit.pool(body, wearing: accessories)) {
            motion = .habit(own.habit, progress: own.progress, side: isRTL ? -own.side : own.side)
        }
        // Who is beside it (9.24.0): it looks when something happens to it, and starts at a sneeze.
        if animated, body != .particles, pointer == nil, let companion {
            let look = companion.attention
            if look > 0 {
                var turned = CreatureMotion()
                turned.gazeX = CreatureCompanion.side.x
                turned.gazeY = companion.isCoinFalling ? -0.1 : CreatureCompanion.side.y
                turned.gazeWeight = look
                turned.turn = 0.42 * look
                motion.add(turned)
            }
            let since = companion.sinceSneeze / CreatureGesture.flinch.duration
            if since >= 0, since < 1, self.gesture == nil { motion.add(.of(.flinch, progress: since, isRTL: isRTL)) }
        }
        prepareBusy(t: animated ? t : Self.stillMoment(pose), mt: mt, animated: animated, style: style)

        var faceTarget = CreatureFace.of(pose)
        faceTarget.anchor = faceAnchor(geo, cy: cy)
        var face = faceTarget
        if let fromFace, animated {
            face = CreatureFace.blend(fromFace, faceTarget, Self.carryFace(mt))
            if mt > ParticleCreatureMetrics.faceTransition + 0.2 { self.fromFace = nil }
        }
        lastFace = face
        var shownFace = animated ? living(face, geo, t: t, gaze: gaze, level: level) : face
        shownFace = Self.apply(motion, to: shownFace)
        if let open = motion.mouth {
            shownFace.mouth = CreatureMouth(form: .open, y: shownFace.mouth.y, width: 0.05 + 0.05 * open, open: 1)
        }
        // Answering (5.3.0): it talks on its own, in phrases; a line being said takes over.
        if pose == .answering {
            shownFace.mouth = CreatureMouth(form: .open, y: shownFace.mouth.y, width: CreatureFace.talkWidth,
                                            open: animated ? CreatureAnswer.mouth(at: t) : CreatureAnswer.stillMouth)
        }
        // Talking (4.10.0): the mouth opens and shuts while the letters leave; a thought holds
        // the eyes on the words instead.
        if let time, style == .hero {
            if let open = CreatureSpeechTiming.mouth(speechSchedule, letters: speechLetters, at: time - speechStart) {
                var width = CreatureFace.talkWidth
                var opening = open
                switch speechEmotion {
                case .joy:
                    width *= 1.3
                    opening = 0.35 + 0.65 * open
                case .whisper:
                    width *= 0.7
                    opening = 0.55 * open
                case .worry, .sad:
                    width *= 0.85
                    opening = 0.7 * open
                case .automatic, .calm, .thought, .dizzy:
                    break
                }
                shownFace.mouth = CreatureMouth(form: .open, y: shownFace.mouth.y, width: width, open: opening)
            }
            if let look = speechLook {
                var glance = CreatureMotion()
                glance.gazeX = look.x
                glance.gazeY = look.y
                glance.gazeWeight = smoothStep((time - speechStart) / 0.35)
                shownFace = Self.apply(glance, to: shownFace)
            }
        }
        let isCrying = pose == .sad && animated && style == .hero
        let tear = isCrying ? (t * 0.55).truncatingRemainder(dividingBy: 1) : nil
        lastPalette = palette
        lastShell = shell
        lastCore = core
        if swarm != nil, blending, mt > ParticleCreatureMetrics.transition + 0.6 { blending = false }
        return Moment(geo: geo, style: style, animated: animated, t: t, mt: mt, cy: cy, palette: palette,
                      shell: shell, core: core, motion: motion, face: shownFace, gaze: animated ? eyesAt : (0, 0), tear: tear,
                      ink: ink, onLight: onLight)
    }

    /// One frame of the sphere of particles.
    func render(
        in context: inout GraphicsContext,
        size: CGSize,
        mood: ParticleCreature.Mood,
        style: ParticleCreature.Style,
        level: Double?,
        time: Double?,
        onLight: Bool = false,
        ink: CreatureInkStrength = .standard,
        still: CreatureGestureFrame? = nil,
        isRTL: Bool = false,
        ambience: CreatureAmbience = .still,
        accessories: [CreatureAccessory] = []
    ) {
        guard let moment = advance(size: size, mood: mood, style: style, level: level, time: time, onLight: onLight,
                                   ink: ink, still: still, isRTL: isRTL, ambience: ambience, accessories: accessories)
        else { return }
        let geo = moment.geo
        let animated = moment.animated
        let t = moment.t
        let mt = moment.mt
        let cy = moment.cy
        let motion = moment.motion
        // About thirty particles leave the sphere for the hand and come back after.
        let handStride = max(2, particles.count / CreatureHandMetrics.particles)
        var handPoints: [CGPoint] = []
        if style == .hero, let hand = motion.hand, hand.reach > 0.001 {
            handPoints = hand.points(count: (particles.count + handStride - 1) / handStride,
                                     center: CGPoint(x: geo.cx, y: cy), radius: geo.radius)
        }

        // Last frame's buffers, written over (8.22.0): no new arrays each frame. One still shared
        // with the start of a change is copied once, on its first write.
        var parts = lastParts
        var depth = lastDepth
        lastParts = []
        lastDepth = []
        if parts.count != particles.count { parts = [CGPoint](repeating: .zero, count: particles.count) }
        if depth.count != particles.count { depth = [Double](repeating: 0.5, count: particles.count) }
        for n in particles.indices {
            var (point, z) = target(particles[n], geo, t: t, mt: mt, cy: cy, level: level)
            if blending, n < fromParts.count {
                let e = Self.carry(mt - particles[n].delay * ParticleCreatureMetrics.stagger)
                point = blend(fromParts[n], point, e)
                z = fromDepth[n] + (z - fromDepth[n]) * e
            }
            if style == .hero && animated { point = displaced(point, geo, t: t) }
            if !handPoints.isEmpty, particles[n].index % handStride == 0, let reach = motion.hand?.reach {
                let k = particles[n].index / handStride
                if k < handPoints.count {
                    let e = smoothStep((reach - particles[n].delay * 0.35) / 0.65)
                    point = blend(point, handPoints[k], e)
                    z += (0.95 - z) * e
                }
            }
            parts[n] = point
            depth[n] = z
        }

        let tear = moment.tear.map { progress in
            let eye = moment.face.left
            let r = geo.radius * CreatureFace.scale
            return CGPoint(
                x: moment.face.anchor.x + eye.x * r,
                y: moment.face.anchor.y + (eye.y + eye.height / 2) * r + progress * r * 0.45
            )
        }

        if blending && mt > ParticleCreatureMetrics.transition + ParticleCreatureMetrics.stagger + 0.3 { blending = false }
        lastParts = parts
        lastDepth = depth

        draw(in: &context, geo: geo, style: style, t: t, cy: cy, palette: moment.palette, shell: moment.shell,
             core: moment.core, parts: parts, depth: depth, face: moment.face, tear: tear, motion: motion, onLight: onLight)
    }

    // MARK: Accessories

    /// Something it wears, or has just taken off, and since when.
    private struct Worn {
        let accessory: CreatureAccessory
        let since: Double
    }

    /// What it wears (4.12.0), by place since 9.22.0: the thing there and when it was put on, and
    /// the one being taken off; the first frame dresses it without a change.
    private var worn: [CreatureAccessory.Place: Worn] = [:]
    private var shed: [CreatureAccessory.Place: Worn] = [:]
    private var outfit: [CreatureAccessory]?

    private func dress(_ accessories: [CreatureAccessory], t: Double, animated: Bool) {
        guard accessories != outfit else { return }
        let changes = animated && outfit != nil
        outfit = accessories
        for place in CreatureAccessory.Place.allCases {
            let new = accessories.last { $0.place == place }
            let old = worn[place]?.accessory
            guard new != old else { continue }
            shed[place] = changes ? old.map { Worn(accessory: $0, since: t) } : nil
            worn[place] = new.map { Worn(accessory: $0, since: changes ? t : -100) }
        }
    }

    /// The pieces to draw now, place by place: the one leaving (with how far it has gone) and the
    /// one worn (with how far it is on, `nil` all the way).
    func wardrobe(at t: Double) -> [(accessory: CreatureAccessory, on: Double?, off: Double?)] {
        var pieces: [(accessory: CreatureAccessory, on: Double?, off: Double?)] = []
        guard !worn.isEmpty || !shed.isEmpty else { return pieces }
        for place in CreatureAccessory.Place.allCases {
            if let old = shed[place] {
                let off = (t - old.since) / CreatureAccessoryMetrics.shed
                if off < 1 { pieces.append((old.accessory, nil, max(off, 0))) } else { shed[place] = nil }
            }
            if let new = worn[place] {
                let on = (t - new.since) / CreatureAccessoryMetrics.wear
                pieces.append((new.accessory, on < 1 ? max(on, 0) : nil, nil))
            }
        }
        return pieces
    }

    /// One accessory: a soft fill and an outline in the mood's colours (light in the dark, ink on
    /// a light page), its solid parts stronger, dots of light along the outline. `on`: its dots
    /// gather from the sphere, then the outline and the fill come; `off`: they fade and the dots
    /// scatter.
    private func drawAccessory(
        _ accessory: CreatureAccessory,
        on: Double?,
        off: Double?,
        in context: GraphicsContext,
        origin: CGPoint,
        unit: Double,
        sphere: CGPoint,
        geo: CreatureGeometry,
        face: CreatureFace,
        palette: [RGB],
        hero: Bool,
        strength: Double,
        t: Double,
        onLight: Bool
    ) {
        let drawing = CreatureAccessoryDrawing.of(accessory, face: face)
        let place: ([CGPoint]) -> [CGPoint] = { points in
            points.map { CGPoint(x: origin.x + $0.x * unit, y: origin.y + $0.y * unit) }
        }
        func path(_ points: [CGPoint], closed: Bool) -> Path {
            var path = Path()
            path.addLines(place(points))
            if closed { path.closeSubpath() }
            return path
        }
        let lineTone = onLight ? deepen(palette[0], CreatureInk.depth) : whiten(palette[1], 0.35)
        let fillTone = onLight ? deepen(palette[0], CreatureCore.depth) : palette[0]
        let solidTone = onLight ? deepen(palette[2], 0.3) : whiten(palette[2], 0.15)
        let formed = (on.map { smoothStep(($0 - 0.45) / 0.35) } ?? 1) * (off.map { 1 - smoothStep($0 / 0.35) } ?? 1) * strength
        let filled = (on.map { smoothStep(($0 - 0.6) / 0.4) } ?? 1) * (off.map { 1 - smoothStep($0 / 0.3) } ?? 1) * strength
        let lineWidth = hero ? max(1, 1.5 * geo.scale) : max(0.7, geo.radius / 22)

        var light = context
        if !onLight { light.blendMode = .plusLighter }
        if filled > 0.01 {
            var fill = light
            fill.opacity = (onLight ? CreatureAccessoryMetrics.inkFill : CreatureAccessoryMetrics.lightFill) * filled
            for shape in drawing.shapes { fill.fill(path(shape, closed: true), with: .color(color(fillTone, 1))) }
        }
        if formed > 0.01 {
            var line = light
            line.opacity = (onLight ? CreatureGlow.inkRimPeak : CreatureGlow.rimPeak) * formed
            for shape in drawing.shapes {
                line.stroke(path(shape, closed: true), with: .color(color(lineTone, 1)), lineWidth: lineWidth)
            }
            for stroke in drawing.lines {
                line.stroke(path(stroke, closed: false), with: .color(color(lineTone, 1)),
                            style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            }
        }
        // The dark lenses and the mask cover the eyes: drawn as they are, not added as light.
        let covers = accessory == .sunglasses || accessory == .sleepMask
        if filled > 0.01 && !drawing.solids.isEmpty {
            var solid = covers ? context : light
            if covers {
                solid.opacity = 0.92 * filled
                let tone = accessory == .sunglasses ? RGB(26, 24, 38) : deepen(palette[2], onLight ? 0.2 : 0.5)
                for piece in drawing.solids { solid.fill(path(piece, closed: true), with: .color(color(tone, 1))) }
                solid.opacity = (onLight ? 0.9 : 0.75) * filled
                for piece in drawing.solids {
                    solid.stroke(path(piece, closed: true), with: .color(color(lineTone, 1)), lineWidth: lineWidth)
                }
            } else {
                solid.opacity = (onLight ? CreatureAccessoryMetrics.inkSolid : CreatureAccessoryMetrics.lightSolid) * filled
                for piece in drawing.solids { solid.fill(path(piece, closed: true), with: .color(color(solidTone, 1))) }
            }
            var mark = context
            mark.opacity = 0.85 * filled
            let markTone = accessory == .sunglasses ? RGB(255, 255, 255) : whiten(palette[1], 0.6)
            for stroke in drawing.marks {
                mark.stroke(path(stroke, closed: false), with: .color(color(markTone, 1)),
                            style: StrokeStyle(lineWidth: lineWidth * 0.9, lineCap: .round, lineJoin: .round))
            }
        }
        // The dots of light along the outline: they gather from the sphere, twinkle, scatter.
        guard hero else { return }
        let spots = place(drawing.dots(spacing: CreatureAccessoryMetrics.dotSpacing * geo.radius / unit))
        guard !spots.isEmpty else { return }
        var dots = light
        let size = 1.3 * geo.unit
        let dotTone = onLight ? lineTone : whiten(lineTone, 0.4)
        for (index, spot) in spots.enumerated() {
            let i = Double(index)
            let seed = fraction(sin(i * 12.9898 + 3.3) * 43758.5453)
            var point = spot
            var alpha = 0.55 + 0.45 * (0.5 + 0.5 * sin(t * 2.4 + i * 1.7))
            if let on {
                // Out of the sphere, staggered, on a little arc.
                let local = min(max((on * CreatureAccessoryMetrics.wear - seed * CreatureAccessoryMetrics.spread)
                    / CreatureAccessoryMetrics.flight, 0), 1)
                guard local > 0 else { continue }
                let angle = seed * 2 * .pi
                let from = CGPoint(x: sphere.x + cos(angle) * geo.radius * 0.6, y: sphere.y + sin(angle) * geo.radius * 0.6)
                let e = 1 - pow(1 - local, 3)
                point = CGPoint(x: from.x + (spot.x - from.x) * e,
                                y: from.y + (spot.y - from.y) * e - sin(.pi * local) * geo.radius * 0.15)
                alpha *= min(1, local * 2)
            }
            if let off {
                let dx = spot.x - sphere.x
                let dy = spot.y - sphere.y
                let d = max(hypot(dx, dy), 1)
                let push = off * geo.radius * (0.3 + 0.3 * seed)
                point = CGPoint(x: spot.x + dx / d * push, y: spot.y + dy / d * push + off * off * geo.radius * 0.2)
                alpha *= 1 - off
            }
            dots.opacity = alpha * strength
            dots.fill(Path(ellipseIn: CGRect(x: point.x - size, y: point.y - size, width: size * 2, height: size * 2)),
                      with: .color(color(dotTone, 1)))
        }
    }

    /// What a gesture does to the face: where the eyes look, how wide they are, a blink.
    private static func apply(_ motion: CreatureMotion, to face: CreatureFace) -> CreatureFace {
        guard motion.gazeWeight > 0 || motion.eyeScale != 1 || motion.blink > 0 || motion.smile > 0 else { return face }
        var face = face
        if motion.smile > 0.5, face.left.form == .lens, face.right.form == .lens {
            let glad = CreatureFace.of(.happy)
            let anchor = face.anchor
            face = glad
            face.anchor = anchor
        }
        let shiftX = motion.gazeX * 0.1 * motion.gazeWeight
        let shiftY = motion.gazeY * 0.07 * motion.gazeWeight
        for side in [\CreatureFace.left, \CreatureFace.right] {
            face[keyPath: side].x += shiftX
            face[keyPath: side].y += shiftY
            face[keyPath: side].width *= motion.eyeScale
            face[keyPath: side].height *= motion.eyeScale
            if motion.blink > 0, face[keyPath: side].form == .lens {
                face[keyPath: side].height *= 1 - 0.92 * motion.blink
            }
        }
        return face
    }

    // MARK: Building

    private func build(style: ParticleCreature.Style, radius: Double) {
        let count: Int = switch style {
        case .hero: min(max(Int(radius * 3.4), 150), 400)
        // Fewer, larger particles in a small avatar (8.22.0), so it reads: 48 at 24 pt, 90 from
        // about 45 pt.
        case .compact: min(90, max(48, Int(radius * 6)))
        }
        guard style != builtStyle || count != builtCount else { return }
        builtStyle = style
        builtCount = count

        let golden = Double.pi * (3 - 5.0.squareRoot())
        particles = (0..<count).map { i in
            let y = 1 - Double(i) / Double(count - 1) * 2
            let r = max(0, 1 - y * y).squareRoot()
            let theta = Double(i) * golden
            return Particle(
                index: i,
                tone: i % 4,
                ux: cos(theta) * r, uy: y, uz: sin(theta) * r,
                theta: theta,
                phase: Double((i * 9301 + 49297) % 233280) / 233280,
                delay: Double((i * 37) % 50) / 50
            )
        }
        globe = CreatureGlobe.places(count: count)
        // As many points as there are particles now; a letter that is filled stays as it is.
        if !glyphText.isEmpty, glyphIsLine || count - Self.coinRing(of: count) <= CreatureSignMetrics.sphereLine { spell(glyphText, again: true) }
        lastParts = []
        lastDepth = []
        blending = false
    }

    private func begin(_ next: CreaturePose, at t: Double, animated: Bool) {
        fromFace = animated ? lastFace : nil
        if animated && lastParts.count == particles.count {
            fromParts = lastParts
            fromDepth = lastDepth
            fromPalette = lastPalette
            fromShell = lastShell
            fromCore = lastCore
            blending = true
        } else {
            fromPalette = CreaturePalette.of(next)
            fromShell = 1
            fromCore = coreStrength(next)
            blending = false
        }
        fromPose = pose
        pose = next
        poseAt = t
    }

    // MARK: Busy

    /// The moment a still frame shows of a busy mood (8.22.0): the beam on the front, the bands
    /// mixed, a pulse on its way, the pen on the front with its line behind it.
    private static func stillMoment(_ pose: CreaturePose) -> Double {
        switch pose {
        case .searching: 0.25
        case .calculating: 1.1
        case .connecting: 0.35
        case .writing: 1.0
        default: 0
        }
    }

    /// Sets up this frame's busy shape (8.22.0) and where its eyes go.
    private func prepareBusy(t: Double, mt: Double, animated: Bool, style: ParticleCreature.Style) {
        busyFlare = 0
        switch pose {
        case .searching:
            search = CreatureSearch(t: t)
            busyGaze = search.gaze
        case .calculating:
            sums = CreatureSums(t: t)
            busyGaze = sums.gaze
            busyFlare = sums.solved
        case .connecting:
            network.configure(particles: swarmCount, compact: style == .compact)
            network.update(t: t)
            busyGaze = network.gaze
        case .writing:
            ribbon = CreatureRibbon(t: t, compact: style == .compact)
            busyGaze = ribbon.gaze
        default:
            break
        }
        // The links come in once the nodes have gathered, and go out as they leave.
        if pose == .connecting {
            linksShown = animated && blending ? smoothStep((mt - 0.3) / 0.5) : 1
        } else if animated && blending && fromPose == .connecting {
            linksShown = 1 - smoothStep(mt / 0.35)
        } else {
            linksShown = 0
        }
    }

    /// The particle's place on the globe of rows.
    private func globePlace(_ p: Particle) -> SIMD3<Double> {
        p.index < globe.count ? globe[p.index] : SIMD3(p.ux, p.uy, p.uz)
    }

    private func place(_ spot: CreatureSpot, _ geo: CreatureGeometry, cy: Double) -> (CGPoint, Double) {
        (CGPoint(x: geo.cx + spot.x * geo.radius, y: cy + spot.y * geo.radius), spot.depth)
    }

    /// A particle of a thinking comet (8.22.0): its ring, where its comet starts round the ring
    /// and its place in the comet, 0 the head. A few comets a ring, a stride of the swarm each.
    private func thinkingComet(_ index: Int) -> (ring: Int, offset: Double, place: Int)? {
        let stride = max(CreatureThought.minStride, particles.count / CreatureThought.groups)
        let place = index % stride - 1
        guard place >= 0, place < CreatureThought.cometLength, particles.count > 1 else { return nil }
        let group = index / stride
        let groups = (particles.count - 2) / stride + 1
        let ring = group % 3
        let perRing = max(1, (groups - ring + 2) / 3)
        return (ring, Double(group / 3) / Double(perRing) * 2 * .pi, place)
    }

    /// How strongly the core burns in a mood (4.9.1): brighter while thinking, dim asleep; while
    /// working (5.3.0), from dim to bright with the work done.
    private func coreStrength(_ pose: CreaturePose) -> Double {
        switch pose {
        case .thinking: CreatureCore.thinking
        case .working: CreatureWork.coreFloor + (CreatureCore.thinking - CreatureWork.coreFloor) * workTarget
        case .calculating: 1.15
        case .searching, .connecting: 1.1
        case .writing: 1.05
        case .asleep: 0.45
        case .sleepy: 0.7
        default: 1
        }
    }

    /// The compact sphere has no room for the coin or the burst; an answer only talks there.
    private static func map(_ mood: ParticleCreature.Mood, style: ParticleCreature.Style) -> ParticleCreature.Mood {
        guard style == .compact else { return mood }
        switch mood {
        case .celebrating, .glyph: return .happy
        default: return mood
        }
    }

    private func effectivePose(at t: Double) -> CreaturePose {
        let base = CreaturePose(requested)
        if t < dizzyUntil { return .dizzy }
        // A coin (9.18.0): its sign, then glad of it.
        let sinceCoin = t - coinAt
        if sinceCoin >= 0, builtForHero, companion != nil {
            // Into the piggy beside it (9.24.0): glad once it has caught it.
            if sinceCoin >= CreatureCoin.caught, sinceCoin < CreatureCoin.shared { return .happy }
        } else if sinceCoin >= 0, sinceCoin < CreatureCoin.length, builtForHero {
            return sinceCoin < CreatureCoin.sign ? .glyph : .happy
        }
        let cheerable: [CreaturePose] = [.idle, .listening, .asleep, .sleepy, .sad, .worried]
        if t - pokeAt < 1.3 && cheerable.contains(base) { return .happy }
        // Dozing off after a quiet spell (4.11.0): sleepy, then asleep.
        if base == .idle, let doze = ambience.dozesAfter, t - quietSince > doze {
            return t - quietSince > doze + CreatureAmbienceMetrics.drowse ? .asleep : .sleepy
        }
        return base
    }

    // MARK: Motion

    /// A change of mood: 0 → 1 over `transition`, with a small overshoot.
    private static func carry(_ elapsed: Double) -> Double {
        let x = min(max(elapsed / ParticleCreatureMetrics.transition, 0), 1)
        let s = 1.2
        let m = x - 1
        return 1 + (s + 1) * m * m * m + s * m * m
    }

    private func tilt(_ t: Double) -> Double {
        switch pose {
        case .confused: 0.13 * sin(t * 1.8)
        case .wink: 0.09
        case .dizzy: 0.15 * sin(t * 5)
        default: 0
        }
    }

    private func centerY(_ geo: CreatureGeometry, t: Double, mt: Double) -> Double {
        let r = geo.radius
        var cy = geo.restY
        switch pose {
        case .happy: cy -= abs(sin(t * 4.2)) * r * 0.14
        case .celebrating where mt >= 0.5: cy -= abs(sin(t * 4.2)) * r * 0.14
        case .proud: cy -= abs(sin(t * 2.4)) * r * 0.05
        case .worried: cy += r * 0.08 + sin(t * 1.2) * r * 0.03
        case .sad: cy += r * 0.08
        case .sleepy: cy += r * 0.03
        case .surprised: cy -= r * 0.06 * exp(-mt * 3)
        default: break
        }
        return cy
    }

    /// Saccades: quick jumps between resting points, sometimes back to the centre. The finger
    /// wins when there is one.
    private func gazeDirection(_ geo: CreatureGeometry, t: Double) -> (x: Double, y: Double) {
        if let pointer {
            return (clampValue((pointer.x - geo.cx) / (geo.radius * 1.4), -1, 1),
                    clampValue((pointer.y - geo.restY) / (geo.radius * 1.4), -1, 1))
        }
        let period = 1.7
        let k = (t / period).rounded(.down)
        let now = Self.saccade(k)
        let before = Self.saccade(k - 1)
        let s = smoothStep((t - k * period) / 0.14)
        let glance = (x: before.x + (now.x - before.x) * s, y: before.y + (now.y - before.y) * s)
        // The phone's tilt (5.3.0), the glances going on on top of it.
        if let tilt {
            return (clampValue(tilt.x + glance.x * CreatureTiltMetrics.glance, -1, 1),
                    clampValue(tilt.y + glance.y * CreatureTiltMetrics.glance, -1, 1))
        }
        return glance
    }

    private static func saccade(_ k: Double) -> (x: Double, y: Double) {
        let a = fraction(sin(k * 91.7 + 3.1) * 43758.5453)
        let b = fraction(sin(k * 57.3 + 1.7) * 24634.6345)
        return a < 0.25 ? (0, 0) : ((a - 0.5) * 1.5, (b - 0.5) * 0.9)
    }

    private static let ringRadius: [Double] = [0.66, 0.88, 1.06]
    private static let ringTilt: [Double] = [1.05, 0.55, 1.35]
    private static let ringSpin: [Double] = [1.6, -1.25, 1.0]
    private static let ringPrecession: [Double] = [0.55, 0.8, -0.45]

    private func target(_ p: Particle, _ geo: CreatureGeometry, t: Double, mt: Double, cy: Double, level: Double?) -> (CGPoint, Double) {
        let r0 = geo.radius
        let cx = geo.cx
        switch pose {
        case .thinking:
            // Comets (8.22.0): a few particles of each ring run along it head first, bright, and
            // the rest of the ring is a faint track that barely moves, so the spin reads, in ink
            // on a white page too (the whole ring turned as one before).
            let comet = thinkingComet(p.index)
            if comet == nil && p.index % 5 == 0 {
                // The core turns as one ball (5.2.0): an angle per particle (its own longitude
                // added) set every one of them on the same meridian, a spinning half circle.
                let a = t * 2.2
                let x = p.ux * cos(a) + p.uz * sin(a)
                let z = -p.ux * sin(a) + p.uz * cos(a)
                return (CGPoint(x: cx + x * r0 * 0.28, y: cy + p.uy * r0 * 0.28), (z + 1) / 2)
            }
            // Gyroscope: each ring spins in its own plane and the plane turns round the centre.
            let ring: Int
            let rr: Double
            let spin: Double
            if let comet {
                ring = comet.ring
                rr = r0 * Self.ringRadius[ring]
                let ahead: Double = Self.ringSpin[ring] < 0 ? -1 : 1
                spin = comet.offset + t * Self.ringSpin[ring] * CreatureThought.cometSpeed
                    - Double(comet.place) * CreatureThought.trail * ahead
            } else {
                ring = p.index % 3
                rr = r0 * Self.ringRadius[ring] * (1 + (p.phase - 0.5) * 0.06)
                spin = p.theta * 3 + t * Self.ringSpin[ring] * CreatureThought.trackSpeed
            }
            let tiltAngle = Self.ringTilt[ring]
            let precession = t * Self.ringPrecession[ring] + Double(ring) * 2.1
            let x = cos(spin) * rr
            let z = sin(spin) * rr
            let y1 = -z * sin(tiltAngle)
            let z1 = z * cos(tiltAngle)
            let x2 = x * cos(precession) + z1 * sin(precession)
            let z2 = -x * sin(precession) + z1 * cos(precession)
            let view = 0.32
            let y3 = y1 * cos(view) - z2 * sin(view)
            let z3 = y1 * sin(view) + z2 * cos(view)
            let near = clampValue(0.5 + 0.5 * z3 / (r0 * 1.1), 0, 1)
            let depth: Double
            if let comet {
                // The head nearest (brightest, largest), the tail less; behind the core it stays.
                let light = CreatureThought.cometLight * (1 - Double(comet.place) / Double(CreatureThought.cometLength))
                depth = near < 0.5 ? near : min(1, near + light)
            } else {
                depth = near * CreatureThought.track
            }
            return (CGPoint(x: cx + x2, y: cy + y3), depth)

        case .searching:
            return place(search.spot(globePlace(p), phase: p.phase), geo, cy: cy)
        case .calculating:
            return place(sums.spot(globePlace(p), phase: p.phase), geo, cy: cy)
        case .connecting:
            return place(network.spot(index: p.index, SIMD3(p.ux, p.uy, p.uz), phase: p.phase), geo, cy: cy)
        case .writing:
            return place(ribbon.spot(index: p.index, count: particles.count, SIMD3(p.ux, p.uy, p.uz), phase: p.phase),
                         geo, cy: cy)

        case .answering where builtStyle == .hero && p.index % CreatureAnswer.ringShare == 0:
            // A third of the swarm flows in a tilted ring round the sphere (5.3.0), its front
            // passing under the face, its back behind the sphere.
            let count = (particles.count + CreatureAnswer.ringShare - 1) / CreatureAnswer.ringShare
            let k = p.index / CreatureAnswer.ringShare
            let a = Double(k) / Double(count) * 2 * .pi + t * CreatureAnswer.ringSpeed
            let rr = r0 * CreatureAnswer.ringRadius * (1 + (p.phase - 0.5) * 0.05)
            let x = cos(a) * rr
            let z = sin(a) * rr
            let y = z * sin(CreatureAnswer.ringTilt) + sin(t * 2 + p.phase * 6) * r0 * 0.012
            let depth = z * cos(CreatureAnswer.ringTilt) / (rr * 1.1)
            return (CGPoint(x: cx + x, y: cy + y + r0 * CreatureAnswer.ringDrop), clampValue(0.5 + 0.5 * depth, 0, 1))

        case .working:
            // The sphere fills with light from the bottom up (5.3.0): below the line the swarm
            // burns bright and large, above it dim; the line itself shines and ripples.
            let (point, z) = sphere(p, geo, t: t, mt: mt, cy: cy, level: level)
            let line = cy + r0 * (1 - 2 * workShown) + sin((point.x - cx) / r0 * 4 + t * 3) * r0 * CreatureWork.ripple
            let below = smoothStep((point.y - line) / (r0 * CreatureWork.edge) + 0.5)
            let crest = max(0, 1 - abs(point.y - line) / (r0 * CreatureWork.crest))
            let lit = CreatureWork.dim + (1 - CreatureWork.dim) * below
            return (point, clampValue(max(z * lit + CreatureWork.lift * below, crest), 0, 1))

        case .glyph:
            let wobble = cos(0.5 * sin(t * 2.2))
            let ringCount = Self.coinRing(of: particles.count)
            let x: Double
            let y: Double
            if p.index < ringCount {
                let a = Double(p.index) / Double(ringCount) * 2 * .pi + t * 0.3
                let rr = r0 * (p.index % 2 == 1 ? 0.96 : 0.86)
                x = cos(a) * rr
                y = sin(a) * rr
            } else if glyphIsLine {
                let q = glyphPoints[(p.index - ringCount) % glyphPoints.count]
                // One depth, which sets a dot's size and light: along a row a wave of it is a line
                // that swells and thins.
                return (CGPoint(x: cx + q.x * r0 * 1.15 * wobble, y: cy + q.y * r0 + r0 * 0.1), 0.85)
            } else {
                // The golden-ratio sequence spreads the particles evenly over the sign's points
                // (a stride through the scan order lined them up in stripes).
                let step = fraction(Double(p.index - ringCount) * 0.618_033_988_749_895)
                let q = glyphPoints[min(glyphPoints.count - 1, Int(step * Double(glyphPoints.count)))]
                x = q.x * r0 * 1.2
                y = q.y * r0 * 1.2 + r0 * 0.1
            }
            return (CGPoint(x: cx + x * wobble, y: cy + y), 0.75 + 0.25 * sin(p.phase * 2 * .pi + t))

        case .celebrating where mt < 0.5:
            let e = 1 - pow(1 - mt / 0.5, 3)
            let length = max(hypot(p.ux, p.uy), 0.0001)
            let d = r0 * (1 + 1.5 * e) * (0.8 + 0.4 * p.phase)
            return (CGPoint(x: cx + p.ux / length * d, y: cy + p.uy / length * d), (p.uz + 1) / 2)

        default:
            return sphere(p, geo, t: t, mt: mt, cy: cy, level: level)
        }
    }

    private func sphere(_ p: Particle, _ geo: CreatureGeometry, t: Double, mt: Double, cy: Double, level: Double?) -> (CGPoint, Double) {
        let r0 = geo.radius
        let spin: Double = switch pose {
        case .listening: 0.6
        case .asleep: 0.12
        case .sleepy, .sad: 0.15
        case .determined: 0.8
        case .working: 0.5
        case .confused: 0.25
        case .dizzy: 1.2
        default: 0.35
        }
        let a = t * spin
        let lean = 0.25 * sin(t * 0.3)
        let x = p.ux * cos(a) + p.uz * sin(a)
        let z0 = -p.ux * sin(a) + p.uz * cos(a)
        let y = p.uy * cos(lean) - z0 * sin(lean)
        let z = p.uy * sin(lean) + z0 * cos(lean)
        var r = r0 * (0.93 + 0.07 * sin(t * 1.3 + p.phase * 2 * .pi))
        var lift = 0.0
        switch pose {
        case .listening:
            let voice = level.map { 0.2 + 0.8 * $0 } ?? (0.45 + 0.55 * abs(sin(t * 2.7) * sin(t * 1.3 + 1)))
            // Two waves at their own pace (8.22.0), one rising and one falling, so the ripple never
            // quite repeats; on their crests the particles come nearer, larger and brighter.
            let wave = 0.65 * sin(p.uy * 10 - t * 8) + 0.35 * sin(p.uy * 6.5 + t * 5.3)
            r = r0 * (1 + 0.16 * voice * wave)
            lift = CreatureListen.crest * voice * max(0, wave)
        case .worried:
            r = r * 0.84 + (fraction(sin(t * 37 + p.phase * 113) * 4375.85) - 0.5) * r0 * 0.02
        case .asleep:
            r *= 0.9
        case .surprised:
            r *= 1 + 0.14 * exp(-mt * 4)
        case .love:
            let beat = pow(max(0, sin(t * 7)), 8) + 0.6 * pow(max(0, sin(t * 7 - 0.9)), 8)
            r *= 1 + 0.06 * beat
        case .proud:
            r *= 1.04
        case .sad, .determined:
            r *= 0.92
        default:
            break
        }
        var sx = 1.0
        var sy = 1.0
        switch pose {
        case .happy, .celebrating:
            sx = 1 + 0.06 * cos(t * 8.4)
            sy = 1 / sx
        case .sad:
            sy = 0.9
        case .sleepy:
            let yawn = pow(max(0, sin(t * 1.05)), 12)
            sy = 1 + 0.09 * yawn
            sx = 1 - 0.03 * yawn
        default:
            break
        }
        var px = x * r * sx
        var py = y * r * sy
        let angle = tilt(t)
        if angle != 0 {
            (px, py) = (px * cos(angle) - py * sin(angle), px * sin(angle) + py * cos(angle))
        }
        let wobble = pose == .dizzy ? (sin(t * 6) * r0 * 0.05, cos(t * 6) * r0 * 0.03) : (0.0, 0.0)
        return (CGPoint(x: geo.cx + px + wobble.0, y: cy + py + wobble.1), min(1, (z + 1) / 2 + lift))
    }

    /// The finger pushes particles aside; a tap scatters them and they spring back.
    private func displaced(_ point: CGPoint, _ geo: CreatureGeometry, t: Double) -> CGPoint {
        var x = point.x
        var y = point.y
        if let pointer {
            let dx = x - pointer.x
            let dy = y - pointer.y
            let d = hypot(dx, dy)
            let reach = geo.radius * 0.5
            if d < reach && d > 0.01 {
                let push = (1 - d / reach) * geo.radius * 0.12
                x += dx / d * push
                y += dy / d * push
            }
        }
        let since = t - pokeAt
        if since >= 0 && since < 1.2 {
            let dx = point.x - pokePoint.x
            let dy = point.y - pokePoint.y
            let d = hypot(dx, dy) + 1
            let strength = geo.radius * 0.4 * exp(-d / (geo.radius * 0.6))
            let tau = 0.12
            let kick = (since / tau) * exp(1 - since / tau)
            x += dx / d * strength * kick
            y += dy / d * strength * kick
        }
        return CGPoint(x: x, y: y)
    }

    // MARK: Face

    /// A change of face: quicker than the swarm, with a small overshoot.
    private static func carryFace(_ elapsed: Double) -> Double {
        let x = min(max(elapsed / ParticleCreatureMetrics.faceTransition, 0), 1)
        let s = 1.4
        let m = x - 1
        return 1 + (s + 1) * m * m * m + s * m * m
    }

    /// Where the face sits: on the sphere, or over the coin.
    private func faceAnchor(_ geo: CreatureGeometry, cy: Double) -> CGPoint {
        let r0 = geo.radius
        switch pose {
        case .glyph:
            return CGPoint(x: geo.cx, y: cy - r0 * 0.55)
        default:
            return CGPoint(x: geo.cx, y: cy - r0 * 0.04)
        }
    }

    /// What time adds to a face: the gaze, blinks, a squint at the finger, the voice, the
    /// heartbeat, a little breathing.
    private func living(_ face: CreatureFace, _ geo: CreatureGeometry, t: Double, gaze: (x: Double, y: Double), level: Double?) -> CreatureFace {
        var face = face
        var lx = gaze.x
        var ly = gaze.y
        switch pose {
        case .thinking:
            lx = 0.45 + 0.15 * sin(t * 0.9)
            ly = -0.6
        case .working:
            // On the light as it rises.
            lx = 0.12 * sin(t * 0.8)
            ly = 0.55 - 0.9 * workShown
        case .searching, .calculating, .connecting, .writing:
            // On the work (8.22.0): the beam, the turning band, a pulse, the pen.
            lx = busyGaze.x
            ly = busyGaze.y
        case .asleep, .dizzy, .answering, .glyph:
            lx = 0
            ly = 0
        default:
            break
        }
        // On the coin as it falls (9.18.0).
        if let glass, glass.coin.stage == .falling {
            lx = 0
            ly = -0.9
        }
        eyesAt = (lx, ly)
        // Looking aside turns the head: both eyes slide, the far one a little smaller.
        face.left.x += lx * 0.1
        face.right.x += lx * 0.1
        face.left.y += ly * 0.07
        face.right.y += ly * 0.07
        face.left.width *= 1 + 0.08 * lx
        face.left.height *= 1 + 0.05 * lx
        face.right.width *= 1 - 0.08 * lx
        face.right.height *= 1 - 0.05 * lx
        face.anchor.y += sin(t * 1.3) * geo.radius * 0.012

        let blink = blinkAmount(t)
        if blink > 0 {
            if face.left.form == .lens { face.left.height *= 1 - 0.92 * blink }
            if face.right.form == .lens { face.right.height *= 1 - 0.92 * blink }
        }
        if pose == .idle, let pointer, hypot(pointer.x - face.anchor.x, pointer.y - face.anchor.y) < geo.radius * 0.5 {
            face.left.lid = min(face.left.lid + 0.3, 0.9)
            face.right.lid = min(face.right.lid + 0.3, 0.9)
        }
        if pose == .listening {
            let voice = level ?? (0.4 + 0.4 * abs(sin(t * 2.7) * sin(t * 1.3 + 1)))
            face.left.height *= 1 + 0.1 * voice
            face.right.height *= 1 + 0.1 * voice
        }
        if pose == .calculating, busyFlare > 0.01 {
            // The sum came out right (8.22.0): a smile in the eyes with the click.
            face.left.cheek = max(face.left.cheek, CreatureSums.smile * busyFlare)
            face.right.cheek = max(face.right.cheek, CreatureSums.smile * busyFlare)
        }
        if pose == .love {
            let beat = 1 + 0.1 * (pow(max(0, sin(t * 7)), 8) + 0.6 * pow(max(0, sin(t * 7 - 0.9)), 8))
            face.left.width *= beat
            face.left.height *= beat
            face.right.width *= beat
            face.right.height *= beat
        }
        return face
    }

    /// 0 open … 1 closed. A blink every 4.3 s, a double one every third time; slow and long
    /// when sleepy; shut for a moment after a tap.
    private func blinkAmount(_ t: Double) -> Double {
        if t - pokeAt < 0.3 { return 1 }
        if pose == .sleepy {
            let c = t.truncatingRemainder(dividingBy: 3)
            return c < 0.5 ? sin(c / 0.5 * .pi) : 0
        }
        let c = t.truncatingRemainder(dividingBy: 4.3)
        let pulse: (Double, Double) -> Double = { start, length in
            c >= start && c < start + length ? sin((c - start) / length * .pi) : 0
        }
        let second = Int((t / 4.3).rounded(.down)) % 3 == 2 ? pulse(0.22, 0.14) : 0
        return max(pulse(0, 0.14), second)
    }

    // MARK: Drawing

    private func draw(
        in context: inout GraphicsContext,
        geo: CreatureGeometry,
        style: ParticleCreature.Style,
        t: Double,
        cy: Double,
        palette: [RGB],
        shell: Double,
        core: Double,
        parts: [CGPoint],
        depth: [Double],
        face: CreatureFace,
        tear: CGPoint?,
        motion: CreatureMotion,
        onLight: Bool
    ) {
        let r0 = geo.radius
        let cx = geo.cx
        let shellRadius = r0 * 1.2
        let center = CGPoint(x: cx, y: cy)
        let sphereRect = CGRect(x: cx - shellRadius, y: cy - shellRadius, width: shellRadius * 2, height: shellRadius * 2)
        let globe = Path(ellipseIn: sphereRect)
        let hero = style == .hero

        // The shadow on the ground: soft all round, an ellipse of a round gradient. Light of the
        // swarm's colour in the dark, a shadow on a light page.
        if hero {
            let groundY = geo.restY + r0 * 1.34
            let lift = max(pose == .happy || pose == .celebrating ? abs(sin(t * 4.2)) : 0, motion.lift)
            let rx = r0 * 1.3 * (1 - lift * 0.2)
            let ry = r0 * 0.2
            let strength = (onLight ? CreatureInk.shadow : CreatureGlow.ground) * shell * (1 - lift * 0.4)
            let tone = onLight ? RGB(0, 0, 0) : palette[0]
            var ground = context
            ground.translateBy(x: cx, y: groundY)
            ground.scaleBy(x: 1, y: ry / rx)
            ground.fill(
                Path(ellipseIn: CGRect(x: -rx, y: -rx, width: rx * 2, height: rx * 2)),
                with: .radialGradient(
                    Gradient(stops: [
                        .init(color: color(tone, strength), location: 0),
                        .init(color: color(tone, strength * 0.45), location: 0.45),
                        .init(color: color(tone, 0), location: 1),
                    ]),
                    center: .zero, startRadius: 0, endRadius: rx
                )
            )
        }

        // A gesture moves the sphere and all on it, turning and squashing it round its bottom
        // (4.10.0); the shadow stays on the ground.
        var body = context
        if motion.movesSphere {
            let pivot = CGPoint(x: cx, y: cy + r0)
            body.translateBy(x: pivot.x + motion.dx * r0, y: pivot.y + motion.dy * r0)
            body.rotate(by: .radians(motion.tilt))
            body.scaleBy(x: motion.sx, y: motion.sy)
            body.translateBy(x: -pivot.x, y: -pivot.y)
        }

        // The glow round the sphere (4.7.0, where the glass was): light of its colour in the
        // dark, a faint haze on a light page; and the sweep of light while thinking.
        if shell > 0.02 {
            var glow = body
            glow.opacity = shell
            if !onLight { glow.blendMode = .plusLighter }
            let pulse = 0.8 + 0.2 * sin(t * 2)
            let alpha = (onLight ? CreatureGlow.haze : CreatureGlow.halo) * pulse
            // On a light page a closer, stronger haze (8.22.0): the faint wide one was lost on white.
            let reach = hero
                ? min(shellRadius * (onLight ? CreatureInk.hazeReach : CreatureGlow.reach), min(geo.width, geo.height) / 2)
                : shellRadius
            glow.fill(
                Path(ellipseIn: CGRect(x: cx - reach, y: cy - reach, width: reach * 2, height: reach * 2)),
                with: .radialGradient(
                    Gradient(stops: [
                        .init(color: color(palette[0], alpha), location: 0),
                        .init(color: color(palette[0], alpha * 0.6), location: min(0.95, shellRadius / reach * 0.8)),
                        .init(color: color(palette[0], 0), location: 1),
                    ]),
                    center: center, startRadius: 0, endRadius: reach
                )
            )
            if pose == .thinking && !onLight {
                glow.fill(globe, with: .conicGradient(
                    Gradient(stops: [
                        .init(color: color(CreaturePalette.sweep, 0), location: 0),
                        .init(color: color(CreaturePalette.sweepPeak, 0.12), location: 0.08),
                        .init(color: color(CreaturePalette.sweep, 0), location: 0.18),
                        .init(color: color(CreaturePalette.sweep, 0), location: 1),
                    ]),
                    center: center, angle: .radians(t * 2.5)
                ))
            }
        }

        // The swarm, bucketed by colour and depth: light added in the dark; in ink on a light
        // page (4.6.1), where light added to white is lost. The far half, the core, the near half.
        let dim: Double = pose == .asleep ? 0.45 : pose == .sleepy ? 0.7 : 1
        var swarm = body
        if !onLight { swarm.blendMode = .plusLighter }
        if !hero { swarm.clip(to: globe) }
        let levels = 6
        var dots = [[Path]](repeating: [Path](repeating: Path(), count: levels), count: 4)
        var halos = [Path](repeating: Path(), count: 4)
        // Ink has no halo to enlarge it, so on a light page the hero's dots are larger (8.22.0);
        // the avatar's are large enough already, and lighter, so its face leads.
        let sizeFactor = hero ? (onLight ? ink.dotScale : 1) : 1.3
        let inkAlpha = hero ? 1 : CreatureInk.compactAlpha
        for n in parts.indices {
            let z = depth[n]
            let level = min(levels - 1, max(0, Int(z * Double(levels))))
            let zl = (Double(level) + 0.5) / Double(levels)
            let radius = (0.7 + 1.8 * zl) * geo.dot * sizeFactor
            let p = parts[n]
            let tone = particles[n].tone
            dots[tone][level].addEllipse(in: CGRect(x: p.x - radius, y: p.y - radius, width: radius * 2, height: radius * 2))
            if hero && !onLight && z > 0.86 {
                let halo = radius * 2.6
                halos[tone].addEllipse(in: CGRect(x: p.x - halo, y: p.y - halo, width: halo * 2, height: halo * 2))
            }
        }
        let inkTones = (0..<4).map { inked(palette[$0]) }
        func fillDots(_ range: Range<Int>) {
            for tone in 0..<4 {
                for level in range where !dots[tone][level].isEmpty {
                    let zl = (Double(level) + 0.5) / Double(levels)
                    let shade = onLight
                        ? color(inkTones[tone], (ink.nearAlpha + ink.depthAlpha * zl) * inkAlpha * dim)
                        : color(whiten(palette[tone], 0.15 * zl), (0.16 + 0.6 * zl) * dim)
                    swarm.fill(dots[tone][level], with: .color(shade))
                }
            }
        }
        // The network's links while connecting (8.22.0): lines of light between the nodes, the
        // far ones behind the core, the near ones over it, each under its nodes.
        var farLinks = [Path](repeating: Path(), count: 3)
        var nearLinks = [Path](repeating: Path(), count: 3)
        if linksShown > 0.01 {
            for link in network.links {
                let a = network.particle(ofNode: link.a)
                let b = network.particle(ofNode: link.b)
                guard a < parts.count, b < parts.count else { continue }
                let bucket = min(2, Int(link.strength * 3))
                if depth[a] + depth[b] < 1 {
                    farLinks[bucket].move(to: parts[a])
                    farLinks[bucket].addLine(to: parts[b])
                } else {
                    nearLinks[bucket].move(to: parts[a])
                    nearLinks[bucket].addLine(to: parts[b])
                }
            }
        }
        let linkTone = onLight ? inked(palette[1]) : whiten(palette[1], 0.2)
        let linkWidth = hero ? max(0.8, 1.1 * geo.unit) : max(0.5, 0.8 * geo.dot)
        func strokeLinks(_ paths: [Path], far: Bool) {
            for bucket in 0..<3 where !paths[bucket].isEmpty {
                let strength = (Double(bucket) + 0.5) / 3
                let alpha = strength * (onLight ? CreatureNetworkInk.ink : CreatureNetworkInk.light)
                    * (far ? CreatureNetworkInk.far : 1) * linksShown * dim
                swarm.stroke(paths[bucket], with: .color(color(linkTone, alpha)), lineWidth: linkWidth)
            }
        }

        // The body (8.22.0): on a light page the sphere is a faint disc of its colour inside its
        // rim, an object on white rather than a cloud of dots.
        if onLight && shell > 0.02 {
            swarm.fill(globe, with: .color(color(deepen(palette[0], CreatureCore.depth), ink.body * shell)))
        }
        strokeLinks(farLinks, far: true)
        fillDots(0..<levels / 2)
        drawCore(in: body, center: center, radius: r0, hero: hero, globe: globe, t: t,
                 palette: palette, strength: core * shell, onLight: onLight)
        strokeLinks(nearLinks, far: false)
        fillDots(levels / 2..<levels)
        for tone in 0..<4 where !halos[tone].isEmpty {
            swarm.fill(halos[tone], with: .color(color(whiten(palette[tone], 0.14), 0.035 * dim)))
        }

        // Faint links between the nearest particles on the front.
        if hero && (pose == .idle || pose == .listening || pose == .happy) {
            let front = Array(parts.indices.filter { depth[$0] > 0.82 }.prefix(90))
            let reach = r0 * 0.17
            var links = [Path](repeating: Path(), count: 3)
            for a in front.indices {
                let pa = parts[front[a]]
                for b in (a + 1)..<front.count {
                    let pb = parts[front[b]]
                    let dx = pa.x - pb.x
                    let dy = pa.y - pb.y
                    let d2 = dx * dx + dy * dy
                    guard d2 < reach * reach else { continue }
                    let strength = 1 - d2.squareRoot() / reach
                    let bucket = min(2, Int(strength * 3))
                    links[bucket].move(to: pa)
                    links[bucket].addLine(to: pb)
                }
            }
            let linkTone = onLight ? deepen(palette[1], CreatureInk.depth) : palette[1]
            for bucket in 0..<3 where !links[bucket].isEmpty {
                let alpha = (Double(bucket) + 0.5) / 3 * (onLight ? CreatureInk.links : 0.11) * dim
                swarm.stroke(links[bucket], with: .color(color(linkTone, alpha)), lineWidth: 0.6 * max(geo.unit, 0.6))
            }
        }

        // The sphere's outline in light (4.7.0): a thin rim, brightest on the side the light
        // falls on, which drifts round slowly; with a glow in the dark, in ink on a light page.
        if shell > 0.02 {
            // On a light page the outline holds all round (8.22.0): the far side of the light
            // kept 0.1 of it before, and the sphere had no edge on white.
            let rimTone = onLight ? inked(palette[0]) : whiten(palette[1], 0.35)
            let peak = onLight ? ink.rimPeak : CreatureGlow.rimPeak
            let floor = onLight ? ink.rimFloor : CreatureGlow.rimFloor
            let crest = onLight ? rimTone : whiten(rimTone, 0.55)
            let light = GraphicsContext.Shading.conicGradient(
                Gradient(stops: [
                    .init(color: color(rimTone, floor), location: 0),
                    .init(color: color(rimTone, peak * 0.7), location: 0.22),
                    .init(color: color(crest, peak), location: 0.32),
                    .init(color: color(rimTone, peak * 0.55), location: 0.45),
                    .init(color: color(rimTone, floor), location: 0.7),
                    .init(color: color(rimTone, floor), location: 1),
                ]),
                center: center,
                angle: .radians(CreatureGlow.lightAngle + t * CreatureGlow.drift)
            )
            let lineWidth = (hero ? max(1, 1.5 * geo.scale) : max(0.7, r0 / 22)) * (onLight ? ink.rimWidth : 1)
            var rim = body
            rim.opacity = shell
            if !onLight {
                rim.blendMode = .plusLighter
                // Its glow (8.22.0 without a blur each frame): a soft band whose fall-off is a
                // radial gradient, lit by angle as the rim is, in one plain layer.
                let reach = lineWidth * CreatureGlow.haloReach
                let outer = shellRadius + reach
                let disc = Path(ellipseIn: CGRect(x: cx - outer, y: cy - outer, width: outer * 2, height: outer * 2))
                rim.drawLayer { halo in
                    halo.fill(disc, with: .radialGradient(
                        Self.softRing(radius: shellRadius, reach: reach, color: RGB(255, 255, 255), alpha: 1),
                        center: center, startRadius: 0, endRadius: outer
                    ))
                    halo.blendMode = .sourceIn
                    halo.fill(disc, with: light)
                }
            }
            rim.stroke(globe, with: light, lineWidth: lineWidth)
        }

        if hero, let hand = motion.hand, hand.reach > 0.02 {
            drawHand(hand, in: body, center: center, radius: r0, palette: palette,
                     lineWidth: max(1, 1.5 * geo.scale), onLight: onLight)
        }

        let pieces = wardrobe(at: t)
        // Behind it, beside it and round its neck (9.22.0); the hero only.
        if hero {
            for piece in pieces where piece.accessory.isOnBody {
                drawAccessory(piece.accessory, on: piece.on, off: piece.off, in: body, origin: center, unit: shellRadius,
                              sphere: center, geo: geo, face: face, palette: palette, hero: hero, strength: shell, t: t,
                              onLight: onLight)
            }
        }

        // A hat (4.12.0) on the top of the sphere, moving with it.
        // The avatar's hat is a little smaller, its brim still on the top of the sphere.
        let hatScale = hero ? 1 : CreatureAccessoryMetrics.compactHat
        let hatOrigin = CGPoint(x: center.x, y: center.y - shellRadius * CreatureAccessoryMetrics.brim * (1 - hatScale))
        for piece in pieces where piece.accessory.isOnHead {
            drawAccessory(piece.accessory, on: piece.on, off: piece.off, in: body, origin: hatOrigin,
                          unit: shellRadius * hatScale, sphere: center, geo: geo, face: face, palette: palette,
                          hero: hero, strength: shell, t: t, onLight: onLight)
        }

        // The face, turned with the head; in ink on a light page.
        var faceLayer = body
        if !hero { faceLayer.clip(to: globe) }
        let lean = tilt(t)
        if lean != 0 {
            faceLayer.translateBy(x: cx, y: geo.restY)
            faceLayer.rotate(by: .radians(lean))
            faceLayer.translateBy(x: -cx, y: -geo.restY)
        }
        let faceInk: Double = onLight ? 1 : 0
        CreatureFaceRenderer.draw(face, in: &faceLayer, radius: r0, hero: hero, time: t, ink: faceInk)
        if let tear { CreatureFaceRenderer.tear(at: tear, radius: r0, in: &faceLayer, ink: faceInk) }

        // Glasses and masks (4.12.0) on the eyes, following the gaze; the hero only.
        if hero {
            for piece in pieces where piece.accessory.place == .face {
                drawAccessory(piece.accessory, on: piece.on, off: piece.off, in: faceLayer, origin: face.anchor,
                              unit: r0 * CreatureFace.scale, sphere: center, geo: geo, face: face, palette: palette,
                              hero: hero, strength: 1, t: t, onLight: onLight)
            }
        }

        if hero { drawExtras(in: &body, geo: geo, t: t, cy: cy, onLight: onLight) }
    }

    /// The hand of a wave or a point (4.10.0) once its particles have gathered: a soft fill and
    /// an outline of the mood's colours, light in the dark, ink on a light page. The particles
    /// themselves are drawn with the swarm, along the outline.
    func drawHand(
        _ hand: CreatureHand,
        in context: GraphicsContext,
        center: CGPoint,
        radius r0: Double,
        palette: [RGB],
        lineWidth: Double,
        onLight: Bool,
        isSolid: Bool = false
    ) {
        let formed = smoothStep((hand.reach - 0.35) / 0.65)
        guard formed > 0.01 else { return }
        let pieces = hand.paths(center: center, radius: r0)
        let light = onLight ? deepen(palette[0], CreatureCore.depth) : palette[0]
        let fillTone = isSolid ? cloth(palette, onLight: onLight) : light
        let lineTone = onLight ? deepen(palette[0], CreatureInk.depth) : whiten(palette[1], 0.35)
        var layer = context
        if !onLight, !isSolid { layer.blendMode = .plusLighter }
        // Each in a layer of its own at full strength, faded as a whole: where the pieces
        // overlap the fill is no denser, and the outline runs round the outside only.
        var fill = layer
        let clear = onLight ? CreatureHandMetrics.inkFill : CreatureHandMetrics.lightFill
        fill.opacity = (isSolid ? CreatureAccessoryMetrics.clothFill : clear) * formed
        fill.drawLayer { shape in
            for piece in pieces { shape.fill(piece, with: .color(color(fillTone, 1))) }
        }
        var outline = layer
        outline.opacity = (onLight ? CreatureGlow.inkRimPeak : CreatureGlow.rimPeak) * formed
        outline.drawLayer { line in
            for piece in pieces { line.stroke(piece, with: .color(color(lineTone, 1)), lineWidth: lineWidth * 2) }
            line.blendMode = .destinationOut
            for piece in pieces { line.fill(piece, with: .color(.black)) }
        }
    }

    /// The core (4.9.1): a soft ball of the mood's colours inside the swarm, so the creature has
    /// a body on a white page. It breathes with the sphere and flares at a tap; colour on a
    /// light page, light in the dark, fainter in the avatar.
    private func drawCore(
        in context: GraphicsContext,
        center: CGPoint,
        radius r0: Double,
        hero: Bool,
        globe: Path,
        t: Double,
        palette: [RGB],
        strength: Double,
        onLight: Bool
    ) {
        let breath = sin(t * CreatureCore.breathRate)
        let since = t - pokeAt
        // A tap's flare, or a sum's click (8.22.0).
        let flare = max(since >= 0 && since < 1.2 ? exp(-since / 0.25) : 0, busyFlare)
        let alpha = min(1, (onLight ? CreatureCore.ink : CreatureCore.light) * (hero ? 1 : CreatureCore.compact)
            * strength * (1 + CreatureCore.breath * breath + CreatureCore.flare * flare))
        guard alpha > 0.005 else { return }
        let reach = r0 * CreatureCore.reach * (1 + CreatureCore.swell * breath + 0.12 * flare)
        let inner = onLight ? deepen(palette[0], CreatureCore.depth) : whiten(palette[0], 0.3)
        let outer = onLight ? deepen(palette[2], CreatureCore.depth) : palette[2]
        let middle = inner + (outer - inner) * 0.5
        var layer = context
        if !onLight { layer.blendMode = .plusLighter }
        if !hero { layer.clip(to: globe) }
        // It fills the sphere almost to the rim and has no edge: its colour holds well out from
        // the centre, then fades to nothing just inside the rim.
        layer.fill(
            Path(ellipseIn: CGRect(x: center.x - reach, y: center.y - reach, width: reach * 2, height: reach * 2)),
            with: .radialGradient(
                Gradient(stops: [
                    .init(color: color(inner, alpha), location: 0),
                    .init(color: color(inner, alpha * 0.9), location: 0.3),
                    .init(color: color(middle, alpha * 0.65), location: 0.55),
                    .init(color: color(outer, alpha * 0.3), location: 0.8),
                    .init(color: color(outer, 0), location: 1),
                ]),
                center: center, startRadius: 0, endRadius: reach
            )
        )
    }

    /// The colour of a hat or a hand beside a body of glass: solid, light on a light page and
    /// deep on a dark one, so the line round it shows.
    private func cloth(_ palette: [RGB], onLight: Bool) -> RGB {
        onLight ? whiten(palette[0], 0.62) : deepen(palette[0], 0.42)
    }

    /// The z's, hearts, sparkles and question mark beside the sphere: in ink on a light page.
    /// - Parameters:
    ///   - away: How much further out they are than beside the sphere of particles.
    ///   - grow: How much larger.
    func drawExtras(in context: inout GraphicsContext, geo: CreatureGeometry, t: Double, cy: Double, onLight: Bool,
                    away: Double = 1, grow: Double = 1) {
        let s = geo.scale * grow
        let shellRadius = geo.radius * 1.2 * (pose == .answering ? 1 : away)
        let cx = geo.cx
        var extras = context
        switch pose {
        case .asleep:
            let letter = extras.resolve(Text(verbatim: "z")
                .font(.system(size: 22 * s, weight: .heavy, design: .rounded))
                .foregroundStyle(color(onLight ? CreatureInk.sleepLetter : CreaturePalette.sleepLetter, 1)))
            for k in 0..<3 {
                let ph = (t * 0.4 + Double(k) / 3).truncatingRemainder(dividingBy: 1)
                extras.opacity = sin(ph * .pi)
                extras.draw(letter, at: CGPoint(x: cx + shellRadius * 0.72 + ph * 30 * s, y: cy - shellRadius * 0.72 - ph * 60 * geo.scale), anchor: .bottomLeading)
            }
        case .love:
            for k in 0..<3 {
                let ph = (t * 0.35 + Double(k) / 3).truncatingRemainder(dividingBy: 1)
                extras.opacity = sin(ph * .pi) * 0.85
                let heart = Self.heart(
                    at: CGPoint(x: cx + shellRadius * (0.7 + 0.15 * sin(ph * 6 + Double(k))), y: cy - shellRadius * 0.5 - ph * 90 * geo.scale),
                    scale: (0.45 + 0.15 * Double(k)) * s
                )
                extras.fill(heart, with: .color(color(onLight ? CreatureInk.heart : CreaturePalette.heart, 1)))
            }
        case .proud:
            for (k, spot) in CreaturePalette.sparkleSpots.enumerated() {
                extras.opacity = 0.25 + 0.75 * pow(abs(sin(t * 2.2 + Double(k) * 1.7)), 3)
                let spark = Self.sparkle(at: CGPoint(x: cx + spot.x * shellRadius, y: cy + spot.y * shellRadius), radius: (7 + Double(k)) * s)
                extras.fill(spark, with: .color(color(onLight ? CreatureInk.sparkle : CreaturePalette.sparkle, 1)))
            }
        case .answering:
            // Waves of light leave the rim as it talks (5.3.0): thin lines of light, unlike the
            // ring's dots, fading and thinning as they spread.
            if !onLight { extras.blendMode = .plusLighter }
            let tone = onLight ? deepen(CreaturePalette.answering[0], CreatureInk.depth) : whiten(CreaturePalette.answering[3], 0.3)
            let width = max(0.8, CreatureAnswer.waveWidth * geo.unit)
            for k in 0..<CreatureAnswer.waves {
                let progress = (t / CreatureAnswer.wavePeriod + Double(k) / Double(CreatureAnswer.waves))
                    .truncatingRemainder(dividingBy: 1)
                let radius = shellRadius * (1.02 + CreatureAnswer.waveReach * progress)
                let wave = Path(ellipseIn: CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2))
                extras.opacity = CreatureAnswer.waveAlpha * pow(1 - progress, 1.6) * min(1, progress * 6)
                if !onLight {
                    // Its glow (8.22.0): a radial gradient, no blurred layer each frame.
                    let reach = width * CreatureAnswer.haloReach
                    let outer = radius + reach
                    extras.fill(
                        Path(ellipseIn: CGRect(x: cx - outer, y: cy - outer, width: outer * 2, height: outer * 2)),
                        with: .radialGradient(Self.softRing(radius: radius, reach: reach, color: tone, alpha: 0.8),
                                              center: CGPoint(x: cx, y: cy), startRadius: 0, endRadius: outer)
                    )
                }
                extras.stroke(wave, with: .color(color(tone, 1)), lineWidth: width * (1 - 0.5 * progress))
            }
        case .confused:
            extras.opacity = 0.9
            let mark = extras.resolve(Text(verbatim: "?")
                .font(.system(size: 34 * s, weight: .heavy, design: .rounded))
                .foregroundStyle(color(onLight ? CreatureInk.question : CreaturePalette.question, 1)))
            extras.draw(mark, at: CGPoint(x: cx + shellRadius * 0.68, y: cy - shellRadius * 0.72 + sin(t * 2.4) * 6 * s), anchor: .bottomLeading)
        default:
            break
        }
    }

    /// A soft ring of light as a radial gradient (8.22.0, in place of a blurred stroke drawn each
    /// frame): the light of a line at `radius` softened out to `reach` either side, the fall-off
    /// of a three-unit line under a blur of two and a half (`CreatureGlow.haloProfile`).
    static func softRing(radius: Double, reach: Double, color rgb: RGB, alpha: Double) -> Gradient {
        let outer = radius + reach
        let profile = CreatureGlow.haloProfile
        var stops: [Gradient.Stop] = [.init(color: Self.paint(rgb, 0), location: 0)]
        for (offset, strength) in profile.reversed() where offset > 0 {
            stops.append(.init(color: Self.paint(rgb, alpha * strength), location: max(0, radius - offset * reach) / outer))
        }
        for (offset, strength) in profile {
            stops.append(.init(color: Self.paint(rgb, alpha * strength), location: min(1, (radius + offset * reach) / outer)))
        }
        return Gradient(stops: stops)
    }

    private static func paint(_ rgb: RGB, _ alpha: Double) -> Color {
        Color(.sRGB, red: rgb.x / 255, green: rgb.y / 255, blue: rgb.z / 255, opacity: alpha)
    }

    static func heart(at point: CGPoint, scale: Double) -> Path {
        var path = Path()
        for k in 0...24 {
            let a = Double(k) / 24 * 2 * .pi
            let sa = sin(a)
            let p = CGPoint(
                x: point.x + 16 * sa * sa * sa * scale,
                y: point.y - (13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) * scale
            )
            if k == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }

    private static func sparkle(at point: CGPoint, radius: Double) -> Path {
        var path = Path()
        for k in 0...32 {
            let a = Double(k) / 32 * 2 * .pi
            let r = radius * (0.25 + 0.75 * pow(abs(cos(2 * a)), 5))
            let p = CGPoint(x: point.x + cos(a) * r, y: point.y + sin(a) * r)
            if k == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }

    private func color(_ rgb: RGB, _ alpha: Double) -> Color {
        Color(.sRGB, red: rgb.x / 255, green: rgb.y / 255, blue: rgb.z / 255, opacity: alpha)
    }

    private func whiten(_ rgb: RGB, _ amount: Double) -> RGB {
        rgb + (RGB(repeating: 255) - rgb) * amount
    }

    private func deepen(_ rgb: RGB, _ amount: Double) -> RGB {
        rgb * (1 - amount)
    }

    /// A colour in ink on a light page (8.22.0): deepened, then taken down further while it is
    /// still lighter than the ink's luminance allows (a cyan, a yellow), so every tone of every
    /// mood reads on white.
    private func inked(_ rgb: RGB) -> RGB {
        CreatureInkStrength.capped(deepen(rgb, CreatureInk.depth), luminance: ink.luminance)
    }
}

/// Light mode (4.6.1): the creature on a light page. Light added to white is lost, so it is
/// drawn with normal blending in deeper colours.
enum CreatureInk {
    /// How far a particle's colour is taken towards black (0.3 until 8.22.0; then capped by the
    /// ink's luminance, `CreatureInkStrength`).
    static let depth: Double = 0.42
    /// The links' strongest opacity (0.11 in the dark, where they add light).
    static let links: Double = 0.22
    /// The shadow under the sphere, where the dark draws a light on the ground (0.18 until 8.22.0).
    static let shadow: Double = 0.24
    /// How far the hero's haze reaches on a light page, in sphere radii (8.22.0; 1.9 before, as in
    /// the dark, where it was too wide and faint to see).
    static let hazeReach: Double = 1.45
    /// The avatar's dots (8.22.0): they shrink with the sphere to this power of its scale, so a
    /// small one keeps its dots (at 40 pt a fifth larger than before, at 24 pt a third), and on a
    /// light page they keep this much of the ink's opacity, so its face stays the clearest thing
    /// in it (the same ink at full strength crowded the eyes of a 40 pt avatar).
    static let compactDotPower: Double = 0.85
    static let compactAlpha: Double = 0.8
    /// The face: its colours this much deeper, its glow this much fainter, so cyan eyes read on
    /// white.
    static let faceDepth: Double = 0.45
    static let faceGlowCut: Double = 0.7
    /// The extras: a lavender z, a pink heart, an amber sparkle, a violet question mark.
    static let sleepLetter: SIMD3<Double> = [104, 98, 170]
    static let heart: SIMD3<Double> = [228, 70, 138]
    static let sparkle: SIMD3<Double> = [222, 156, 20]
    static let question: SIMD3<Double> = [112, 92, 226]
}

/// How strongly the creature is inked on a light page (8.22.0, the owner's request: Ten read faintly
/// on white). Every colour is deepened, then taken down while its luminance is above
/// `luminance`: in the standard ink a particle at full strength is at least 4.6:1 on white and
/// one of middle depth at least 3.2:1 (2.1 to 3.1 before, under the 3:1 a graphic needs). Its
/// outline holds all round, the sphere is a faint disc of its colour, the dots are larger.
/// Under Increase Contrast, stronger: 7:1 and 5.1:1.
struct CreatureInkStrength: Equatable {
    /// The highest relative luminance of an ink colour.
    let luminance: Double
    /// A particle's opacity, the far ones fainter: `nearAlpha + depthAlpha × depth` (0.4 + 0.55
    /// before).
    let nearAlpha: Double
    let depthAlpha: Double
    /// The dots' size against the dark's.
    let dotScale: Double
    /// The rim's opacity where the light falls and elsewhere (0.6 and 0.1 before), and its width
    /// against the dark's.
    let rimPeak: Double
    let rimFloor: Double
    let rimWidth: Double
    /// The body: the sphere's fill of its colour inside the rim.
    let body: Double

    static let standard = CreatureInkStrength(
        luminance: 0.18, nearAlpha: 0.55, depthAlpha: 0.45, dotScale: 1.2,
        rimPeak: 0.75, rimFloor: 0.32, rimWidth: 1.3, body: 0.07
    )
    static let increased = CreatureInkStrength(
        luminance: 0.1, nearAlpha: 0.7, depthAlpha: 0.3, dotScale: 1.3,
        rimPeak: 0.9, rimFloor: 0.5, rimWidth: 1.5, body: 0.1
    )

    /// The relative luminance of a colour, 0…255 a channel (WCAG).
    static func luminance(_ rgb: SIMD3<Double>) -> Double {
        func linear(_ value: Double) -> Double {
            let v = value / 255
            return v <= 0.039_28 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(rgb.x) + 0.7152 * linear(rgb.y) + 0.0722 * linear(rgb.z)
    }

    /// `rgb` taken down, keeping its hue, until its luminance is at most `luminance`.
    static func capped(_ rgb: SIMD3<Double>, luminance cap: Double) -> SIMD3<Double> {
        var colour = rgb
        for _ in 0..<4 {
            let current = luminance(colour)
            guard current > cap, current > 0 else { break }
            colour *= pow(cap / current, 1 / 2.2)
        }
        return colour
    }
}

/// What holds the swarm together since the glass went (4.7.0): a glow round it and a rim of
/// light along its outline, as in the owner's references of a sphere made of light.
enum CreatureGlow {
    /// The glow's opacity at the centre: light in the dark, a haze on a light page.
    static let halo: Double = 0.2
    static let haze: Double = 0.13
    /// How far the hero's glow reaches, in sphere radii (the square's edge at most).
    static let reach: Double = 1.9
    /// The light on the ground under the sphere in the dark.
    static let ground: Double = 0.2
    /// The rim's opacity where the light falls and on the far side in the dark (in ink since
    /// 8.22.0: `CreatureInkStrength`), and the outlines of an accessory and a hand in ink.
    static let rimPeak: Double = 0.85
    static let rimFloor: Double = 0.12
    static let inkRimPeak: Double = 0.6
    /// Where the light falls on the rim (radians, from the right, clockwise: the lower right)
    /// and how fast it drifts round (radians a second).
    static let lightAngle: Double = 0.2
    static let drift: Double = 0.25
    /// The rim's glow (8.22.0, drawn without a blur): how far it reaches either side of the rim, in
    /// rim widths, and its fall-off there, as (share of the reach, strength) from the rim out:
    /// a three-width line under a blur of two and a half, as it was drawn before.
    static let haloReach: Double = 7
    static let haloProfile: [(Double, Double)] = [
        (0, 0.45), (0.18, 0.4), (0.36, 0.29), (0.54, 0.17), (0.71, 0.076), (0.89, 0.028), (1, 0),
    ]
}

/// The core (4.9.1, the owner's idea once the glass went): a soft ball of the mood's colours
/// at the centre of the swarm, its heart. Without it the swarm had no body on a white page.
enum CreatureCore {
    /// How far it reaches, in particle-sphere radii (it fades out there): almost the whole
    /// sphere, whose rim is at 1.2 (the owner's review: the first core, 0.72, was a cloud round
    /// the eyes).
    static let reach: Double = 1.12
    /// Its opacity at the centre: colour on a light page, light in the dark (fainter there, so
    /// the glowing eyes over it keep their contrast).
    static let ink: Double = 0.55
    static let light: Double = 0.3
    /// On a light page its colours this much deeper, so the pale moods (the coin's yellow) show.
    static let depth: Double = 0.1
    /// The avatar's core, as a share of the hero's.
    static let compact: Double = 0.7
    /// The breath, in step with the sphere's (radians a second): how much it swells and
    /// brightens.
    static let breathRate: Double = 1.3
    static let swell: Double = 0.06
    static let breath: Double = 0.15
    /// Brighter while thinking; how much a tap makes it flare.
    static let thinking: Double = 1.3
    static let flare: Double = 0.6
}

/// Answering (5.3.0): the ring round the sphere, the waves from its rim, the talking mouth.
enum CreatureAnswer {
    /// Every third particle flows in the ring.
    static let ringShare = 3
    /// The ring's radius (the rim is at 1.2), its tilt (its front under the face), how far below
    /// the centre it sits, and its speed (radians a second).
    static let ringRadius: Double = 1.42
    static let ringTilt: Double = 0.5
    static let ringDrop: Double = 0.06
    static let ringSpeed: Double = 0.9
    /// A wave leaves the rim this often (seconds), three on their way at once, and goes this far
    /// (rim radii) as it fades; its line's width (particle units) and strength.
    static let wavePeriod: Double = 1.2
    static let waves = 3
    static let waveReach: Double = 0.42
    static let waveWidth: Double = 1.4
    static let waveAlpha: Double = 0.6
    /// How far a wave's glow reaches either side of it, in its widths (8.22.0, drawn without a
    /// blur: a line two and a half widths wide under a blur of two, as before).
    static let haloReach: Double = 6
    /// Phrases of this length (seconds) with a pause at their end; the syllables' rate.
    static let phrase: Double = 1.6
    static let pause: Double = 0.35
    static let syllables: Double = 11
    /// The mouth in a still frame.
    static let stillMouth: Double = 0.5

    /// How far the mouth is open at `t`: syllables in phrases, nearly shut in the pauses.
    static func mouth(at t: Double) -> Double {
        let inPhrase = t.truncatingRemainder(dividingBy: phrase) < phrase - pause
        guard inPhrase else { return 0.15 }
        return 0.25 + 0.75 * max(0, sin(t * syllables)) * (0.6 + 0.4 * sin(t * 2.3))
    }
}

/// Working (5.3.0): the light that fills the sphere with the work done.
enum CreatureWork {
    /// How quickly the light follows the progress (a share of the gap a second, times 5).
    static let follow: Double = 5
    /// Above the line the swarm keeps this much of its light; below it every particle comes this
    /// much nearer (brighter and larger).
    static let dim: Double = 0.25
    static let lift: Double = 0.5
    /// The line's soft edge and its shining crest (sphere radii), and its ripple.
    static let edge: Double = 0.18
    static let crest: Double = 0.1
    static let ripple: Double = 0.03
    /// The core at no work done (it reaches the thinking glow when the work is done).
    static let coreFloor: Double = 0.75
}

/// Thinking's rings (8.22.0): comets running along a faint track.
enum CreatureThought {
    /// About this many comets in all, a stride of the swarm each (at least this long), each of
    /// this many particles, the head first, this far apart (radians) round the ring.
    static let groups = 8
    static let minStride = 12
    static let cometLength = 4
    static let trail = 0.075
    /// The comets' speed and the track's, as shares of the ring's spin.
    static let cometSpeed = 1.6
    static let trackSpeed = 0.15
    /// How much nearer (larger, brighter) a comet's head is drawn, and how much of its depth the
    /// track keeps.
    static let cometLight = 0.4
    static let track = 0.7
}

/// Listening (8.22.0): how much nearer a particle on a wave's crest is drawn at full voice.
enum CreatureListen {
    static let crest = 0.25
}

/// Connecting (8.22.0): the links' strongest opacity in the dark (added light) and in ink, and how
/// much of it the far ones keep.
enum CreatureNetworkInk {
    static let light = 0.5
    static let ink = 0.55
    static let far = 0.45
}

// MARK: - Geometry

struct CreatureGeometry {
    let width: Double
    let height: Double
    let radius: Double
    let cx: Double
    /// The sphere's centre at rest; some moods bounce or sink from it.
    let restY: Double
    /// Particle and eye sizes.
    let unit: Double
    /// Particle sizes (8.22.0): the unit in the hero; in the avatar they shrink more slowly than
    /// the sphere, so a small one still shows its dots.
    let dot: Double

    init(size: CGSize, style: ParticleCreature.Style) {
        width = size.width
        height = size.height
        let side = min(width, height)
        cx = width / 2
        switch style {
        case .hero:
            radius = side * 0.28
            restY = height * 0.47
            unit = radius / 105
            dot = unit
        case .compact:
            radius = side * 0.337
            restY = height / 2
            unit = radius / 40
            dot = pow(unit, CreatureInk.compactDotPower)
        }
    }

    /// The board's offsets and sizes were drawn for a radius of 150.
    var scale: Double { radius / 150 }
}

// MARK: - Poses, eyes, colours

/// The mood on screen: a requested mood, or a short reaction to a touch.
enum CreaturePose: Equatable {
    case idle, listening, thinking, answering, working, glyph, celebrating, happy, surprised, love, proud
    case wink, confused, determined, worried, sad, sleepy, asleep, dizzy
    case searching, calculating, connecting, writing

    init(_ mood: ParticleCreature.Mood) {
        switch mood {
        case .idle: self = .idle
        case .listening: self = .listening
        case .thinking: self = .thinking
        case .answering: self = .answering
        case .working: self = .working
        case .searching: self = .searching
        case .calculating: self = .calculating
        case .connecting: self = .connecting
        case .writing: self = .writing
        case .happy: self = .happy
        case .celebrating: self = .celebrating
        case .surprised: self = .surprised
        case .love: self = .love
        case .proud: self = .proud
        case .wink: self = .wink
        case .confused: self = .confused
        case .determined: self = .determined
        case .worried: self = .worried
        case .sad: self = .sad
        case .sleepy: self = .sleepy
        case .asleep: self = .asleep
        case .glyph: self = .glyph
        }
    }
}

/// The creature's own colours: four tones per pose for the swarm, and its extras. Its look is
/// its identity, so these are fixed rather than taken from the accent.
enum CreaturePalette {
    typealias RGB = SIMD3<Double>

    static let idle: [RGB] = [[124, 108, 255], [64, 214, 255], [255, 112, 190], [176, 160, 255]]
    static let listening: [RGB] = [[96, 150, 255], [64, 228, 255], [150, 124, 255], [205, 196, 255]]
    static let thinking: [RGB] = [[124, 108, 255], [70, 200, 255], [230, 110, 220], [176, 160, 255]]
    static let answering: [RGB] = [[124, 108, 255], [150, 140, 255], [106, 92, 255], [176, 170, 255]]
    static let working: [RGB] = [[96, 130, 255], [70, 210, 255], [130, 120, 255], [150, 230, 255]]
    static let happy: [RGB] = [[46, 214, 150], [255, 214, 90], [90, 236, 180], [60, 200, 230]]
    static let coin: [RGB] = [[255, 212, 94], [255, 188, 58], [255, 236, 160], [240, 168, 40]]
    static let worried: [RGB] = [[245, 158, 40], [255, 186, 80], [255, 138, 70], [255, 214, 130]]
    static let asleep: [RGB] = [[120, 116, 190], [100, 130, 200], [150, 140, 210], [90, 100, 170]]
    static let surprised: [RGB] = [[90, 200, 255], [200, 230, 255], [130, 160, 255], [170, 240, 255]]
    static let love: [RGB] = [[255, 110, 170], [255, 160, 200], [230, 90, 150], [255, 190, 215]]
    static let proud: [RGB] = [[255, 200, 90], [176, 140, 255], [255, 226, 150], [140, 120, 255]]
    static let sad: [RGB] = [[110, 140, 210], [90, 120, 190], [140, 160, 220], [80, 110, 170]]
    static let determined: [RGB] = [[110, 90, 255], [80, 70, 220], [150, 120, 255], [60, 90, 230]]
    static let confused: [RGB] = [[150, 130, 255], [90, 200, 230], [200, 150, 255], [120, 170, 240]]
    static let sleepy: [RGB] = [[140, 130, 210], [110, 140, 210], [170, 160, 225], [100, 115, 190]]
    // The busy moods (8.22.0): cyan for a search, mint for sums, teal for a connection, pink at
    // the pen for writing, each on the creature's own violet.
    static let searching: [RGB] = [[90, 140, 255], [60, 220, 255], [130, 110, 255], [160, 235, 255]]
    static let calculating: [RGB] = [[124, 108, 255], [80, 225, 190], [176, 130, 255], [120, 200, 255]]
    static let connecting: [RGB] = [[70, 160, 255], [70, 230, 220], [120, 120, 255], [170, 240, 255]]
    static let writing: [RGB] = [[124, 108, 255], [170, 150, 255], [255, 120, 196], [150, 190, 255]]

    static func of(_ pose: CreaturePose) -> [RGB] {
        switch pose {
        case .idle, .wink, .dizzy: idle
        case .listening: listening
        case .thinking: thinking
        case .answering: answering
        case .working: working
        case .searching: searching
        case .calculating: calculating
        case .connecting: connecting
        case .writing: writing
        case .happy, .celebrating: happy
        case .glyph: coin
        case .worried: worried
        case .asleep: asleep
        case .surprised: surprised
        case .love: love
        case .proud: proud
        case .sad: sad
        case .determined: determined
        case .confused: confused
        case .sleepy: sleepy
        }
    }

    static let sweep: RGB = [120, 150, 255]
    static let sweepPeak: RGB = [130, 190, 255]
    static let sleepLetter: RGB = [186, 182, 232]
    static let heart: RGB = [255, 140, 190]
    static let sparkle: RGB = [255, 224, 140]
    static let question: RGB = [206, 198, 255]
    static let sparkleSpots: [CGPoint] = [
        CGPoint(x: -0.95, y: -0.7), CGPoint(x: 0.92, y: -0.55), CGPoint(x: -0.8, y: 0.75), CGPoint(x: 1.0, y: 0.6),
    ]
}

// MARK: - Glyph

/// The points of a character for `.glyph`, sampled once from a 160 pt rendering, as offsets
/// from the centre in units of its size.
enum GlyphSampler {
    /// - Parameters:
    ///   - weight: Lighter for a few points: they cannot fill a heavy stroke.
    ///   - step: How far apart the points are, in pixels of the rendering; 1 for a thin weight.
    static func points(for text: String, weight: UIFont.Weight = .heavy, step: Int = 3) -> [CGPoint] {
        let side = 160
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { _ in
            let font = UIFont.systemFont(ofSize: 128, weight: weight)
            let string = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: UIColor.white])
            let bounds = string.size()
            string.draw(at: CGPoint(x: (Double(side) - bounds.width) / 2, y: (Double(side) - bounds.height) / 2 + 6))
        }
        guard let cgImage = image.cgImage else { return [.zero] }
        let width = cgImage.width
        let height = cgImage.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let base = buffer.baseAddress,
                  let bitmap = CGContext(
                    data: base, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
                  ) else { return false }
            bitmap.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return [.zero] }
        var points: [CGPoint] = []
        for y in stride(from: 0, to: height, by: step) {
            for x in stride(from: 0, to: width, by: step) where pixels[(y * width + x) * 4 + 3] > 128 {
                points.append(CGPoint(
                    x: (Double(x) - Double(width) / 2) / Double(width),
                    y: (Double(y) - Double(height) / 2) / Double(height)
                ))
            }
        }
        return points.isEmpty ? [.zero] : points
    }
}

// MARK: - Helpers

private func clampValue(_ value: Double, _ low: Double, _ high: Double) -> Double {
    min(max(value, low), high)
}

private func fraction(_ value: Double) -> Double {
    value - value.rounded(.down)
}

private func smoothStep(_ x: Double) -> Double {
    let c = clampValue(x, 0, 1)
    return c * c * (3 - 2 * c)
}

private func blend(_ a: CGPoint, _ b: CGPoint, _ e: Double) -> CGPoint {
    CGPoint(x: a.x + (b.x - a.x) * e, y: a.y + (b.y - a.y) * e)
}

// MARK: - Skeleton

/// The creature's place while it loads: a grey sphere where the swarm will be.
public struct ParticleCreatureSkeleton: View {
    let style: ParticleCreature.Style

    public init(style: ParticleCreature.Style = .hero) {
        self.style = style
    }

    public var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let diameter = side * (style == .hero ? 0.28 : 0.337) * 2.4
            Skeleton.circle(diameter)
                .position(x: proxy.size.width / 2, y: proxy.size.height * (style == .hero ? 0.47 : 0.5))
        }
        .skeletonLoadingLabel()
    }
}
