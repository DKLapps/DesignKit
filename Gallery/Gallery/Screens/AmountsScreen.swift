//
//  AmountsScreen.swift
//  DesignKit Gallery
//
//  Amounts & currency: entering an amount, the calculator, currencies, and every way an
//  amount is shown.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct AmountsScreen: View {
    static let title = "Amounts & Currency"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        FormattedAmountTextPage()
        LiveAmountTextPage()
        AmountInputPage()
        AmountDigitDisplayPage()
        CalculatorPage()
        CurrencyAmountInputPage()
        TransferRoutePage()
        QuickAmountChipsPage()
        SplitEditorPage()
        CurrencyPickerMenuPage()
        CurrencyListPage()
        CurrencyRowPage()
        ConvertedAmountPage()
        SpentBudgetTextPage()
        AmountPercentagePage()
        RedactableAmountPage()
    }
}

private struct FormattedAmountTextPage: View {
    @State private var amount = 1_234_567.89
    @State private var policy: AmountDisplayPolicy = .adaptive
    @State private var sign: AmountSign = .automatic
    @State private var unit = 0
    @State private var hidden = false
    @State private var negative = false
    @State private var state: SpecimenState = .content
    /// The amount's currency: the tenge, or the dollar of a case.
    @State private var currency = "KZT"

    private var currencyDisplay: AmountCurrencyDisplay {
        switch unit {
        case 1: return .code
        case 2: return .numberOnly
        default: return .symbol
        }
    }

    var body: some View {
        ComponentPage(
            name: "FormattedAmountText",
            summary: "An amount with its currency: grouped digits, decimals hidden when zero, the sign and the unit as you choose. Every amount in DesignKit is one.",
            apps: [.tenra],
            notes: [
                "Hidden amounts: .amountsHidden() above it turns it into •••• ₸.",
                "Loading: FormattedAmountTextSkeleton(font:width:).",
            ],
            code: amountCode,
            cases: amountCases
        ) {
            if state == .loading {
                FormattedAmountTextSkeleton(font: AppTypography.h1, width: 220)
            } else {
                FormattedAmountText(
                    amount: negative ? -amount : amount,
                    currency: currency,
                    fontSize: AppTypography.h1,
                    fontWeight: .bold,
                    color: AppColors.Text.primary,
                    policy: policy,
                    sign: sign,
                    currencyDisplay: currencyDisplay
                )
                .amountsHidden(hidden)
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Amount", value: $amount, in: 0...5_000_000, step: 0.01) {
                $0.formatted(.number.precision(.fractionLength(2)))
            }
            ToggleControl("Negative", isOn: $negative)
            ChoiceControl("Policy", selection: $policy, options: [("Full", .full), ("Adaptive", .adaptive), ("Compact", .compact)])
            ChoiceControl("Sign", selection: $sign, options: [("Auto", .automatic), ("Always", .always), ("Never", .never)])
            ChoiceControl("Unit", selection: $unit, options: [("Symbol", 0), ("Code", 1), ("Number", 2)])
            ToggleControl("Hidden", isOn: $hidden)
        }
    }

    /// The amount as the controls set it, the defaults left out; its skeleton while it loads.
    private var amountCode: String {
        if state == .loading {
            return SwiftCode.call("FormattedAmountTextSkeleton", [
                .labeled("font", "AppTypography.h1"),
                .number("width", 220, default: 100),
            ])
        }
        let unitCode: String
        switch unit {
        case 1: unitCode = ".code"
        case 2: unitCode = ".numberOnly"
        default: unitCode = ".symbol"
        }
        let text = SwiftCode.call("FormattedAmountText", [
            .labeled("amount", SwiftCode.number(negative ? -amount : amount)),
            .text("currency", currency),
            .labeled("fontSize", "AppTypography.h1"),
            .labeled("fontWeight", ".bold"),
            .labeled("color", "AppColors.Text.primary"),
            .option("policy", ".\(policy)", default: ".adaptive"),
            .option("sign", ".\(sign)", default: ".automatic"),
            .option("currencyDisplay", unitCode, default: ".symbol"),
        ])
        return hidden ? SwiftCode.modifier(text, "amountsHidden") : text
    }

