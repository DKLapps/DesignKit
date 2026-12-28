//
//  SelectableBalanceCard.swift
//  DesignKit
//
//  A named balance to pick from: icon, name and amount in a full-width card, outlined in the
//  accent colour when selected. Ported from Tenra's AccountRadioButton; reading the balance
//  from its account store stays in Tenra as an adapter.
//  9.28.0: `newAmount:`, what the balance becomes: "48 200 ₸ → 38 200 ₸".
//

import SwiftUI
import DesignTokens
import DesignSupport

/// One option of a "pick where the money comes from" list; the caller keeps the selection.
///
/// ```swift
/// ForEach(wallets) { wallet in
///     SelectableBalanceCard(iconSource: wallet.icon, title: wallet.name,
///                           amount: wallet.balance, currency: wallet.currency,
///                           isSelected: selectedID == wallet.id) {
///         selectedID = wallet.id
///     }
/// }
/// ```
///
/// While an amount is being typed, `newAmount` shows what the balance becomes after the arrow,
/// on the same line, so the card keeps its height. Too long for the card, the pair is set
/// smaller, then only "→ 38 200 ₸" stays. A balance that falls below zero is in the warning
/// colour with a warning sign before it, and keeps its minus.
public struct SelectableBalanceCard: View {
    let iconSource: IconSource?
    let title: String
    let amount: Double
    let currency: String
    let newAmount: Double?
    let isSelected: Bool
    let action: () -> Void

    /// - Parameters:
    ///   - newAmount: What the balance becomes (9.28.0), after a transfer or a top-up; `nil` (the
    ///     default) shows the balance alone.
    ///   - isSelected: Outlines the card in `AppColors.accent` (2 pt), animated.
    public init(
        iconSource: IconSource?,
        title: String,
        amount: Double,
        currency: String,
        newAmount: Double? = nil,
        isSelected: Bool,
        action: @escaping () -> Void
    ) {
        self.iconSource = iconSource
        self.title = title
        self.amount = amount
        self.currency = currency
        self.newAmount = newAmount
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.md) {
                Icon(source: iconSource, size: AppIconSize.Tile.sm)

                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(title)
                        .font(AppTypography.body)
                        .foregroundStyle(.secondary)

                    if let newAmount {
                        balanceChange(to: newAmount)
                    } else {
                        balance
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AppSpacing.lg)
            .cardStyle()
            .overlay {
                RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                    .stroke(AppColors.accent, lineWidth: 2)
                    .opacity(isSelected ? 1 : 0)
                    .animation(AppAnimation.gentleSpring, value: isSelected)
            }
        }
        .buttonStyle(.bounce)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private var balance: some View {
        FormattedAmountText(
            amount: amount,
            currency: currency,
            fontSize: AppTypography.body,
            fontWeight: .semibold,
            color: .primary
        )
    }

    /// "48 200 ₸ → 38 200 ₸" in the balance's own line: the balance, hidden, keeps the height
    /// whichever variant fits.
    private func balanceChange(to newAmount: Double) -> some View {
        balance
            .hidden()
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .leading) {
                ViewThatFits(in: .horizontal) {
                    change(to: newAmount, font: AppTypography.body, showsBalance: true, policy: .full)
                    change(to: newAmount, font: AppTypography.bodySmall, showsBalance: true, policy: .full)
                    change(to: newAmount, font: AppTypography.body, showsBalance: false, policy: .adaptive)
                }
            }
    }

    private func change(to newAmount: Double, font: Font, showsBalance: Bool, policy: AmountDisplayPolicy) -> some View {
        // Below zero because of this change; a debt that shrinks is no warning.
        let isShort = newAmount < 0 && newAmount < amount
        return HStack(spacing: AppSpacing.sm) {
            if showsBalance {
                FormattedAmountText(amount: amount, currency: currency, fontSize: font, fontWeight: .regular,
                                    color: AppColors.Text.secondary, policy: policy)
            }
            Icon("arrow.right", size: AppIconSize.sm, tint: .monochrome(AppColors.Text.tertiary))
                .flipsForRightToLeftLayoutDirection(true)
                .accessibilityHidden(true)
            HStack(spacing: AppSpacing.xs) {
                if isShort {
                    Icon("exclamationmark.triangle.fill", size: AppIconSize.sm,
                         tint: .monochrome(AppColors.Text.warning))
                        .accessibilityHidden(true)
                }
                FormattedAmountText(amount: newAmount, currency: currency, fontSize: font, fontWeight: .semibold,
                                    color: isShort ? AppColors.Text.warning : .primary, policy: policy)
            }
        }
        .lineLimit(1)
    }
}

// MARK: - Skeleton

/// Placeholder of a `SelectableBalanceCard`: the same card, a round icon, the title and the
/// amount, unselected.
public struct SelectableBalanceCardSkeleton: View {
    public init() {}

    public var body: some View {
        HStack(spacing: AppSpacing.md) {
            IconSkeleton(size: AppIconSize.Tile.sm)
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                SkeletonText(AppTypography.body, width: 100)
                SkeletonText(AppTypography.body, width: 120)
            }
        }
        .shimmer()
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.lg)
        .cardStyle()
        .skeletonLoadingLabel()
    }
}
