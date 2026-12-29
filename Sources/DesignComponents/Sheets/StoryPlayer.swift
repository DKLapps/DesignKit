//
//  StoryPlayer.swift
//  DesignKit
//
//  A year, a month or a trip told as stories (the wow plan's second direction,
//  docs/plans/2026-12-14-wow-ui.md; like Strava's "Month in Sport", Oura's year and Live Nation):
//  full-screen slides with a segment for each across the top, each slide running a few seconds
//  then moving on. A tap on the right goes forward, on the left back; a finger held down stops the
//  slide, its bar and its motion (`StoryClock`); a swipe down or the close button closes it. With the
//  slides built from `StorySlide`, `StoryNumber` and `StoryRanking`, or as `StoryStage` scenes, every
//  app's recap reads the same.
//
//  9.30.0 (Platina's year, the founder: the header belongs at the top, a hold must pause): `title:`
//  between the bar and the slide; the time stops the moment a finger is down, and the count and
//  the aurora stop with it; the slide fills the screen under the status bar too.
//
//  Under Reduce Motion the slides cross-fade and their contents appear without moving. While
//  VoiceOver runs the slides do not move on by themselves: a swipe up or down steps through them.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// Full-screen stories: a segment per slide across the top, tap right or left to step, hold to
/// pause, swipe down to close.
///
/// ```swift
/// .fullScreenCover(isPresented: $showsYear) {
///     StoryPlayer(count: 4, closeTitle: "Close", onClose: { showsYear = false }) { index in
///         switch index {
///         case 0: StorySlide(eyebrow: "2026", title: "Your year in trophies", tint: .pink) { … }
///         case 1: StorySlide(title: "Trophies earned", tint: .indigo) { StoryNumber(value: 412) }
///         …
///         }
///     }
/// }
/// ```
public struct StoryPlayer<Slide: View, Footer: View>: View {
    let count: Int
    let duration: Double
    let title: String?
    let closeTitle: String
    let onFinish: (() -> Void)?
    let onClose: () -> Void
    let slide: (Int) -> Slide
    let footer: (Int) -> Footer

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.designKitMotion) private var designKitMotion
    @State private var index = 0
    @State private var clock = StoryClock()
    /// A finger is down. The system resets it when the touch ends, and when it takes the touch away.
    @GestureState private var isTouched = false
    /// The finger has stayed down long enough to be a hold.
    @State private var isHeld = false
    @State private var touchStart: Date?
    @State private var isClosing = false
    @State private var dragOffset: CGFloat = 0
    @State private var width: CGFloat = 0
    @State private var safeArea = EdgeInsets()
    @State private var chromeHeight = StoryPlayerMetrics.chromeRoom
    @State private var footerHeight = StoryPlayerMetrics.footerRoom
    @Environment(\.layoutDirection) private var layoutDirection

    /// - Parameters:
    ///   - count: how many slides.
    ///   - duration: each slide's time on screen, in seconds.
    ///   - title: a line over every slide, between the bar and the slide: what the stories are
    ///     about ("2026 in review", 9.30.0).
    ///   - closeTitle: the close button's VoiceOver label (key `common.close`).
    ///   - onFinish: after the last slide's time; `nil`: it stays on the last slide.
    ///   - onClose: the close button, a swipe down, VoiceOver's escape.
    ///   - slide: the slide at an index, filling the screen.
    ///   - footer: under the slide, over its background: a share button, a "Next" for the last
    ///     slide.
    public init(
        count: Int,
        duration: Double = StoryPlayerMetrics.duration,
        title: String? = nil,
        closeTitle: String = String(localized: "common.close", defaultValue: "Close"),
        onFinish: (() -> Void)? = nil,
        onClose: @escaping () -> Void,
        @ViewBuilder slide: @escaping (Int) -> Slide,
        @ViewBuilder footer: @escaping (Int) -> Footer
    ) {
        self.count = max(1, count)
        self.duration = max(1, duration)
        self.title = title
        self.closeTitle = closeTitle
        self.onFinish = onFinish
        self.onClose = onClose
        self.slide = slide
        self.footer = footer
    }

    private var allowsMotion: Bool { !reduceMotion && designKitMotion }
    /// Slides move on by themselves unless a finger is on them or VoiceOver reads them.
    private var runs: Bool { !isTouched && !voiceOver }

    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ZStack {
                slide(index)
                    .environment(\.storyClock, clock)
                    .environment(\.storyInsets, insets)
                    .id(index)
                    .transition(allowsMotion ? .asymmetric(insertion: .opacity.combined(with: .scale(scale: 1.04)),
                                                           removal: .opacity)
                                             : .opacity)
                    .ignoresSafeArea()
            }
            // A mask over the whole screen: a clip kept the slide out of the safe areas.
            .mask {
                RoundedRectangle(cornerRadius: dragOffset > 0 ? AppRadius.xl : 0, style: .continuous)
                    .ignoresSafeArea()
            }
            .overlay(alignment: .top) {
                chrome.onGeometryChange(for: CGFloat.self) { $0.size.height } action: { chromeHeight = $0 }
            }
            .overlay(alignment: .bottom) {
                footer(index)
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.bottom, AppSpacing.lg)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { footerHeight = $0 }
                    .opacity(isHeld ? 0 : 1)
            }
            .contentShape(Rectangle())
            .scaleEffect(1 - min(dragOffset, 300) / 1500)
            .offset(y: dragOffset)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
            .onGeometryChange(for: EdgeInsets.self) { $0.safeAreaInsets } action: { safeArea = $0 }
            .gesture(touch)
        }
        .onChange(of: runs, initial: true) { _, runs in
            if runs { clock.resume(at: Date()) } else { clock.pause(at: Date()) }
        }
        .onChange(of: isTouched) { _, isTouched in
            guard !isTouched else { return }
            isHeld = false
            // The system took the touch away: there was no `onEnded` to clear its start.
            Task { touchStart = nil }
            if dragOffset > 0, !isClosing {
                withAnimation(AppAnimation.gentleSpring) { dragOffset = 0 }
            }
        }
        .task(id: isTouched) {
            guard isTouched else { return }
            try? await Task.sleep(for: .seconds(StoryPlayerMetrics.holdDuration))
            if !Task.isCancelled { isHeld = true }
        }
        .environment(\.colorScheme, .dark)
        .animation(allowsMotion ? AppAnimation.gentleSpring : .easeInOut(duration: AppAnimation.standard), value: index)
        .animation(AppAnimation.fastAnimation, value: isHeld)
        .task(id: TimerKey(index: index, runs: runs)) { await runTimer() }
        .hapticCue(.tap, trigger: index)
        .accessibilityElement(children: .contain)
        .accessibilityAction(.escape) { onClose() }
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: step(by: 1)
            case .decrement: step(by: -1)
            @unknown default: break
            }
        }
    }

    // MARK: - Chrome

    private var chrome: some View {
        VStack(spacing: AppSpacing.md) {
            HStack(spacing: StoryPlayerMetrics.segmentGap) {
                ForEach(0..<count, id: \.self) { segment in
                    StorySegment(fraction: { date in fraction(of: segment, at: date) }, runs: clock.isRunning && segment == index)
                }
            }
            .accessibilityHidden(true)
            ZStack {
                if let title {
                    Text(title)
                        .font(AppTypography.h4.weight(.bold))
                        .foregroundStyle(AppColors.Text.primaryOnDark)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, AppIconSize.Tile.lg)
                        .accessibilityAddTraits(.isHeader)
                }
                HStack {
                    Spacer()
                    Button(action: onClose) {
                        Icon(source: .sfSymbol("xmark"), style: .glyph(AppIconSize.lg, tint: .monochrome(.white)))
                            .frame(width: AppIconSize.Tile.lg, height: AppIconSize.Tile.lg)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(closeTitle))
                    .opacity(isHeld ? 0 : 1)
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.top, AppSpacing.sm)
    }

    /// What the bar, the title and the footer cover of the slide, from the screen's edges.
    private var insets: EdgeInsets {
        EdgeInsets(top: safeArea.top + chromeHeight, leading: safeArea.leading,
                   bottom: safeArea.bottom + footerHeight, trailing: safeArea.trailing)
    }

    /// How full a segment is: the slides before the shown one full, those after it empty.
    private func fraction(of segment: Int, at date: Date) -> Double {
        if segment < index { return 1 }
        if segment > index { return 0 }
        return min(1, clock.elapsed(at: date) / duration)
    }

    // MARK: - Touch

    /// One gesture for all a finger does (9.30.0): the slide's time stands while it is down
    /// (`isTouched`), and what it did is read when it lifts (`StoryTouch`). A long press beside a
    /// drag, as it was, could miss its end.
    private var touch: some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($isTouched) { _, isTouched, _ in isTouched = true }
            .onChanged { value in
                if touchStart == nil { touchStart = value.time }
                let (x, y) = (value.translation.width, value.translation.height)
                if dragOffset > 0 || (y > StoryPlayerMetrics.dragSlop && y > abs(x)) { dragOffset = max(0, y) }
            }
            .onEnded { value in
                let outcome = StoryTouch.outcome(
                    seconds: value.time.timeIntervalSince(touchStart ?? value.time),
                    startX: value.startLocation.x, translation: value.translation,
                    width: width, isRightToLeft: layoutDirection == .rightToLeft
                )
                touchStart = nil
                switch outcome {
                case .step(let offset): step(by: offset)
                case .close:
                    isClosing = true
                    onClose()
                case .resume: break
                }
            }
    }

    /// Steps to the next or previous slide; past the last one it finishes.
    private func step(by offset: Int) {
        let next = index + offset
        if next >= count {
            if let onFinish { onFinish() } else { clock = StoryClock(ranBefore: duration, runningSince: clock.runningSince) }
            return
        }
        clock = StoryClock(runningSince: voiceOver ? nil : Date())
        index = max(0, next)
    }

    /// Sleeps for what is left of the slide's time, then moves on.
    private func runTimer() async {
        guard runs else { return }
        try? await Task.sleep(for: .seconds(max(0, duration - clock.elapsed(at: Date()))))
        guard !Task.isCancelled else { return }
        step(by: 1)
    }

    private struct TimerKey: Hashable {
        let index: Int
        let runs: Bool
    }
}

