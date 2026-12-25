//
//  WalletCard.swift
//  DesignKit
//
//  An account as a card in its bank's colour (9.25.0): the logo and the name along the top edge,
//  the balance large at the bottom, the logo once more, big and faint, at the side. The colour
//  comes from the logo itself. Under another card of a CardStack only the top edge shows, so
//  there the balance moves up beside the name. PaymentCard is the bank card as an object
//  (digits, network, frozen); this one is any account: cash, a deposit, a wallet.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// Which part of a `WalletCard` is seen.
public enum WalletCardLayout: Hashable, Sendable {
    /// The whole card: the balance large at the bottom.
    case whole
    /// Only its top edge, under another card of a `CardStack`: the balance beside the name.
    case covered
}

/// "Kaspi Gold / 412 300 ₸ / Tenge" on the colour of the bank's logo.
///
/// ```swift
/// CardStack(accounts, onOpen: open) { account in
///     WalletCard(title: account.name, iconSource: account.icon,
///                amount: account.balance, currency: account.currency,
///                layout: account.id == accounts.last?.id ? .whole : .covered)
/// }
/// ```
///
/// It fills the height it is given (200 pt without one).
public struct WalletCard: View {
    let title: String
    let iconSource: IconSource?
    let amount: Double
    let currency: String
    let caption: String?
    let tint: Color?
    let layout: WalletCardLayout

    @State private var logoColor: Color?

    /// - Parameters:
    ///   - iconSource: The bank's logo or a symbol, beside the name and faint at the card's side.
    ///   - caption: A line under the balance: the currency's name, a card's digits.
    ///   - tint: The card's colour; `nil` takes the logo's, or the accent when there is no logo
    ///     or it has no colour of its own.
    ///   - layout: The whole card, or its top edge under another card of a stack.
    public init(
        title: String,
        iconSource: IconSource? = nil,
        amount: Double,
        currency: String,
        caption: String? = nil,
        tint: Color? = nil,
        layout: WalletCardLayout = .whole
    ) {
        self.title = title
        self.iconSource = iconSource
        self.amount = amount
        self.currency = currency
        self.caption = caption
        self.tint = tint
        self.layout = layout
        // A logo seen before colours the card from its first frame.
        self._logoColor = State(initialValue: Self.brand(of: iconSource)
            .flatMap { DominantColorExtractor.cachedAccentColor(forBrand: $0) })
    }

    private static func brand(of source: IconSource?) -> String? {
        if case .brandService(let name) = source { return name }
        return nil
    }

    private var palette: WalletCardPalette {
        WalletCardPalette(tint ?? logoColor ?? DesignKitTheme.accent)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
    }

    public var body: some View {
        let palette = self.palette
        VStack(alignment: .leading, spacing: 0) {
            header(palette)
                .frame(height: CardStackMetrics.peek)
            Spacer(minLength: 0)
            if layout == .whole {
                balance(palette)
                    .padding(.bottom, AppSpacing.lg)
            }
        }
        .padding(.horizontal, AppSpacing.lg)
        .frame(maxWidth: .infinity, minHeight: WalletCardMetrics.minHeight,
               idealHeight: CardStackMetrics.cardHeight, maxHeight: .infinity, alignment: .top)
        .foregroundStyle(palette.ink)
        .background { face(palette) }
        .clipShape(shape)
        .overlay(shape.strokeBorder(AppColors.Border.onDark, lineWidth: 1))
        .contentShape(shape)
        // The top edge is 56 pt in every stack: past this size the name would be cut in half.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .combine)
        .task(id: Self.brand(of: iconSource)) {
            guard tint == nil else { return }
            guard let brand = Self.brand(of: iconSource) else {
                logoColor = nil
                return
            }
            let color = await DominantColorExtractor.accentColor(forBrand: brand)
            guard !Task.isCancelled, color != logoColor else { return }
            withAnimation(.easeInOut(duration: AppAnimation.standard)) { logoColor = color }
        }
    }

