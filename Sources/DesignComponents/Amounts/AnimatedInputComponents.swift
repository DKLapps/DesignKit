//
//  AnimatedInputComponents.swift
//  Tenra
//
//  Created: Phase 16 - AnimatedHeroInput
//
//  Shared building blocks for animated text/amount input:
//  - BlinkingCursor: blinking insertion point indicator
//  - AmountDigitDisplay: animated amount display with .numericText() transition
//  - AmountInput: self-contained amount input (display + hidden TextField + focus)
//

import SwiftUI
import DesignTokens
import DesignSupport

// MARK: - BlinkingCursor

/// Animated blinking cursor shown when input is focused.
public struct BlinkingCursor: View {
    var height: CGFloat = 36

    public init(height: CGFloat = 36) {
        self.height = height
    }

    @State private var opacity: Double = 1.0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public var body: some View {
        Rectangle()
            .fill(AppColors.Text.primary)
            .frame(width: 2, height: height)
            .opacity(opacity)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) {
                    opacity = 0.0
                }
            }
            .onDisappear {
                opacity = 1.0
            }
    }
}

// MARK: - AmountDigitDisplay

extension HorizontalAlignment {
    /// The middle of an amount's digits, its cursor left out: what `CurrencyAmountInput` puts on
    /// the middle of its line when the currency chip stands beside the amount.
    private enum AmountDigitsCenter: AlignmentID {
        static func defaultValue(in context: ViewDimensions) -> CGFloat { context[HorizontalAlignment.center] }
    }

    static let amountDigitsCenter = HorizontalAlignment(AmountDigitsCenter.self)
}

/// Animated amount display using a single `Text` with `.numericText()` transition.
///
/// Font sizing handled by `.minimumScaleFactor(0.3)` — no manual `@State` font size,
/// no measurement mismatch, no animation conflicts. SwiftUI handles sizing internally
/// as part of Text rendering in the same render pass as the content transition.
///
/// Visual grouping via `AttributedString.kern` — NOT space characters.
/// `.numericText()` does positional character diffing. Spaces in the string shift
/// positions on grouping change ("1 234" → "12 345"), causing multiple digits to animate.
/// Kern is a styling attribute, invisible to `.numericText()` — the string stays "12345"
/// but renders as "12 345". Only the actual typed/deleted digit animates.
public struct AmountDigitDisplay: View {
    let rawAmount: String
    var baseFontSize: CGFloat = 56
    var color: Color = AppColors.Text.primary
    var isFocused: Bool = false
    var cursorHeight: CGFloat = 36

    public init(rawAmount: String, baseFontSize: CGFloat = 56, color: Color = AppColors.Text.primary, isFocused: Bool = false, cursorHeight: CGFloat = 36) {
        self.rawAmount = rawAmount
        self.baseFontSize = baseFontSize
        self.color = color
        self.isFocused = isFocused
        self.cursorHeight = cursorHeight
    }

    /// Clean digit string — no space characters, stable positions for `.numericText()`.
    /// Preserves leading minus for negative amounts.
    ///
    /// Trailing-zero fractional parts must be stripped at the binding source via
    /// `AmountInputFormatting.bindingString(for:)`, NOT here — stripping in the
    /// display would desync the visible string from the underlying TextField
    /// binding and make the first delete-key presses appear to do nothing.
    private var displayAmount: String {
        let cleaned = AmountInputFormatting.cleanAmountString(rawAmount)
        if cleaned.isEmpty || cleaned == "-" { return "0" }
        guard let decimal = Decimal(string: cleaned), decimal != 0 else { return "0" }
        return cleaned
    }

    /// Attributed string with kern at group boundaries for visual digit grouping.
    /// Kern scales with `.minimumScaleFactor` since it's part of the text render pass.
    private var attributedDisplay: AttributedString {
        let live = AmountInputFormatting.liveDisplay(for: rawAmount)
        var result = AttributedString(live.text)
        let groupKern = baseFontSize * 0.25
        for offset in live.kernAfter {
            let start = result.index(result.startIndex, offsetByCharacters: offset)
            let end = result.index(afterCharacter: start)
            result[start..<end].kern = groupKern
        }
        return result
    }

