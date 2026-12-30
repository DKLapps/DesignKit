//
//  ActionsScreen.swift
//  DesignKit Gallery
//
//  Actions: buttons and the controls that run something, ready-made prompts.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct ActionsScreen: View {
    static let title = "Actions"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        DSButtonPage()
        DSButtonStylePage()
        BounceStylePage()
        ReactionButtonPage()
        GlassActionMenuPage()
        AmountVisibilityTogglePage()
        UniversalFilterButtonPage()
        SuggestionChipsPage()
        VoiceOrbButtonPage()
        SlideToConfirmPage()
    }
}

private struct DSButtonPage: View {
    @State private var title = "Save"
    @State private var showsIcon = true
    @State private var placement: DSButton.IconPlacement = .leading
    @State private var appearance: DSButton.Appearance = .primary
    @State private var role: DSButton.Role = .normal
    @State private var size: DSButton.Size = .large
    @State private var shape: DSButton.Shape = .automatic
    @State private var fullWidth = false
    @State private var loading = false
    @State private var disabled = false

    var body: some View {
        ComponentPage(
            name: "DSButton",
            summary: "The button of the design system: a title with an icon before, after or above it (or the icon alone), appearance × role × size, a loading state, full width or its own.",
            since: "2.0.0",
            apps: [.tenra, .dalada, .platina],
            notes: [
                "Loading keeps the button's width, shows a spinner and blocks taps: DSButton(\"Save\", isLoading: saving).",
                "Icon on top draws a tile (the actions under a detail screen's hero; EntityActionButton before 2.0). Give it the width: a row of them in an HStack.",
                "A delete-selected bar: DSButton(\"Delete (3)\", role: .destructive, shape: .capsule, fullWidth: true) (BulkDeleteButton before 2.0).",
                "A press plays a light haptic, a warning one for a destructive button.",
            ],
            code: code,
            cases: cases
        ) {
            Group {
                if placement == .top {
                    HStack(spacing: AppSpacing.md) {
                        button
                        DSButton("Share", systemImage: "square.and.arrow.up", iconPlacement: .top,
                                 appearance: appearance) {}
                    }
                    .fixedSize(horizontal: false, vertical: true)
                } else {
                    button
                }
            }
            .frame(maxWidth: .infinity)
        } controls: {
            ChoiceControl("Icon", selection: $placement, options: [
                ("Leading", .leading), ("Trailing", .trailing), ("Top", .top), ("Only", .only),
            ])
            ToggleControl("Show icon", isOn: $showsIcon)
            ChoiceControl("Appearance", selection: $appearance, options: [
                ("Primary", .primary), ("Secondary", .secondary), ("Flat", .flat),
            ])
            ChoiceControl("Role", selection: $role, options: [
                ("Normal", .normal), ("Destructive", .destructive), ("Neutral", .neutral),
            ])
            ChoiceControl("Size", selection: $size, options: [
                ("Large", .large), ("Medium", .medium), ("Small", .small),
            ])
            ChoiceControl("Shape", selection: $shape, options: [
                ("Automatic", .automatic), ("Capsule", .capsule), ("Rounded", .roundedRectangle),
            ])
            ToggleControl("Full width", isOn: $fullWidth)
            ToggleControl("Loading", isOn: $loading)
            ToggleControl("Disabled", isOn: $disabled)
            TextControl("Title", text: $title)
        }
    }

    private var button: some View {
        DSButton(
            title,
            systemImage: showsIcon || placement == .only ? symbol : nil,
            iconPlacement: placement,
            appearance: appearance,
            role: role,
            size: size,
            shape: shape,
            fullWidth: fullWidth,
            isLoading: loading,
            isDisabled: disabled
        ) {
            loading = true
            Task {
                try? await Task.sleep(for: .seconds(2))
                loading = false
            }
        }
    }

    private var symbol: String {
        switch placement {
        case .trailing: "arrow.right"
        case .only: "xmark"
        default: role == .destructive ? "trash" : "checkmark"
        }
    }

    /// The call as the controls set it, the defaults left out.
    private var code: String {
        SwiftCode.call("DSButton", [
            .text(title),
            showsIcon || placement == .only ? .text("systemImage", symbol) : nil,
            .option("iconPlacement", ".\(placement)", default: ".leading"),
            .option("appearance", ".\(appearance)", default: ".primary"),
            .option("role", ".\(role)", default: ".normal"),
            .option("size", ".\(size)", default: ".large"),
            .option("shape", ".\(shape)", default: ".automatic"),
            .flag("fullWidth", fullWidth),
            .flag("isLoading", loading),
            .flag("isDisabled", disabled),
        ], trailing: "save()")
    }