    /// Amounts as the apps show them.
    private var amountCases: [SpecimenCase] {
        [
            SpecimenCase("Zero") {
                state = .content; amount = 0; negative = false; currency = "KZT"; policy = .adaptive
                sign = .automatic; unit = 0; hidden = false
            },
            SpecimenCase("Expense") {
                state = .content; amount = 12_500; negative = true; currency = "KZT"; policy = .adaptive
                sign = .automatic; unit = 0; hidden = false
            },
            SpecimenCase("Huge balance") {
                state = .content; amount = 4_875_320.5; negative = false; currency = "KZT"; policy = .compact
                sign = .automatic; unit = 0; hidden = false
            },
            SpecimenCase("Dollar income") {
                state = .content; amount = 249.99; negative = false; currency = "USD"; policy = .full
                sign = .always; unit = 1; hidden = false
            },
        ]
    }
}

private struct AmountInputPage: View {
    @State private var amount = "1250"
    @State private var size = 48.0

    var body: some View {
        ComponentPage(
            name: "AmountInput",
            summary: "An amount typed in large digits that animate as they change; the size shrinks to fit.",
            code: inputCode,
            cases: inputCases
        ) {
            AmountInput(amount: $amount, baseFontSize: size)
        } controls: {
            SliderControl("Font size", value: $size, in: 32...64, step: 2)
            TextControl("Amount", text: $amount)
        }
    }

    /// The field as the controls set it, the default size left out.
    private var inputCode: String {
        SwiftCode.call("AmountInput", [
            .labeled("amount", "$amount"),
            .number("baseFontSize", size, default: 56),
        ])
    }

    /// Amounts as people type them.
    private var inputCases: [SpecimenCase] {
        [
            SpecimenCase("Empty") { amount = ""; size = 48 },
            SpecimenCase("Cents") { amount = "19.99"; size = 48 },
            SpecimenCase("Huge amount") { amount = "125000000"; size = 48 },
            SpecimenCase("Small field") { amount = "1250"; size = 32 },
        ]
    }
}

private struct AmountDigitDisplayPage: View {
    @State private var raw = "1250.5"
    @State private var isFocused = true

    var body: some View {
        ComponentPage(
            name: "AmountDigitDisplay",
            summary: "The digits of an amount being typed, grouped, with a BlinkingCursor while focused: what AmountInput and the calculator draw.",
            code: digitsCode,
            cases: digitsCases
        ) {
            AmountDigitDisplay(rawAmount: raw, baseFontSize: 48, isFocused: isFocused)
        } controls: {
            ToggleControl("Focused (cursor)", isOn: $isFocused)
            TextControl("Digits", text: $raw)
        }
    }

    /// The digits as the controls set them, the defaults left out.
    private var digitsCode: String {
        SwiftCode.call("AmountDigitDisplay", [
            .text("rawAmount", raw),
            .number("baseFontSize", 48, default: 56),
            .flag("isFocused", isFocused),
        ])
    }

    /// Digits as people type them.
    private var digitsCases: [SpecimenCase] {
        [
            SpecimenCase("Nothing typed") { raw = ""; isFocused = true },
            SpecimenCase("Cents") { raw = "0.05"; isFocused = true },
            SpecimenCase("Huge amount") { raw = "125000000"; isFocused = false },
        ]
    }
}

private struct CalculatorPage: View {
    @State private var model = CalculatorInputModel(seed: "1250")
    @State private var size: CalculatorKeypad.Size = .regular

    var body: some View {
        ComponentPage(
            name: "CalculatorKeypad",
            summary: "A keypad with + − × ÷ that drives a CalculatorAmountDisplay above it; hold ⌫ to clear.",
            apps: [.tenra],
            canvas: .fill,
            notes: [
                "size: .compact: 44 pt keys instead of 54 (9.28.0), for a form that would not fit over the keypad on a smaller iPhone.",
            ],
            code: calculatorCode,
            cases: calculatorCases
        ) {
            VStack(spacing: AppSpacing.md) {
                CalculatorAmountDisplay(model: model, baseFontSize: 44)
                    .frame(maxWidth: .infinity)
                CalculatorKeypad(model: model, size: size)
            }
        } controls: {
            ChoiceControl("Size", selection: $size, options: [("Regular", .regular), ("Compact", .compact)])
            ActionControl("Reset to 1 250", systemImage: "arrow.counterclockwise") { model.seed("1250") }
            ActionControl("Clear", systemImage: "xmark.circle") { model.clear() }
        }
    }

