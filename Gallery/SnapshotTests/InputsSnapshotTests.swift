//
//  InputsSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  Pickers, chips, rating input, text fields, tags, the message composer, search suggestions,
//  the calculator keypad, amount text, action buttons. Nothing is focused.
//

import SwiftUI
import Testing
import DesignTokens
import DesignSupport
import DesignComponents

extension ComponentSnapshots {
    @MainActor
    @Suite("Inputs")
    struct Inputs {
        @Test func pickers() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    SegmentedPicker(
                        title: "Period",
                        selection: .constant("month"),
                        options: [(label: "Week", value: "week"), (label: "Month", value: "month"), (label: "Year", value: "year")]
                    )
                    ChipPicker("Weather", options: ["Sunny", "Cloudy", "Rain"], selection: .constant(Optional("Cloudy"))) { $0 }
                    ChipPicker(
                        options: ["Lake", "River", "Camp"],
                        selection: .constant(Set(["Lake", "Camp"])),
                        systemImage: { _ in "drop" }
                    ) { $0 }
                    RatingPicker(rating: .constant(3))
                }
                .frame(maxWidth: .infinity, alignment: .leading),
                appearances: [.light, .dark, .largeText]
            )
        }

        @Test func textFieldsAndTags() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    FormTextField(text: .constant(""), placeholder: "Place name")
                    FormTextField(text: .constant("Big Almaty Lake"), placeholder: "Place name", helpText: "Shown on the map")
                    FormTextField(text: .constant("-5"), placeholder: "Amount", errorMessage: "Amount must be positive")
                    TagInput("Add a tag", tags: .constant(["Pike", "Early morning"]), suggestions: ["Perch", "Night"])
                }
            )
        }

        /// One composer per snapshot: three glass fields stacked in one picture settled in one of
        /// two layouts from run to run (October 2026), half a pixel apart.
        /// 4.6.0: the person's message, the other side's, and one that was not sent.
        @Test func messageBubbles() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.md) {
                    MessageBubble("How much did I spend on cafés this month?")
                    MessageBubble("Here is October so far, a little calmer than September.", role: .incoming)
                    MessageBubble("And on taxis?", failure: "No connection") {}
                }
                .frame(width: 360),
                appearances: [.light, .dark, .largeText]
            )
        }

        /// 8.9.0: a reply in Markdown (a heading, a paragraph with bold, a list, a note), the
        /// person's message with its state under it, a day and an event across the conversation.
        /// No times: they would change from run to run.
        @Test func conversation() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.md) {
                    ConversationDivider(date: .now)
                    MessageBubble("How much did I spend on cafés?", status: .read)
                    MessageBubble(markdown: """
                    ## October so far
                    You spent **42,300 ₸** on cafés.
                    - Coffee: 18,400 ₸
                    - Lunch out: 23,900 ₸
                    > Most of it on weekdays.
                    """)
                    ConversationDivider("Ten changed the October budget", systemImage: "pencil")
                    MessageBubble("Thanks!", status: .sending)
                }
                .frame(width: 360),
                appearances: [.light, .dark, .largeText]
            )
        }

        /// 9.2.0: a reply with inline tokens (capsules for categories, a value, changes, an
        /// action) on the line's baseline, in a bubble and in an article.
        @Test func inlineTokens() async {
            let reply = """
            In November [spending](t:value) was [12%](t:down) lower than October.

            A third went to [Groceries](t:groceries), then [Utilities](t:utilities). [Cafés](t:cafes) grew the most: [31%](t:up). Ahead: [3 payments](t:payments). An [ordinary link](https://example.com) stays a link.
            """
            let resolve: (URL) -> InlineToken? = { url in
                switch url.absoluteString {
                case "t:value": .value("243,700 ₸")
                case "t:down": .trend("12%", direction: .down, color: AppColors.Status.positive)
                case "t:up": .trend("31%", direction: .up, color: AppColors.Status.negative)
                case "t:groceries": .chip("Groceries", symbol: "cart", tint: .green)
                case "t:utilities": .chip("Utilities", symbol: "house", tint: .orange)
                case "t:cafes": .chip("Cafés", symbol: "cup.and.saucer", tint: .pink)
                case "t:payments": .link("3 payments")
                default: nil
                }
            }
            // One component per snapshot: both together at large text outgrow the screen.
            await assertComponentSnapshot(
                MessageBubble(markdown: reply)
                    .inlineTokens(resolve)
                    .frame(width: 360),
                named: "bubble",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                ArticleBody(ArticleBody.Block.parse(markdown: reply))
                    .inlineTokens(resolve)
                    .frame(width: 360),
                named: "article",
                appearances: [.light, .dark]
            )
        }

        /// 8.27.0: an assistant's steps while it works (the last one running), opened with a
        /// failed step and the skipped one after it, and folded under its title.
        @Test func actionLog() async {
            let working: [ActionLog.Step] = [
                .init(id: "spending", "Looked at spending", detail: "October, 214 expenses", systemImage: "chart.pie"),
                .init(id: "compare", "Compared with September", detail: "Cafés up 18 %", systemImage: "arrow.left.arrow.right"),
                .init(id: "budget", "Checked the café budget", systemImage: "gauge.with.needle", status: .running),
            ]
            var failed = working
            failed[2].status = .failed
            failed[2].detail = "The budget could not be saved. Try again."
            failed.append(.init(id: "reply", "Wrote the answer", systemImage: "text.bubble", status: .skipped))
            let done = failed.map { step -> ActionLog.Step in
                var step = step
                step.status = .done
                return step
            }
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    ActionLog(working)
                    ActionLog(failed, isExpanded: .constant(true))
                    ActionLog(done, title: "What Ten did")
                }
                .frame(width: 360),
                appearances: [.light, .dark, .largeText]
            )
        }

        /// 4.6.0: prompts in one row and wrapped.
        @Test func suggestionChips() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    SuggestionChips(["Compare with September", "Where can I save?"]) { _ in }
                    SuggestionChips(["Show my subscriptions", "How are my budgets?", "What did I spend most on?"], systemImage: "sparkles", layout: .wrap) { _ in }
                }
                .frame(width: 360, alignment: .leading),
                appearances: [.light, .dark]
            )
        }

        @Test func messageComposer() async {
            await assertComponentSnapshot(
                MessageComposer(text: .constant(""), placeholder: "Add a comment…") {},
                named: "empty"
            )
            await assertComponentSnapshot(
                MessageComposer(
                    text: .constant("Same here, thin ice up north"),
                    placeholder: "Reply…",
                    quote: MessageQuote(title: "Replying to Aida", text: "Was anyone on the lake this weekend?"),
                    errorMessage: "No connection. Try again.",
                    onCancelQuote: {}
                ) {},
                named: "reply",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                MessageComposer(text: .constant(""), placeholder: "Sign in to comment") {}
                    .disabled(true),
                named: "disabled"
            )
            // limit: (4.1.0): the count over the field from 80%, red and no sending over it.
            await assertComponentSnapshot(
                MessageComposer(text: .constant("Thin ice up north, stay off it."), placeholder: "Add a comment…",
                                limit: 36) {},
                named: "nearLimit"
            )
            await assertComponentSnapshot(
                MessageComposer(text: .constant("Thin ice up north, stay off the lake this week."),
                                placeholder: "Add a comment…", limit: 36) {},
                named: "overLimit"
            )
            // 4.8.0: the attach slot and the microphone while the text is blank; the send button
            // comes back with text.
            await assertComponentSnapshot(
                MessageComposer(
                    text: .constant(""),
                    placeholder: "Ask about your money…",
                    leading: { MessageComposerAccessory(systemImage: "paperclip") },
                    onVoice: {}
                ) {},
                named: "accessories",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                MessageComposer(
                    text: .constant("How much did I spend on cafes?"),
                    placeholder: "Ask about your money…",
                    leading: { MessageComposerAccessory(systemImage: "paperclip") },
                    onVoice: {}
                ) {},
                named: "accessoriesWithText"
            )
        }

        /// FormTextField(limit:) (4.1.0): the count beside the help line from 80% of the limit,
        /// red over it.
        @Test func textFieldCounters() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    FormTextField(text: .constant("Big Almaty Lake, north"), placeholder: "Place name",
                                  helpText: "Shown on the map", limit: 24)
                    FormTextField(text: .constant("Big Almaty Lake, the north shore"), placeholder: "Place name",
                                  limit: 24)
                },
                appearances: [.light, .dark, .largeText]
            )
        }

        /// The lines under a search field (3.5.0): recent queries and suggestions, the typed
        /// part in bold, the ↖ fill button, under the sections' compact headers.
        @Test func searchSuggestions() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    SectionHeader("Recent") {
                        // As `.dsSearchSuggestions` draws it: in the accent (5.2.0).
                        Button("Clear") {}
                            .buttonStyle(.borderless)
                            .tint(AppColors.accent)
                    }
                    SearchSuggestionRow.recent("Kapchagay", highlighting: "ka") {}
                    SearchSuggestionRow.recent("pike") {}
                    SectionHeader("Suggestions")
                        .padding(.top, AppSpacing.sm)
                    SearchSuggestionRow(
                        "Kaindy Lake",
                        subtitle: "Lake · 280 km",
                        icon: .sfSymbol("drop.fill"),
                        tint: AppColors.accent,
                        highlighting: "ka"
                    ) {}
                    SearchSuggestionRow(
                        "Kapchagay Reservoir",
                        subtitle: "Reservoir · 70 km",
                        icon: .sfSymbol("water.waves"),
                        tint: AppColors.accent,
                        highlighting: "ka"
                    ) {}
                    SearchSuggestionRow("Coffee", subtitle: "Category", icon: .sfSymbol("cup.and.saucer.fill"),
                                        tint: AppColors.Status.warning, highlighting: "co")
                }
                .padding(AppSpacing.lg)
                .cardStyle(),
                appearances: [.light, .dark, .largeText]
            )
        }

        /// CurrencyRow (3.6.0): chosen in the accent, locked in grey, not chosen.
        @Test func currencyRows() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.md) {
                    CurrencyRow(CurrencyInfo(code: "KZT", name: "Kazakhstani tenge", symbol: "₸"),
                                isSelected: true, isLocked: true)
                    CurrencyRow(CurrencyInfo(code: "USD", name: "US dollar", symbol: "$"), isSelected: true)
                    CurrencyRow(CurrencyInfo(code: "EUR", name: "Euro", symbol: "€"), isSelected: false)
                }
                .cardContentPadding()
                .cardStyle(),
                appearances: [.light, .dark, .largeText]
            )
        }

        @Test func calculatorKeypad() async {
            await assertComponentSnapshot(
                CalculatorKeypad(model: CalculatorInputModel(seed: "1250"))
            )
        }

        @Test func currencyInputs() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.lg) {
                    CurrencyPickerMenu(selection: .constant("KZT"), currencies: ["KZT", "USD"])
                    // The calculator's display (no cursor); the base currency, so no ≈ line.
                    CurrencyAmountInput(
                        amount: .constant("1250"),
                        currency: .constant("KZT"),
                        baseCurrency: "KZT",
                        currencies: ["KZT", "USD"],
                        errorMessage: "Not enough on the account",
                        calculatorModel: CalculatorInputModel(seed: "1250")
                    )
                }
                .frame(maxWidth: .infinity),
                appearances: [.light, .dark, .largeText]
            )
        }

        /// The chip beside the amount (9.28.0), the digits in the middle of the line: an empty one,
        /// one with an expression above it, and one so long that it shrinks (under it at the
        /// accessibility size); then the compact keypad.
        @Test func trailingCurrencyAndCompactKeypad() async {
            let sum = CalculatorInputModel(seed: "1250")
            sum.tapOperator(.add)
            sum.tapDigit("5")
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.lg) {
                    ForEach([CalculatorInputModel(seed: ""), sum, CalculatorInputModel(seed: "125000000.55")], id: \.expression) { model in
                        CurrencyAmountInput(
                            amount: .constant(model.amountText),
                            currency: .constant("KZT"),
                            baseCurrency: "KZT",
                            currencies: ["KZT", "USD"],
                            calculatorModel: model,
                            currencyPlacement: .trailing
                        )
                    }
                    CalculatorKeypad(model: CalculatorInputModel(seed: "1250"), size: .compact)
                },
                appearances: [.light, .dark, .largeText]
            )
        }

        @Test func amountText() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    AmountDigitDisplay(rawAmount: "1250.5")
                    // FormattedAmountView before 2.0: the same text in body semibold.
                    FormattedAmountText(amount: 1_234_567.89, currency: "KZT",
                                        fontSize: AppTypography.body, fontWeight: .semibold, color: AppColors.Text.primary)
                    FormattedAmountText(amount: 4_990, currency: "USD", prefix: "+",
                                        fontSize: AppTypography.body, fontWeight: .semibold, color: SampleColors.income)
                    SpentBudgetText(spent: 185_000, budget: 250_000, currency: "KZT")
                }
                .frame(maxWidth: .infinity, alignment: .leading),
                appearances: [.light, .dark, .largeText]
            )
        }

        @Test func amountSignAndUnit() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    FormattedAmountText(amount: 5_000, currency: "KZT", fontSize: AppTypography.h4,
                                        color: SampleColors.income, sign: .always)
                    FormattedAmountText(amount: -1_200.5, currency: "KZT", fontSize: AppTypography.h4, sign: .always)
                    FormattedAmountText(amount: -1_200.5, currency: "KZT", fontSize: AppTypography.h4, sign: .never)
                    FormattedAmountText(amount: 49.9, currency: "USD", fontSize: AppTypography.h4, currencyDisplay: .code)
                    FormattedAmountText(amount: 1_250, currency: "KZT", fontSize: AppTypography.h4,
                                        color: AppColors.Status.warning, sign: .always,
                                        currencyDisplay: .systemImage("star.fill"))
                    FormattedAmountText(amount: 318_400, currency: "KZT", fontSize: AppTypography.h4,
                                        currencyDisplay: .numberOnly)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            )
        }

        @Test func hiddenAmounts() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    FormattedAmountText(amount: 1_284_500, currency: "KZT", fontSize: AppTypography.h1,
                                        fontWeight: .bold, color: AppColors.Text.primary)
                    FormattedAmountText(amount: -1_200.5, currency: "USD", fontSize: AppTypography.h4,
                                        sign: .always, currencyDisplay: .code)
                    SpentBudgetText(spent: 185_000, budget: 250_000, currency: "KZT")
                    HeroProportionBar(segments: [
                        DonutSlice(id: "food", amount: 42_000, color: AppColors.accent, label: "Food", percentage: 58),
                        DonutSlice(id: "rent", amount: 30_000, color: AppColors.Status.positive, label: "Rent", percentage: 42),
                    ], currency: "KZT")
                    AmountVisibilityToggle(isHidden: .constant(true))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .amountsHidden(),
                appearances: [.light, .largeText]
            )
        }

        @Test func actionButtons() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    HStack(spacing: AppSpacing.xl) {
                        PlusTabLabel(isExpanded: false)
                        PlusTabLabel(isExpanded: true)
                    }
                    .font(AppTypography.bodyEmphasis)
                    // BulkDeleteButton and EntityActionButton before 2.0.
                    DSButton("Delete (3)", role: .destructive, shape: .capsule, fullWidth: true) {}
                    HStack(spacing: AppSpacing.sm) {
                        DSButton("Edit", systemImage: "pencil", iconPlacement: .top) {}
                        DSButton("Delete", systemImage: "trash", iconPlacement: .top, role: .destructive) {}
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            )
        }

        /// DSButton (2.0.0): the icon before, after, alone; the three appearances with a role;
        /// full width. No loading state: its spinner turns on a clock.
        @Test func dsButtons() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    HStack(spacing: AppSpacing.sm) {
                        DSButton("Save", systemImage: "checkmark", size: .medium) {}
                        DSButton("Next", systemImage: "arrow.right", iconPlacement: .trailing,
                                 appearance: .secondary, size: .medium) {}
                        DSButton("Close", systemImage: "xmark", iconPlacement: .only,
                                 appearance: .secondary, size: .medium) {}
                    }
                    HStack(spacing: AppSpacing.sm) {
                        DSButton("Delete", systemImage: "trash", role: .destructive, size: .small) {}
                        DSButton("Cancel", appearance: .flat, role: .neutral, size: .small) {}
                        DSButton("Disabled", size: .small, isDisabled: true) {}
                    }
                    DSButton("Start trip", fullWidth: true) {}
                    DSButton("Share", systemImage: "square.and.arrow.up", appearance: .secondary,
                             shape: .capsule, fullWidth: true) {}
                }
                .frame(maxWidth: .infinity, alignment: .leading),
                appearances: [.light, .dark, .largeText]
            )
        }

        /// DateRangePickerSheet's own calendar (5.2.0): the period on top, its ends filled, the
        /// days between on the band. A month long past, so today never shows on it.
        @Test func dateRangePickerSheet() async {
            let calendar = Calendar(identifier: .gregorian)
            let start = calendar.date(from: DateComponents(year: 2025, month: 9, day: 8)) ?? .now
            let end = calendar.date(from: DateComponents(year: 2025, month: 9, day: 19)) ?? .now
            await assertComponentSnapshot(
                DateRangePickerSheet(range: start...end) { _ in }
                    .frame(height: 640)
            )
        }

        /// SearchablePicker (8.9.0) on its screen: the options in a glass card with their
        /// icons and lines, one picked.
        @Test func searchablePicker() async {
            let options = [
                SearchablePickerOption("Cafés", value: 1, subtitle: "Coffee, lunch out", systemImage: "cup.and.saucer.fill"),
                SearchablePickerOption("Groceries", value: 2, systemImage: "cart.fill"),
                SearchablePickerOption("Taxi", value: 3, subtitle: "Rides and parking", systemImage: "car.fill"),
                SearchablePickerOption("Rent", value: 4, systemImage: "house.fill"),
            ]
            await assertComponentSnapshot(
                NavigationStack {
                    SearchablePicker(options, selection: .constant(Optional(2)))
                        .navigationTitle("Category")
                        .navigationBarTitleDisplayMode(.inline)
                }
                .frame(height: 520),
                appearances: [.light, .dark]
            )
        }

        /// One row of glass buttons per snapshot.
        @Test func dateButtons() async {
            await assertComponentSnapshot(
                DateButtons(selectedDate: .constant(Date()), onSave: { _ in }),
                named: "enabled",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                DateButtons(selectedDate: .constant(Date()), isDisabled: true, onSave: { _ in }),
                named: "disabled"
            )
            // 9.33.0: the day in a menu, and Save.
            await assertComponentSnapshot(
                DateButtons(selectedDate: .constant(Date()), style: .save, onSave: { _ in }),
                named: "save",
                appearances: [.light, .dark, .largeText]
            )
        }

        @Test func animatedTitleInput() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.xl) {
                    AnimatedTitleInput(text: .constant(""), placeholder: "Account name")
                    AnimatedTitleInput(text: .constant("Kaspi Gold"), placeholder: "Account name")
                    AnimatedTitleInput(text: .constant("Savings"), placeholder: "Name",
                                       font: AppTypography.h3, alignment: .leading)
                }
                .frame(maxWidth: .infinity),
                appearances: [.light, .dark, .largeText]
            )
        }

        @Test func amountPercentageView() async {
            await assertComponentSnapshot(
                AmountPercentage(amount: 42_000, currency: "KZT", percentage: 42)
                    .frame(maxWidth: .infinity, alignment: .leading),
                appearances: [.light, .largeText]
            )
        }

        /// PickerCarousel (4.14.0): the focused card in the middle (open, chosen), a closed one
        /// beside it dim with a lock, its condition above.
        @Test func pickerCarousel() async {
            await assertComponentSnapshot(
                PickerCarousel(
                    items: SnapshotOption.samples,
                    focused: .constant("sunglasses"),
                    chosen: "glasses",
                    title: { $0.name },
                    condition: { $0.condition }
                ) { option in
                    Icon(source: .sfSymbol(option.symbol), size: AppIconSize.Tile.xxxl)
                },
                appearances: [.light, .dark, .largeText]
            )
        }
    }
}

/// Options for PickerCarousel's snapshot: symbols instead of the creature, open and closed.
private struct SnapshotOption: Identifiable {
    let id: String
    let name: String
    let symbol: String
    let condition: String?

    static let samples = [
        SnapshotOption(id: "glasses", name: "Glasses", symbol: "eyeglasses", condition: nil),
        SnapshotOption(id: "sunglasses", name: "Sunglasses", symbol: "sun.max.fill", condition: "Open the app 7 days in a row"),
        SnapshotOption(id: "crown", name: "Crown", symbol: "crown.fill", condition: "Reach a savings goal"),
    ]
}
