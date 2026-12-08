//
//  StatsStrip.swift
//  DesignKit
//
//  A card of counters side by side: a number in the h4 style and its caption under it,
//  centred, equal widths ("42 days · 17 trips · 384 km · 9 catches"). Ported from Dalada's
//  ProfileStatsCard; loading and caching the numbers stay in the app.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A card of counters.
///
/// ```swift
/// StatsStrip(items: [
///     .init(value: "42", title: "days outdoors"),
///     .init(value: "17", title: "trips"),
///     .init(value: "384", title: "km"),
/// ])
/// ```
///
/// Two to five items read well on an iPhone. The numbers keep one size (8.24.0): side by side
/// when every number fits its column, in two columns when one does not (the last one alone,
/// centred, under an odd count), and in two columns at accessibility text sizes. Captions wrap to
/// two lines. A card: pads itself and draws its own surface. For one figure with a trend,
/// `StatTile`.
///
/// A counter that needs explaining (how it is counted, where it comes from) takes `info:`
/// (8.19.0): an `InfoTip` after its caption, on the caption's first line.
///
/// ```swift
/// .init(value: "1.8%", title: "of players",
///       info: "The percentage of the game's players who have earned the trophy.",
///       infoTitle: "Share of players")
/// ```
///
/// What the counters sum up can stand over them in the same card (8.24.0): a progress bar, a
/// line of totals.
///
/// ```swift
/// StatsStrip(items: counters) {
///     LinearProgressBar(value: 0.64)
/// }
/// ```
public struct StatsStrip: View {
    /// One counter.
    public struct Item: Identifiable, Sendable {
        public let value: String
        public let title: String
        /// What the counter means, in an `InfoTip` after its caption (8.19.0): a sentence or two.
        public let info: String?
        /// The tip's heading, the counter's name (the caption is often only its unit); `nil`
        /// shows the text alone, and VoiceOver names the tip "More information".
        public let infoTitle: String?
        public var id: String { title }

        /// - Parameters:
        ///   - info: What the counter means and how it is counted, in an `InfoTip` after the
        ///     caption (8.19.0).
        ///   - infoTitle: The tip's heading, the counter's full name.
        public init(value: String, title: String, info: String? = nil, infoTitle: String? = nil) {
            self.value = value
            self.title = title
            self.info = info
            self.infoTitle = infoTitle
        }
    }

    let items: [Item]
    /// Over the counters, in the same card: what they sum up.
    let header: AnyView?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(items: [Item]) {
        self.items = items
        self.header = nil
    }

    /// A card of counters with what they sum up over them (8.24.0): a progress bar, a line of
    /// totals. The header takes the card's width, leading.
    public init<Header: View>(items: [Item], @ViewBuilder header: () -> Header) {
        self.items = items
        self.header = AnyView(header())
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            if let header {
                header
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            // A header alone (nothing counted yet) leaves no gap under it.
            if !items.isEmpty {
                StatsStripLayout(isStacked: dynamicTypeSize.isAccessibilitySize) {
                    ForEach(items) { item in
                        value(item)
                        caption(item)
                    }
                }
                // Each counter reads as one element (its number carries the caption), and a tip
                // as a button of its own after it.
                .accessibilityElement(children: .contain)
            }
        }
        .cardContentPadding()
        .cardStyle()
    }

    /// The number. The layout measures it and gives it a column only where it fits whole; it
    /// shrinks (to 60%) only where even two columns are too narrow for it.
    private func value(_ item: Item) -> some View {
        Text(verbatim: item.value)
            .font(AppTypography.h4)
            .foregroundStyle(AppColors.Text.primary)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .accessibilityHidden(item.info != nil)
            .accessibilityLabel(Text(verbatim: "\(item.value), \(item.title)"))
    }

    @ViewBuilder
    private func caption(_ item: Item) -> some View {
        let text = Text(verbatim: item.title)
            .font(AppTypography.caption)
            .foregroundStyle(AppColors.Text.secondary)
            .multilineTextAlignment(.center)
            .lineLimit(2)
        if let info = item.info {
            // The counter is read here, on the caption the tip follows, so the tip's button keeps
            // its own action under VoiceOver.
            text
                .accessibilityLabel(Text(verbatim: "\(item.value), \(item.title)"))
                .infoTip(info, title: item.infoTitle)
        } else {
            text
                .accessibilityHidden(true)
        }
    }
}

/// The counters' numbers and captions, in pairs: side by side when every number fits its column
/// at full size, otherwise (and at accessibility text sizes) in two columns, the last counter
/// alone and centred under an odd count. A number sits over its caption; the numbers of a row
/// line up, and so do its captions.
struct StatsStripLayout: Layout {
    /// Accessibility text sizes: two columns whatever the numbers.
    let isStacked: Bool
    var columnSpacing: CGFloat = AppSpacing.sm
    var rowSpacing: CGFloat = AppSpacing.md
    /// Between a number and its caption.
    var captionSpacing: CGFloat = AppSpacing.xxs

