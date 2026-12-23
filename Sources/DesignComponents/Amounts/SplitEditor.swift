//
//  SplitEditor.swift
//  DesignKit
//
//  Splitting a bill (9.19.0): the total at the top, "Equally" or "By amount", and a row for each
//  person with their avatar, name and share. Equally, a tap includes or leaves out a person and
//  the total is shared among those in, to the cent, the odd cents to the first. By amount, each
//  share has − and + and a line says what is left to assign or how much it goes over. Who the
//  people are and what happens with the shares (requests, a debt) stays in the app.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// One person in a split.
public struct SplitParticipant: Identifiable, Hashable, Sendable {
    public let id: String
    public var name: String
    /// A line under the name: "You", "Owes you".
    public var caption: String?
    /// In the split; in the equal mode a person left out pays nothing.
    public var isIncluded: Bool
    /// Their share.
    public var amount: Double

    public init(id: String, name: String, caption: String? = nil, isIncluded: Bool = true, amount: Double = 0) {
        self.id = id
        self.name = name
        self.caption = caption
        self.isIncluded = isIncluded
        self.amount = amount
    }
}

/// How a split shares the total.
public enum SplitMode: Hashable, Sendable, CaseIterable {
    /// The total in equal shares among those included.
    case equal
    /// Each share set by hand.
    case amount
}

/// The arithmetic of a split. Pure, for tests and the app's own checks.
public enum SplitMath {
    /// `total` in `count` equal shares rounded to `fractionDigits`; the odd units go to the first
    /// shares so the shares add up to the total exactly.
    public static func equalShares(total: Double, count: Int, fractionDigits: Int = 2) -> [Double] {
        guard count > 0 else { return [] }
        let scale = pow(10, Double(fractionDigits))
        let units = Int((total * scale).rounded())
        let base = units / count
        let extra = units - base * count
        return (0..<count).map { Double(base + ($0 < extra ? 1 : 0)) / scale }
    }

    /// The participants with the total shared equally among those included, zero for the rest.
    public static func splitEqually(_ participants: [SplitParticipant], total: Double,
                                    fractionDigits: Int = 2) -> [SplitParticipant] {
        let shares = equalShares(total: total, count: participants.filter(\.isIncluded).count,
                                 fractionDigits: fractionDigits)
        var next = shares.makeIterator()
        return participants.map { participant in
            var participant = participant
            participant.amount = participant.isIncluded ? (next.next() ?? 0) : 0
            return participant
        }
    }

    /// What is left to assign: positive while short, negative when the shares go over.
    public static func remainder(_ participants: [SplitParticipant], total: Double) -> Double {
        let assigned = participants.filter(\.isIncluded).reduce(0) { $0 + $1.amount }
        return ((total - assigned) * 100).rounded() / 100
    }
}

/// "12 400 ₸ / Equally · By amount / You 4 134 ₸ / Alex 4 133 ₸ / Dana 4 133 ₸".
///
/// ```swift
/// SplitEditor(total: 12_400, currency: "KZT", participants: $people, mode: $mode)
/// ```
public struct SplitEditor: View {
    let total: Double
    let currency: String
    let step: Double
    let fractionDigits: Int
    @Binding var participants: [SplitParticipant]
    @Binding var mode: SplitMode
    /// Counts the taps on the rows, for their haptic: shares also change by themselves.
    @State private var touches = 0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// - Parameters:
    ///   - step: How much − and + change a share by hand.
    ///   - fractionDigits: The smallest unit of an equal share: 2 for cents, 0 for whole tenge.
    public init(total: Double, currency: String, participants: Binding<[SplitParticipant]>,
                mode: Binding<SplitMode>, step: Double = 100, fractionDigits: Int = 2) {
        self.total = total
        self.currency = currency
        self.step = step
        self.fractionDigits = fractionDigits
        self._participants = participants
        self._mode = mode
    }