    /// Buttons as the apps draw them.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Save") {
                title = "Save"; showsIcon = true; placement = .leading; appearance = .primary
                role = .normal; size = .large; shape = .automatic; fullWidth = true; loading = false; disabled = false
            },
            SpecimenCase("Long title") {
                title = "Continue without signing in to your account"; showsIcon = false; placement = .leading
                appearance = .secondary; role = .normal; size = .large; fullWidth = true; loading = false; disabled = false
            },
            SpecimenCase("Delete selected") {
                title = "Delete (3)"; showsIcon = true; placement = .leading; appearance = .primary
                role = .destructive; size = .large; shape = .capsule; fullWidth = true; loading = false; disabled = false
            },
            SpecimenCase("Saving") {
                title = "Save"; showsIcon = false; appearance = .primary; role = .normal; fullWidth = true
                loading = true; disabled = false
            },
            SpecimenCase("Close") {
                title = "Close"; placement = .only; appearance = .secondary; role = .neutral; size = .medium
                shape = .automatic; fullWidth = false; loading = false; disabled = false
            },
        ]
    }
}

private struct DSButtonStylePage: View {
    @State private var appearance: DSButton.Appearance = .primary
    @State private var role: DSButton.Role = .normal
    @State private var size: DSButton.Size = .large
    @State private var disabled = false

    var body: some View {
        ComponentPage(
            name: ".dsButton",
            summary: "DSButton's style for a Button whose label you build yourself: appearance × role × size.",
            since: "2.0.0",
            apps: [.tenra, .dalada, .platina],
            notes: [
                "appButton(_:role:size:disabled:) before 2.0; primaryButton() = .dsButton(), secondaryButton() = .dsButton(.secondary).",
                "Prefer DSButton: it adds the icon placement, loading, full width and haptics.",
            ],
            code: code,
            cases: cases
        ) {
            Button {} label: {
                VStack(spacing: AppSpacing.xxs) {
                    Text("Pay 12 500 ₸")
                    Text("Kaspi Gold").font(AppTypography.caption)
                }
                .frame(maxWidth: .infinity)
            }
            .dsButton(appearance, role: role, size: size, disabled: disabled)
        } controls: {
            ChoiceControl("Appearance", selection: $appearance, options: [
                ("Primary", .primary), ("Secondary", .secondary), ("Flat", .flat),
            ])
            ChoiceControl("Role", selection: $role, options: [
                ("Normal", .normal), ("Destructive", .destructive), ("Neutral", .neutral),
            ])
            ChoiceControl("Size", selection: $size, options: [
                ("Large", .large), ("Medium", .medium), ("Small", .small),
            ])
            ToggleControl("Disabled", isOn: $disabled)
        }
    }

    /// The button with its own label as the controls set it, the defaults left out.
    private var code: String {
        let stack = SwiftCode.call("VStack", [.labeled("spacing", "AppSpacing.xxs")],
                                   trailing: "Text(\"Pay 12 500 ₸\")\nText(\"Kaspi Gold\").font(AppTypography.caption)")
        let label = SwiftCode.modifier(stack, "frame", [.labeled("maxWidth", ".infinity")])
        let button = "Button { pay() } label:" + SwiftCode.closure(label)
        let appearanceArgument: SwiftCode.Argument? = appearance == .primary ? nil : .positional(".\(appearance)")
        return SwiftCode.modifier(button, "dsButton", [
            appearanceArgument,
            .option("role", ".\(role)", default: ".normal"),
            .option("size", ".\(size)", default: ".large"),
            .flag("disabled", disabled),
        ])
    }

    /// Payment buttons as an app draws them.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Pay") {
                appearance = .primary; role = .normal; size = .large; disabled = false
            },
            SpecimenCase("Pay later") {
                appearance = .secondary; role = .normal; size = .medium; disabled = false
            },
            SpecimenCase("Cancel payment") {
                appearance = .flat; role = .destructive; size = .large; disabled = false
            },
            SpecimenCase("No funds") {
                appearance = .primary; role = .normal; size = .large; disabled = true
            },
        ]
    }
}

