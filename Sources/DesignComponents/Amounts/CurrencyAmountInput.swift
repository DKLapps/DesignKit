//
//  CurrencyAmountInput.swift
//  DesignKit
//
//  The amount at the top of an add or edit sheet: the large animated amount (typed, or the
//  calculator's display), "≈ 1 234 ₸" when the amount is in another currency, the currency
//  chip, and the validation error. Ported from Tenra's AmountInputView: the conversion goes
//  through DesignKitCurrencyConverter (convertSync, then convert), and the currencies to
//  offer, the customize action and the currency of the "≈" line are parameters. Which
//  currency the line shows and which result it may show: CurrencyEquivalent.swift.
//  9.28.0: `currencyPlacement: .trailing`, the chip beside the amount instead of under it.
//  9.31.0: with it the digits stand in the middle of the line, not the digits and the chip together.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A large amount with its currency.
///
/// ```swift
/// CurrencyAmountInput(
///     amount: $amountText,
///     currency: $currency,
///     baseCurrency: "KZT",
///     equivalentCurrency: account.currency,   // optional: "≈" in the account's currency
///     currencies: ["KZT", "USD", "EUR"],
///     errorMessage: error
/// )
/// ```
///
/// The "≈" line appears when the amount is above zero and in another currency than the
/// line's: `equivalentCurrency`, or `baseCurrency` when that is nil (the default) or the
/// amount is already in `equivalentCurrency`. It needs the host's converter
/// (`DesignKitCurrencyConverter`), shows a small spinner until a rate comes, and disappears
/// when there is no rate. Typing waits 0.3 s before converting; new currencies convert at
/// once. One conversion runs at a time and the latest input wins: a slower, older one never
/// overwrites it.
public struct CurrencyAmountInput: View {
    /// Where the currency chip stands.
    public enum CurrencyPlacement: Hashable, Sendable {
        /// Under the amount and its "≈" line.
        case below
        /// Beside the amount (9.28.0), about 48 pt shorter, for a form over a keypad. The digits
        /// stay in the middle of the line whatever is typed and the chip hangs after them; a long
        /// amount shrinks to leave the chip its place (9.31.0; before, the two were centred
        /// together). At accessibility text sizes the chip is under the amount, as `.below`.
        case trailing
    }

    @Binding var amount: String
    @Binding var currency: String
    let baseCurrency: String
    let equivalentCurrency: String?
    let currencies: [String]
    let errorMessage: String?
    let calculatorModel: CalculatorInputModel?
    let onCalculatorTap: (() -> Void)?
    let onAmountChange: ((String) -> Void)?
    let onCustomizeCurrencies: (() -> Void)?
    let currencyPlacement: CurrencyPlacement

    @State private var equivalent = CurrencyEquivalentState()
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// A line of the 56 pt amount, at the reader's text size.
    @ScaledMetric(relativeTo: .body) private var amountLineHeight: CGFloat = 68

    /// - Parameters:
    ///   - equivalentCurrency: The currency of the "≈" line, such as the currency of the account
    ///     the amount goes to (1.14.0). An amount already in it shows its `baseCurrency` value
    ///     instead, and no line when it is in `baseCurrency` too. `nil` (the default) is
    ///     `baseCurrency`: the line shows the base-currency value, as before 1.14.0.
    ///   - currencies: What the currency chip offers (`CurrencyPickerMenu`).
    ///   - calculatorModel: When set, the amount is entered with the in-app calculator keypad:
    ///     the large display reads the model (the host owns it, places the keypad and mirrors
    ///     `model.amountText` into `amount`). Otherwise the system keyboard, focused on appear.
    ///   - onCalculatorTap: The calculator display was tapped (re-show the keypad).
    ///   - onCustomizeCurrencies: Adds "Customize…" to the currency menu.
    ///   - currencyPlacement: The chip under the amount (`.below`, the default) or beside it
    ///     (`.trailing`, 9.28.0).
    public init(
        amount: Binding<String>,
        currency: Binding<String>,
        baseCurrency: String,
        equivalentCurrency: String? = nil,
        currencies: [String],
        errorMessage: String? = nil,
        calculatorModel: CalculatorInputModel? = nil,
        onCalculatorTap: (() -> Void)? = nil,
        onAmountChange: ((String) -> Void)? = nil,
        onCustomizeCurrencies: (() -> Void)? = nil,
        currencyPlacement: CurrencyPlacement = .below
    ) {
        self._amount = amount
        self._currency = currency
        self.baseCurrency = baseCurrency
        self.equivalentCurrency = equivalentCurrency
        self.currencies = currencies
        self.errorMessage = errorMessage
        self.calculatorModel = calculatorModel
        self.onCalculatorTap = onCalculatorTap
        self.onAmountChange = onAmountChange
        self.onCustomizeCurrencies = onCustomizeCurrencies
        self.currencyPlacement = currencyPlacement
    }

