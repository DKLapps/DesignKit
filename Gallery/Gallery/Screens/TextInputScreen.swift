//
//  TextInputScreen.swift
//  DesignKit Gallery
//
//  Text input: fields, the hero title, the message field, tags, search suggestions.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct TextInputScreen: View {
    static let title = "Text Input"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        FormTextFieldPage()
        AnimatedTitleInputPage()
        MessageComposerPage()
        TagInputPage()
        SearchSuggestionsPage()
    }
}

private struct FormTextFieldPage: View {
    @State private var text = "Big Almaty Lake"
    @State private var style = 0
    @State private var showsError = false
    @State private var showsHelp = true
    @State private var disabled = false
    @State private var limited = false

    private var fieldStyle: FormTextField.Style {
        switch style {
        case 1: return .multiline(min: 2, max: 5)
        case 2: return .inline
        case 3: return .row
        case 4: return .rowMultiline(min: 2, max: 5)
        default: return .standard
        }
    }

    var body: some View {
        ComponentPage(
            name: "FormTextField",
            summary: "A form field with focus, error, help and disabled states; inline styles sit in a row's trailing slot, row styles fill a FormSection row (3.0.0).",
            apps: [.tenra, .dalada, .platina],
            canvas: .fill,
            notes: [
                "Inline styles show no error or help text: put validation at the form level (InlineStatusText).",
                "limit: (4.1.0) counts characters under the field from 80% of it, red over it; the field doesn't cut the text.",
            ],
            styles: ["standard", "multiline", "inline", "inlineMultiline", "row", "rowMultiline"],
            code: fieldCode,
            cases: fieldCases
        ) {
            if style >= 3 {
                // Row styles fill a row of a FormSection on their own: the card is their chrome.
                FormSection(header: "Place") {
                    FormTextField(
                        text: $text,
                        placeholder: "Place name",
                        style: fieldStyle,
                        errorMessage: showsError ? "The name is too short" : nil,
                        helpText: showsHelp ? "Shown on the map" : nil,
                        limit: limited ? 20 : nil,
                        isDisabled: disabled
                    )
                }
            } else if style == 2 {
                UniversalRow(config: .standard) {
                    Text("Name").font(AppTypography.body)
                } trailing: {
                    FormTextField(text: $text, placeholder: "Place name", style: fieldStyle, isDisabled: disabled)
                }
            } else {
                FormTextField(
                    text: $text,
                    placeholder: "Place name",
                    style: fieldStyle,
                    errorMessage: showsError ? "The name is too short" : nil,
                    helpText: showsHelp ? "Shown on the map" : nil,
                    limit: limited ? 20 : nil,
                    isDisabled: disabled
                )
            }
        } controls: {
            ChoiceControl("Style", selection: $style, options: [("Standard", 0), ("Multiline", 1), ("Inline", 2), ("Row", 3), ("Row, multiline", 4)])
            ToggleControl("Error", isOn: $showsError)
            ToggleControl("Help text", isOn: $showsHelp)
            ToggleControl("Limit 20", isOn: $limited)
            ToggleControl("Disabled", isOn: $disabled)
            TextControl("Text", text: $text)
        }
    }

    /// The field as the controls set it, the defaults left out; in its row or card when it needs one.
    private var fieldCode: String {
        let inline = style == 2
        let field = SwiftCode.call("FormTextField", [
            .labeled("text", "$name"),
            .text("placeholder", "Place name"),
            .option("style", fieldStyleCode, default: ".standard"),
            !inline && showsError ? .text("errorMessage", "The name is too short") : nil,
            !inline && showsHelp ? .text("helpText", "Shown on the map") : nil,
            !inline && limited ? .labeled("limit", "20") : nil,
            .flag("isDisabled", disabled),
        ])
        if inline {
            return SwiftCode.call("UniversalRow", [.text("title", "Name")], trailing: field)
        }
        if style >= 3 {
            return SwiftCode.call("FormSection", [.text("header", "Place")], trailing: field)
        }
        return field
    }

    /// The style picked, as Swift writes it.
    private var fieldStyleCode: String {
        switch style {
        case 1: return ".multiline(min: 2, max: 5)"
        case 2: return ".inline"
        case 3: return ".row"
        case 4: return ".rowMultiline(min: 2, max: 5)"
        default: return ".standard"
        }
    }

