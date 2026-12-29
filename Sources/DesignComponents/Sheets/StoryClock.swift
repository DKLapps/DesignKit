//
//  StoryClock.swift
//  DesignKit
//
//  A story slide's own time (9.30.0): it runs while the slide does and stands while a finger holds
//  it. The bar over the slides, the time to the next one and everything that moves on a slide read
//  this one clock, so a hold stops all of it and lifting the finger goes on from the same place.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// How long a story's slide has been running, without its pauses.
///
/// `StoryPlayer` hands it to its slides as `\.storyClock`: a slide's own motion that should stop
/// under a held finger is drawn from `elapsed(at:)`.
///
/// ```swift
/// @Environment(\.storyClock) private var clock
/// TimelineView(.animation(paused: clock?.isRunning == false)) { timeline in
///     Spinner(angle: .degrees(40 * (clock?.elapsed(at: timeline.date) ?? 0)))
/// }
/// ```
public struct StoryClock: Hashable, Sendable {
    /// What ran before the last pause.
    private(set) var ranBefore: TimeInterval
    /// Since when it runs; `nil` while it stands.
    private(set) var runningSince: Date?

    init(ranBefore: TimeInterval = 0, runningSince: Date? = nil) {
        self.ranBefore = ranBefore
        self.runningSince = runningSince
    }

    public var isRunning: Bool { runningSince != nil }

    /// The seconds the slide has run by `date`.
    public func elapsed(at date: Date) -> TimeInterval {
        ranBefore + (runningSince.map { max(0, date.timeIntervalSince($0)) } ?? 0)
    }

    mutating func pause(at date: Date) {
        ranBefore = elapsed(at: date)
        runningSince = nil
    }

    mutating func resume(at date: Date) {
        guard runningSince == nil else { return }
        runningSince = date
    }
}

public extension EnvironmentValues {
    /// The shown slide's clock, inside a `StoryPlayer`; `nil` elsewhere.
    @Entry var storyClock: StoryClock? = nil
}

extension EnvironmentValues {
    /// What the player's bar and footer cover of a slide, from the screen's edges.
    @Entry var storyInsets = EdgeInsets(
        top: StoryPlayerMetrics.chromeRoom, leading: 0, bottom: StoryPlayerMetrics.footerRoom, trailing: 0
    )
}

/// What a lifted finger meant.
enum StoryTouch: Equatable {
    case step(Int)
    case close
    /// It held the slide, or slid off somewhere: the slide goes on from where it stood.
    case resume

    /// A quick touch that stayed in place steps: back on the leading third, else forward. A touch
    /// longer than `StoryPlayerMetrics.holdDuration` was a hold and never steps.
    static func outcome(
        seconds: TimeInterval, startX: CGFloat, translation: CGSize, width: CGFloat, isRightToLeft: Bool
    ) -> StoryTouch {
        let (x, y) = (abs(translation.width), abs(translation.height))
        if translation.height > StoryPlayerMetrics.closeDistance, y > x { return .close }
        guard seconds < StoryPlayerMetrics.holdDuration, width > 0,
              max(x, y) < StoryPlayerMetrics.tapSlop else { return .resume }
        let fromLeading = isRightToLeft ? width - startX : startX
        return .step(fromLeading < width * StoryPlayerMetrics.backShare ? -1 : 1)
    }
}

/// The dates a slide's entrance is drawn at: 60 a second until `end` seconds of the clock, then no
/// more; one while the clock stands.
struct StorySchedule: TimelineSchedule {
    let clock: StoryClock
    let end: TimeInterval

    func entries(from startDate: Date, mode: TimelineScheduleMode) -> [Date] {
        let left = end - clock.elapsed(at: startDate)
        guard clock.isRunning, left > 0 else { return [startDate] }
        let last = startDate.addingTimeInterval(left)
        return stride(from: 0, to: left, by: 1.0 / 60).map { startDate.addingTimeInterval($0) } + [last]
    }
}

/// Draws `content` from the slide's elapsed seconds up to `end`, then leaves it at rest: on the
/// player's clock, or, outside a player, on its own from when it appears. With motion off, and while
/// VoiceOver reads the slide (its clock stands then), it is drawn once, as at the end.
struct StoryTimeline<Content: View>: View {
    let end: TimeInterval
    let content: (TimeInterval) -> Content

    @Environment(\.storyClock) private var playerClock
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.designKitMotion) private var designKitMotion
    @State private var ownClock = StoryClock(runningSince: Date())

    init(end: TimeInterval, @ViewBuilder content: @escaping (TimeInterval) -> Content) {
        self.end = end
        self.content = content
    }

    var body: some View {
        if reduceMotion || voiceOver || !designKitMotion {
            content(end)
        } else {
            let clock = playerClock ?? ownClock
            TimelineView(StorySchedule(clock: clock, end: end)) { timeline in
                content(min(end, clock.elapsed(at: timeline.date)))
            }
        }
    }
}

enum StoryEase {
    /// 0 to 1 over `duration` from `start`, slowing down.
    static func out(_ time: TimeInterval, start: TimeInterval, duration: TimeInterval) -> Double {
        let share = min(1, max(0, (time - start) / duration))
        return 1 - pow(1 - share, 3)
    }
}