private struct BounceStylePage: View {
    @State private var taps = 0

    var body: some View {
        ComponentPage(
            name: ".bounce",
            summary: "Press feedback for something tappable that is not a button: it shrinks to 96% and darkens a little. Press and hold the card.",
            apps: [.tenra, .platina],
            canvas: .fill,
            notes: [
                "For cards and rows (Tenra: account cards, transaction rows, Finances tiles). A button is a DSButton.",
            ],
            code: code
        ) {
            Button { taps += 1 } label: {
                BalanceCard(iconSource: .sfSymbol("creditcard.fill"), title: "Kaspi Gold",
                            amount: 1_250_000, currency: "KZT")
            }
            .buttonStyle(.bounce)
        } controls: {
            HStack {
                Text("Taps").font(AppTypography.bodySmall)
                Spacer()
                Text("\(taps)").font(AppTypography.bodySmall).monospacedDigit()
                    .foregroundStyle(AppColors.Text.secondary)
            }
        }
    }

    /// A card that opens its account, with the bounce on press.
    private var code: String {
        let card = SwiftCode.call("BalanceCard", [
            .labeled("iconSource", ".sfSymbol(\"creditcard.fill\")"),
            .text("title", "Kaspi Gold"),
            .labeled("amount", SwiftCode.number(1_250_000)),
            .text("currency", "KZT"),
        ])
        let button = "Button { openAccount() } label:" + SwiftCode.closure(card)
        return SwiftCode.modifier(button, "buttonStyle", [.positional(".bounce")])
    }
}

private struct ReactionButtonPage: View {
    @State private var count = 12
    @State private var isSelected = false
    @State private var interactive = true
    @State private var kind = 0

    var body: some View {
        ComponentPage(
            name: "ReactionButton",
            summary: "A reaction under a post: symbol and count, filled in the accent once the user reacted. Without an action (own post, guest) only the count.",
            since: "1.12.0",
            apps: [.dalada],
            code: code,
            cases: cases
        ) {
            ReactionButton(
                systemImage: kind == 0 ? "hand.thumbsup" : "lightbulb",
                selectedSystemImage: kind == 0 ? "hand.thumbsup.fill" : "lightbulb.fill",
                count: count,
                isSelected: isSelected,
                title: kind == 1 ? "Helpful · \(count)" : nil,
                accessibilityLabel: "\(count)",
                action: interactive ? {
                    isSelected.toggle()
                    count += isSelected ? 1 : -1
                } : nil
            )
        } controls: {
            ChoiceControl("Kind", selection: $kind, options: [("Respect", 0), ("Helpful", 1)])
            StepperControl("Count", value: $count, in: 0...999)
            ToggleControl("Reacted", isOn: $isSelected)
            ToggleControl("Can react", isOn: $interactive)
        }
    }

    /// The button as the controls set it, the defaults left out.
    private var code: String {
        let respect = kind == 0
        let title: SwiftCode.Argument? = kind == 1 ? .text("title", "Helpful · \(count)") : nil
        let action: SwiftCode.Argument? = interactive ? nil : .labeled("action", "nil")
        return SwiftCode.call("ReactionButton", [
            .text("systemImage", respect ? "hand.thumbsup" : "lightbulb"),
            .text("selectedSystemImage", respect ? "hand.thumbsup.fill" : "lightbulb.fill"),
            .labeled("count", "\(count)"),
            .labeled("isSelected", isSelected ? "true" : "false"),
            title,
            .text("accessibilityLabel", "\(count)"),
            action,
        ], trailing: interactive ? "react()" : nil)
    }

    /// Reactions under posts and reviews.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Respect") {
                kind = 0; count = 12; isSelected = false; interactive = true
            },
            SpecimenCase("Reacted") {
                kind = 0; count = 13; isSelected = true; interactive = true
            },
            SpecimenCase("Helpful review") {
                kind = 1; count = 4; isSelected = false; interactive = true
            },
            SpecimenCase("Own post") {
                kind = 0; count = 0; isSelected = false; interactive = false
            },
        ]
    }
}

private struct AmountVisibilityTogglePage: View {
    @State private var isHidden = false