    private var remainder: Double { SplitMath.remainder(participants, total: total) }

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(alignment: .firstTextBaseline) {
                FormattedAmountText(amount: total, currency: currency, fontSize: AppTypography.h2)
                Spacer(minLength: AppSpacing.sm)
                status
            }
            SegmentedPicker(title: Self.modeText, selection: $mode, options: [
                (Self.equalText, SplitMode.equal), (Self.amountText, SplitMode.amount),
            ])
            VStack(spacing: 0) {
                ForEach($participants) { $participant in
                    row($participant)
                    if participant.id != participants.last?.id {
                        Divider().padding(.leading, AppIconSize.xxl + AppSpacing.md)
                    }
                }
            }
        }
        .padding(AppSpacing.lg)
        .cardStyle()
        .onChange(of: mode) { _, mode in
            if mode == .equal { reshare() }
        }
        .onChange(of: total) { _, _ in
            if mode == .equal { reshare() }
        }
        .onAppear {
            if mode == .equal { reshare() }
        }
        .hapticCue(.select, trigger: mode)
        .hapticCue(.tick, trigger: touches)
    }

    @ViewBuilder private var status: some View {
        let left = remainder
        if mode == .amount, abs(left) >= 0.005 {
            HStack(spacing: AppSpacing.xs) {
                Text(left > 0 ? Self.leftText : Self.overText)
                FormattedAmountText(amount: abs(left), currency: currency, fontSize: AppTypography.caption,
                                    color: left > 0 ? AppColors.Text.warning : AppColors.Text.negative)
            }
            .font(AppTypography.caption)
            .foregroundStyle(left > 0 ? AppColors.Text.warning : AppColors.Text.negative)
            .transition(.opacity)
        } else {
            Icon("checkmark.circle.fill", size: AppIconSize.md, tint: .monochrome(AppColors.Text.positive))
                .accessibilityElement()
                .accessibilityLabel(Self.splitText)
                .transition(.opacity)
        }
    }

    private func row(_ participant: Binding<SplitParticipant>) -> some View {
        let person = participant.wrappedValue
        // At the accessibility sizes the share goes under the name: side by side both are cut.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: AppSpacing.xs))
            : AnyLayout(HStackLayout(spacing: AppSpacing.md))
        return HStack(spacing: AppSpacing.md) {
            Avatar(name: person.name, size: AppIconSize.xxl)
                // The circle keeps its size, so its letters do too.
                .dynamicTypeSize(...DynamicTypeSize.large)
                .opacity(person.isIncluded ? 1 : SplitEditorMetrics.excludedOpacity)
            layout {
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    Text(person.name)
                        .font(AppTypography.body)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    if let caption = person.caption {
                        Text(caption)
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.Text.secondary)
                            .lineLimit(2)
                    }
                }
                .opacity(person.isIncluded ? 1 : SplitEditorMetrics.excludedOpacity)
                .frame(maxWidth: .infinity, alignment: .leading)
                share(participant)
            }
        }
        .padding(.vertical, AppSpacing.sm)
        .animation(AppAnimation.snappy, value: person.amount)
    }

    /// The share with its tick (equally) or its − and + (by amount).
    private func share(_ participant: Binding<SplitParticipant>) -> some View {
        let person = participant.wrappedValue
        return HStack(spacing: AppSpacing.md) {
            switch mode {
            case .equal:
                FormattedAmountText(amount: person.amount, currency: currency, fontSize: AppTypography.bodyEmphasis,
                                    color: person.isIncluded ? AppColors.Text.primary : AppColors.Text.tertiary)
                    .contentTransition(.numericText())
                Button {
                    touches += 1
                    withAnimation(AppAnimation.snappy) {
                        participant.wrappedValue.isIncluded.toggle()
                        reshare()
                    }
                } label: {
                    SelectionIndicator(isSelected: person.isIncluded)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(person.name)
                .accessibilityAddTraits(person.isIncluded ? [.isButton, .isSelected] : .isButton)
            case .amount:
                stepButton("minus", label: "\(Self.lessText), \(person.name)") {
                    participant.wrappedValue.amount = max(0, person.amount - step)
                }
                .disabled(person.amount <= 0)
                FormattedAmountText(amount: person.amount, currency: currency, fontSize: AppTypography.bodyEmphasis)
                    .contentTransition(.numericText())
                    .frame(minWidth: SplitEditorMetrics.amountWidth, alignment: .trailing)
                stepButton("plus", label: "\(Self.moreText), \(person.name)") {
                    participant.wrappedValue.amount = person.amount + step
                    participant.wrappedValue.isIncluded = true
                }
            }
        }
        // The share is never cut: a long name wraps instead.
        .layoutPriority(1)
    }

    private func stepButton(_ systemImage: String, label: String, action: @escaping () -> Void) -> some View {
        Button {
            touches += 1
            action()
        } label: {
            Icon(systemImage, size: AppIconSize.sm, tint: .monochrome(AppColors.Text.action), scalesWithText: false)
                .frame(width: SplitEditorMetrics.stepButton, height: SplitEditorMetrics.stepButton)
                .background(AppColors.Background.container, in: Circle())
                .contentShape(Circle().inset(by: -SplitEditorMetrics.hitOutset))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func reshare() {
        let split = SplitMath.splitEqually(participants, total: total, fractionDigits: fractionDigits)
        if split != participants { participants = split }
    }

    static var modeText: String { String(localized: "split.mode", defaultValue: "Split") }
    static var equalText: String { String(localized: "split.equal", defaultValue: "Equally") }
    static var amountText: String { String(localized: "split.amount", defaultValue: "By amount") }
    static var leftText: String { String(localized: "split.left", defaultValue: "Left") }
    static var overText: String { String(localized: "split.over", defaultValue: "Over by") }
    static var splitText: String { String(localized: "split.done", defaultValue: "All shared") }
    static var lessText: String { String(localized: "split.less", defaultValue: "Less") }
    static var moreText: String { String(localized: "split.more", defaultValue: "More") }
}

enum SplitEditorMetrics {
    static let excludedOpacity: Double = 0.45
    static let stepButton: CGFloat = 32
    /// The − and + reach 44 pt for a finger.
    static let hitOutset: CGFloat = 6
    static let amountWidth: CGFloat = 80
}

/// Placeholder of a `SplitEditor`: the same card, the total, the switch and three rows.
public struct SplitEditorSkeleton: View {
    let rows: Int

    public init(rows: Int = 3) {
        self.rows = max(1, rows)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            SkeletonText(AppTypography.h2, width: 140)
            Skeleton.capsule(height: 32)
            ForEach(0..<rows, id: \.self) { _ in
                HStack(spacing: AppSpacing.md) {
                    Skeleton.circle(AppIconSize.xxl)
                    SkeletonText(AppTypography.body, width: 100)
                    Spacer()
                    SkeletonText(AppTypography.bodyEmphasis, width: 70)
                }
                .padding(.vertical, AppSpacing.sm)
            }
        }
        .shimmer()
        .padding(AppSpacing.lg)
        .cardStyle()
        .skeletonLoadingLabel()
    }
}