public extension StoryPlayer where Footer == EmptyView {
    /// Stories with nothing under the slides.
    init(
        count: Int,
        duration: Double = StoryPlayerMetrics.duration,
        title: String? = nil,
        closeTitle: String = String(localized: "common.close", defaultValue: "Close"),
        onFinish: (() -> Void)? = nil,
        onClose: @escaping () -> Void,
        @ViewBuilder slide: @escaping (Int) -> Slide
    ) {
        self.init(count: count, duration: duration, title: title, closeTitle: closeTitle, onFinish: onFinish,
                  onClose: onClose, slide: slide, footer: { _ in EmptyView() })
    }
}

/// One segment of the bar across the top: a white track, filled as the slide's time runs.
private struct StorySegment: View {
    let fraction: (Date) -> Double
    let runs: Bool

    var body: some View {
        TimelineView(.animation(paused: !runs)) { context in
            GeometryReader { proxy in
                Capsule()
                    .fill(Color.white.opacity(0.3))
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(Color.white)
                            .frame(width: proxy.size.width * fraction(context.date))
                    }
            }
        }
        .frame(height: StoryPlayerMetrics.segmentHeight)
    }
}

// MARK: - Slides

/// A story slide: its tint's aurora behind, a line over the title, the title, the hero (a
/// number, a ranking, a medal) and a line under it, rising in one after another.
///
/// ```swift
/// StorySlide(eyebrow: "June", title: "Kilometres walked", message: "Your longest month yet.",
///            tint: .green) {
///     StoryNumber(value: 182, unit: "km")
/// }
/// ```
public struct StorySlide<Hero: View>: View {
    let eyebrow: String?
    let title: String
    let message: String?
    let tint: Color
    let hero: Hero