    public var body: some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            HStack(spacing: AppSpacing.xs) {
                Text(attributedDisplay)
                    .font(AppTypography.numbers(.custom(AppTypography.fontFamily, size: baseFontSize).weight(.bold)))
                    .contentTransition(.numericText())
                    .foregroundStyle(color)
                    .animation(AppAnimation.contentSpring, value: displayAmount)
                    .lineLimit(1)
                    .minimumScaleFactor(0.3)
                    .alignmentGuide(.amountDigitsCenter) { $0[HorizontalAlignment.center] }

                // Render the cursor ONLY while focused. Previously it stayed mounted
                // and was hidden with `.opacity(isFocused ? 1 : 0)`, but BlinkingCursor's
                // internal `.repeatForever` opacity animation kept running and fought the
                // parent opacity, so the cursor never visually settled to hidden on blur.
                // Removing it from the hierarchy tears the animation down (onDisappear).
                if isFocused {
                    BlinkingCursor(height: cursorHeight)
                        .transition(.opacity.animation(.easeInOut(duration: 0.15)))
                }
            }
            Spacer(minLength: 0)
        }
    }
}

// MARK: - AmountInput

/// Self-contained amount input: animated display + hidden TextField + focus management.
///
/// Replaces both `AmountInputView`'s core and the old `AnimatedAmountInput`.
/// `AmountInputView` wraps this with currency selector, conversion display, and error.
/// `EditableHero` uses this directly.
///
/// Usage:
/// ```swift
/// // Transaction form (auto-focus, copy/paste)
/// AmountInput(amount: $amount, autoFocus: true, showContextMenu: true)
///
/// // Hero section (custom size, placeholder color)
/// AmountInput(amount: $balance, baseFontSize: 48, placeholderColor: AppColors.Text.tertiary)
/// ```
public struct AmountInput: View {
    @Binding var amount: String
    var baseFontSize: CGFloat = 56
    var color: Color = AppColors.Text.primary
    /// Color when amount is empty/zero. When nil, uses `color`.
    var placeholderColor: Color? = nil
    var cursorHeight: CGFloat = 36
    var autoFocus: Bool = false
    var showContextMenu: Bool = false
    var onAmountChange: ((String) -> Void)? = nil

    public init(amount: Binding<String>, baseFontSize: CGFloat = 56, color: Color = AppColors.Text.primary, placeholderColor: Color? = nil, cursorHeight: CGFloat = 36, autoFocus: Bool = false, showContextMenu: Bool = false, onAmountChange: ((String) -> Void)? = nil) {
        self._amount = amount
        self.baseFontSize = baseFontSize
        self.color = color
        self.placeholderColor = placeholderColor
        self.cursorHeight = cursorHeight
        self.autoFocus = autoFocus
        self.showContextMenu = showContextMenu
        self.onAmountChange = onAmountChange
    }

    @FocusState private var isFocused: Bool

    private var isPlaceholder: Bool {
        amount.isEmpty || amount == "0"
    }

    private var effectiveColor: Color {
        if let placeholderColor, isPlaceholder { return placeholderColor }
        return color
    }

    public var body: some View {
        VStack(spacing: 0) {
            Button {
                HapticManager.light()
                isFocused = true
            } label: {
                AmountDigitDisplay(
                    rawAmount: amount,
                    baseFontSize: baseFontSize,
                    color: effectiveColor,
                    isFocused: isFocused,
                    cursorHeight: cursorHeight
                )
            }
            .buttonStyle(.plain)
            .contextMenu(showContextMenu ? ContextMenu {
                Button {
                    UIPasteboard.general.string = amount.isEmpty ? "0" : amount
                } label: {
                    Label(String(localized: "button.copy"), symbol: "doc.on.doc")
                }

                if UIPasteboard.general.hasStrings {
                    Button {
                        pasteAmount()
                    } label: {
                        Label(String(localized: "button.paste"), symbol: "doc.on.clipboard")
                    }
                }
            } : nil)

            // Hidden TextField — actual input source
            TextField("", text: $amount)
                .keyboardType(.decimalPad)
                .focused($isFocused)
                .opacity(0)
                .frame(height: 0)
                .onChange(of: amount) { _, newValue in
                    onAmountChange?(newValue)
                }
        }
        .task {
            guard autoFocus else { return }
            await Task.yield()
            isFocused = true
        }
    }

    private func pasteAmount() {
        guard let clipboardText = UIPasteboard.general.string else { return }
        let cleaned = AmountInputFormatting.cleanPastedAmount(clipboardText)
        guard !cleaned.isEmpty, Double(cleaned) != nil else { return }
        amount = cleaned
    }
}
