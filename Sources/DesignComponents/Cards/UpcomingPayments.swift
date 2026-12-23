//
//  UpcomingPayments.swift
//  DesignKit
//
//  The payments ahead, by day (9.19.0): a strip of the next seven days with a dot under each day
//  that has a payment, then the days themselves down a dashed line, each day's payments under
//  its date with their icon, name, a caption and the amount; a paid one is ticked and grey.
//  Where the payments come from (subscriptions, loans, recurring rules) stays in the app.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// One payment ahead.
public struct UpcomingPayment: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let caption: String?
    public let iconSource: IconSource?
    public let amount: Double
    public let currency: String
    public let date: Date
    public let isPaid: Bool

    /// - Parameter caption: "Monthly", "Card •• 4417".
    public init(id: String, title: String, caption: String? = nil, iconSource: IconSource? = nil,
                amount: Double, currency: String, date: Date, isPaid: Bool = false) {
        self.id = id
        self.title = title
        self.caption = caption
        self.iconSource = iconSource
        self.amount = amount
        self.currency = currency
        self.date = date
        self.isPaid = isPaid
    }
}

/// "Mon Tue Wed … with dots / Today · Netflix 4 990 ₸ / 24 December · Rent 250 000 ₸".
///
/// ```swift
/// UpcomingPayments(payments, onSelect: { open($0) })
/// ```
public struct UpcomingPayments: View {
    let payments: [UpcomingPayment]
    let showsWeek: Bool
    let today: Date
    let calendar: Calendar
    let onSelect: ((UpcomingPayment) -> Void)?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// - Parameters:
    ///   - showsWeek: The strip of the next seven days above the list.
    ///   - today: The day the strip starts and "Today" means (the current day by default).
    ///   - onSelect: A tap on a payment; `nil` leaves the rows still.
    public init(_ payments: [UpcomingPayment], showsWeek: Bool = true, today: Date = Date(),
                calendar: Calendar = .current, onSelect: ((UpcomingPayment) -> Void)? = nil) {
        self.payments = payments
        self.showsWeek = showsWeek
        self.today = today
        self.calendar = calendar
        self.onSelect = onSelect
    }

    private var days: [UpcomingPaymentsGrouping.Day] {
        UpcomingPaymentsGrouping.days(payments, calendar: calendar)
    }

