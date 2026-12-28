//
//  TransferRoute.swift
//  DesignKit
//
//  Where money goes (9.19.0): two accounts side by side, each with its icon, name and balance,
//  and between them a round button that swaps them (turning half a turn) or a plain arrow when
//  they cannot swap. An end that can be changed is a button with a chevron (9.25.0). Above a
//  transfer's amount. And QuickAmountChips: a row of ready amounts
//  and "All" under an amount being typed. 9.28.0: the swap button on its own, TransferSwapButton,
//  for two ends one above the other. The accounts and what a swap does stay in the app.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// "Kaspi Gold 412 300 ₸  ⇄  Savings 1 250 000 ₸": the two ends of a transfer.
///
/// ```swift
/// TransferRoute(from: .init(title: "Kaspi Gold", iconSource: .sfSymbol("creditcard"),
///                           amount: 412_300, currency: "KZT"),
///               to: .init(title: "Savings", iconSource: .sfSymbol("banknote"),
///                         amount: 1_250_000, currency: "KZT"),
///               onSwap: { swap(&from, &to) })
/// ```
public struct TransferRoute: View {
    /// One end of a transfer: an account, a pocket, a person.
    public struct Endpoint: Hashable {
        public let title: String
        public let iconSource: IconSource?
        public let amount: Double?
        public let currency: String?
        public let caption: String?

        /// - Parameters:
        ///   - amount: The balance under the name; with `currency`. `nil` shows `caption` instead.
        ///   - caption: A line under the name when there is no balance (a card's digits, a
        ///     person's bank).
        public init(title: String, iconSource: IconSource? = nil, amount: Double? = nil,
                    currency: String? = nil, caption: String? = nil) {
            self.title = title
            self.iconSource = iconSource
            self.amount = amount
            self.currency = currency
            self.caption = caption
        }
    }

    let from: Endpoint
    let to: Endpoint
    let onSwap: (() -> Void)?
    let onSelectFrom: (() -> Void)?
    let onSelectTo: (() -> Void)?

    /// - Parameters:
    ///   - onSwap: Swaps the two ends; `nil` shows an arrow instead of the button.
    ///   - onSelectFrom: A tap on the first end, to pick another account (9.25.0): the end
    ///     becomes a button with a chevron by its name.
    ///   - onSelectTo: The same for the second end.
    public init(from: Endpoint, to: Endpoint, onSwap: (() -> Void)? = nil,
                onSelectFrom: (() -> Void)? = nil, onSelectTo: (() -> Void)? = nil) {
        self.from = from
        self.to = to
        self.onSwap = onSwap
        self.onSelectFrom = onSelectFrom
        self.onSelectTo = onSelectTo
    }

    public var body: some View {
        HStack(alignment: .center, spacing: AppSpacing.sm) {
            end(from, onSelect: onSelectFrom)
            middle
            end(to, onSelect: onSelectTo)
        }
        .padding(AppSpacing.lg)
        .cardStyle()
    }

    @ViewBuilder private func end(_ endpoint: Endpoint, onSelect: (() -> Void)?) -> some View {
        if let onSelect {
            Button(action: onSelect) {
                self.endpoint(endpoint, showsChevron: true)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.bounce)
        } else {
            self.endpoint(endpoint, showsChevron: false)
        }
    }

