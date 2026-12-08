//
//  ItemRow.swift
//  DesignKit
//
//  A list row for an item of the app's own (3.6.0, audit round 5): a symbol, the title, a
//  description, lines of short facts joined by "·", and an accessory on the trailing edge.
//  Dalada's trips, places, articles and gear and Tenra's backups and subcategories built this
//  row by hand, each a little differently; what each line says stays in the app.
//

import SwiftUI
import DesignTokens
import DesignSupport

// MARK: - Meta line

/// One fact in a `MetaLine`: text, text with a symbol, or a symbol alone.
public struct MetaItem {
    enum Kind {
        case text(Text)
        case label(Text, systemImage: String)
        case symbol(String, accessibilityLabel: Text)
    }

    let kind: Kind
    /// The item's colour; the line's by default.
    let tint: Color?

    /// A symbol alone follows the facts without a dot ("4 min 🔖").
    var isSymbol: Bool {
        if case .symbol = kind { return true }
        return false
    }

    public static func text(_ string: String, tint: Color? = nil) -> MetaItem {
        MetaItem(kind: .text(Text(verbatim: string)), tint: tint)
    }

    /// Formatted or localized text: `Text(date, format: …)`, `Text("trips.minutes \(n)")`.
    public static func text(_ text: Text, tint: Color? = nil) -> MetaItem {
        MetaItem(kind: .text(text), tint: tint)
    }

    public static func label(_ string: String, systemImage: String, tint: Color? = nil) -> MetaItem {
        MetaItem(kind: .label(Text(verbatim: string), systemImage: systemImage), tint: tint)
    }

    public static func label(_ text: Text, systemImage: String, tint: Color? = nil) -> MetaItem {
        MetaItem(kind: .label(text, systemImage: systemImage), tint: tint)
    }

    /// A symbol alone ("saved", "pinned"); VoiceOver reads `accessibilityLabel`.
    public static func symbol(_ systemImage: String, accessibilityLabel: String, tint: Color? = nil) -> MetaItem {
        MetaItem(kind: .symbol(systemImage, accessibilityLabel: Text(verbatim: accessibilityLabel)), tint: tint)
    }
}

/// Short facts on one line: "12 Oct · 14.2 km · 3 h", or labels with symbols side by side.
/// It takes the font around it (`ItemRow` sets it; elsewhere, `.font(AppTypography.caption)`)
/// and draws in `tint`, an item's own tint over it. Facts that do not fit on one line go on as
/// few lines as they fit, each whole (8.24.0): a fact moves to the next line with the ones after
/// it rather than breaking mid-word, and a line starts without a dot. Only a fact wider than the
/// line wraps. `.lineLimit(1)` on the line keeps it to one line, each fact to one line of its
/// own. At accessibility text sizes the facts go one under another, without dots (a symbol
/// alone stays after its fact).
public struct MetaLine: View {
    public enum Separator {
        /// "·" between the items: facts of one kind (a date, a distance, a duration). A symbol
        /// alone follows without one.
        case dot
        /// Space between the items: labels with symbols ("Friends", "Pending").
        case space
    }

    let items: [MetaItem]
    let separator: Separator
    let tint: Color