    var body: some View {
        ComponentPage(
            name: "AmountVisibilityToggle",
            summary: "The eye that hides every amount below it (.amountsHidden), for the toolbar of a screen of amounts.",
            since: "1.7.0",
            code: code,
            cases: cases
        ) {
            HStack(spacing: AppSpacing.md) {
                FormattedAmountText(amount: 1_284_500, currency: "KZT", fontSize: AppTypography.h2,
                                    fontWeight: .bold, color: AppColors.Text.primary)
                AmountVisibilityToggle(isHidden: $isHidden)
            }
            .amountsHidden(isHidden)
        } controls: {
            ToggleControl("Hidden", isOn: $isHidden)
        }
    }

    /// The eye beside the amount it hides, bound to the screen's own state.
    private var code: String {
        let amount = SwiftCode.call("FormattedAmountText", [
            .labeled("amount", SwiftCode.number(1_284_500)),
            .text("currency", "KZT"),
            .labeled("fontSize", "AppTypography.h2"),
            .labeled("fontWeight", ".bold"),
            .labeled("color", "AppColors.Text.primary"),
        ])
        let stack = SwiftCode.call("HStack", [.labeled("spacing", "AppSpacing.md")],
                                   trailing: amount + "\nAmountVisibilityToggle(isHidden: $amountsHidden)")
        return SwiftCode.modifier(stack, "amountsHidden", [.positional("amountsHidden")])
    }

    /// A balance shown and hidden.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Balance shown") { isHidden = false },
            SpecimenCase("Balance hidden") { isHidden = true },
        ]
    }
}

private struct UniversalFilterButtonPage: View {
    @State private var isSelected = false
    @State private var showsChevron = true
    @State private var asMenu = false
    @State private var period = "Month"

    var body: some View {
        ComponentPage(
            name: "UniversalFilterButton",
            summary: "A filter chip on Liquid Glass: a tap or a menu, with an optional icon and chevron.",
            apps: [.tenra],
            code: code,
            cases: cases
        ) {
            if asMenu {
                UniversalFilterButton(title: period, isSelected: isSelected, showChevron: showsChevron) {
                    Image(systemName: "calendar")
                } menuContent: {
                    ForEach(["Week", "Month", "Year"], id: \.self) { value in
                        Button(value) { period = value }
                    }
                }
            } else {
                UniversalFilterButton(title: "All accounts", isSelected: isSelected, showChevron: showsChevron,
                                      onTap: { isSelected.toggle() }) {
                    Image(systemName: "creditcard")
                }
            }
        } controls: {
            ToggleControl("Selected", isOn: $isSelected)
            ToggleControl("Chevron", isOn: $showsChevron)
            ToggleControl("Menu", isOn: $asMenu)
        }
    }

    /// The chip as the controls set it, the defaults left out.
    private var code: String {
        let title: SwiftCode.Argument = asMenu ? .labeled("title", "period") : .text("title", "All accounts")
        let onTap: SwiftCode.Argument? = asMenu ? nil : .labeled("onTap", "{ showAccounts() }")
        let chip = SwiftCode.call("UniversalFilterButton", [
            title,
            .flag("isSelected", isSelected),
            .flag("showChevron", showsChevron, default: true),
            onTap,
        ], trailing: asMenu ? "Image(systemName: \"calendar\")" : "Image(systemName: \"creditcard\")")
        guard asMenu else { return chip }
        let menu = "ForEach([\"Week\", \"Month\", \"Year\"], id: \\.self) { value in\n    Button(value) { period = value }\n}"
        return chip + " menuContent:" + SwiftCode.closure(menu)
    }

    /// Filters of a list of transactions.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("All accounts") {
                asMenu = false; isSelected = false; showsChevron = true
            },
            SpecimenCase("Filtered") {
                asMenu = false; isSelected = true; showsChevron = true
            },
            SpecimenCase("This month") {
                asMenu = true; period = "Month"; isSelected = false; showsChevron = true
            },
            SpecimenCase("Whole year") {
                asMenu = true; period = "Year"; isSelected = true; showsChevron = true
            },
        ]
    }
}

private struct VoiceOrbButtonPage: View {
    @State private var level = 0.3
    @State private var followsLevel = true
    @State private var taps = 0

