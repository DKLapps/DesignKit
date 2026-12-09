//
//  ChipFlow.swift
//  DesignKit
//
//  Chips in rows like `FlowLayout`, up to a number of rows, the rest as a last chip "+N"
//  (8.27.0): a place's tags in one line of a row, a game's platforms, the filters of a card that
//  should not take the screen.
//

import SwiftUI
import DesignTokens

/// Chips that wrap like `FlowLayout` and stop at `maxRows`; the ones that do not fit become a
/// last chip, "+N".
///
/// ```swift
/// ChipFlow(place.tags, id: \.self, maxRows: 1) { Badge($0) }
///
/// // "+N" opens the rest; the chips are the app's own
/// ChipFlow(gear.tags, id: \.self, maxRows: showsAllTags ? nil : 2,
///          onMore: { showsAllTags = true }) { tag in
///     Badge(tag.name, color: tag.color)
/// } more: { count in
///     Badge("+\(count)", color: AppColors.Text.secondary)
/// }
/// ```
///
/// `maxRows: nil` shows every chip. The chips are measured once each, out of sight, at their
/// ideal width, so `chip` runs twice for each element: keep it free of side effects. With
/// `onMore` the "+N" chip is a button, which is also how VoiceOver reaches the hidden chips.
public struct ChipFlow<Data: RandomAccessCollection, ID: Hashable, Chip: View, More: View>: View {
    let data: Data
    let id: KeyPath<Data.Element, ID>
    let maxRows: Int?
    let spacing: CGFloat
    let lineSpacing: CGFloat
    let onMore: (() -> Void)?
    let chip: (Data.Element) -> Chip
    let more: (Int) -> More

    @State private var widths: [ID: CGFloat] = [:]
    @State private var moreWidth: CGFloat = 0
    @State private var available: CGFloat = 0

    public init(
        _ data: Data,
        id: KeyPath<Data.Element, ID>,
        maxRows: Int?,
        spacing: CGFloat = AppSpacing.sm,
        lineSpacing: CGFloat = AppSpacing.sm,
        onMore: (() -> Void)? = nil,
        @ViewBuilder chip: @escaping (Data.Element) -> Chip,
        @ViewBuilder more: @escaping (Int) -> More
    ) {
        self.data = data
        self.id = id
        self.maxRows = maxRows
        self.spacing = spacing
        self.lineSpacing = lineSpacing
        self.onMore = onMore
        self.chip = chip
        self.more = more
    }

    public var body: some View {
        let items = Array(data)
        let shown = shownCount(of: items)
        FlowLayout(spacing: spacing, lineSpacing: lineSpacing) {
            ForEach(items.prefix(shown), id: id) { chip($0) }
            if shown < items.count {
                moreChip(items.count - shown)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { available = $0 }
        .background(alignment: .topLeading) {
            if maxRows != nil {
                measuring(items)
            }
        }
    }

    @ViewBuilder
    private func moreChip(_ count: Int) -> some View {
        if let onMore {
            Button(action: onMore) { more(count) }
                .buttonStyle(.plain)
        } else {
            more(count)
        }
    }

    /// Every chip and the widest "+N" at their ideal width, drawn nowhere.
    private func measuring(_ items: [Data.Element]) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(items, id: id) { item in
                chip(item)
                    .fixedSize()
                    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                        widths[item[keyPath: id]] = width
                    }
            }
            more(max(items.count, 1))
                .fixedSize()
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { moreWidth = $0 }
        }
        .hidden()
        .accessibilityHidden(true)
    }

    /// All of them until they are measured or when they fit; otherwise as many as fit in
    /// `maxRows` with "+N" after them.
    private func shownCount(of items: [Data.Element]) -> Int {
        guard let maxRows, available > 0 else { return items.count }
        let measured = items.map { widths[$0[keyPath: id]] }
        guard !measured.contains(where: { $0 == nil }) else { return items.count }
        return ChipFlowFit.shownCount(
            widths: measured.map { $0 ?? 0 },
            moreWidth: moreWidth,
            available: available,
            maxRows: maxRows,
            spacing: spacing
        )
    }
}

public extension ChipFlow where Data.Element: Identifiable, ID == Data.Element.ID {
    /// Identifiable chips: `ChipFlow(filters, maxRows: 1) { FilterChip($0) } more: { … }`.
    init(
        _ data: Data,
        maxRows: Int?,
        spacing: CGFloat = AppSpacing.sm,
        lineSpacing: CGFloat = AppSpacing.sm,
        onMore: (() -> Void)? = nil,
        @ViewBuilder chip: @escaping (Data.Element) -> Chip,
        @ViewBuilder more: @escaping (Int) -> More
    ) {
        self.init(data, id: \.id, maxRows: maxRows, spacing: spacing, lineSpacing: lineSpacing,
                  onMore: onMore, chip: chip, more: more)
    }
}

public extension ChipFlow where More == Badge {
    /// "+N" as a grey `Badge`, the look of tags drawn as badges.
    init(
        _ data: Data,
        id: KeyPath<Data.Element, ID>,
        maxRows: Int?,
        spacing: CGFloat = AppSpacing.sm,
        lineSpacing: CGFloat = AppSpacing.sm,
        onMore: (() -> Void)? = nil,
        @ViewBuilder chip: @escaping (Data.Element) -> Chip
    ) {
        self.init(data, id: id, maxRows: maxRows, spacing: spacing, lineSpacing: lineSpacing,
                  onMore: onMore, chip: chip) { count in
            Badge("+\(count)", color: AppColors.Text.secondary)
        }
    }
}

public extension ChipFlow where More == Badge, Data.Element: Identifiable, ID == Data.Element.ID {
    /// Identifiable chips with "+N" as a grey `Badge`.
    init(
        _ data: Data,
        maxRows: Int?,
        spacing: CGFloat = AppSpacing.sm,
        lineSpacing: CGFloat = AppSpacing.sm,
        onMore: (() -> Void)? = nil,
        @ViewBuilder chip: @escaping (Data.Element) -> Chip
    ) {
        self.init(data, id: \.id, maxRows: maxRows, spacing: spacing, lineSpacing: lineSpacing,
                  onMore: onMore, chip: chip)
    }
}

/// How many chips a `ChipFlow` shows: the same rows as `FlowLayout` makes of them.
enum ChipFlowFit {
    /// All of them when they fit in `maxRows` rows of `available` width; otherwise the most
    /// that fit with the "+N" chip after them, at least none.
    static func shownCount(
        widths: [CGFloat],
        moreWidth: CGFloat,
        available: CGFloat,
        maxRows: Int,
        spacing: CGFloat
    ) -> Int {
        // Half a point less than the row, so rounding never makes a row FlowLayout would wrap.
        let width = max(available - 0.5, 0)
        if rows(widths, width: width, spacing: spacing) <= maxRows { return widths.count }
        var shown = widths.count - 1
        while shown > 0 {
            if rows(Array(widths.prefix(shown)) + [moreWidth], width: width, spacing: spacing) <= maxRows {
                return shown
            }
            shown -= 1
        }
        return 0
    }

    /// The rows `FlowLayout` makes of subviews this wide: a subview wider than the row gets the
    /// row's width, a row ends when the next one does not fit.
    static func rows(_ widths: [CGFloat], width: CGFloat, spacing: CGFloat) -> Int {
        var rows = 0
        var row: CGFloat = 0
        for subview in widths.map({ min($0, width) }) {
            if rows == 0 || row + spacing + subview > width {
                rows += 1
                row = subview
            } else {
                row += spacing + subview
            }
        }
        return rows
    }
}