    /// The display and the keypad over one model, as an amount sheet wires them.
    private var calculatorCode: String {
        let declaration = "@State private var calculator = "
            + SwiftCode.call("CalculatorInputModel", [.text("seed", "1250")])
        let display = SwiftCode.modifier(
            SwiftCode.call("CalculatorAmountDisplay", [
                .labeled("model", "calculator"),
                .number("baseFontSize", 44, default: 56),
            ]),
            "frame", [.labeled("maxWidth", ".infinity")]
        )
        let keypad = SwiftCode.call("CalculatorKeypad", [
            .labeled("model", "calculator"),
            .option("size", size == .compact ? ".compact" : ".regular", default: ".regular"),
        ])
        return declaration + "\n\n" + "VStack(spacing: AppSpacing.md)" + SwiftCode.closure(display + "\n" + keypad)
    }

    /// Amounts as people work them out.
    private var calculatorCases: [SpecimenCase] {
        [
            SpecimenCase("Empty") { model.clear() },
            SpecimenCase("Cents") { model.seed("19.99") },
            SpecimenCase("Huge amount") { model.seed("125000000") },
            SpecimenCase("Split a bill") {
                model.seed("18600"); model.tapOperator(.divide); model.tapDigit("3")
            },
        ]
    }
}

private struct CurrencyAmountInputPage: View {
    @State private var amount = "1250"
    @State private var currency = "USD"
    @State private var showsError = false
    /// The "≈" line's currency: the base currency (KZT, the same as leaving it out) or a
    /// euro card's.
    @State private var equivalentCurrency = "KZT"
    @State private var placement: CurrencyAmountInput.CurrencyPlacement = .below

    var body: some View {
        ComponentPage(
            name: "CurrencyAmountInput",
            summary: "An amount with its currency chip and, in another currency, ≈ the amount in the base currency or in an account's (equivalentCurrency).",
            since: "1.10.0",
            apps: [.tenra],
            notes: [
                "The ≈ line needs the app's DesignKitCurrencyConverter.",
                "With a EUR card, USD shows ≈ €; EUR, the card's own currency, shows ≈ ₸.",
                "currencyPlacement: .trailing: the chip beside the amount, about 48 pt shorter (9.28.0); the digits stay in the middle of the line, a long amount shrinks (9.31.0). Under the amount at accessibility text sizes."
            ],
            code: inputCode,
            cases: inputCases
        ) {
            CurrencyAmountInput(
                amount: $amount,
                currency: $currency,
                baseCurrency: "KZT",
                equivalentCurrency: equivalentCurrency,
                currencies: ["KZT", "USD", "EUR", "RUB"],
                errorMessage: showsError ? "Not enough on the account" : nil,
                currencyPlacement: placement
            )
        } controls: {
            ChoiceControl("Chip", selection: $placement, options: [("Below", .below), ("Beside", .trailing)])
            ChoiceControl("Currency", selection: $currency, options: [("KZT", "KZT"), ("USD", "USD"), ("EUR", "EUR")])
            ChoiceControl("≈ in", selection: $equivalentCurrency, options: [("Base currency", "KZT"), ("EUR card", "EUR")])
            ToggleControl("Error", isOn: $showsError)
        }
    }

    /// The field as the controls set it, the defaults left out.
    private var inputCode: String {
        SwiftCode.call("CurrencyAmountInput", [
            .labeled("amount", "$amount"),
            .labeled("currency", "$currency"),
            .text("baseCurrency", "KZT"),
            .option("equivalentCurrency", SwiftCode.string(equivalentCurrency), default: SwiftCode.string("KZT")),
            .labeled("currencies", SwiftCode.array(["KZT", "USD", "EUR", "RUB"].map { SwiftCode.string($0) })),
            showsError ? .text("errorMessage", "Not enough on the account") : nil,
            .option("currencyPlacement", placement == .trailing ? ".trailing" : ".below", default: ".below"),
        ])
    }

    /// Amounts as people enter them.
    private var inputCases: [SpecimenCase] {
        [
            SpecimenCase("Empty") {
                amount = ""; currency = "KZT"; equivalentCurrency = "KZT"; showsError = false
            },
            SpecimenCase("In dollars") {
                amount = "49.99"; currency = "USD"; equivalentCurrency = "KZT"; showsError = false
            },
            SpecimenCase("EUR card") {
                amount = "1250"; currency = "USD"; equivalentCurrency = "EUR"; showsError = false
            },
            SpecimenCase("Too much") {
                amount = "5000000"; currency = "KZT"; equivalentCurrency = "KZT"; showsError = true
            },
        ]
    }
}