    /// Fields as the apps' forms fill them.
    private var fieldCases: [SpecimenCase] {
        [
            SpecimenCase("Place name") {
                text = "Big Almaty Lake"; style = 0; showsError = false; showsHelp = true; limited = false; disabled = false
            },
            SpecimenCase("Empty") {
                text = ""; style = 0; showsError = false; showsHelp = true; limited = false; disabled = false
            },
            SpecimenCase("Too short") {
                text = "Ab"; style = 0; showsError = true; showsHelp = false; limited = false; disabled = false
            },
            SpecimenCase("Over the limit") {
                text = "Upper Kolsai Lake, past the ranger post"; style = 3; showsError = false; showsHelp = false
                limited = true; disabled = false
            },
            SpecimenCase("Long note") {
                text = "Park by the bridge, then walk an hour upstream. The best spot is past the second bend, under the big willow."
                style = 4; showsError = false; showsHelp = true; limited = false; disabled = false
            },
        ]
    }
}

private struct AnimatedTitleInputPage: View {
    @State private var title = ""
    @State private var alignment = 0

    var body: some View {
        ComponentPage(
            name: "AnimatedTitleInput",
            summary: "A large title typed in place, each letter animating in: the name in an edit sheet's hero.",
            code: titleCode,
            cases: titleCases
        ) {
            AnimatedTitleInput(text: $title, placeholder: "Untitled",
                               alignment: alignment == 0 ? .center : .leading)
        } controls: {
            ChoiceControl("Alignment", selection: $alignment, options: [("Center", 0), ("Leading", 1)])
            TextControl("Text", text: $title)
        }
    }

    /// The title field as the controls set it, the defaults left out.
    private var titleCode: String {
        SwiftCode.call("AnimatedTitleInput", [
            .labeled("text", "$name"),
            .text("placeholder", "Untitled"),
            .option("alignment", alignment == 0 ? ".center" : ".leading", default: ".center"),
        ])
    }

    /// Names typed into an edit sheet's hero.
    private var titleCases: [SpecimenCase] {
        [
            SpecimenCase("Empty") { title = ""; alignment = 0 },
            SpecimenCase("Account name") { title = "Kaspi Gold"; alignment = 0 },
            SpecimenCase("Long name") { title = "Emergency fund for the new car"; alignment = 0 },
            SpecimenCase("Leading") { title = "Groceries"; alignment = 1 },
        ]
    }
}

private struct MessageComposerPage: View {
    @State private var text = ""
    @State private var showsQuote = true
    @State private var showsError = false
    @State private var isSending = false
    @State private var disabled = false
    @State private var limited = false
    @State private var attach = false
    @State private var voice = false

    var body: some View {
        ComponentPage(
            name: "MessageComposer",
            summary: "The field at the bottom of a conversation: glass that grows to five lines, the send button inside, the quoted message, the send error; an attach slot and a microphone for an assistant.",
            since: "1.12.0",
            apps: [.tenra, .dalada, .platina],
            canvas: .fill,
            notes: [
                "Put it in safeAreaBar(edge: .bottom) so the list scrolls under the glass, with .scrollEdgeEffectStyle(.soft, for: .bottom) (built with Xcode 27 the edge as it comes is hard); give it the screen margins.",
                "Signed out: .disabled(true) with a placeholder that says why.",
                "limit: (4.1.0) shows the count over the field from 80% of it; over it the count is red and sending is off.",
                "leading: (4.8.0) puts an attach button or menu inside the glass, with MessageComposerAccessory as its label. onVoice: puts a microphone in the send button's place while the text is blank.",
            ],
            anatomy: [
                "Error and count, optional: why the send failed, and the count from 80% of `limit:` (`errorMessage:`)",
                "Quote, optional: the message being answered, above the text, with a remove button (`quote:`, `onCancelQuote:`)",
                "Leading, optional: an attach button or menu, `MessageComposerAccessory` as its label (`leading:`)",
                "Field: Liquid Glass that grows to five lines, almost opaque while focused (`text:`, `placeholder:`)",
                "Send: an arrow, a spinner while sending, or a microphone while the text is blank (`onSend:`, `onVoice:`)",
            ],
            code: composerCode,
            cases: composerCases
        ) {
            Group {
                if attach {
                    MessageComposer(
                        text: $text,
                        placeholder: "Ask about your money…",
                        quote: showsQuote ? MessageQuote(title: "Replying to Aida", text: "Was anyone on the lake this weekend?") : nil,
                        isSending: isSending,
                        errorMessage: showsError ? "No connection. Try again." : nil,
                        limit: limited ? 40 : nil,
                        leading: {
                            Menu {
                                Button("Receipt", systemImage: "camera") {}
                                Button("Statement", systemImage: "doc") {}
                            } label: {
                                MessageComposerAccessory(systemImage: "paperclip")
                            }
                            .accessibilityLabel("Attach")
                        },
                        onVoice: voice ? {} : nil,
                        onCancelQuote: { showsQuote = false }
                    ) {
                        send()
                    }
                } else {
                    MessageComposer(
                        text: $text,
                        placeholder: disabled ? "Sign in to comment" : "Add a comment…",
                        quote: showsQuote ? MessageQuote(title: "Replying to Aida", text: "Was anyone on the lake this weekend?") : nil,
                        isSending: isSending,
                        errorMessage: showsError ? "No connection. Try again." : nil,
                        limit: limited ? 40 : nil,
                        onVoice: voice ? {} : nil,
                        onCancelQuote: { showsQuote = false }
                    ) {
                        send()
                    }
                }
            }
            .disabled(disabled)
        } controls: {
            ToggleControl("Attach", isOn: $attach)
            ToggleControl("Voice", isOn: $voice)
            ToggleControl("Quote", isOn: $showsQuote)
            ToggleControl("Error", isOn: $showsError)
            ToggleControl("Sending", isOn: $isSending)
            ToggleControl("Limit 40", isOn: $limited)
            ToggleControl("Disabled", isOn: $disabled)
            TextControl("Text", text: $text)
        }
    }

