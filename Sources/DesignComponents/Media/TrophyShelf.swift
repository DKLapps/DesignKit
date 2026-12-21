//
//  TrophyShelf.swift
//  DesignKit
//
//  A collection of medals on a shelf (the wow plan's fourth direction,
//  docs/plans/2026-12-14-wow-ui.md; like Strava's trophy case, Me+ and stoic): how many are
//  earned over a bar, then a grid of metal medals in their tiers, the ones not earned yet as grey
//  silhouettes with a lock, the newest marked New. The earned ones swing in one after another as
//  the shelf appears; a tap opens one (the app shows it large, an `UnlockMedal` in a
//  `MomentOverlay`).
//
//  The medals are `UnlockMedal`s still (`isLive: false`): pictures rendered once from the 3D
//  medal and kept, so a shelf of fifty costs no more
//  than its pictures. Under Reduce Motion nothing swings.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A shelf of medals: earned ones in their metal, the rest as locked silhouettes, the newest
/// marked New, a tap to open one.
///
/// ```swift
/// TrophyShelf(trophies.map { t in
///     TrophyShelf.Item(id: t.id, title: t.name, detail: t.earnedText, systemImage: t.symbol,
///                      tier: t.grade, isEarned: t.isEarned, isNew: t.isNew)
/// }, summary: "34 of 52 earned", newLabel: "New") { item in open(item.id) }
/// ```
public struct TrophyShelf: View {
    /// What stands on the shelf.
    public enum Style: String, CaseIterable, Hashable, Sendable {
        /// Round metal medals (`UnlockMedal`).
        case medal
        /// Trophy cups on plinths (`TrophyCup`), as a games tracker's trophies.
        case cup
    }

    /// One medal on the shelf.
    public struct Item: Identifiable, Hashable {
        public let id: String
        public let title: String
        public let detail: String?
        public let systemImage: String
        public let tier: UnlockMedal.Tier
        public let isEarned: Bool
        public let isNew: Bool

        /// - Parameters:
        ///   - detail: under the title: the date it was earned, or how far along it is.
        ///   - tier: the metal once earned.
        ///   - isNew: earned since the person last looked; marked New.
        public init(
            id: String,
            title: String,
            detail: String? = nil,
            systemImage: String,
            tier: UnlockMedal.Tier,
            isEarned: Bool,
            isNew: Bool = false
        ) {
            self.id = id
            self.title = title
            self.detail = detail
            self.systemImage = systemImage
            self.tier = tier
            self.isEarned = isEarned
            self.isNew = isNew && isEarned
        }
    }

    let items: [Item]
    let columns: Int
    let style: Style
    let summary: String?
    let newLabel: String
    let lockedLabel: String
    let onOpen: ((Item) -> Void)?

    @ScaledMetric(relativeTo: .body) private var medalSize: CGFloat = TrophyShelfMetrics.medalSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion

    /// - Parameters:
    ///   - columns: medals a row.
    ///   - style: medals or cups.
    ///   - summary: over the shelf ("34 of 52 earned"), with a bar of the earned share; `nil`:
    ///     the grid alone.
    ///   - newLabel: the mark on a new medal (key `trophyShelf.new`).
    ///   - lockedLabel: VoiceOver's word for a medal not earned yet (key `trophyShelf.locked`).
    ///   - onOpen: a tap on a medal; `nil`: the medals are not buttons.
    public init(
        _ items: [Item],
        columns: Int = 3,
        style: Style = .medal,
        summary: String? = nil,
        newLabel: String = String(localized: "trophyShelf.new", defaultValue: "New"),
        lockedLabel: String = String(localized: "trophyShelf.locked", defaultValue: "Locked"),
        onOpen: ((Item) -> Void)? = nil
    ) {
        self.items = items
        self.columns = max(1, columns)
        self.style = style
        self.summary = summary
        self.newLabel = newLabel
        self.lockedLabel = lockedLabel
        self.onOpen = onOpen
    }

    private var earnedShare: Double {
        guard !items.isEmpty else { return 0 }
        return Double(items.filter(\.isEarned).count) / Double(items.count)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            if let summary {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text(summary)
                        .font(AppTypography.bodyEmphasis)
                    LinearProgressBar(value: earnedShare, animatesOnAppear: !reduceMotion && designKitMotion)
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.md, alignment: .top), count: columns),
                      spacing: AppSpacing.xl) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    cell(item, order: index)
                }
            }
        }
    }

    @ViewBuilder
    private func cell(_ item: Item, order: Int) -> some View {
        let content = TrophyShelfCell(item: item, style: style, medalSize: medalSize, newLabel: newLabel, order: order)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(item.title))
            .accessibilityValue(Text([item.isEarned ? nil : lockedLabel, item.isNew ? newLabel : nil, item.detail]
                .compactMap { $0 }.joined(separator: ", ")))
        if let onOpen {
            Button { onOpen(item) } label: { content }
                .buttonStyle(.bounce)
        } else {
            content
        }
    }
}

/// A medal on the shelf, its title and detail under it.
private struct TrophyShelfCell: View {
    let item: TrophyShelf.Item
    let style: TrophyShelf.Style
    let medalSize: CGFloat
    let newLabel: String
    let order: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @State private var swung = false