    /// Beside the amount an accessibility-sized chip would leave the digits less room than they
    /// have at the usual size, so there it goes under them.
    private var placement: CurrencyPlacement {
        dynamicTypeSize.isAccessibilitySize ? .below : currencyPlacement
    }

    public var body: some View {
        let request = equivalentRequest
        let display = equivalent.display(for: request, instant: Self.instantConversion)
        VStack(spacing: placement == .below ? AppSpacing.md : AppSpacing.xxs) {
            switch placement {
            case .below:
                amountDisplay
            case .trailing:
                AmountWithTrailingChip(spacing: AppSpacing.md, amountLineHeight: amountLineHeight) {
                    amountDisplay
                    currencyChip
                }
                // The chip moves with the digits as they come and go.
                .animation(AppAnimation.contentSpring, value: calculatorModel?.expression ?? amount)
            }

            // Converted amount: "≈ 1 234 ₸"
            convertedAmountView(display)
                .animation(AppAnimation.gentleSpring, value: display.isVisible)

            // Currency chip (centred)
            if placement == .below {
                currencyChip
            }

            // Validation error
            if let errorMessage {
                Text(errorMessage)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Status.negativeText)
                    .multilineTextAlignment(.center)
            }
        }
        // One conversion at a time, keyed on what it converts: a new amount or new currencies
        // cancel the running one, and a result that comes back after that is dropped.
        .task(id: request) {
            await updateConvertedAmount(for: request)
        }
    }

    // MARK: - Amount and currency

    @ViewBuilder
    private var amountDisplay: some View {
        if let calculatorModel {
            CalculatorAmountDisplay(model: calculatorModel, onTap: onCalculatorTap)
        } else {
            AmountInput(
                amount: $amount,
                baseFontSize: 56,
                color: errorMessage != nil ? AppColors.Status.negative : AppColors.Text.primary,
                autoFocus: true,
                showContextMenu: true,
                onAmountChange: onAmountChange
            )
        }
    }

    private var currencyChip: some View {
        CurrencyPickerMenu(selection: $currency, currencies: currencies, onCustomize: onCustomizeCurrencies)
    }

    // MARK: - Converted amount

    @ViewBuilder
    private func convertedAmountView(_ display: CurrencyEquivalentDisplay) -> some View {
        if display.isVisible {
            HStack(spacing: AppSpacing.xs) {
                Text(String(localized: "currency.conversion.approximate", defaultValue: "≈"))
                    .font(AppTypography.h4)
                    .foregroundStyle(AppColors.Text.secondary)

                if let converted = display.convertedValue {
                    Text(Self.groupedDigits(converted.amount))
                        .font(AppTypography.h4)
                        .fontWeight(.medium)
                        .foregroundStyle(AppColors.Text.secondary)
                        .contentTransition(.numericText())
                        .animation(AppAnimation.gentleSpring, value: converted.amount)

                    Text(verbatim: Formatting.currencySymbol(for: converted.currency))
                        .font(AppTypography.h4)
                        .fontWeight(.medium)
                        .foregroundStyle(AppColors.Text.secondary)
                        .contentTransition(.numericText())
                } else {
                    ProgressView()
                        .scaleEffect(0.6)
                }
            }
            .transition(.opacity.combined(with: .scale(scale: 0.95)))
        }
    }

    /// What the line converts for the inputs as they are now; nil when there is no line.
    private var equivalentRequest: CurrencyEquivalentRequest? {
        CurrencyEquivalentRequest(
            amount: Self.parse(amount),
            currency: currency,
            equivalentCurrency: equivalentCurrency,
            baseCurrency: baseCurrency
        )
    }

    /// The value from cached rates (`convertSync`), so new currencies show their value at
    /// once instead of a spinner; nil without a cached rate or that hook.
    private nonisolated static func instantConversion(_ request: CurrencyEquivalentRequest) -> Double? {
        DesignKitCurrencyConverter.convertSync?(request.amount, request.from, request.to)
    }

    private static func parse(_ text: String) -> Double? {
        Double(AmountInputFormatting.cleanAmountString(text))
    }

    /// The digits with kern at the group boundaries instead of spaces, so `.numericText()`
    /// animates only the digits that change (as `AmountDigitDisplay` does).
    private static func groupedDigits(_ value: Double) -> AttributedString {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        formatter.usesGroupingSeparator = false
        formatter.decimalSeparator = "."

        let raw = formatter.string(from: NSNumber(value: value)) ?? "0"
        var result = AttributedString(raw)

        let integerEnd = raw.firstIndex(of: ".") ?? raw.endIndex
        let integerCount = raw.distance(from: raw.startIndex, to: integerEnd)
        guard integerCount > 3 else { return result }

        let groupKern: CGFloat = 3.0
        var attrIndex = result.startIndex
        for charIndex in 0..<integerCount {
            let nextIndex = result.index(afterCharacter: attrIndex)
            if charIndex < integerCount - 1 && (integerCount - charIndex - 1) % 3 == 0 {
                result[attrIndex..<nextIndex].kern = groupKern
            }
            attrIndex = nextIndex
        }
        return result
    }

    /// Converts `request` (nil: no line, which clears the last result). The result is kept
    /// only if no newer conversion began meanwhile; no rate (nil) hides the line instead of
    /// leaving the previous number on it.
    @MainActor
    private func updateConvertedAmount(for request: CurrencyEquivalentRequest?) async {
        guard let ticket = equivalent.begin(request) else { return }
        if ticket.waitsForTyping {
            // Typing: convert once it pauses.
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
        }
        let value = await DesignKitCurrencyConverter.converted(
            ticket.request.amount, from: ticket.request.from, to: ticket.request.to
        )
        equivalent.finish(ticket, value: value)
    }
}