private struct CurrencyPickerMenuPage: View {
    @State private var currency = "KZT"
    @State private var customizes = true

    var body: some View {
        ComponentPage(
            name: "CurrencyPickerMenu",
            summary: "The currency chip: a menu of the app's currencies, with “Customize…” at the end.",
            since: "1.10.0",
            apps: [.tenra],
            code: menuCode,
            cases: menuCases
        ) {
            CurrencyPickerMenu(selection: $currency, currencies: ["KZT", "USD", "EUR", "RUB"],
                               onCustomize: customizes ? {} : nil)
        } controls: {
            ToggleControl("Customize…", isOn: $customizes)
        }
    }

    /// The chip as the controls set it, without “Customize…” when it is off.
    private var menuCode: String {
        SwiftCode.call("CurrencyPickerMenu", [
            .labeled("selection", "$currency"),
            .labeled("currencies", SwiftCode.array(["KZT", "USD", "EUR", "RUB"].map { SwiftCode.string($0) })),
            customizes ? .labeled("onCustomize", "{ showsCurrencySettings = true }") : nil,
        ])
    }

    /// Chips as the apps set them.
    private var menuCases: [SpecimenCase] {
        [
            SpecimenCase("Tenge") { currency = "KZT"; customizes = true },
            SpecimenCase("Dollar") { currency = "USD"; customizes = true },
            SpecimenCase("Fixed list") { currency = "RUB"; customizes = false },
        ]
    }
}

private struct CurrencyListPage: View {
    @State private var currency = "KZT"

    var body: some View {
        ComponentPage(
            name: "CurrencyList",
            summary: "Every currency, popular ones first, with search; pushed from a currency chip.",
            since: "1.10.0",
            apps: [.tenra],
            code: listCode
        ) {
            NavigationLink {
                CurrencyList(selection: currency) { currency = $0 }
                    .navigationTitle("Currency")
            } label: {
                Text("Currency: \(currency)").filterChipStyle()
            }
            .buttonStyle(.plain)
        }
    }

    /// The list pushed from a currency chip; a pick sets the currency.
    private var listCode: String {
        let list = SwiftCode.modifier(
            SwiftCode.call("CurrencyList", [.labeled("selection", "currency")], trailing: "currency = $0"),
            "navigationTitle", [.text("Currency")]
        )
        return "NavigationLink {\n" + SwiftCode.indent(list) + "\n} label: {\n"
            + SwiftCode.indent("Text(currency)") + "\n}"
    }
}

private struct CurrencyRowPage: View {
    @State private var chosen: Set<String> = ["USD"]
    @State private var locksKZT = true

    private let currencies = [
        CurrencyInfo(code: "KZT", name: "Kazakhstani tenge", symbol: "₸"),
        CurrencyInfo(code: "USD", name: "US dollar", symbol: "$"),
        CurrencyInfo(code: "EUR", name: "Euro", symbol: "€"),
    ]

    var body: some View {
        ComponentPage(
            name: "CurrencyRow",
            summary: "One currency: the code over its name, the symbol and a check when chosen; a locked one (an account's own) is checked in grey. The row CurrencyList draws, for lists of the app's own.",
            since: "3.6.0",
            apps: [.tenra],
            canvas: .fill,
            notes: ["No padding of its own: a List insets it. Wrap it in a Button with .buttonStyle(.plain) to make it pick."],
            code: rowCode,
            cases: rowCases
        ) {
            VStack(spacing: AppSpacing.md) {
                ForEach(currencies) { currency in
                    let isLocked = locksKZT && currency.code == "KZT"
                    Button {
                        guard !isLocked else { return }
                        if chosen.contains(currency.code) { chosen.remove(currency.code) } else { chosen.insert(currency.code) }
                    } label: {
                        CurrencyRow(currency, isSelected: chosen.contains(currency.code), isLocked: isLocked)
                    }
                    .buttonStyle(.plain)
                }
            }
            .cardContentPadding()
            .cardStyle()
        } controls: {
            ToggleControl("KZT locked", isOn: $locksKZT)
        }
    }