    private func send() {
        isSending = true
        Task {
            try? await Task.sleep(for: .seconds(1))
            text = ""
            isSending = false
        }
    }

    /// The composer as the controls set it, the defaults left out.
    private var composerCode: String {
        let placeholder = attach ? "Ask about your money…" : disabled ? "Sign in to comment" : "Add a comment…"
        let quote = SwiftCode.call("MessageQuote", [
            .text("title", "Replying to Aida"),
            .text("text", "Was anyone on the lake this weekend?"),
        ])
        let leading = "{\n" + SwiftCode.indent(attachMenuCode) + "\n}"
        let composer = SwiftCode.call("MessageComposer", [
            .labeled("text", "$text"),
            .text("placeholder", placeholder),
            showsQuote ? .labeled("quote", quote) : nil,
            .flag("isSending", isSending),
            showsError ? .text("errorMessage", "No connection. Try again.") : nil,
            limited ? .labeled("limit", "40") : nil,
            attach ? .labeled("leading", leading) : nil,
            voice ? .labeled("onVoice", "{ startDictation() }") : nil,
            showsQuote ? .labeled("onCancelQuote", "{ cancelReply() }") : nil,
        ], trailing: "send()")
        return disabled ? SwiftCode.modifier(composer, "disabled", [.positional("true")]) : composer
    }

    /// The attach menu in the leading slot.
    private var attachMenuCode: String {
        let items = [
            SwiftCode.call("Button", [.positional(SwiftCode.string("Receipt")), .text("systemImage", "camera")],
                           trailing: "attachReceipt()"),
            SwiftCode.call("Button", [.positional(SwiftCode.string("Statement")), .text("systemImage", "doc")],
                           trailing: "attachStatement()"),
        ].joined(separator: "\n")
        let label = SwiftCode.call("MessageComposerAccessory", [.text("systemImage", "paperclip")])
        let menu = "Menu {\n" + SwiftCode.indent(items) + "\n} label: {\n" + SwiftCode.indent(label) + "\n}"
        return SwiftCode.modifier(menu, "accessibilityLabel", [.positional(SwiftCode.string("Attach"))])
    }

    /// Conversations as the apps hold them.
    private var composerCases: [SpecimenCase] {
        [
            SpecimenCase("Reply") {
                text = "Yes, we were there on Saturday. The ice is thin near the dam."
                showsQuote = true; showsError = false; isSending = false; disabled = false; limited = false
                attach = false; voice = false
            },
            SpecimenCase("Over the limit") {
                text = "Bring the big tent, two stoves and the spare headlamps for everyone"
                showsQuote = false; showsError = false; isSending = false; disabled = false; limited = true
                attach = false; voice = false
            },
            SpecimenCase("Offline") {
                text = "See you at the lake at six"
                showsQuote = false; showsError = true; isSending = false; disabled = false; limited = false
                attach = false; voice = false
            },
            SpecimenCase("Signed out") {
                text = ""
                showsQuote = false; showsError = false; isSending = false; disabled = true; limited = false
                attach = false; voice = false
            },
            SpecimenCase("Assistant") {
                text = ""
                showsQuote = false; showsError = false; isSending = false; disabled = false; limited = false
                attach = true; voice = true
            },
        ]
    }
}