    var body: some View {
        ComponentPage(
            name: "VoiceOrbButton",
            summary: "The stop button while the voice records: VoiceWave's orb swelling with the voice, a glyph in the middle. Only the resting circle takes the tap.",
            since: "4.14.0",
            apps: [.tenra],
            canvas: .dark(minHeight: 220),
            notes: [
                "Read the level in a small view of its own, so its updates redraw the orb only.",
                "restingDiameter is the circle to anchor a hint (.spotlight) to.",
            ],
            code: code,
            cases: cases
        ) {
            VStack(spacing: AppSpacing.sm) {
                VoiceOrbButton(level: followsLevel ? level : nil, accessibilityLabel: "Stop recording") {
                    taps += 1
                }
                Text(verbatim: "Taps: \(taps)")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.secondary)
            }
            .frame(maxWidth: .infinity)
        } controls: {
            ToggleControl("Follows the level", isOn: $followsLevel)
            SliderControl("Level", value: $level, in: 0...1)
        }
    }

    /// The orb as the controls set it: the live level of the recorder, or none.
    private var code: String {
        SwiftCode.call("VoiceOrbButton", [
            .labeled("level", followsLevel ? "recorder.level" : "nil"),
            .text("accessibilityLabel", "Stop recording"),
        ], trailing: "stopRecording()")
    }

    /// Moments of a recording.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Silence") { followsLevel = true; level = 0 },
            SpecimenCase("Speaking") { followsLevel = true; level = 0.5 },
            SpecimenCase("Loud") { followsLevel = true; level = 1 },
            SpecimenCase("No level") { followsLevel = false },
        ]
    }
}

#Preview { NavigationStack { ActionsScreen() } }

/// A Liquid Glass button that flows open into its actions (2.3.0).
private struct GlassActionMenuPage: View {
    @State private var direction: GlassActionMenu.Direction = .up
    @State private var last = "None yet"

    var body: some View {
        ComponentPage(
            name: "GlassActionMenu",
            summary: "A floating glass button that flows open into its actions and melts them back in, the way iOS 26's toolbars morph. For the add button of a screen.",
            since: "2.3.0",
            apps: [.dalada],
            canvas: .tall(minHeight: 340),
            notes: [
                "The morph is the system's: each glass shape has a glassEffectID in one GlassEffectContainer. Nothing of ours runs per frame.",
                "An action runs, then the menu closes. VoiceOver reads each action's title; the button reads \"Actions\" / \"Close\" (keys menu.open, menu.close).",
                "Under Reduce Motion the actions fade in and out.",
            ],
            code: code,
            cases: cases
        ) {
            ZStack(alignment: .bottomTrailing) {
                AuroraBackground(intensity: 0.6)
                    .clipShape(.rect(cornerRadius: AppRadius.xl))
                Text("Last action: \(last)")
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(AppColors.Text.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(AppSpacing.lg)
                GlassActionMenu(items: [
                    .init("Scan a receipt", systemImage: "doc.viewfinder") { last = "Scan a receipt" },
                    .init("Transfer", systemImage: "arrow.left.arrow.right") { last = "Transfer" },
                    .init("Expense", systemImage: "minus") { last = "Expense" },
                ], direction: direction)
                .padding(AppSpacing.lg)
            }
            .frame(height: 320)
        } controls: {
            ChoiceControl("Direction", selection: $direction, options: [("Up", .up), ("Leading", .leading)])
        }
    }

    /// The menu as the controls set it, the defaults left out.
    private var code: String {
        let items = SwiftCode.array([
            ".init(\"Scan a receipt\", systemImage: \"doc.viewfinder\") { scanReceipt() }",
            ".init(\"Transfer\", systemImage: \"arrow.left.arrow.right\") { addTransfer() }",
            ".init(\"Expense\", systemImage: \"minus\") { addExpense() }",
        ])
        return SwiftCode.call("GlassActionMenu", [
            .labeled("items", items),
            .option("direction", ".\(direction)", default: ".up"),
        ])
    }

    /// Where the menu sits on a screen.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Corner button") { direction = .up },
            SpecimenCase("Bottom bar") { direction = .leading },
        ]
    }
}

private struct SuggestionChipsPage: View {
    @State private var wrap = false
    @State private var icon = true
    @State private var lastTapped = "—"
    @State private var state: SpecimenState = .content

    private let suggestions = ["Compare with September", "Where can I save?", "Show my subscriptions", "How are my budgets?"]