    /// The rows as the controls set them: a tap picks, the account's own currency locked.
    private var rowCode: String {
        let row = SwiftCode.call("CurrencyRow", [
            .positional("currency"),
            .labeled("isSelected", "chosen.contains(currency.code)"),
            locksKZT ? .labeled("isLocked", "currency.code == accountCurrency") : nil,
        ])
        let button = "Button { toggle(currency.code) } label: {\n" + SwiftCode.indent(row) + "\n}"
        let plain = SwiftCode.modifier(button, "buttonStyle", [.positional(".plain")])
        return "ForEach(currencies) { currency in\n" + SwiftCode.indent(plain) + "\n}"
    }

    /// Choices as an account's currencies hold them.
    private var rowCases: [SpecimenCase] {
        [
            SpecimenCase("Account currency") { locksKZT = true; chosen = ["USD"] },
            SpecimenCase("Nothing chosen") { locksKZT = false; chosen = [] },
            SpecimenCase("All chosen") { locksKZT = false; chosen = ["KZT", "USD", "EUR"] },
        ]
    }
}

private struct ConvertedAmountPage: View {
    @State private var from = "USD"
    /// The amount converted: 100, or a case's.
    @State private var amount = 100.0

    var body: some View {
        ComponentPage(
            name: "ConvertedAmount",
            summary: "≈ an amount in another currency, converted by the app's DesignKitCurrencyConverter.",
            apps: [.tenra],
            notes: ["The Gallery sets a sample converter; without one the view shows nothing."],
            code: convertedCode,
            cases: convertedCases
        ) {
            ConvertedAmount(amount: amount, fromCurrency: from, toCurrency: "KZT",
                                fontSize: AppTypography.bodySmall, color: AppColors.Text.secondary)
        } controls: {
            ChoiceControl("From", selection: $from, options: [("USD", "USD"), ("EUR", "EUR"), ("RUB", "RUB")])
        }
    }

    /// The line as the controls set it.
    private var convertedCode: String {
        SwiftCode.call("ConvertedAmount", [
            .labeled("amount", SwiftCode.number(amount)),
            .text("fromCurrency", from),
            .text("toCurrency", "KZT"),
            .labeled("fontSize", "AppTypography.bodySmall"),
            .labeled("color", "AppColors.Text.secondary"),
        ])
    }

    /// Amounts in other currencies, as the apps convert them.
    private var convertedCases: [SpecimenCase] {
        [
            SpecimenCase("Subscription") { amount = 9.99; from = "USD" },
            SpecimenCase("Rent in euros") { amount = 1_250; from = "EUR" },
            SpecimenCase("Huge amount") { amount = 2_500_000; from = "RUB" },
        ]
    }
}

private struct SpentBudgetTextPage: View {
    @State private var spent = 185_000.0
    @State private var budget = 250_000.0

    var body: some View {
        ComponentPage(
            name: "SpentBudgetText",
            summary: "“Spent / budget” on one line.",
            apps: [.tenra],
            code: budgetCode,
            cases: budgetCases
        ) {
            SpentBudgetText(spent: spent, budget: budget, currency: "KZT")
        } controls: {
            SliderControl("Spent", value: $spent, in: 0...400_000, step: 1_000)
            SliderControl("Budget", value: $budget, in: 50_000...400_000, step: 1_000)
        }
    }

    /// The line as the controls set it, the default look left out.
    private var budgetCode: String {
        SwiftCode.call("SpentBudgetText", [
            .labeled("spent", SwiftCode.number(spent)),
            .labeled("budget", SwiftCode.number(budget)),
            .text("currency", "KZT"),
        ])
    }

    /// Budgets as a month goes.
    private var budgetCases: [SpecimenCase] {
        [
            SpecimenCase("Nothing spent") { spent = 0; budget = 250_000 },
            SpecimenCase("On the limit") { spent = 250_000; budget = 250_000 },
            SpecimenCase("Over budget") { spent = 312_000; budget = 250_000 },
        ]
    }
}

private struct AmountPercentagePage: View {
    @State private var percentage = 42.0

    var body: some View {
        ComponentPage(
            name: "AmountPercentage",
            summary: "An amount with its share under it: the trailing side of a breakdown row.",
            code: shareCode,
            cases: shareCases
        ) {
            AmountPercentage(amount: 42_000, currency: "KZT", percentage: percentage)
        } controls: {
            SliderControl("Share", value: $percentage, in: 0...100, step: 1) { "\(Int($0))%" }
        }
    }

    /// The amount and its share as the control sets it.
    private var shareCode: String {
        SwiftCode.call("AmountPercentage", [
            .labeled("amount", SwiftCode.number(42_000)),
            .text("currency", "KZT"),
            .labeled("percentage", SwiftCode.number(percentage)),
        ])
    }