private struct TagInputPage: View {
    @State private var tags = ["Pike", "Early morning"]
    @State private var limited = false

    var body: some View {
        ComponentPage(
            name: "TagInput",
            summary: "Free-form tags as removable chips, a field for the next one and matching suggestions.",
            since: "0.7.0",
            apps: [.dalada],
            canvas: .fill,
            notes: ["Return or a comma adds a tag; duplicates and blanks are dropped. A fixed set of options → ChipPicker."],
            code: tagCode,
            cases: tagCases
        ) {
            TagInput("Add a tag", tags: $tags, suggestions: ["Perch", "Night", "Kids", "4x4 only"],
                     maxTags: limited ? 3 : nil)
        } controls: {
            ToggleControl("At most 3", isOn: $limited)
            ActionControl("Clear", systemImage: "xmark.circle") { tags = [] }
        }
    }

    /// The tags field as the controls set it, the defaults left out.
    private var tagCode: String {
        let suggestions = ["Perch", "Night", "Kids", "4x4 only"].map { SwiftCode.string($0) }
        return SwiftCode.call("TagInput", [
            .text("Add a tag"),
            .labeled("tags", "$tags"),
            .labeled("suggestions", SwiftCode.array(suggestions)),
            limited ? .labeled("maxTags", "3") : nil,
        ])
    }

    /// Tags of a catch or a place, from none to more than a line.
    private var tagCases: [SpecimenCase] {
        [
            SpecimenCase("Two tags") { tags = ["Pike", "Early morning"]; limited = false },
            SpecimenCase("No tags") { tags = []; limited = false },
            SpecimenCase("At the limit") { tags = ["Pike", "Perch", "Night"]; limited = true },
            SpecimenCase("Many tags") {
                tags = ["Pike", "Perch", "Early morning", "Night", "Kids", "Boat launch", "4x4 only"]
                limited = false
            },
        ]
    }
}

/// Places and categories to suggest, the kind both apps offer.
private let sampleSuggestions: [SearchSuggestion] = [
    SearchSuggestion("Kapchagay Reservoir", subtitle: "Reservoir · 70 km", icon: .sfSymbol("water.waves"), tint: AppColors.accent),
    SearchSuggestion("Kaindy Lake", subtitle: "Lake · 280 km", icon: .sfSymbol("drop.fill"), tint: AppColors.accent),
    SearchSuggestion("Big Almaty Lake", subtitle: "Lake · 28 km", icon: .sfSymbol("drop.fill"), tint: AppColors.accent),
    SearchSuggestion("Kolsai Lakes", subtitle: "Lakes · 300 km", icon: .sfSymbol("drop.fill"), tint: AppColors.accent),
    SearchSuggestion("Coffee", subtitle: "Category", icon: .sfSymbol("cup.and.saucer.fill"), tint: AppColors.Status.warning),
    SearchSuggestion("Car", subtitle: "Category", icon: .sfSymbol("car.fill"), tint: AppColors.Status.warning),
]

private let sampleRecent = RecentSearches(["Kapchagay", "pike", "coffee"])

private struct SearchSuggestionsPage: View {
    @State private var state: SpecimenState = .content
    @State private var typed = "ka"
    @State private var recent = sampleRecent
    @State private var showsRecent = true
    @State private var showsSubtitles = true
    @State private var isTrying = false

    private var suggestions: [SearchSuggestion] {
        guard state == .content else { return [] }
        return sampleSuggestions.map { suggestion in
            SearchSuggestion(suggestion.title, subtitle: showsSubtitles ? suggestion.subtitle : nil,
                             icon: suggestion.icon, tint: suggestion.tint)
        }
    }

    private var recentBinding: Binding<RecentSearches>? {
        showsRecent && state != .empty ? $recent : nil
    }