/// The amount with the currency chip after it: the digits' middle (`.amountDigitsCenter`, the
/// cursor left out) is the line's middle. The amount gets its own width, or what is left between
/// the chip and as much room on the other side (its text then shrinks). The chip stands level with
/// the amount's line, which is the last one: a calculator shows its expression above it.
private struct AmountWithTrailingChip: Layout {
    let spacing: CGFloat
    let amountLineHeight: CGFloat

    private struct Measured {
        var amount: CGSize = .zero
        /// The digits' middle, from the amount's leading edge.
        var digitsCenter: CGFloat = 0
        var chip: CGSize = .zero
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = measured(width: proposal.width, subviews)
        let content = sizes.amount.width + 2 * (spacing + sizes.chip.width)
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? content
        return CGSize(width: width,
                      height: max(sizes.amount.height, sizes.chip.height))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let sizes = measured(width: bounds.width, subviews)
        let left = bounds.midX - sizes.digitsCenter
        subviews[0].place(at: CGPoint(x: left, y: bounds.maxY), anchor: .bottomLeading,
                          proposal: ProposedViewSize(sizes.amount))
        let amountLine = min(sizes.amount.height, amountLineHeight)
        subviews[1].place(at: CGPoint(x: left + sizes.amount.width + spacing,
                                      y: bounds.maxY - max(amountLine, sizes.chip.height) / 2),
                          anchor: .leading, proposal: ProposedViewSize(sizes.chip))
    }

    private func measured(width: CGFloat?, _ subviews: Subviews) -> Measured {
        guard subviews.count == 2 else { return Measured() }
        let chip = subviews[1].sizeThatFits(.unspecified)
        let ideal = subviews[0].dimensions(in: .unspecified)
        // What follows the digits inside the amount: its cursor.
        let cursor = max(0, ideal.width - 2 * ideal[HorizontalAlignment.amountDigitsCenter])
        let room = width.map { max(0, $0 - 2 * (chip.width + spacing) - cursor) } ?? ideal.width
        let amountWidth = min(ideal.width.rounded(.up), room)
        let amount = subviews[0].dimensions(in: ProposedViewSize(width: amountWidth, height: nil))
        return Measured(amount: CGSize(width: amountWidth, height: amount.height),
                        digitsCenter: amount[HorizontalAlignment.amountDigitsCenter], chip: chip)
    }
}