    /// Shares as a breakdown shows them.
    private var shareCases: [SpecimenCase] {
        [
            SpecimenCase("Nothing") { percentage = 0 },
            SpecimenCase("A sliver") { percentage = 0.4 },
            SpecimenCase("All of it") { percentage = 100 },
        ]
    }
}

private struct RedactableAmountPage: View {
    @State private var isLoading = false
    @State private var hidden = false

    var body: some View {
        ComponentPage(
            name: "RedactableAmount",
            summary: "A card's total that shows a skeleton line of its own width while it loads.",
            since: "1.7.0",
            apps: [.tenra],
            code: totalCode,
            cases: totalCases
        ) {
            RedactableAmount(amount: 2_450_000, currency: "KZT", isLoading: isLoading)
                .amountsHidden(hidden)
        } controls: {
            ToggleControl("Loading", isOn: $isLoading)
            ToggleControl("Hidden", isOn: $hidden)
        }
    }

    /// The total as the controls set it.
    private var totalCode: String {
        let total = SwiftCode.call("RedactableAmount", [
            .labeled("amount", SwiftCode.number(2_450_000)),
            .text("currency", "KZT"),
            .labeled("isLoading", isLoading ? "true" : "false"),
        ])
        return hidden ? SwiftCode.modifier(total, "amountsHidden") : total
    }

    /// A card's total as it loads and hides.
    private var totalCases: [SpecimenCase] {
        [
            SpecimenCase("Loading") { isLoading = true; hidden = false },
            SpecimenCase("Loaded") { isLoading = false; hidden = false },
            SpecimenCase("Hidden") { isLoading = false; hidden = true },
        ]
    }
}

#Preview { NavigationStack { AmountsScreen() } }

/// An amount that rolls up on its first appearance and flashes the direction of a change (2.3.0).
private struct LiveAmountTextPage: View {
    @State private var amount = 1_284_500.0
    @State private var replay = 0
    @State private var rollsUp = true
    @State private var flashes = true
    @State private var hidden = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "LiveAmountText",
            summary: "A hero amount that arrives and changes visibly: the digits roll up from zero when it first appears, and a change flashes green (up) or red (down) while the digits roll to the new value.",
            since: "2.3.0",
            apps: [.tenra],
            notes: [
                "Built on FormattedAmountText, whose digits already roll; no timers. Hidden amounts stay hidden.",
                "Loading: LiveAmountTextSkeleton (the FormattedAmountText line). With SkeletonReveal the amount comes into focus, then rolls up.",
                "Under Reduce Motion the amount is simply there and changes without a flash.",
            ],
            code: liveCode,
            cases: liveCases
        ) {
            SkeletonReveal(isLoading: state == .loading) {
                LiveAmountText(
                    amount: amount,
                    currency: "KZT",
                    fontSize: AppTypography.h1,
                    fontWeight: .bold,
                    rollsUpOnAppear: rollsUp,
                    flashesChanges: flashes
                )
                .amountsHidden(hidden)
                .id(replay)
            } skeleton: {
                LiveAmountTextSkeleton(font: AppTypography.h1, width: 220)
            }
        } controls: {
            StateControl(state: $state)
            ActionControl("Income +45 000", systemImage: "arrow.up") { amount += 45_000 }
            ActionControl("Expense −12 300", systemImage: "arrow.down") { amount -= 12_300 }
            ActionControl("Replay the roll-up", systemImage: "arrow.counterclockwise") { replay += 1 }
            ToggleControl("Rolls up on appear", isOn: $rollsUp)
            ToggleControl("Flashes changes", isOn: $flashes)
            ToggleControl("Hidden", isOn: $hidden)
        }
    }

    /// The amount as the controls set it, the defaults left out; its skeleton while it loads.
    private var liveCode: String {
        if state == .loading {
            return SwiftCode.call("LiveAmountTextSkeleton", [
                .labeled("font", "AppTypography.h1"),
                .number("width", 220, default: 100),
            ])
        }
        let text = SwiftCode.call("LiveAmountText", [
            .labeled("amount", SwiftCode.number(amount)),
            .text("currency", "KZT"),
            .labeled("fontSize", "AppTypography.h1"),
            .labeled("fontWeight", ".bold"),
            .flag("rollsUpOnAppear", rollsUp, default: true),
            .flag("flashesChanges", flashes, default: true),
        ])
        return hidden ? SwiftCode.modifier(text, "amountsHidden") : text
    }

    /// Balances as a hero shows them, each arriving anew.
    private var liveCases: [SpecimenCase] {
        [
            SpecimenCase("Zero") {
                state = .content; amount = 0; rollsUp = true; flashes = true; hidden = false; replay += 1
            },
            SpecimenCase("Huge balance") {
                state = .content; amount = 125_000_000; rollsUp = true; flashes = true; hidden = false; replay += 1
            },
            SpecimenCase("Overdrawn") {
                state = .content; amount = -48_300; rollsUp = true; flashes = true; hidden = false; replay += 1
            },
            SpecimenCase("Still") {
                state = .content; amount = 1_284_500; rollsUp = false; flashes = false; hidden = false; replay += 1
            },
        ]
    }
}