    /// - Parameters:
    ///   - eyebrow: a short line over the title ("2026", "June").
    ///   - title: what the slide is about.
    ///   - message: a line under the hero.
    ///   - tint: the aurora's colour.
    public init(
        eyebrow: String? = nil,
        title: String,
        message: String? = nil,
        tint: Color = AppColors.accent,
        @ViewBuilder hero: () -> Hero
    ) {
        self.eyebrow = eyebrow
        self.title = title
        self.message = message
        self.tint = tint
        self.hero = hero()
    }

    public var body: some View {
        ZStack {
            AuroraBackground(colors: AuroraBackground.palette(around: tint), intensity: 1)
                .ignoresSafeArea()
            VStack(spacing: AppSpacing.xl) {
                Spacer(minLength: StoryPlayerMetrics.chromeRoom)
                VStack(spacing: AppSpacing.sm) {
                    if let eyebrow {
                        Text(eyebrow.uppercased())
                            .font(AppTypography.caption.weight(.semibold))
                            .tracking(2)
                            .foregroundStyle(AppColors.Text.secondaryOnDark)
                            .cascadeIn(index: 0)
                    }
                    Text(title)
                        .font(AppTypography.h1)
                        .foregroundStyle(AppColors.Text.primaryOnDark)
                        .multilineTextAlignment(.center)
                        .cascadeIn(index: 1)
                }
                hero
                    .cascadeIn(index: 2)
                if let message {
                    Text(message)
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.Text.secondaryOnDark)
                        .multilineTextAlignment(.center)
                        .cascadeIn(index: 3)
                }
                Spacer(minLength: StoryPlayerMetrics.footerRoom)
            }
            .padding(.horizontal, AppSpacing.xxl)
        }
        .environment(\.colorScheme, .dark)
        .accessibilityElement(children: .combine)
    }
}

public extension StorySlide where Hero == EmptyView {
    /// A slide of words only: the opening or the closing one.
    init(eyebrow: String? = nil, title: String, message: String? = nil, tint: Color = AppColors.accent) {
        self.init(eyebrow: eyebrow, title: title, message: message, tint: tint) { EmptyView() }
    }
}