    private var allowsMotion: Bool { !reduceMotion && designKitMotion }

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            medal
                .rotationEffect(.degrees(item.isEarned && allowsMotion && !swung ? swingDegrees : 0),
                                anchor: style == .cup ? .bottom : .top)
                .overlay(alignment: .topTrailing) {
                    if item.isNew {
                        Badge(newLabel, style: .filled)
                            .offset(x: AppSpacing.sm, y: -AppSpacing.xs)
                    }
                }
            VStack(spacing: AppSpacing.xxs) {
                Text(item.title)
                    .font(AppTypography.caption.weight(.semibold))
                    .foregroundStyle(item.isEarned ? AppColors.Text.primary : AppColors.Text.tertiary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                if let detail = item.detail {
                    Text(detail)
                        .font(AppTypography.caption2)
                        .foregroundStyle(AppColors.Text.tertiary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            guard item.isEarned, allowsMotion, !swung else { return }
            withAnimation(.interpolatingSpring(stiffness: TrophyShelfMetrics.swingStiffness, damping: TrophyShelfMetrics.swingDamping)
                .delay(Double(order) * TrophyShelfMetrics.swingStep)) {
                swung = true
            }
        }
    }

    /// A medal swings in from its ribbon, a cup rocks on its plinth.
    private var swingDegrees: Double {
        style == .cup ? TrophyShelfMetrics.rockDegrees : TrophyShelfMetrics.swingDegrees
    }

    @ViewBuilder
    private var medal: some View {
        if style == .cup {
            cup
        } else if item.isEarned {
            UnlockMedal(systemImage: item.systemImage, tier: item.tier, size: medalSize, isLive: false)
        } else {
            // A grey silhouette of the medal with a lock in its middle.
            ZStack {
                Circle()
                    .fill(SurfaceStyle.glass.containerStrong)
                Circle()
                    .strokeBorder(AppColors.Text.tertiary.opacity(0.35), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                    .padding(medalSize * 0.07)
                Icon(source: .sfSymbol("lock.fill"),
                     style: .glyph(medalSize * TrophyShelfMetrics.lockScale, tint: .monochrome(AppColors.Text.tertiary)))
            }
            .frame(width: medalSize, height: medalSize)
        }
    }
}

extension TrophyShelfCell {
    @ViewBuilder
    var cup: some View {
        if item.isEarned {
            TrophyCup(systemImage: item.systemImage, tier: item.tier, size: medalSize * TrophyShelfMetrics.cupScale,
                      isLive: false)
        } else {
            // A grey silhouette of the cup with a lock on its bowl.
            let height = medalSize * TrophyShelfMetrics.cupScale
            ZStack(alignment: .top) {
                TrophyCupSilhouette()
                    .fill(SurfaceStyle.glass.containerStrong)
                Icon(source: .sfSymbol("lock.fill"),
                     style: .glyph(medalSize * TrophyShelfMetrics.lockScale * 0.8, tint: .monochrome(AppColors.Text.tertiary)))
                    .padding(.top, height * 0.18)
            }
            .frame(width: height * TrophyCupMetrics.widthRatio, height: height)
        }
    }
}

public enum TrophyShelfMetrics {
    /// A medal's diameter at the default text size; it grows with Dynamic Type.
    public static let medalSize: CGFloat = 76
    static let lockScale: CGFloat = 0.3
    /// The swing in: from this lean, round the medal's top, one after another.
    static let swingDegrees: Double = -18
    static let swingStiffness: Double = 170
    static let swingDamping: Double = 9
    static let swingStep: Double = 0.05
    /// A cup's height against a medal's diameter, and how far it rocks in.
    static let cupScale: CGFloat = 1.1
    static let rockDegrees: Double = -8
}

// MARK: - Skeleton

/// Placeholder of a `TrophyShelf`: the summary and its bar, then grey discs with two lines under
/// each.
public struct TrophyShelfSkeleton: View {
    let count: Int
    let columns: Int
    let style: TrophyShelf.Style
    let showsSummary: Bool

    @ScaledMetric(relativeTo: .body) private var medalSize: CGFloat = TrophyShelfMetrics.medalSize

    public init(count: Int = 6, columns: Int = 3, style: TrophyShelf.Style = .medal, showsSummary: Bool = true) {
        self.count = max(1, count)
        self.columns = max(1, columns)
        self.style = style
        self.showsSummary = showsSummary
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            if showsSummary {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    SkeletonText(AppTypography.bodyEmphasis, width: 140)
                    Skeleton(height: 8, cornerRadius: 4)
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.md), count: columns),
                      spacing: AppSpacing.xl) {
                ForEach(0..<count, id: \.self) { _ in
                    VStack(spacing: AppSpacing.sm) {
                        if style == .cup {
                            TrophyCupSilhouette()
                                .fill(Skeleton.fill)
                                .frame(width: medalSize * TrophyShelfMetrics.cupScale * TrophyCupMetrics.widthRatio,
                                       height: medalSize * TrophyShelfMetrics.cupScale)
                        } else {
                            Skeleton.circle(medalSize)
                        }
                        SkeletonText(AppTypography.caption, width: 70)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .shimmer()
        .skeletonLoadingLabel()
    }
}