    @Environment(\.itemRowStyle) private var style
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.lineLimit) private var lineLimit

    /// - Parameters:
    ///   - tint: The line's colour; the secondary grey by default, the tertiary for a fainter
    ///     line (a note under the facts).
    public init(_ items: [MetaItem], separator: Separator = .dot, tint: Color = AppColors.Text.secondary) {
        self.items = items
        self.separator = separator
        self.tint = tint
    }

    private var spacing: CGFloat {
        switch separator {
        case .dot: style == .large ? AppSpacing.sm : AppSpacing.xs
        case .space: AppSpacing.sm
        }
    }

    /// Each fact with the symbols alone that follow it.
    private var groups: [[MetaItem]] {
        var groups: [[MetaItem]] = []
        for item in items {
            if item.isSymbol, !groups.isEmpty {
                groups[groups.count - 1].append(item)
            } else {
                groups.append([item])
            }
        }
        return groups
    }

    public var body: some View {
        let groups = self.groups
        return Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    ForEach(Array(groups.enumerated()), id: \.offset) { _, group in
                        groupView(group)
                    }
                }
            } else if lineLimit == 1 || groups.count < 2 {
                line(groups[...])
            } else {
                // The first of the ways to set the facts on lines whose every line fits: one
                // line, then two (the first as full as it can be), and so on.
                ViewThatFits(in: .horizontal) {
                    ForEach(Array(Self.wraps(count: groups.count).enumerated()), id: \.offset) { _, lines in
                        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                            ForEach(lines, id: \.lowerBound) { range in
                                line(groups[range])
                            }
                        }
                    }
                }
            }
        }
        .foregroundStyle(tint)
    }

    /// Facts side by side, with dots between them.
    private func line(_ groups: ArraySlice<[MetaItem]>) -> some View {
        HStack(spacing: spacing) {
            ForEach(Array(groups.enumerated()), id: \.offset) { index, group in
                if separator == .dot && index > 0 {
                    Text(verbatim: "·")
                        .accessibilityHidden(true)
                }
                groupView(group)
            }
        }
    }

    /// Every way to set `count` facts on lines, in order, each line a range of them: fewer lines
    /// first, and of as many lines, the earlier ones fuller ("A · B / C" before "A / B · C").
    /// Over six facts (32 ways), one line or one fact a line.
    static func wraps(count: Int) -> [[Range<Int>]] {
        guard count > 0 else { return [] }
        guard count <= 6 else {
            return [[0..<count], (0..<count).map { $0..<($0 + 1) }]
        }
        // The lines' lengths, the longest first line first.
        var splits: [[Int]] = []
        func split(_ remaining: Int, _ lengths: [Int]) {
            guard remaining > 0 else {
                splits.append(lengths)
                return
            }
            for length in stride(from: remaining, through: 1, by: -1) {
                split(remaining - length, lengths + [length])
            }
        }
        split(count, [])
        let ordered = splits.enumerated()
            .sorted { ($0.element.count, $0.offset) < ($1.element.count, $1.offset) }
            .map(\.element)
        return ordered.map { lengths in
            var start = 0
            return lengths.map { length in
                defer { start += length }
                return start..<(start + length)
            }
        }
    }

    private func groupView(_ group: [MetaItem]) -> some View {
        HStack(spacing: spacing) {
            ForEach(Array(group.enumerated()), id: \.offset) { _, item in
                itemView(item)
            }
        }
    }

    @ViewBuilder
    private func itemView(_ item: MetaItem) -> some View {
        switch item.kind {
        case .text(let text):
            text.foregroundStyle(item.tint ?? tint)
        case .label(let text, let systemImage):
            Label { text } icon: { Icon(systemImage, size: AppIconSize.xs) }
                .labelStyle(.titleAndIcon)
                .foregroundStyle(item.tint ?? tint)
        case .symbol(let systemImage, let accessibilityLabel):
            Icon(systemImage, size: AppIconSize.xs)
                .foregroundStyle(item.tint ?? tint)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(accessibilityLabel)
        }
    }
}

// MARK: - Row

/// The look of an `ItemRow` (and the `MetaLine`s in it).
public enum ItemRowStyle: Hashable {
    /// Title in bodyEmphasis, facts in caption.
    case standard
    /// Title in body, facts in bodySmall, a little more air.
    case large

    /// The space between the leading symbol or glyph and the text.
    var leadingSpacing: CGFloat { self == .large ? AppSpacing.sm : AppSpacing.md }

    /// Where the text of a row with a `.symbol` starts: the pale circle and the space after it
    /// (8.1.0). An `ItemRow` sets it on itself; a `Button` or `NavigationLink` around the row
    /// keeps it to its label, so put it on the link: `.rowDividerInset(ItemRowStyle.standard.symbolDividerInset)`.
    public var symbolDividerInset: CGFloat { AppIconSize.xxl + leadingSpacing }
}

/// What stands before an `ItemRow`'s title.
public enum ItemRowLeading {
    /// A symbol on a pale circle of its tint, centred on the row.
    case symbol(String, tint: Color = AppColors.accent)
    /// A symbol alone, at the top of the row (next to a description).
    case glyph(String, tint: Color = AppColors.accent)
}