    private func endpoint(_ endpoint: Endpoint, showsChevron: Bool) -> some View {
        VStack(spacing: AppSpacing.xxs) {
            icon(endpoint)
                .padding(.bottom, AppSpacing.xs)
            HStack(spacing: AppSpacing.xxs) {
                Text(endpoint.title)
                    .font(AppTypography.bodySmall.weight(.semibold))
                    .foregroundStyle(AppColors.Text.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                if showsChevron {
                    Icon("chevron.down", size: AppIconSize.xs, tint: .monochrome(AppColors.Text.secondary))
                }
            }
            if let amount = endpoint.amount, let currency = endpoint.currency {
                FormattedAmountText(amount: amount, currency: currency, fontSize: AppTypography.caption,
                                    fontWeight: .regular, color: AppColors.Text.secondary)
            } else if let caption = endpoint.caption {
                Text(caption)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func icon(_ endpoint: Endpoint) -> some View {
        Group {
            if let source = endpoint.iconSource {
                Icon(source: source, size: AppIconSize.Tile.sm)
            } else {
                Avatar(name: endpoint.title, size: AppIconSize.Tile.sm)
            }
        }
    }

    @ViewBuilder private var middle: some View {
        if let onSwap {
            TransferSwapButton(axis: .horizontal, action: onSwap)
        } else {
            Icon("arrow.right", size: AppIconSize.md, tint: .monochrome(AppColors.Text.tertiary))
                .frame(width: TransferRouteMetrics.swap)
                .flipsForRightToLeftLayoutDirection(true)
        }
    }
}

public enum TransferRouteMetrics {
    static let swap: CGFloat = 40
}

/// The round button that turns a transfer around (9.28.0): `TransferRoute`'s, on its own for two
/// ends that stand one above the other (two `SnapCardPicker`s under "From" and "To").
///
/// ```swift
/// SectionHeader("To")
///     .overlay(alignment: .trailing) { TransferSwapButton { swap(&from, &to) } }
/// ```
///
/// 40 pt round, 44 pt to touch; the arrows turn half a turn with each tap (still under Reduce
/// Motion). VoiceOver reads `transfer.swap`.
public struct TransferSwapButton: View {
    let axis: Axis
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @State private var turns: Double = 0

    /// - Parameter axis: How the two ends stand: `.vertical` (the default), one above the other,
    ///   or `.horizontal`, side by side.
    public init(axis: Axis = .vertical, action: @escaping () -> Void) {
        self.axis = axis
        self.action = action
    }

    public var body: some View {
        Button {
            withAnimation(AppAnimation.motion(AppAnimation.bouncy, reduceMotion: reduceMotion,
                                              isEnabled: designKitMotion)) {
                turns += 1
            }
            action()
        } label: {
            Icon(axis == .horizontal ? "arrow.left.arrow.right" : "arrow.up.arrow.down",
                 size: AppIconSize.md, tint: .monochrome(AppColors.Text.action), scalesWithText: false)
                .rotationEffect(.degrees(turns * 180))
                .frame(width: TransferRouteMetrics.swap, height: TransferRouteMetrics.swap)
                .background(AppColors.Background.floating, in: Circle())
                .overlay(Circle().strokeBorder(AppColors.Border.normal, lineWidth: 1))
                .contentShape(Circle().inset(by: -AppSpacing.xxs))
        }
        .buttonStyle(.plain)
        .hapticCue(.tap, trigger: turns)
        .accessibilityLabel(Self.swapText)
    }

    static var swapText: String { String(localized: "transfer.swap", defaultValue: "Swap accounts") }
}

/// Placeholder of a `TransferRoute`: the same card, two icons and their lines.
public struct TransferRouteSkeleton: View {
    public init() {}

    public var body: some View {
        HStack(spacing: AppSpacing.sm) {
            endpoint
            Skeleton.circle(TransferRouteMetrics.swap)
            endpoint
        }
        .shimmer()
        .padding(AppSpacing.lg)
        .cardStyle()
        .skeletonLoadingLabel()
    }

    private var endpoint: some View {
        VStack(spacing: AppSpacing.xxs) {
            IconSkeleton(size: AppIconSize.Tile.sm)
                .padding(.bottom, AppSpacing.xs)
            SkeletonText(AppTypography.bodySmall, width: 80)
            SkeletonText(AppTypography.caption, width: 60)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Quick amounts

/// "5 000 ₸  10 000 ₸  20 000 ₸  All": ready amounts under an amount being typed.
///
/// ```swift
/// QuickAmountChips([5_000, 10_000, 20_000], currency: "KZT", maximum: balance) { amount = $0 }
/// ```
public struct QuickAmountChips: View {
    let amounts: [Double]
    let currency: String
    let maximum: Double?
    let selection: Double?
    let onPick: (Double) -> Void

    /// - Parameters:
    ///   - maximum: Adds "All" with this amount (the whole balance); amounts above it are dimmed.
    ///   - selection: The amount now typed: its chip is shown selected.
    public init(_ amounts: [Double], currency: String, maximum: Double? = nil, selection: Double? = nil,
                onPick: @escaping (Double) -> Void) {
        self.amounts = amounts
        self.currency = currency
        self.maximum = maximum
        self.selection = selection
        self.onPick = onPick
    }

    public var body: some View {
        // Three amounts and "All" fit one line of a phone; more, or larger text, wraps.
        FlowLayout(spacing: AppSpacing.xs) {
            ForEach(amounts, id: \.self) { amount in
                chip(amount: amount, isEnabled: maximum.map { amount <= $0 } ?? true) {
                    FormattedAmountText(amount: amount, currency: currency, fontSize: AppTypography.bodySmall,
                                        fontWeight: .medium, color: AppColors.Text.primary,
                                        showDecimalsWhenZero: false)
                }
            }
            if let maximum {
                chip(amount: maximum, isEnabled: true) {
                    Text(Self.allText)
                }
            }
        }
        .hapticCue(.select, trigger: selection)
    }

    private func chip<Label: View>(amount: Double, isEnabled: Bool, @ViewBuilder label: () -> Label) -> some View {
        Button {
            onPick(amount)
        } label: {
            label()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .filterChipStyle(isSelected: selection == amount)
                .opacity(isEnabled ? 1 : QuickAmountChipsMetrics.disabledOpacity)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }

    static var allText: String { String(localized: "transfer.all", defaultValue: "All") }
}

enum QuickAmountChipsMetrics {
    static let disabledOpacity: Double = 0.4
}