private struct TransferRoutePage: View {
    @State private var swapped = false
    @State private var canSwap = true
    @State private var toPerson = false
    @State private var canPick = true
    @State private var state: SpecimenState = .content

    private var account: TransferRoute.Endpoint {
        .init(title: "Kaspi Gold", iconSource: .sfSymbol("creditcard.fill"), amount: 412_300, currency: "KZT")
    }

    private var other: TransferRoute.Endpoint {
        toPerson
            ? .init(title: "Dana Akhmetova", caption: "Halyk •• 0932")
            : .init(title: "Savings", iconSource: .sfSymbol("banknote.fill"), amount: 1_250_000, currency: "KZT")
    }

    var body: some View {
        ComponentPage(
            name: "TransferRoute · TransferSwapButton",
            summary: "The two ends of a transfer side by side, each with its icon, name and balance, and a round button between them that swaps them.",
            since: "9.19.0",
            apps: [.tenra],
            notes: [
                "onSwap: swaps the ends in the app; the button turns half a turn and taps. Without it the middle is an arrow.",
                "TransferSwapButton { }: the round button on its own (9.28.0), for two ends one above the other: in the header of the second one, trailing.",
                "onSelectFrom:, onSelectTo: an end becomes a button with a chevron, to pick another account (9.25.0).",
                "An end without an icon shows the name's avatar; without a balance, its caption (a card's digits, a person's bank).",
            ],
            dos: [
                "Put it above the amount of a transfer, with QuickAmountChips under the amount.",
            ],
            donts: [
                "Don't use it for a payment to a shop: one end is enough there.",
            ],
            anatomy: [
                "From: icon, name, balance or caption (`from:`)",
                "Middle: the swap button (`onSwap:`) or an arrow",
                "To: icon, name, balance or caption (`to:`)",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                TransferRouteSkeleton()
            } else {
                TransferRoute(from: swapped ? other : account, to: swapped ? account : other,
                              onSwap: canSwap ? { swapped.toggle() } : nil,
                              onSelectFrom: canPick ? {} : nil,
                              onSelectTo: canPick ? { toPerson.toggle() } : nil)
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Can swap", isOn: $canSwap)
            ToggleControl("Can pick", isOn: $canPick)
            ToggleControl("To a person", isOn: $toPerson)
        }
    }

    private var code: String {
        if state == .loading {
            return SwiftCode.call("TransferRouteSkeleton")
        }
        return SwiftCode.call("TransferRoute", [
            .labeled("from", "from"),
            .labeled("to", "to"),
            canSwap ? SwiftCode.Argument.labeled("onSwap", "{ swap(&from, &to) }") : nil,
            canPick ? SwiftCode.Argument.labeled("onSelectFrom", "{ picks = .from }") : nil,
            canPick ? SwiftCode.Argument.labeled("onSelectTo", "{ picks = .to }") : nil,
        ])
    }

    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Between my accounts") {
                toPerson = false; canSwap = true; swapped = false; state = .content
            },
            SpecimenCase("To a person") {
                toPerson = true; canSwap = false; swapped = false; state = .content
            },
        ]
    }
}

private struct QuickAmountChipsPage: View {
    @State private var amount: Double?
    @State private var showsAll = true
    @State private var balance = 412_300.0