    private func header(_ palette: WalletCardPalette) -> some View {
        HStack(spacing: AppSpacing.sm) {
            if let iconSource {
                switch iconSource {
                case .sfSymbol:
                    Icon(source: iconSource, style: .glyph(AppIconSize.lg, tint: .monochrome(palette.ink)).scaling(false))
                case .brandService:
                    Icon(source: iconSource, style: .serviceLogo(size: AppIconSize.xl).scaling(false))
                }
            }
            Text(title)
                .font(AppTypography.bodyEmphasis)
                .lineLimit(1)
            Spacer(minLength: AppSpacing.sm)
            if layout == .covered {
                FormattedAmountText(amount: amount, currency: currency, fontSize: AppTypography.bodyEmphasis,
                                    color: palette.ink)
                    .layoutPriority(1)
            }
        }
    }

    private func balance(_ palette: WalletCardPalette) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
            FormattedAmountText(amount: amount, currency: currency, fontSize: AppTypography.h1,
                                fontWeight: .bold, color: palette.ink)
            if let caption {
                Text(caption)
                    .font(AppTypography.bodySmall)
                    .opacity(WalletCardMetrics.captionOpacity)
                    .lineLimit(1)
            }
        }
    }

    private func face(_ palette: WalletCardPalette) -> some View {
        LinearGradient(colors: [palette.fill, palette.fill.mix(with: .black, by: palette.shade)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
            .overlay(alignment: .bottomTrailing) {
                if layout == .whole {
                    mark(palette)
                        .offset(x: WalletCardMetrics.markOutset, y: WalletCardMetrics.markOutset)
                        .accessibilityHidden(true)
                }
            }
    }

    @ViewBuilder private func mark(_ palette: WalletCardPalette) -> some View {
        switch iconSource {
        case .sfSymbol(let name):
            Image(symbol: name)
                .resizable()
                .scaledToFit()
                .frame(width: WalletCardMetrics.mark, height: WalletCardMetrics.mark)
                .foregroundStyle(palette.ink)
                .opacity(WalletCardMetrics.symbolMarkOpacity)
        case .brandService:
            Icon(source: iconSource, style: .serviceLogo(size: WalletCardMetrics.mark))
                .opacity(WalletCardMetrics.logoMarkOpacity)
        case .none:
            EmptyView()
        }
    }
}

/// The card's colour and what is read on it. A light colour (a yellow, a lime) keeps its look
/// under black text; any other is deepened until white text on it is 4.5:1.
struct WalletCardPalette {
    let fill: Color
    let ink: Color
    /// How much darker the lower right corner is.
    let shade: Double

    init(_ tint: Color) {
        if AppColors.contrastRatio(.white, tint) < WalletCardMetrics.lightTintContrast {
            fill = tint
            ink = AppColors.Text.primaryOnLight
            shade = 0.12
        } else {
            fill = AppColors.readableFill(tint)
            ink = AppColors.Text.primaryOnDark
            shade = 0.35
        }
    }
}

enum WalletCardMetrics {
    static let minHeight: CGFloat = 120
    static let mark: CGFloat = 148
    /// How far the faint logo runs over the card's lower right corner.
    static let markOutset: CGFloat = 24
    static let symbolMarkOpacity: Double = 0.14
    static let logoMarkOpacity: Double = 0.22
    static let captionOpacity: Double = 0.8
    /// White on the colour below this contrast: the colour is light, its text is black.
    static let lightTintContrast: Double = 2.4
}

// MARK: - Skeleton

/// Placeholder of a `WalletCard`: the same card, its name and balance.
public struct WalletCardSkeleton: View {
    let layout: WalletCardLayout

    public init(layout: WalletCardLayout = .whole) {
        self.layout = layout
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: AppSpacing.sm) {
                Skeleton.circle(AppIconSize.xl)
                SkeletonText(AppTypography.bodyEmphasis, width: 110)
                Spacer(minLength: AppSpacing.sm)
                if layout == .covered {
                    SkeletonText(AppTypography.bodyEmphasis, width: 80)
                }
            }
            .frame(height: CardStackMetrics.peek)
            Spacer(minLength: 0)
            if layout == .whole {
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    SkeletonText(AppTypography.h1, width: 180)
                    SkeletonText(AppTypography.bodySmall, width: 70)
                }
                .padding(.bottom, AppSpacing.lg)
            }
        }
        .shimmer()
        .padding(.horizontal, AppSpacing.lg)
        .frame(maxWidth: .infinity, minHeight: WalletCardMetrics.minHeight,
               idealHeight: CardStackMetrics.cardHeight, maxHeight: .infinity, alignment: .top)
        .background(AppColors.Background.card, in: RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous))
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .skeletonLoadingLabel()
    }
}