/// A story's big number: it counts up from zero as the slide appears, its unit after it.
public struct StoryNumber: View {
    let value: Double
    let unit: String?
    let fractionDigits: Int

    /// - Parameters:
    ///   - unit: after the number, smaller ("km", "trophies").
    ///   - fractionDigits: digits after the point.
    public init(value: Double, unit: String? = nil, fractionDigits: Int = 0) {
        self.value = value
        self.unit = unit
        self.fractionDigits = fractionDigits
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: AppSpacing.sm) {
            StoryTimeline(end: StoryPlayerMetrics.countDelay + StoryPlayerMetrics.countDuration) { time in
                Text(Self.count(to: value, at: time).formatted(.number.precision(.fractionLength(fractionDigits))))
                    .font(AppTypography.numbers(AppTypography.display))
                    .fontWeight(.bold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
            }
            if let unit {
                Text(unit)
                    .font(AppTypography.h3)
                    .foregroundStyle(AppColors.Text.secondaryOnDark)
            }
        }
        .foregroundStyle(AppColors.Text.primaryOnDark)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text([value.formatted(.number.precision(.fractionLength(fractionDigits))), unit]
            .compactMap { $0 }.joined(separator: " ")))
    }

    /// The number on its way up from zero, `time` seconds into the slide.
    static func count(to value: Double, at time: TimeInterval) -> Double {
        value * StoryEase.out(time, start: StoryPlayerMetrics.countDelay, duration: StoryPlayerMetrics.countDuration)
    }
}

/// A story's top three (or more): place, title and value, one row after another.
public struct StoryRanking: View {
    /// One place of the ranking.
    public struct Item: Identifiable, Hashable {
        public let id: String
        public let title: String
        public let value: String

        public init(_ title: String, value: String) {
            self.id = title
            self.title = title
            self.value = value
        }
    }

    let items: [Item]

    public init(_ items: [Item]) {
        self.items = items
    }

    public var body: some View {
        VStack(spacing: AppSpacing.md) {
            ForEach(Array(items.enumerated()), id: \.element.id) { place, item in
                HStack(spacing: AppSpacing.md) {
                    Text("\(place + 1)")
                        .font(AppTypography.numbers(AppTypography.h2))
                        .foregroundStyle(AppColors.Text.secondaryOnDark)
                        .frame(minWidth: 32)
                    Text(item.title)
                        .font(AppTypography.bodyEmphasis)
                        .lineLimit(2)
                    Spacer(minLength: AppSpacing.sm)
                    Text(item.value)
                        .font(AppTypography.numbers(AppTypography.bodyEmphasis))
                }
                .foregroundStyle(AppColors.Text.primaryOnDark)
                .padding(AppSpacing.md)
                .background(Color.white.opacity(place == 0 ? 0.18 : 0.1),
                            in: RoundedRectangle(cornerRadius: AppRadius.card, style: .continuous))
                .cascadeIn(index: 3 + place)
            }
        }
    }
}

public enum StoryPlayerMetrics {
    /// A slide's default time on screen.
    public static let duration: Double = 5
    static let segmentHeight: CGFloat = 3
    static let segmentGap: CGFloat = 4
    static let holdDuration: Double = 0.25
    /// The share of the width, from the leading edge, that goes back.
    static let backShare: CGFloat = 1.0 / 3
    /// A finger that moved less than this stayed in place: a tap.
    static let tapSlop: CGFloat = 10
    /// How far down a finger goes before the stories follow it.
    static let dragSlop: CGFloat = 20
    /// How far a swipe down closes.
    static let closeDistance: CGFloat = 120
    /// Room left for the bar and the close button over a slide's content, and for a footer under it.
    static let chromeRoom: CGFloat = 88
    static let footerRoom: CGFloat = 96
    static let countDuration: Double = 1.2
    static let countDelay: Double = 0.25
}

// MARK: - Skeleton

/// Placeholder of a `StoryPlayer` while the recap is computed: the segments, a title and a big
/// number in grey on black.
public struct StoryPlayerSkeleton: View {
    let count: Int

    public init(count: Int = 5) {
        self.count = max(1, count)
    }

    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: AppSpacing.xl) {
                HStack(spacing: StoryPlayerMetrics.segmentGap) {
                    ForEach(0..<count, id: \.self) { _ in
                        Capsule().fill(Color.white.opacity(0.2)).frame(height: StoryPlayerMetrics.segmentHeight)
                    }
                }
                .padding(.horizontal, AppSpacing.md)
                Spacer()
                Skeleton(height: 34, width: 220)
                Skeleton(height: 72, width: 180)
                Skeleton(height: 18, width: 240)
                Spacer()
            }
            .padding(.top, AppSpacing.sm)
            .shimmer()
        }
        .environment(\.colorScheme, .dark)
        .skeletonLoadingLabel()
    }
}
