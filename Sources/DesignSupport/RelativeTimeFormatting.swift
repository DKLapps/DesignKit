//
//  RelativeTimeFormatting.swift
//  DesignKit
//
//  When something happened, the way a person says it (8.9.0, benchmark round 4: Astryx's
//  Timestamp and Timer): "Just now", "5 min ago", "3 hr ago", "Yesterday, 14:20", then the day.
//  And how long something has run: "42 sec", "5 min", "1 hr, 2 min", or a clock "1:02:34".
//  `RelativeTime` shows them and keeps them current; these are the texts. Their formatters are
//  made once per locale, calendar and style and kept (8.23.0): a list of rows asks for a time
//  each, and a new formatter (and a calendar) for every one cost more than the text.
//

import Foundation

public extension Formatting {
    /// How the units of a relative time or a duration are written.
    enum TimeUnitsStyle: Sendable {
        /// "5 min. ago", "1 hr, 2 min": for the screen.
        case abbreviated
        /// "5 minutes ago", "1 hour, 2 minutes": for VoiceOver.
        case full
    }

    /// When `date` was (or will be), seen from `now`:
    ///
    /// | How far | Reads |
    /// |---|---|
    /// | under a minute | "Just now" (key `time.justNow`) |
    /// | under an hour | "5 min ago", "in 10 min" |
    /// | the same day | "3 hr ago", "in 2 hr" |
    /// | the day before or after | "Yesterday, 14:20", "Tomorrow, 09:00" (key `time.dayAndTime`) |
    /// | earlier or later | the day: "3 Nov", "3 Nov 2025" in another year |
    ///
    /// The day comes from the `DesignKitDateFormat.day` hook when the app sets it (`day:`), so it
    /// reads as the app's other dates do.
    static func relativeTime(
        _ date: Date,
        now: Date = .now,
        unitsStyle: TimeUnitsStyle = .abbreviated,
        calendar: Calendar = .current,
        locale: Locale = .current,
        day: (@Sendable (_ date: Date, _ includeYear: Bool) -> String)? = DesignKitDateFormat.day
    ) -> String {
        let seconds = date.timeIntervalSince(now)
        if abs(seconds) < 60 {
            return String(localized: "time.justNow", defaultValue: "Just now")
        }

        if abs(seconds) < 3600 || calendar.isDate(date, inSameDayAs: now) {
            let key = TimeFormatters.RelativeKey(locale: locale, calendar: calendar, full: unitsStyle == .full, named: false)
            return TimeFormatters.shared.relative(key) { $0.localizedString(for: date, relativeTo: now) }
        }

        let startOfToday = calendar.startOfDay(for: now)
        let startOfDay = calendar.startOfDay(for: date)
        let days = calendar.dateComponents([.day], from: startOfToday, to: startOfDay).day ?? 0
        if abs(days) == 1 {
            let key = TimeFormatters.RelativeKey(locale: locale, calendar: calendar, full: unitsStyle == .full, named: true)
            let dayWord = TimeFormatters.shared.relative(key) { $0.localizedString(from: DateComponents(day: days)) }
            let time = date.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: locale, calendar: calendar,
                                                         timeZone: calendar.timeZone))
            return String(localized: "time.dayAndTime", defaultValue: "\(dayWord), \(time)")
        }

        let includeYear = !calendar.isDate(date, equalTo: now, toGranularity: .year)
        if let day {
            return day(date, includeYear)
        }
        var style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
            .day().month(.abbreviated)
        if includeYear {
            style = style.year()
        }
        return date.formatted(style)
    }

    /// The title of a day in a conversation or a feed (8.9.0): "Today", "Yesterday", then the day
    /// ("3 Nov", with the year in another year), from the `DesignKitDateFormat.day` hook when the
    /// app sets it. A day ahead reads "Tomorrow".
    static func dayTitle(
        _ date: Date,
        now: Date = .now,
        calendar: Calendar = .current,
        locale: Locale = .current,
        day: (@Sendable (_ date: Date, _ includeYear: Bool) -> String)? = DesignKitDateFormat.day
    ) -> String {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now),
                                           to: calendar.startOfDay(for: date)).day ?? 0
        if abs(days) <= 1 {
            let key = TimeFormatters.RelativeKey(locale: locale, calendar: calendar, full: true, named: true)
            return TimeFormatters.shared.relative(key) { $0.localizedString(from: DateComponents(day: days)) }
        }
        let includeYear = !calendar.isDate(date, equalTo: now, toGranularity: .year)
        if let day {
            return day(date, includeYear)
        }
        var style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
            .day().month(.wide)
        if includeYear {
            style = style.year()
        }
        return date.formatted(style)
    }

    /// How long something has run: "42 sec" under a minute, "5 min" under an hour, "1 hr, 2 min"
    /// past it (`.abbreviated`), or "42 seconds", "1 hour, 2 minutes" (`.full`).
    static func elapsedTime(
        _ interval: TimeInterval,
        unitsStyle: TimeUnitsStyle = .abbreviated,
        locale: Locale = .current
    ) -> String {
        let seconds = max(0, interval.rounded(.down))
        let units: TimeFormatters.DurationUnits = switch seconds {
        case ..<60: .seconds
        case ..<3600: .minutes
        default: .hoursAndMinutes
        }
        let key = TimeFormatters.DurationKey(
            locale: locale,
            calendar: Calendar.current,
            full: unitsStyle == .full,
            units: units,
            // `.dropAll` leaves nothing for zero seconds; "0 sec" then.
            keepsZero: seconds < 1
        )
        return TimeFormatters.shared.duration(key) { $0.string(from: seconds) } ?? ""
    }

    /// A running clock: "0:42", "12:05", "1:02:34" (minutes and seconds, hours once there are
    /// any).
    static func clockTime(_ interval: TimeInterval) -> String {
        let total = Int(max(0, interval.rounded(.down)))
        let hours = total / 3600
        let minutes = total % 3600 / 60
        let seconds = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - Formatters

/// The formatters of `Formatting.relativeTime`, `.dayTitle` and `.elapsedTime`, made once per
/// configuration and kept (8.23.0), behind one lock: times are formatted on any thread. A
/// formatter is set up when it is made and never changed afterwards; it formats under the lock.
nonisolated final class TimeFormatters: @unchecked Sendable {
    static let shared = TimeFormatters()

    /// What a relative formatter is made from.
    struct RelativeKey: Hashable {
        let locale: Locale
        let calendar: Calendar
        /// Units in full ("5 minutes ago") rather than short ("5 min. ago").
        let full: Bool
        /// Named days ("Yesterday") rather than numbers ("1 day ago").
        let named: Bool
    }

    /// The units an elapsed time is written in.
    enum DurationUnits: Hashable {
        case seconds, minutes, hoursAndMinutes
    }

    /// What a duration formatter is made from.
    struct DurationKey: Hashable {
        let locale: Locale
        /// The calendar it counts in, before the locale is set on it.
        let calendar: Calendar
        let full: Bool
        let units: DurationUnits
        /// Writes zero ("0 sec") instead of dropping it.
        let keepsZero: Bool
    }

    /// Different configurations kept at once before the cache starts over: a few locales and
    /// calendars in a run, two unit styles, named or not, three sets of units.
    private static let capacity = 64

    private let lock = NSLock()
    private var relatives: [RelativeKey: RelativeDateTimeFormatter] = [:]
    private var durations: [DurationKey: DateComponentsFormatter] = [:]

    /// `format` with the relative formatter of `key`.
    func relative<T>(_ key: RelativeKey, _ format: (RelativeDateTimeFormatter) -> T) -> T {
        lock.withLock {
            if let formatter = relatives[key] { return format(formatter) }
            if relatives.count >= Self.capacity { relatives.removeAll() }
            let formatter = RelativeDateTimeFormatter()
            formatter.locale = key.locale
            formatter.calendar = key.calendar
            formatter.unitsStyle = key.full ? .full : .short
            formatter.dateTimeStyle = key.named ? .named : .numeric
            formatter.formattingContext = .beginningOfSentence
            relatives[key] = formatter
            return format(formatter)
        }
    }

    /// `format` with the duration formatter of `key`.
    func duration<T>(_ key: DurationKey, _ format: (DateComponentsFormatter) -> T) -> T {
        lock.withLock {
            if let formatter = durations[key] { return format(formatter) }
            if durations.count >= Self.capacity { durations.removeAll() }
            let formatter = DateComponentsFormatter()
            var calendar = key.calendar
            calendar.locale = key.locale
            formatter.calendar = calendar
            formatter.unitsStyle = key.full ? .full : .short
            formatter.zeroFormattingBehavior = key.keepsZero ? .default : .dropAll
            switch key.units {
            case .seconds: formatter.allowedUnits = [.second]
            case .minutes: formatter.allowedUnits = [.minute]
            case .hoursAndMinutes: formatter.allowedUnits = [.hour, .minute]
            }
            durations[key] = formatter
            return format(formatter)
        }
    }
}