    var body: some View {
        ComponentPage(
            name: "SearchSuggestions",
            summary: "Lines under the system search field: the recent queries while it is empty, the app's suggestions that match what is typed, the typed part in bold. .dsSearchSuggestions after .searchable; RecentSearches keeps the queries.",
            since: "3.5.0",
            apps: [.tenra, .dalada],
            canvas: .fill,
            notes: [
                "The search stays the system's: .searchable places the field, the lines go in its own suggestion list, which covers the screen while it shows.",
                "A tap puts the text in the field, records it and hides the suggestions until the text changes; ↖ puts it in the field to keep typing; swipe removes a recent query.",
                "Keep RecentSearches with @AppStorage under the screen's own key. Suggestions whose title, subtitle or completion contain the text show, up to limit (5).",
            ],
            code: suggestionsCode,
            cases: suggestionsCases
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                List {
                    SearchSuggestionsContent(
                        text: $typed,
                        recent: recentBinding,
                        suggestions: suggestions,
                        isLoading: state == .loading
                    )
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .frame(height: 360)
                if state == .empty || (recentBinding == nil && typed.isEmpty) {
                    Text("Nothing to suggest: the screen's content stays in view.")
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.Text.secondary)
                }
            }
            .sheet(isPresented: $isTrying) {
                SearchSuggestionsDemo()
            }
        } controls: {
            StateControl(state: $state, states: [.content, .loading, .empty])
            TextControl("Typed text", text: $typed)
            ToggleControl("Recent queries", isOn: $showsRecent)
            ToggleControl("Subtitles", isOn: $showsSubtitles)
            ActionControl("Reset recent queries", systemImage: "arrow.counterclockwise") { recent = sampleRecent }
            ActionControl("Try it in a search field", systemImage: "magnifyingglass") { isTrying = true }
        }
    }

    /// The screen's list with the system search field and the suggestions under it, as the
    /// controls set them; the recent queries live in the screen's @AppStorage.
    private var suggestionsCode: String {
        let list = SwiftCode.call("List", [.positional("results")], trailing: "PlaceRow(place: $0)")
        let searchable = SwiftCode.modifier(list, "searchable", [.labeled("text", "$query")])
        let suggestion = SwiftCode.call("SearchSuggestion", [
            .positional("$0.name"),
            showsSubtitles ? .labeled("subtitle", "$0.kind") : nil,
            .labeled("icon", "$0.icon"),
        ])
        let mapped: String = "places.map" + SwiftCode.closure(suggestion)
        let recentArgument: SwiftCode.Argument? = recentBinding != nil ? .labeled("recent", "$recent") : nil
        let suggestionsArgument: SwiftCode.Argument? = state == .content ? .labeled("suggestions", mapped) : nil
        return SwiftCode.modifier(searchable, "dsSearchSuggestions", [
            .labeled("text", "$query"),
            recentArgument,
            suggestionsArgument,
            .flag("isLoading", state == .loading),
        ])
    }

    /// The field as a person uses it: empty, typing, nothing found, the places still loading.
    private var suggestionsCases: [SpecimenCase] {
        [
            SpecimenCase("Empty field") {
                typed = ""; recent = sampleRecent; showsRecent = true; showsSubtitles = true; state = .content
            },
            SpecimenCase("Typing") {
                typed = "ka"; recent = sampleRecent; showsRecent = true; showsSubtitles = true; state = .content
            },
            SpecimenCase("No match") {
                typed = "Balkhash"; recent = sampleRecent; showsRecent = true; showsSubtitles = true; state = .content
            },
            SpecimenCase("Loading") {
                typed = "kap"; recent = sampleRecent; showsRecent = true; showsSubtitles = true; state = .loading
            },
        ]
    }
}

/// A real search: places filtered as you type, with DesignKit's suggestions under the field.
private struct SearchSuggestionsDemo: View {
    @State private var query = ""
    @State private var recent = sampleRecent
    @State private var opened: String?
    @Environment(\.dismiss) private var dismiss

    private var results: [SearchSuggestion] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return sampleSuggestions }
        return sampleSuggestions.filter { SearchMatch.matches(trimmed, $0.title, $0.subtitle) }
    }

    var body: some View {
        NavigationStack {
            List {
                if let opened {
                    Text("Opened \(opened)")
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.Text.secondary)
                }
                ForEach(results) { place in
                    SearchSuggestionRow(place.title, subtitle: place.subtitle, icon: place.icon, tint: place.tint)
                }
            }
            .navigationTitle("Places")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Places and categories")
            .dsSearchSuggestions(text: $query, recent: $recent, suggestions: sampleSuggestions,
                                 onSelect: { suggestion in opened = suggestion.title })
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview { NavigationStack { TextInputScreen() } }
