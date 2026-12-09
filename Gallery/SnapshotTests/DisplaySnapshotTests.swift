//
//  DisplaySnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  Badges, stat tiles, avatars, rating, relative times, timeline, calendar, expandable text, flow
//  layout.
//

import SwiftUI
import Testing
import DesignTokens
import DesignSupport
import DesignComponents

extension ComponentSnapshots {
    @MainActor
    @Suite("Display")
    struct Display {
        @Test func badges() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    HStack(spacing: AppSpacing.sm) {
                        Badge("New")
                        Badge("Ban", systemImage: "nosign", color: AppColors.Status.negative)
                        Badge("Filled", color: AppColors.Status.positive, style: .filled)
                    }
                    HStack(spacing: AppSpacing.md) {
                        TrendBadge(direction: .up, changePercent: 12.5)
                        TrendBadge(direction: .down, changePercent: -3.2, style: .inline)
                        TrendBadge(direction: .flat, changePercent: 0, style: .changeIndicator)
                        // Every status: an unknown symbol draws nothing (archived did until 5.2.0).
                        StatusIndicatorBadge(status: .active)
                        StatusIndicatorBadge(status: .paused)
                        StatusIndicatorBadge(status: .archived)
                        StatusIndicatorBadge(status: .pending)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading),
                appearances: [.light, .dark, .largeText]
            )
        }

        @Test func statTilesAvatarsRating() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    HStack(spacing: AppSpacing.md) {
                        StatTile(title: "Distance", value: "12.4 km", systemImage: "figure.hiking")
                        StatTile(title: "Catches", value: "7", valueColor: AppColors.Status.positive)
                    }
                    HStack(spacing: AppSpacing.md) {
                        Avatar(name: "Ayan Seitkali")
                        Avatar(name: "Dana", size: 56, tint: AppColors.Status.positive)
                        Avatar(name: nil)
                        AvatarGroup(names: ["Ayan", "Dana", "Marat", "Aru", "Timur", "Saule"], size: 32)
                    }
                    HStack(spacing: AppSpacing.lg) {
                        Rating(rating: 4.3)
                        Rating(rating: 2.5, size: 20)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading),
                appearances: [.light, .dark, .largeText]
            )
        }

        /// AvatarGroup with photos (5.5.0): the app's own avatar views, photos (the Gallery's
        /// DesignKitPhotoLoader holds them) and initials mixed, then "+2".
        @Test func avatarGroupPhotos() async {
            let names = ["Ayan", "Dana", "Marat", "Aru", "Timur", "Saule"]
            await assertComponentSnapshot(
                AvatarGroup(Array(names.indices), size: 40) { index in
                    if index.isMultiple(of: 2) {
                        RemotePhoto(key: "gallery-photo-\(index)", url: URL(string: "https://gallery.invalid/photo/\(index).jpg"))
                    } else {
                        Avatar(name: names[index], size: 40)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            )
        }

        /// RelativeTime (8.9.0). Only the forms that read the same whenever the test runs: a time
        /// moments ago, minutes ago, a run of minutes, and a date in another year.
        @Test func relativeTimes() async {
            let now = Date.now
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    RelativeTime(now.addingTimeInterval(-10))
                    RelativeTime(now.addingTimeInterval(-5 * 60 - 20))
                        .foregroundStyle(AppColors.Text.secondary)
                    RelativeTime(now.addingTimeInterval(-12 * 60 - 20), style: .elapsed)
                        .font(AppTypography.h4)
                    RelativeTime(Date(timeIntervalSince1970: 1_579_089_600))   // 15 January 2020, noon UTC
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.Text.tertiary)
                }
                .font(AppTypography.body)
                .frame(maxWidth: .infinity, alignment: .leading),
                appearances: [.light, .largeText]
            )
        }

        @Test func activityTimeline() async {
            await assertComponentSnapshot(
                ActivityTimeline(TimelineSample.events) { event in
                    TimelineMarker(systemImage: event.symbol, color: event.color)
                } content: { event in
                    VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                        Text(verbatim: event.title)
                            .font(AppTypography.bodyEmphasis)
                        Text(verbatim: event.detail)
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.Text.secondary)
                    }
                },
                appearances: [.light, .dark, .largeText]
            )
        }

        /// Fixed day (Wednesday 17 June 2026, weeks from Monday) so the strip never moves.
        @Test func monthCalendar() async {
            var calendar = Calendar(identifier: .gregorian)
            calendar.firstWeekday = 2
            calendar.locale = Locale(identifier: "en_US")
            let today = calendar.date(from: DateComponents(year: 2026, month: 6, day: 17))!
            let range = CalendarRange(today: today, calendar: calendar)
            let byDay = range.itemsByDay(CalendarSample.items) { item, _ in
                [calendar.date(from: DateComponents(year: 2026, month: 6, day: item.day))!]
            }

            await assertComponentSnapshot(
                MonthCalendar(range: range, itemsByDay: byDay, itemName: { $0.name }) { item in
                    Image(systemName: item.symbol)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(AppColors.Text.primaryOnDark)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(item.color)
                } accessory: { period in
                    Badge(period.kind == .week ? "Week" : "Month")
                }
            )
        }

        /// Knockouts on a grey `.fill` card (8.20.0): the rings between avatars and round the
        /// calendar's markers take the card's grey, not the page's white.
        @Test func knockoutsOnGreyCard() async {
            await assertComponentSnapshot(
                AvatarGroup(names: ["Ayan", "Dana", "Marat", "Aru", "Timur", "Saule"], maxVisible: 4, size: 40)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardContentPadding()
                    .cardStyle()
                    .surfaceStyle(.fill),
                named: "avatarGroup"
            )

            var calendar = Calendar(identifier: .gregorian)
            calendar.firstWeekday = 2
            calendar.locale = Locale(identifier: "en_US")
            let today = calendar.date(from: DateComponents(year: 2026, month: 6, day: 17))!
            let range = CalendarRange(today: today, calendar: calendar)
            let byDay = range.itemsByDay(CalendarSample.items) { item, _ in
                [calendar.date(from: DateComponents(year: 2026, month: 6, day: item.day))!]
            }
            await assertComponentSnapshot(
                MonthCalendar(range: range, itemsByDay: byDay, itemName: { $0.name }) { item in
                    Image(systemName: item.symbol)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(AppColors.Text.primaryOnDark)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(item.color)
                } accessory: { period in
                    Badge(period.kind == .week ? "Week" : "Month")
                }
                .cardContentPadding()
                .cardStyle()
                .surfaceStyle(.fill),
                named: "monthCalendar"
            )
        }

        @Test func textAndFlow() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    ExpandableText(
                        "Great spot for pike in the early morning. The road is rough after rain, a 4x4 is better. Camping is allowed on the north shore; bring your own firewood.",
                        lineLimit: 2
                    )
                    FlowLayout {
                        ForEach(["Lake", "Free camping", "Fire allowed", "No motorboats", "Pike", "Road: 4x4", "Toilets"], id: \.self) { tag in
                            Badge(tag)
                        }
                    }
                    HStack(spacing: AppSpacing.lg) {
                        HeroSymbol(systemImage: "bell.badge", size: 72)
                        HeroSymbol(systemImage: "location", size: 72, tint: AppColors.Status.positive)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading),
                appearances: [.light, .dark, .largeText]
            )
        }

        /// 8.27.0: a status dot on the avatar's edge, ringed in the surface's colour, at the
        /// sizes the apps use; an app's own round picture takes it through `.avatarStatus`.
        @Test func avatarStatus() async {
            await assertComponentSnapshot(
                HStack(spacing: AppSpacing.lg) {
                    Avatar(name: "Ayan Seitkali", size: AppIconSize.xl, status: .online)
                    Avatar(name: "Dana", status: .away)
                    Avatar(name: "Marat", size: AppIconSize.Tile.xl, status: .busy)
                    Avatar(name: "Aru", size: AppIconSize.Tile.xxxl, status: .offline)
                    Circle()
                        .fill(AppColors.Status.positive)
                        .frame(width: AppIconSize.xxl, height: AppIconSize.xxl)
                        .avatarStatus(AvatarStatus(color: AppColors.accent, label: "Playing"))
                }
                .frame(maxWidth: .infinity, alignment: .leading),
                appearances: [.light, .dark]
            )
        }

        /// 8.27.0: chips stop at their rows and the rest is "+N"; with no limit every chip shows.
        @Test func chipFlow() async {
            let tags = ["Lake", "Free camping", "Fire allowed", "No motorboats", "Pike", "Road: 4x4", "Toilets"]
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    ChipFlow(tags, id: \.self, maxRows: 1) { Badge($0) }
                    ChipFlow(tags, id: \.self, maxRows: 2) { Badge($0) }
                    ChipFlow(tags, id: \.self, maxRows: nil) { Badge($0) }
                }
                .frame(width: 280, alignment: .leading),
                appearances: [.light, .dark, .largeText]
            )
        }
    }
}

