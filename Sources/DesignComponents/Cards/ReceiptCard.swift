//
//  ReceiptCard.swift
//  DesignKit
//
//  A receipt (9.19.0): a paper slip with a torn, zigzag bottom edge, the merchant and the time
//  at the top, the lines bought with their amounts, a dashed rule, the total in bold, and an
//  optional line at the foot (a number, "Paid with Kaspi Gold"). For a transaction's detail.
//  Where the lines come from (a scanned receipt, a fiscal check) stays in the app.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// "Magnum / 23 Dec, 18:40 / Milk 2 × 650 … / Total 5 870 ₸", on a slip with a torn edge.
///
/// ```swift
/// ReceiptCard(title: "Magnum", subtitle: "23 Dec, 18:40",
///             items: [.init(title: "Milk", detail: "2 × 650 ₸", amount: 1_300)],
///             total: 5_870, currency: "KZT", footer: "Paid with Kaspi Gold")
/// ```
public struct ReceiptCard: View {
    /// A line of the receipt.
    public struct Item: Hashable {
        public let title: String
        public let detail: String?
        public let amount: Double

        /// - Parameter detail: A line under the title: "2 × 650 ₸", "4.878 L".
        public init(title: String, detail: String? = nil, amount: Double) {
            self.title = title
            self.detail = detail
            self.amount = amount
        }
    }

    let title: String
    let subtitle: String?
    let iconSource: IconSource?
    let items: [Item]
    let total: Double
    let currency: String
    let footer: String?

    /// - Parameters:
    ///   - title: The merchant.
    ///   - subtitle: The date and time, the address.
    ///   - iconSource: The merchant's logo or a category's symbol, above the title.
    ///   - footer: A line at the foot: the receipt's number, how it was paid.
    public init(title: String, subtitle: String? = nil, iconSource: IconSource? = nil, items: [Item],
                total: Double, currency: String, footer: String? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.iconSource = iconSource
        self.items = items
        self.total = total
        self.currency = currency
        self.footer = footer
    }

    public var body: some View {
        VStack(spacing: AppSpacing.md) {
            VStack(spacing: AppSpacing.xs) {
                if let iconSource {
                    Icon(source: iconSource, size: AppIconSize.Tile.md)
                        .padding(.bottom, AppSpacing.xs)
                }
                Text(title)
                    .font(AppTypography.h4)
                    .multilineTextAlignment(.center)
                if let subtitle {
                    Text(subtitle)
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.Text.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)

            ReceiptRule()

            VStack(spacing: AppSpacing.sm) {
                // By place: a receipt can carry the same line twice.
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    HStack(alignment: .firstTextBaseline, spacing: AppSpacing.md) {
                        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                            Text(item.title)
                                .font(AppTypography.bodySmall)
                            if let detail = item.detail {
                                Text(detail)
                                    .font(AppTypography.caption)
                                    .foregroundStyle(AppColors.Text.secondary)
                            }
                        }
                        Spacer(minLength: AppSpacing.sm)
                        FormattedAmountText(amount: item.amount, currency: currency,
                                            fontSize: AppTypography.bodySmall, fontWeight: .regular)
                    }
                    .accessibilityElement(children: .combine)
                }
            }

            ReceiptRule()

            HStack(alignment: .firstTextBaseline) {
                Text(Self.totalText)
                    .font(AppTypography.bodyEmphasis)
                Spacer(minLength: AppSpacing.sm)
                FormattedAmountText(amount: total, currency: currency, fontSize: AppTypography.h4)
            }
            .accessibilityElement(children: .combine)

            if let footer {
                Text(footer)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(AppSpacing.lg)
        .padding(.bottom, ReceiptCardMetrics.toothDepth)
        .background {
            ReceiptShape()
                .fill(AppColors.Background.floating)
                .shadow(color: .black.opacity(ReceiptCardMetrics.shadowOpacity), radius: 8, y: 3)
        }
    }

    static var totalText: String { String(localized: "receipt.total", defaultValue: "Total") }
}

public enum ReceiptCardMetrics {
    /// How deep the torn edge's teeth are.
    public static let toothDepth: CGFloat = 8
    static let toothWidth: CGFloat = 16
    static let shadowOpacity: Double = 0.08
}

/// A slip with rounded top corners and a zigzag bottom edge.
public struct ReceiptShape: Shape {
    public init() {}

    public func path(in rect: CGRect) -> Path {
        let radius = AppRadius.lg
        let depth = ReceiptCardMetrics.toothDepth
        let teeth = max(1, Int((rect.width / ReceiptCardMetrics.toothWidth).rounded()))
        let width = rect.width / CGFloat(teeth)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY - depth))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + radius))
        path.addArc(center: CGPoint(x: rect.minX + radius, y: rect.minY + radius), radius: radius,
                    startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
        path.addArc(center: CGPoint(x: rect.maxX - radius, y: rect.minY + radius), radius: radius,
                    startAngle: .degrees(270), endAngle: .degrees(0), clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - depth))
        // The teeth, right to left.
        for tooth in 0..<teeth {
            let right = rect.maxX - CGFloat(tooth) * width
            path.addLine(to: CGPoint(x: right - width / 2, y: rect.maxY))
            path.addLine(to: CGPoint(x: right - width, y: rect.maxY - depth))
        }
        path.closeSubpath()
        return path
    }
}

/// The dashed rule between a receipt's parts.
private struct ReceiptRule: View {
    var body: some View {
        Line()
            // A text grey: the separator's merges with the slip in dark.
            .stroke(AppColors.Text.tertiary, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            .frame(height: 1)
            .accessibilityHidden(true)
    }

    private struct Line: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            return path
        }
    }
}

/// Placeholder of a `ReceiptCard`: the same slip, the merchant, `lines` lines and the total.
public struct ReceiptCardSkeleton: View {
    let lines: Int

    public init(lines: Int = 3) {
        self.lines = max(1, lines)
    }

    public var body: some View {
        VStack(spacing: AppSpacing.md) {
            VStack(spacing: AppSpacing.xs) {
                SkeletonText(AppTypography.h4, width: 120)
                SkeletonText(AppTypography.caption, width: 90)
            }
            ReceiptRule()
            ForEach(0..<lines, id: \.self) { _ in
                HStack {
                    SkeletonText(AppTypography.bodySmall, width: 120)
                    Spacer()
                    SkeletonText(AppTypography.bodySmall, width: 60)
                }
            }
            ReceiptRule()
            HStack {
                SkeletonText(AppTypography.bodyEmphasis, width: 60)
                Spacer()
                SkeletonText(AppTypography.h4, width: 90)
            }
        }
        .shimmer()
        .padding(AppSpacing.lg)
        .padding(.bottom, ReceiptCardMetrics.toothDepth)
        .background {
            ReceiptShape()
                .fill(AppColors.Background.floating)
        }
        .skeletonLoadingLabel()
    }
}