    /// How the counters are laid out.
    enum Arrangement: Equatable {
        /// All in one row.
        case row
        /// Two columns.
        case twoColumns
    }

    /// The counters in one row when each number (its width at full size) fits a column of an
    /// equal share of `width`; two columns otherwise, or when `isStacked`.
    static func arrangement(valueWidths: [CGFloat], width: CGFloat, spacing: CGFloat, isStacked: Bool) -> Arrangement {
        let count = valueWidths.count
        guard count > 2 else { return .row }
        if isStacked { return .twoColumns }
        let column = (width - spacing * CGFloat(count - 1)) / CGFloat(count)
        // Half a point for rounding: a number measured at its column's width still fits.
        return valueWidths.allSatisfy { $0 <= column + 0.5 } ? .row : .twoColumns
    }

    private struct Frames {
        var size: CGSize
        /// Each subview's top centre and the width it is offered.
        var places: [(point: CGPoint, width: CGFloat)]
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        frames(width: proposal.width, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let frames = frames(width: bounds.width, subviews: subviews)
        for (index, place) in frames.places.enumerated() where index < subviews.count {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + place.point.x, y: bounds.minY + place.point.y),
                anchor: .top,
                proposal: ProposedViewSize(width: place.width, height: nil)
            )
        }
    }

    /// The subviews come in pairs: a number, then its caption.
    private func frames(width proposedWidth: CGFloat?, subviews: Subviews) -> Frames {
        let count = subviews.count / 2
        guard count > 0 else { return Frames(size: .zero, places: []) }
        let values = (0..<count).map { subviews[$0 * 2] }
        let captions = (0..<count).map { subviews[$0 * 2 + 1] }
        let valueWidths = values.map { $0.sizeThatFits(.unspecified).width }
        // Without a width offered (an ideal size, or an endless one), a row as wide as its
        // widest counter needs.
        let offered: CGFloat? = proposedWidth.flatMap { $0.isFinite ? $0 : nil }
        let width: CGFloat
        if let offered {
            width = offered
        } else {
            let widest = (0..<count)
                .map { max(valueWidths[$0], captions[$0].sizeThatFits(.unspecified).width) }
                .max() ?? 0
            width = widest * CGFloat(count) + columnSpacing * CGFloat(count - 1)
        }
        let columns = Self.arrangement(valueWidths: valueWidths, width: width, spacing: columnSpacing, isStacked: isStacked) == .row
            ? count : 2
        let columnWidth = max(0, (width - columnSpacing * CGFloat(columns - 1)) / CGFloat(columns))
        let offer = ProposedViewSize(width: columnWidth, height: nil)

        var places = Array(repeating: (point: CGPoint.zero, width: columnWidth), count: count * 2)
        var top: CGFloat = 0
        for rowStart in stride(from: 0, to: count, by: columns) {
            let row = rowStart..<min(rowStart + columns, count)
            let valueHeight = row.map { values[$0].sizeThatFits(offer).height }.max() ?? 0
            let captionHeight = row.map { captions[$0].sizeThatFits(offer).height }.max() ?? 0
            for index in row {
                // A counter alone in its row (the last of an odd count) stands in the middle.
                let x = row.count == 1 && columns > 1
                    ? width / 2
                    : CGFloat(index - rowStart) * (columnWidth + columnSpacing) + columnWidth / 2
                places[index * 2] = (CGPoint(x: x, y: top), columnWidth)
                places[index * 2 + 1] = (CGPoint(x: x, y: top + valueHeight + captionSpacing), columnWidth)
            }
            top += valueHeight + captionSpacing + captionHeight
            if row.upperBound < count { top += rowSpacing }
        }
        return Frames(size: CGSize(width: width, height: top), places: places)
    }
}

// MARK: - Skeleton

/// Placeholder of a `StatsStrip`: the same glass card with `count` columns of a number line
/// and a caption line.
public struct StatsStripSkeleton: View {
    let count: Int

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(count: Int = 4) {
        self.count = max(1, count)
    }

    public var body: some View {
        StatsStripLayout(isStacked: dynamicTypeSize.isAccessibilitySize) {
            ForEach(0..<count, id: \.self) { _ in
                SkeletonText(AppTypography.h4, width: 40)
                SkeletonText(AppTypography.caption, width: 56)
            }
        }
        .shimmer()
        .cardContentPadding()
        .cardStyle()
        .skeletonLoadingLabel()
    }
}