    var body: some View {
        ComponentPage(
            name: "SuggestionChips",
            summary: "Ready-made things to say: chips under an answer or on an empty chat, each one a prompt sent with a tap. Nothing stays selected.",
            since: "4.6.0",
            apps: [.tenra, .platina],
            canvas: .fill,
            notes: [
                "One scrolling row under an answer (inset: keeps the first chip off the edge); wrapped lines for the prompts of an empty chat.",
                "A choice that stays selected is a ChipPicker.",
                "9.33.0: chips with an icon and a colour of their own: SuggestionChips(chips: [SuggestionChip(\"Cafés\", icon: .sfSymbol(\"cup.and.saucer.fill\"), tint: .orange)]).",
            ],
            code: code,
            cases: cases
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                if state == .loading {
                    SuggestionChipsSkeleton()
                } else {
                    SuggestionChips(suggestions, systemImage: icon ? "sparkles" : nil, layout: wrap ? .wrap : .scroll) {
                        lastTapped = $0
                    }
                }
                Text("Tapped: \(lastTapped)")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.secondary)
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Wrap", isOn: $wrap)
            ToggleControl("Icon", isOn: $icon)
        }
    }

    /// The chips as the controls set them, the defaults left out; the skeleton while loading.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("SuggestionChipsSkeleton")
        }
        let symbol: SwiftCode.Argument? = icon ? .text("systemImage", "sparkles") : nil
        return SwiftCode.call("SuggestionChips", [
            .positional(SwiftCode.array(suggestions.map(SwiftCode.string))),
            symbol,
            .option("layout", wrap ? ".wrap" : ".scroll", default: ".scroll"),
        ], trailing: "send($0)")
    }

    /// Prompts as the assistant offers them.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Under an answer") {
                state = .content; wrap = false; icon = true
            },
            SpecimenCase("Empty chat") {
                state = .content; wrap = true; icon = true
            },
            SpecimenCase("Plain") {
                state = .content; wrap = false; icon = false
            },
            SpecimenCase("Loading") {
                state = .loading
            },
        ]
    }
}

private struct SlideToConfirmPage: View {
    @State private var confirmed = false
    @State private var title = "Slide to pay"
    @State private var showsConfirmedTitle = true
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "SlideToConfirm",
            summary: "Slide to confirm: a round handle pulled to the end of its track. Let go early and it springs back; at the end it becomes a check and the track fills.",
            since: "9.17.0",
            notes: [
                "isConfirmed: turns true at the end; the app does the step and sets it back to false to reset.",
                "A quick flick towards the end confirms too. The pull plays a tap, the end a success haptic.",
                "VoiceOver reads it as a button: a double tap confirms.",
                "The track runs left to right in every language.",
            ],
            dos: [
                "Use it for a step a stray tap should not start: paying, sending money, closing a trip.",
                "Say the step in the prompt: “Slide to pay 12 500 ₸”.",
            ],
            donts: [
                "Don't use it for an everyday action: a button is quicker.",
                "Don't put two on one screen.",
            ],
            code: code,
            cases: cases
        ) {
            VStack(spacing: AppSpacing.lg) {
                SlideToConfirm(title, confirmedTitle: showsConfirmedTitle ? "Paid" : nil, isConfirmed: $confirmed)
                    .disabled(state == .disabled)
                if confirmed {
                    DSButton("Reset", appearance: .secondary) { confirmed = false }
                }
            }
        } controls: {
            StateControl(state: $state, states: [.content, .disabled])
            ToggleControl("Confirmed", isOn: $confirmed)
            ToggleControl("Confirmed title", isOn: $showsConfirmedTitle)
        }
    }

    private var code: String {
        let control = SwiftCode.call("SlideToConfirm", [
            .text(title),
            showsConfirmedTitle ? SwiftCode.Argument.text("confirmedTitle", "Paid") : nil,
            .labeled("isConfirmed", "$paid"),
        ])
        return state == .disabled ? SwiftCode.modifier(control, "disabled") : control
    }

    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Pay") {
                title = "Slide to pay"; confirmed = false; state = .content
            },
            SpecimenCase("Send money") {
                title = "Slide to send 125 000 ₸"; confirmed = false; state = .content
            },
            SpecimenCase("Done") {
                title = "Slide to pay"; confirmed = true; state = .content
            },
            SpecimenCase("Not enough money") {
                title = "Slide to pay"; confirmed = false; state = .disabled
            },
        ]
    }
}