    /// Dates are written in the calendar they are grouped by, so a day never reads as its neighbour.
    private var style: Date.FormatStyle {
        var style = Date.FormatStyle.dateTime
        style.calendar = calendar
        style.timeZone = calendar.timeZone
        return style
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            if showsWeek {
                week
            }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(days.enumerated()), id: \.element.date) { index, day in
                    dayView(day, isLast: index == days.count - 1)
                }
            }
        }
        .padding(AppSpacing.lg)
        .cardStyle()
    }

    // MARK: Week

    private var week: some View {
        let start = calendar.startOfDay(for: today)
        let busy = Set(days.map(\.date))
        return HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { offset in
                let date = calendar.date(byAdding: .day, value: offset, to: start) ?? start
                let isToday = offset == 0
                VStack(spacing: AppSpacing.xs) {
                    Text(date.formatted(style.weekday(.abbreviated)))
                        .font(AppTypography.caption2)
                        .foregroundStyle(AppColors.Text.secondary)
                    Text(date.formatted(style.day()))
                        .font(AppTypography.numbers(AppTypography.bodySmall).weight(isToday ? .semibold : .regular))
                        .foregroundStyle(isToday ? AppColors.Text.onAccent : AppColors.Text.primary)
                        .frame(width: UpcomingPaymentsMetrics.dayCircle, height: UpcomingPaymentsMetrics.dayCircle)
                        .background(isToday ? DesignKitTheme.accent : .clear, in: Circle())
                    Circle()
                        .fill(busy.contains(date) ? DesignKitTheme.accent : .clear)
                        .frame(width: UpcomingPaymentsMetrics.dot, height: UpcomingPaymentsMetrics.dot)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(date.formatted(style.weekday(.wide).day().month(.wide)))
                .accessibilityValue(busy.contains(date) ? Self.hasPaymentsText : "")
            }
        }
        // Seven days share the width; larger text is in the list below, which names every day.
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    // MARK: Days

    private func dayView(_ day: UpcomingPaymentsGrouping.Day, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: AppSpacing.md) {
            // The line of days: a dot at each date, dashes down to the next.
            VStack(spacing: 0) {
                Circle()
                    .fill(day.date == calendar.startOfDay(for: today) ? DesignKitTheme.accent : AppColors.Text.tertiary)
                    .frame(width: UpcomingPaymentsMetrics.lineDot, height: UpcomingPaymentsMetrics.lineDot)
                    .padding(.top, UpcomingPaymentsMetrics.lineDotTop)
                if !isLast {
                    UpcomingPaymentsDash()
                        .stroke(AppColors.Border.opaque, style: StrokeStyle(lineWidth: 1.5, lineCap: .round,
                                                                           dash: [3, 4]))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(width: UpcomingPaymentsMetrics.lineDot)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                HStack {
                    Text(dayTitle(day.date))
                        .font(AppTypography.bodySmall.weight(.semibold))
                    Spacer(minLength: AppSpacing.sm)
                    if day.payments.count > 1, let currency = day.payments.first?.currency,
                       day.payments.allSatisfy({ $0.currency == currency }) {
                        FormattedAmountText(amount: day.payments.reduce(0) { $0 + $1.amount }, currency: currency,
                                            fontSize: AppTypography.caption, fontWeight: .regular,
                                            color: AppColors.Text.secondary)
                    }
                }
                .accessibilityAddTraits(.isHeader)
                ForEach(day.payments) { payment in
                    paymentRow(payment)
                }
            }
            .padding(.bottom, isLast ? 0 : AppSpacing.lg)
        }
        // As tall as the day's rows, so the dashes reach the next day.
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private func paymentRow(_ payment: UpcomingPayment) -> some View {
        // At the accessibility sizes the amount goes under the name: side by side both are cut.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: AppSpacing.xxs))
            : AnyLayout(HStackLayout(spacing: AppSpacing.md))
        let row = HStack(spacing: AppSpacing.md) {
            Icon(source: payment.iconSource, size: AppIconSize.Tile.sm)
            layout {
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    Text(payment.title)
                        .font(AppTypography.body)
                        .lineLimit(2)
                    if let caption = payment.caption {
                        Text(caption)
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.Text.secondary)
                            .lineLimit(2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: AppSpacing.md) {
                    if payment.isPaid {
                        Icon("checkmark.circle.fill", size: AppIconSize.sm, tint: .monochrome(AppColors.Text.positive))
                    }
                    FormattedAmountText(amount: payment.amount, currency: payment.currency,
                                        fontSize: AppTypography.bodyEmphasis,
                                        color: payment.isPaid ? AppColors.Text.secondary : AppColors.Text.primary)
                }
                // The amount is never cut: a long name wraps instead.
                .layoutPriority(1)
            }
        }
        .opacity(payment.isPaid ? UpcomingPaymentsMetrics.paidOpacity : 1)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(payment.isPaid ? Self.paidText : "")

        if let onSelect {
            Button { onSelect(payment) } label: { row }
                .buttonStyle(.plain)
        } else {
            row
        }
    }

    private func dayTitle(_ date: Date) -> String {
        let start = calendar.startOfDay(for: today)
        if date == start { return Self.todayText }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: start), date == tomorrow {
            return Self.tomorrowText
        }
        return date.formatted(style.day().month(.wide))
    }

    static var todayText: String { String(localized: "upcoming.today", defaultValue: "Today") }
    static var tomorrowText: String { String(localized: "upcoming.tomorrow", defaultValue: "Tomorrow") }
    static var paidText: String { String(localized: "upcoming.paid", defaultValue: "Paid") }
    static var hasPaymentsText: String { String(localized: "upcoming.hasPayments", defaultValue: "Payments due") }
}

public enum UpcomingPaymentsMetrics {
    static let dayCircle: CGFloat = 32
    static let dot: CGFloat = 5
    static let lineDot: CGFloat = 10
    static let lineDotTop: CGFloat = 5
    static let paidOpacity: Double = 0.6
}

/// The payments grouped by their day, the earliest day first. Pure, for tests.
enum UpcomingPaymentsGrouping {
    struct Day: Hashable {
        let date: Date
        let payments: [UpcomingPayment]
    }

    static func days(_ payments: [UpcomingPayment], calendar: Calendar) -> [Day] {
        let grouped = Dictionary(grouping: payments) { calendar.startOfDay(for: $0.date) }
        return grouped.keys.sorted().map { date in
            Day(date: date, payments: grouped[date, default: []].sorted { $0.date < $1.date })
        }
    }
}

private struct UpcomingPaymentsDash: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY + 4))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        return path
    }
}

/// Placeholder of `UpcomingPayments`: the same card, the week's seven days and two days of rows.
public struct UpcomingPaymentsSkeleton: View {
    let showsWeek: Bool

    public init(showsWeek: Bool = true) {
        self.showsWeek = showsWeek
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            if showsWeek {
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { _ in
                        VStack(spacing: AppSpacing.xs) {
                            SkeletonText(AppTypography.caption2, width: 24)
                            Skeleton.circle(UpcomingPaymentsMetrics.dayCircle)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            ForEach(0..<2, id: \.self) { _ in
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    SkeletonText(AppTypography.bodySmall, width: 90)
                    HStack(spacing: AppSpacing.md) {
                        IconSkeleton(size: AppIconSize.Tile.sm)
                        SkeletonText(AppTypography.body, width: 110)
                        Spacer()
                        SkeletonText(AppTypography.bodyEmphasis, width: 70)
                    }
                }
                .padding(.leading, UpcomingPaymentsMetrics.lineDot + AppSpacing.md)
            }
        }
        .shimmer()
        .padding(AppSpacing.lg)
        .cardStyle()
        .skeletonLoadingLabel()
    }
}