    var body: some View {
        ComponentPage(
            name: "QuickAmountChips",
            summary: "Ready amounts in a row under an amount being typed, and “All” for the whole balance.",
            since: "9.19.0",
            notes: [
                "maximum: adds “All” and dims the amounts above it.",
                "selection: shows the chip of the amount now typed as selected.",
            ],
            dos: [
                "Offer three or four round amounts the person often sends.",
            ],
            donts: [
                "Don’t put more than four and “All”: past one line they stop being quick.",
            ],
            code: code,
            cases: cases
        ) {
            VStack(spacing: AppSpacing.lg) {
                FormattedAmountText(amount: amount ?? 0, currency: "KZT", fontSize: AppTypography.h1)
                QuickAmountChips([5_000, 10_000, 20_000], currency: "KZT", maximum: showsAll ? balance : nil,
                                 selection: amount) { amount = $0 }
            }
        } controls: {
            ToggleControl("All", isOn: $showsAll)
            SliderControl("Balance", value: $balance, in: 1_000...500_000, step: 1_000)
        }
    }

    private var code: String {
        SwiftCode.call("QuickAmountChips", [
            .positional("[5_000, 10_000, 20_000]"),
            .text("currency", "KZT"),
            showsAll ? SwiftCode.Argument.labeled("maximum", "balance") : nil,
            .labeled("selection", "amount"),
        ], trailing: "amount = $0")
    }

    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Plenty on the card") {
                balance = 412_300; showsAll = true; amount = nil
            },
            SpecimenCase("Only 12 000 left") {
                balance = 12_000; showsAll = true; amount = nil
            },
        ]
    }
}

private struct SplitEditorPage: View {
    @State private var total = 12_400.0
    @State private var mode: SplitMode = .equal
    @State private var people = SplitEditorPage.three
    @State private var state: SpecimenState = .content

    private static let three = [
        SplitParticipant(id: "you", name: "You", caption: "Paid"),
        SplitParticipant(id: "alex", name: "Alex Kim", caption: "Owes you"),
        SplitParticipant(id: "dana", name: "Dana Akhmetova", caption: "Owes you"),
    ]

    var body: some View {
        ComponentPage(
            name: "SplitEditor",
            summary: "Splitting a bill: the total, Equally or By amount, and a row for each person with their share. Equally shares the total among those ticked, to the cent; by amount, − and + set each share and a line says what is left.",
            since: "9.19.0",
            notes: [
                "participants: and mode: are bindings; the editor writes the shares into the participants.",
                "Equally, the odd cents go to the first people (fractionDigits: 0 for whole tenge). SplitMath does the same sums for the app.",
                "By amount, step: is what − and + change a share by.",
            ],
            dos: [
                "Show who paid with a caption (“Paid”), and the others with “Owes you”.",
            ],
            donts: [
                "Don't let the person send requests while something is left or over: check SplitMath.remainder.",
            ],
            anatomy: [
                "Total: the bill (`total:`)",
                "Status: what is left or over by, or a tick when all is shared",
                "Mode: Equally or By amount (`mode:`)",
                "Rows: avatar, name, caption, share, and a tick (equally) or − and + (by amount) (`participants:`)",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                SplitEditorSkeleton(rows: people.count)
            } else {
                SplitEditor(total: total, currency: "KZT", participants: $people, mode: $mode, step: 500,
                            fractionDigits: 0)
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Total", value: $total, in: 1_000...50_000, step: 100)
        }
    }

    private var code: String {
        if state == .loading {
            return SwiftCode.call("SplitEditorSkeleton", [.number("rows", Double(people.count), default: 3)])
        }
        return SwiftCode.call("SplitEditor", [
            .labeled("total", SwiftCode.number(total)),
            .text("currency", "KZT"),
            .labeled("participants", "$people"),
            .labeled("mode", "$mode"),
            .number("step", 500, default: 100),
            .number("fractionDigits", 0, default: 2),
        ])
    }

    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Dinner for three") {
                total = 12_400; people = Self.three; mode = .equal; state = .content
            },
            SpecimenCase("Taxi for two") {
                total = 3_100
                people = [SplitParticipant(id: "you", name: "You", caption: "Paid"),
                          SplitParticipant(id: "alex", name: "Alex Kim", caption: "Owes you")]
                mode = .equal; state = .content
            },
            SpecimenCase("Shares by hand") {
                total = 12_400
                people = [SplitParticipant(id: "you", name: "You", caption: "Paid", amount: 5_000),
                          SplitParticipant(id: "alex", name: "Alex Kim", caption: "Owes you", amount: 4_000),
                          SplitParticipant(id: "dana", name: "Dana Akhmetova", caption: "Owes you", amount: 2_000)]
                mode = .amount; state = .content
            },
        ]
    }
}
