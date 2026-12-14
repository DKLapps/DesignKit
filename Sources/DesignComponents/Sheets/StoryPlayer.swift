//
//  StoryPlayer.swift
//  DesignKit
//
//  A year, a month or a trip told as stories (the wow plan's second direction,
//  docs/plans/2026-12-14-wow-ui.md; like Strava's "Month in Sport", Oura's year and Live Nation):
//  full-screen slides with a segment for each across the top, each slide running a few seconds
//  then moving on. A tap on the right goes forward, on the left back; holding pauses and hides the
//  chrome; a swipe down or the close button closes it. With the slides built from `StorySlide`,
//  `StoryNumber` and `StoryRanking` every app's recap reads the same.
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
    let closeTitle: String
    let onFinish: (() -> Void)?
    let onClose: () -> Void
    let slide: (Int) -> Slide
    let footer: (Int) -> Footer

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.designKitMotion) private var designKitMotion
    @State private var index = 0
    @State private var isHeld = false
    /// When the shown slide's time started running, and how much of it ran before a pause.
    @State private var runningSince = Date()
    @State private var ranBefore: TimeInterval = 0
    @State private var dragOffset: CGFloat = 0
    @State private var width: CGFloat = 0
    @Environment(\.layoutDirection) private var layoutDirection

    /// - Parameters:
    ///   - count: how many slides.
    ///   - duration: each slide's time on screen, in seconds.
    ///   - closeTitle: the close button's VoiceOver label (key `common.close`).
    ///   - onFinish: after the last slide's time; `nil`: it stays on the last slide.
    ///   - onClose: the close button, a swipe down, VoiceOver's escape.
    ///   - slide: the slide at an index, filling the screen.
    ///   - footer: under the slide, over its background: a share button, a "Next" for the last
    ///     slide.
    public init(
        count: Int,
        duration: Double = StoryPlayerMetrics.duration,
        closeTitle: String = String(localized: "common.close", defaultValue: "Close"),
        onFinish: (() -> Void)? = nil,
        onClose: @escaping () -> Void,
        @ViewBuilder slide: @escaping (Int) -> Slide,
        @ViewBuilder footer: @escaping (Int) -> Footer
    ) {
        self.count = max(1, count)
        self.duration = max(1, duration)
        self.closeTitle = closeTitle
        self.onFinish = onFinish
        self.onClose = onClose
        self.slide = slide
        self.footer = footer
    }

    private var allowsMotion: Bool { !reduceMotion && designKitMotion }
    /// Slides move on by themselves unless held or read by VoiceOver.
    private var runs: Bool { !isHeld && !voiceOver }

    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            ZStack {
                slide(index)
                    .id(index)
                    .transition(allowsMotion ? .asymmetric(insertion: .opacity.combined(with: .scale(scale: 1.04)),
                                                           removal: .opacity)
                                             : .opacity)
                    .ignoresSafeArea()
            }
            .clipShape(RoundedRectangle(cornerRadius: dragOffset > 0 ? AppRadius.xl : 0, style: .continuous))
            .overlay(alignment: .top) { chrome.opacity(isHeld ? 0 : 1) }
            .overlay(alignment: .bottom) {
                footer(index)
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.bottom, AppSpacing.lg)
                    .opacity(isHeld ? 0 : 1)
            }
            .scaleEffect(1 - min(dragOffset, 300) / 1500)
            .offset(y: dragOffset)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
            .gesture(tapsAndHold)
            .simultaneousGesture(swipeDown)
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
                    StorySegment(fraction: { date in fraction(of: segment, at: date) }, runs: runs && segment == index)
                }
            }
            .accessibilityHidden(true)
            HStack {
                Spacer()
                Button(action: onClose) {
                    Icon(source: .sfSymbol("xmark"), style: .glyph(AppIconSize.lg, tint: .monochrome(.white)))
                        .frame(width: AppIconSize.Tile.lg, height: AppIconSize.Tile.lg)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(closeTitle))
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.top, AppSpacing.sm)
    }

    /// How full a segment is: the slides before the shown one full, those after it empty.
    private func fraction(of segment: Int, at date: Date) -> Double {
        if segment < index { return 1 }
        if segment > index { return 0 }
        let ran = ranBefore + (runs ? date.timeIntervalSince(runningSince) : 0)
        return min(1, ran / duration)
    }

    // MARK: - Gestures

    /// A tap on the leading third goes back, anywhere else forward; a press of 0.25 s holds.
    private var tapsAndHold: some Gesture {
        let press = LongPressGesture(minimumDuration: StoryPlayerMetrics.holdDuration, maximumDistance: 20)
            .onEnded { _ in hold(true) }
        let lift = DragGesture(minimumDistance: 0)
            .onEnded { value in
                if isHeld {
                    hold(false)
                } else if abs(value.translation.height) < 10, width > 0 {
                    let fromLeading = layoutDirection == .rightToLeft ? width - value.startLocation.x : value.startLocation.x
                    step(by: fromLeading < width * StoryPlayerMetrics.backShare ? -1 : 1)
                }
            }
        return press.simultaneously(with: lift)
    }

    private var swipeDown: some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { value in
                guard value.translation.height > 0, abs(value.translation.height) > abs(value.translation.width) else { return }
                dragOffset = value.translation.height
            }
            .onEnded { value in
                if value.translation.height > StoryPlayerMetrics.closeDistance {
                    onClose()
                } else {
                    withAnimation(AppAnimation.gentleSpring) { dragOffset = 0 }
                }
            }
    }

    private func hold(_ held: Bool) {
        guard held != isHeld else { return }
        if held {
            ranBefore += Date().timeIntervalSince(runningSince)
        } else {
            runningSince = Date()
        }
        isHeld = held
    }

    /// Steps to the next or previous slide; past the last one it finishes.
    private func step(by offset: Int) {
        let next = index + offset
        if next >= count {
            if let onFinish { onFinish() } else { ranBefore = duration }
            return
        }
        restartTime()
        index = max(0, next)
    }

    private func restartTime() {
        ranBefore = 0
        runningSince = Date()
    }

    /// Sleeps for what is left of the slide's time, then moves on.
    private func runTimer() async {
        guard runs else { return }
        runningSince = Date()
        let left = duration - ranBefore
        try? await Task.sleep(for: .seconds(max(0, left)))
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
        closeTitle: String = String(localized: "common.close", defaultValue: "Close"),
        onFinish: (() -> Void)? = nil,
        onClose: @escaping () -> Void,
        @ViewBuilder slide: @escaping (Int) -> Slide
    ) {
        self.init(count: count, duration: duration, closeTitle: closeTitle, onFinish: onFinish,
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

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion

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

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @State private var shown: Double?

    /// - Parameters:
    ///   - unit: after the number, smaller ("km", "trophies").
    ///   - fractionDigits: digits after the point.
    public init(value: Double, unit: String? = nil, fractionDigits: Int = 0) {
        self.value = value
        self.unit = unit
        self.fractionDigits = fractionDigits
    }

    private var allowsMotion: Bool { !reduceMotion && designKitMotion }

    public var body: some View {
        let number = shown ?? (allowsMotion ? 0 : value)
        HStack(alignment: .firstTextBaseline, spacing: AppSpacing.sm) {
            Text(number.formatted(.number.precision(.fractionLength(fractionDigits))))
                .font(AppTypography.numbers(AppTypography.display))
                .fontWeight(.bold)
                .contentTransition(.numericText(value: number))
                .lineLimit(1)
                .minimumScaleFactor(0.4)
            if let unit {
                Text(unit)
                    .font(AppTypography.h3)
                    .foregroundStyle(AppColors.Text.secondaryOnDark)
            }
        }
        .foregroundStyle(AppColors.Text.primaryOnDark)
        .onAppear {
            guard shown == nil else { return }
            if allowsMotion {
                withAnimation(.smooth(duration: StoryPlayerMetrics.countDuration).delay(StoryPlayerMetrics.countDelay)) {
                    shown = value
                }
            } else {
                shown = value
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text([value.formatted(.number.precision(.fractionLength(fractionDigits))), unit]
            .compactMap { $0 }.joined(separator: " ")))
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