private struct TimelineSample: Identifiable {
    let id: Int
    let title: String
    let detail: String
    let symbol: String?
    let color: Color?

    static let events = [
        TimelineSample(id: 1, title: "Left Almaty", detail: "06:10", symbol: "car.fill", color: nil),
        TimelineSample(id: 2, title: "Check-in: Big Almaty Lake", detail: "08:45 · clear, 12 °C", symbol: "mappin", color: .green),
        TimelineSample(id: 3, title: "Caught a pike, 2.1 kg", detail: "10:20 · released", symbol: "fish.fill", color: .teal),
        TimelineSample(id: 4, title: "Back home", detail: "19:30", symbol: nil, color: .gray),
    ]
}

private struct CalendarSample: Identifiable {
    let id: Int
    let name: String
    let day: Int
    let symbol: String
    let color: Color

    static let items = [
        CalendarSample(id: 1, name: "Netflix", day: 18, symbol: "play.fill", color: .red),
        CalendarSample(id: 2, name: "Spotify", day: 18, symbol: "music.note", color: .green),
        CalendarSample(id: 3, name: "Rent", day: 20, symbol: "house.fill", color: .blue),
        CalendarSample(id: 4, name: "Gym", day: 18, symbol: "dumbbell.fill", color: .orange),
        CalendarSample(id: 5, name: "Cloud", day: 18, symbol: "cloud.fill", color: .cyan),
    ]
}