/// A row for an item of the app's own (a trip, a place, an article, a backup): a symbol, the
/// title with an optional badge, a description, lines of facts (`MetaLine`) and an accessory.
///
/// A row of a glass section (8.1.0): it pads itself `AppSpacing.md` above and below, as a
/// `FormSection` or a `CardList(layout: .section)` puts its rows back to back, and the divider
/// under it starts at its text. In a stack that spaces its rows, or a `List`, pass
/// `verticalPadding: 0` (before 8.1.0 it had no padding of its own, and every app padded it in
/// a section by hand).
///
/// ```swift
/// NavigationLink(value: trip.id) {
///     ItemRow(trip.title, meta: [MetaLine([.text(date), .text(distance), .text(duration)])],
///             leading: .symbol(trip.activity.systemImage), titleLineLimit: 1) {
///         DisclosureChevron()
///     }
/// }
/// ```
///
/// - `.standard`: title in bodyEmphasis, facts in caption (Dalada's lists).
/// - `.large`: title in body, facts in bodySmall, a little more air (Tenra's settings lists).
public struct ItemRow<Accessory: View>: View {
    public typealias Style = ItemRowStyle
    public typealias Leading = ItemRowLeading

    let title: String
    let badge: String?
    let detail: String?
    let meta: [MetaLine]
    let leading: Leading?
    let style: Style
    let titleFont: Font?
    let titleLineLimit: Int?
    let verticalPadding: CGFloat
    let accessory: Accessory

    /// The glyph grows with the text, as a `.title3` symbol would.
    @ScaledMetric(relativeTo: .title3) private var glyphSize: CGFloat = AppIconSize.md
    @ScaledMetric(relativeTo: .title3) private var glyphSlot: CGFloat = AppIconSize.lg + AppSpacing.xs

    /// - Parameters:
    ///   - badge: A `Badge` right after the title ("Auto").
    ///   - detail: A description under the title, up to two lines (an article's summary).
    ///   - meta: Lines of facts under it; the first in the secondary grey, pass a tint for a
    ///     fainter one.
    ///   - titleFont: Overrides the style's title font, for a row that had another one.
    ///   - verticalPadding: Above and below the row: `AppSpacing.md` in a glass section, 0 in a
    ///     stack that spaces its rows or a `List`.
    ///   - accessory: The trailing edge: `DisclosureChevron()`, a status symbol, a button.
    public init(
        _ title: String,
        badge: String? = nil,
        detail: String? = nil,
        meta: [MetaLine] = [],
        leading: Leading? = nil,
        style: Style = .standard,
        titleFont: Font? = nil,
        titleLineLimit: Int? = nil,
        verticalPadding: CGFloat = AppSpacing.md,
        @ViewBuilder accessory: () -> Accessory
    ) {
        self.title = title
        self.badge = badge
        self.detail = detail
        self.meta = meta
        self.leading = leading
        self.style = style
        self.titleFont = titleFont
        self.titleLineLimit = titleLineLimit
        self.verticalPadding = verticalPadding
        self.accessory = accessory()
    }

    private var isTopAligned: Bool {
        if case .glyph = leading { return true }
        return false
    }

