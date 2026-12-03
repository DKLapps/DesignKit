//
//  RelativeTime.swift
//  DesignKit
//
//  A time that stays current on screen (8.9.0, benchmark round 4: Astryx's Timestamp and Timer).
//  "5 min. ago" becomes "6 min. ago" a minute later without the screen asking; a running session
//  counts up. Dalada's comments, threads, reviews and session bar, Tenra's history and backups.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// When something happened, or how long it has run, kept current.
///
/// ```swift
/// RelativeTime(comment.createdAt)                          // "Just now", "5 min. ago", "Yesterday, 14:20", "3 Nov"
/// RelativeTime(session.startedAt, style: .elapsed)         // "42 sec", "5 min", "1 hr, 2 min"
/// RelativeTime(session.startedAt, style: .clock)           // "0:42", "1:02:34"
///     .font(AppTypography.numbers(AppTypography.h3))
/// ```
///
/// Style it as text (`.font`, `.foregroundStyle`); `.clock` keeps its digits one width so the
/// count does not jitter. `.relative` redraws every 30 seconds; `.elapsed` when its text changes,
/// every second for its first minute and then every minute (8.23.0); `.clock` is counted by the
/// system (`Text(timerInterval:)`, 8.23.0), its spoken form changing as `.elapsed` does.
/// VoiceOver reads the units in full ("5 minutes ago"); a long press on iPad or Mac shows
/// the full date. The texts are `Formatting.relativeTime(_:)`, `.elapsedTime(_:)` and
/// `.clockTime(_:)`; the day of an older date follows the `DesignKitDateFormat.day` hook.
/// Strings: `time.justNow`, `time.dayAndTime`. It formats a date the caller already has, so it has
/// no skeleton: a skeleton of the row it stands in uses `SkeletonText`.
public struct RelativeTime: View {
    /// What the time says.
    public enum Style: Hashable, Sendable {
        /// When it happened: "5 min. ago", "Yesterday, 14:20", "3 Nov".
        case relative
        /// How long since: "42 sec", "5 min", "1 hr, 2 min".
        case elapsed
        /// A running clock since: "0:42", "1:02:34".
        case clock
    }

    let date: Date
    let style: Style

    /// - Parameters:
    ///   - date: When it happened (`.relative`) or started (`.elapsed`, `.clock`).
    public init(_ date: Date, style: Style = .relative) {
        self.date = date
        self.style = style
    }

    public var body: some View {
        timeline
            .help(Text(date.formatted(date: .long, time: .shortened)))
    }

    @ViewBuilder
    private var timeline: some View {
        switch style {
        case .relative:
            TimelineView(.periodic(from: .now, by: RelativeTimeMetrics.relativeRefresh)) { context in
                text(at: context.date)
                    .accessibilityLabel(Text(verbatim: spoken(at: context.date)))
            }
        case .elapsed, .clock:
            TimelineView(ElapsedTimeSchedule(start: date)) { context in
                text(at: context.date)
                    .accessibilityLabel(Text(verbatim: spoken(at: context.date)))
            }
        }
    }

    @ViewBuilder
    private func text(at now: Date) -> some View {
        switch style {
        case .relative:
            Text(verbatim: Formatting.relativeTime(date, now: now))
        case .elapsed:
            Text(verbatim: Formatting.elapsedTime(now.timeIntervalSince(date)))
        case .clock:
            // "0:42", "1:02:34", as `Formatting.clockTime(_:)` writes it, counted by the system:
            // the timeline round it redraws only the spoken form.
            Text(timerInterval: date...Date.distantFuture, countsDown: false)
                .monospacedDigit()
        }
    }

    private func spoken(at now: Date) -> String {
        switch style {
        case .relative:
            Formatting.relativeTime(date, now: now, unitsStyle: .full)
        case .elapsed, .clock:
            Formatting.elapsedTime(now.timeIntervalSince(date), unitsStyle: .full)
        }
    }
}

enum RelativeTimeMetrics {
    /// How often a relative time redraws: often enough that "5 min. ago" is never two minutes
    /// stale.
    static let relativeRefresh: TimeInterval = 30
}

/// When the text of an elapsed time changes (8.23.0): every second for its first minute ("42 sec"),
/// then every minute ("5 min", "1 hr, 2 min"), counted from `start`. Each moment falls a hair
/// after the change, so the seconds counted from `start` never round down to the one before.
struct ElapsedTimeSchedule: TimelineSchedule {
    let start: Date

    /// How far after a change its moment falls.
    static let lag: TimeInterval = 0.001

    func entries(from startDate: Date, mode: TimelineScheduleMode) -> UnfoldSequence<Date, (Date?, TimeInterval)> {
        let start = start
        let elapsed = startDate.timeIntervalSince(start)
        // Before the start: now, then each second from it. After it: the last moment, so the
        // text is current at once, then the ones after it.
        let state: (Date?, TimeInterval) = elapsed < Self.lag
            ? (startDate, 0)
            : (nil, Self.change(atOrBefore: elapsed - Self.lag))
        return sequence(state: state) { state in
            if let now = state.0 {
                state.0 = nil
                return now
            }
            let offset = state.1
            state.1 = Self.change(after: offset)
            return start.addingTimeInterval(offset + Self.lag)
        }
    }

    /// The last change at or before `elapsed` seconds (0 or more), in seconds from the start.
    static func change(atOrBefore elapsed: TimeInterval) -> TimeInterval {
        elapsed < 60 ? max(0, elapsed.rounded(.down)) : (elapsed / 60).rounded(.down) * 60
    }

    /// The change after the one at `offset` seconds from the start.
    static func change(after offset: TimeInterval) -> TimeInterval {
        offset < 59 ? offset + 1 : ((offset / 60).rounded(.down) + 1) * 60
    }
}