    public var body: some View {
        HStack(alignment: isTopAligned ? .top : .center, spacing: style.leadingSpacing) {
            leadingView
            VStack(alignment: .leading, spacing: style == .large ? AppSpacing.xs : AppSpacing.xxs) {
                titleLine
                if let detail {
                    Text(verbatim: detail)
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.Text.secondary)
                        .lineLimit(2)
                }
                ForEach(Array(meta.enumerated()), id: \.offset) { _, line in
                    line
                }
                .font(style == .large ? AppTypography.bodySmall : AppTypography.caption)
            }
            Spacer(minLength: 0)
            accessory
        }
        .scaledPadding(.vertical, verticalPadding)
        .environment(\.itemRowStyle, style)
        .contentShape(Rectangle())
        // 8.1.0: a section's divider under this row starts where its text does.
        .rowDividerInset(dividerInset)
    }

    /// The leading symbol or glyph and the space after it.
    private var dividerInset: CGFloat {
        switch leading {
        case .symbol: style.symbolDividerInset
        case .glyph: glyphSlot + style.leadingSpacing
        case nil: 0
        }
    }

    @ViewBuilder
    private var titleLine: some View {
        let text = Text(verbatim: title)
            .font(titleFont ?? (style == .large ? AppTypography.body : AppTypography.bodyEmphasis))
            .foregroundStyle(AppColors.Text.primary)
            .lineLimit(titleLineLimit)
        if let badge {
            HStack(spacing: AppSpacing.sm) {
                text
                Badge(badge)
            }
        } else {
            text
        }
    }

    @ViewBuilder
    private var leadingView: some View {
        switch leading {
        case .symbol(let name, let tint):
            Icon(name, size: AppIconSize.md, scalesWithText: false)
                .foregroundStyle(tint)
                .frame(width: AppIconSize.xxl, height: AppIconSize.xxl)
                .background(AppColors.pale(tint), in: Circle())
                .accessibilityHidden(true)
        case .glyph(let name, let tint):
            Icon(name, size: glyphSize, scalesWithText: false)
                .foregroundStyle(tint)
                .frame(width: glyphSlot)
                .accessibilityHidden(true)
        case nil:
            EmptyView()
        }
    }
}

public extension ItemRow where Accessory == EmptyView {
    /// A row with nothing on the trailing edge.
    init(
        _ title: String,
        badge: String? = nil,
        detail: String? = nil,
        meta: [MetaLine] = [],
        leading: Leading? = nil,
        style: Style = .standard,
        titleFont: Font? = nil,
        titleLineLimit: Int? = nil,
        verticalPadding: CGFloat = AppSpacing.md
    ) {
        self.init(title, badge: badge, detail: detail, meta: meta, leading: leading, style: style,
                  titleFont: titleFont, titleLineLimit: titleLineLimit,
                  verticalPadding: verticalPadding) { EmptyView() }
    }
}

// MARK: - Style environment

private struct ItemRowStyleKey: EnvironmentKey {
    static let defaultValue: ItemRowStyle? = nil
}

extension EnvironmentValues {
    /// The style of the `ItemRow` around a `MetaLine`, which spaces its dots by it.
    var itemRowStyle: ItemRowStyle? {
        get { self[ItemRowStyleKey.self] }
        set { self[ItemRowStyleKey.self] = newValue }
    }
}

// MARK: - Skeleton

/// Placeholder of an `ItemRow`: the pale circle (or none), a title line and `metaLines`
/// shorter lines, in the style's fonts, padded as the row is (`verticalPadding`, 8.1.0).
public struct ItemRowSkeleton: View {
    let style: ItemRowStyle
    let showsLeading: Bool
    let showsDetail: Bool
    let metaLines: Int
    let verticalPadding: CGFloat

    public init(
        style: ItemRowStyle = .standard,
        showsLeading: Bool = true,
        showsDetail: Bool = false,
        metaLines: Int = 1,
        verticalPadding: CGFloat = AppSpacing.md
    ) {
        self.style = style
        self.showsLeading = showsLeading
        self.showsDetail = showsDetail
        self.metaLines = metaLines
        self.verticalPadding = verticalPadding
    }

    public var body: some View {
        HStack(spacing: style.leadingSpacing) {
            if showsLeading {
                Skeleton.circle(AppIconSize.xxl)
            }
            VStack(alignment: .leading, spacing: style == .large ? AppSpacing.xs : AppSpacing.xxs) {
                SkeletonText(style == .large ? AppTypography.body : AppTypography.bodyEmphasis, width: 160)
                if showsDetail {
                    SkeletonText(AppTypography.bodySmall, width: 220)
                }
                ForEach(0..<max(metaLines, 0), id: \.self) { _ in
                    SkeletonText(style == .large ? AppTypography.bodySmall : AppTypography.caption, width: 120)
                }
            }
            Spacer(minLength: 0)
        }
        .scaledPadding(.vertical, verticalPadding)
        .shimmer()
        .skeletonLoadingLabel()
        .rowDividerInset(showsLeading ? style.symbolDividerInset : 0)
    }
}
