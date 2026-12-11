//
//  PatternsScreen.swift
//  DesignKit Gallery
//
//  Whole screens put together from DesignKit's components, as docs/design-system.md §4 describes
//  them (docs/benchmark.md 24). The screens themselves stay in the apps: these show that the
//  pieces fit, with sample data and no app model. Each keeps to `.readableWidth()`, so an iPad
//  shows the column a large screen gets.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct PatternsScreen: View {
    static let title = "Patterns"

    @State private var showsEditSheet = false
    @State private var showsOnboarding = false

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xl) {
                FormSection(header: "Screens",
                            footer: "Each is a whole screen made of DesignKit's components only, as docs/design-system.md §4 describes it. The apps build theirs over their own models.") {
                    UniversalRow("Settings", icon: "gearshape",
                                 hint: "FormSection cards of UniversalRow: menus, switches, a screen, actions",
                                 accessory: .navigation { SettingsPattern() })
                    UniversalRow("Detail", icon: "creditcard",
                                 hint: "HeroSection, two DSButtons, info rows, a day of TransactionRows",
                                 accessory: .navigation { DetailPattern() })
                    UniversalRow("Things a person keeps", icon: "square.stack",
                                 hint: "CardList and its toolbar; loading, empty and error",
                                 accessory: .navigation { KeptListPattern() })
                    UniversalRow("Dashboard", icon: "square.grid.2x2",
                                 hint: "StatsStrip, BalanceCards in a carousel, CashFlowCard, ProgressRingTileGrid",
                                 accessory: .navigation { DashboardPattern() })
                    UniversalRow("Conversation", icon: "bubble.left.and.bubble.right",
                                 hint: "MessageBubble, ConversationDivider, TypingIndicator, SuggestionChips, MessageComposer",
                                 accessory: .navigation { ConversationPattern() })
                    UniversalRow("Search", icon: "magnifyingglass",
                                 hint: ".dsSearchSuggestions, ItemRows in a FormSection, EmptyState",
                                 accessory: .navigation { SearchPattern() })
                    UniversalRow("Profile", icon: "person.crop.circle",
                                 hint: "Avatar, StatsStrip, StreakCard, AchievementMedals, PersonRows",
                                 accessory: .navigation { ProfilePattern() })
                    UniversalRow("Activity", icon: "list.bullet.below.rectangle",
                                 hint: "ActivityTimeline, CommentRows with ReactionButton, ReviewCards, LoadMoreFooter, MessageComposer",
                                 accessory: .navigation { ActivityPattern() })
                    UniversalRow("Article", icon: "doc.richtext",
                                 hint: "PhotoCarousel, MetaLine, AvatarGroup, ArticleBody, ExpandableText, DSButton",
                                 accessory: .navigation { ArticlePattern() })
                    UniversalRow("Offline and error", icon: "wifi.slash",
                                 hint: "StatusBanner, SkeletonReveal over CardListSkeleton, EmptyState(style: .error), .dsRefreshable",
                                 accessory: .navigation { OfflinePattern() })
                    UniversalRow("Progress", icon: "chart.bar",
                                 hint: "ProgressRing, LinearProgressBars, CalendarHeatmap, StreakCard, AchievementMedal with .holographic",
                                 accessory: .navigation { ProgressPattern() })
                }
                FormSection(header: "Sheets and flows") {
                    UniversalRow("Edit sheet", icon: "square.and.pencil",
                                 hint: "EditSheetContainer over FormSection cards, InlineStatusText",
                                 accessory: .action { showsEditSheet = true })
                    UniversalRow("Onboarding", icon: "hand.wave",
                                 hint: "OnboardingPager of OnboardingPages, DSButtons",
                                 accessory: .action { showsOnboarding = true })
                }
            }
            .screenPadding()
            .padding(.vertical, AppSpacing.md)
            .readableWidth()
        }
        .navigationTitle(Self.title)
        .sheet(isPresented: $showsEditSheet) { EditSheetPattern() }
        .fullScreenCover(isPresented: $showsOnboarding) {
            SampleOnboarding { showsOnboarding = false }
        }
    }
}

// MARK: - Settings

/// docs/design-system.md §4, Lists: settings. Glass sections of rows on the page; no `List`.
private struct SettingsPattern: View {
    @State private var currency = "KZT"
    @State private var appearance = 0
    @State private var language = "English"
    @State private var reminders = true
    @State private var daysBefore = 1
    @State private var sounds = false
    @State private var confirmsDelete = false

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xl) {
                FormSection(header: "General") {
                    UniversalRow("Main currency", icon: "dollarsign.circle",
                                 accessory: .menu($currency, options: [
                                     (label: "Tenge", value: "KZT"),
                                     (label: "Dollar", value: "USD"),
                                     (label: "Euro", value: "EUR"),
                                 ]))
                    UniversalRow("Appearance", icon: "circle.lefthalf.filled",
                                 accessory: .menu($appearance, options: [
                                     (label: "System", value: 0),
                                     (label: "Light", value: 1),
                                     (label: "Dark", value: 2),
                                 ]))
                    UniversalRow("Language", icon: "globe", value: language,
                                 accessory: .navigation { LanguagePattern(selection: $language) })
                }
                FormSection(header: "Reminders", footer: "A reminder arrives before a payment is due.") {
                    UniversalRow("Reminders", icon: "bell", accessory: .toggle($reminders))
                    if reminders {
                        UniversalRow("Days before", icon: "calendar.badge.clock",
                                     accessory: .stepper($daysBefore, in: 1...7, format: { $0 == 1 ? "1 day" : "\($0) days" }))
                        UniversalRow("Sounds", icon: "speaker.wave.2", accessory: .toggle($sounds))
                    }
                }
                FormSection(header: "Data") {
                    UniversalRow("Export", icon: "square.and.arrow.up", accessory: .action {})
                    UniversalRow("Delete all data", icon: "trash", role: .destructive,
                                 accessory: .action { confirmsDelete = true })
                }
            }
            .screenPadding()
            .padding(.vertical, AppSpacing.md)
            .readableWidth()
        }
        .navigationTitle("Settings")
        .animation(AppAnimation.contentSpring, value: reminders)
        .confirmationDialog("Delete all data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {}
        } message: {
            Text("Accounts, transactions and settings leave this device.")
        }
    }
}

/// A screen a settings row opens: one choice out of a list, a check on the picked one.
private struct LanguagePattern: View {
    @Binding var selection: String

    private let languages = ["English", "Kazakh", "Russian"]

    var body: some View {
        ScrollView {
            FormSection {
                ForEach(languages, id: \.self) { language in
                    UniversalRow(language, accessory: .checkmark(isSelected: language == selection) {
                        selection = language
                    })
                }
            }
            .screenPadding()
            .padding(.vertical, AppSpacing.md)
            .readableWidth()
        }
        .navigationTitle("Language")
    }
}

// MARK: - Detail

/// docs/design-system.md §4, Detail screen: the hero, its actions, the facts, then the history by
/// day (Tenra's entity screens).
private struct DetailPattern: View {
    private let icon = IconSource.sfSymbol("creditcard.fill")
    private let tint = IconTint.monochrome(.orange)
    private let account = TransactionRow.Account(name: "Kaspi Gold", icon: .sfSymbol("creditcard.fill"))

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                HeroSection(icon: icon, title: "Kaspi Gold", iconTint: tint,
                            primaryAmount: 1_250_000, primaryCurrency: "KZT", subtitle: "Card account")
                    .screenPadding()
                    .scrollHero()

                // The glass buttons share one sampling region (glass cannot sample glass).
                GlassEffectContainer(spacing: AppSpacing.md) {
                    HStack(spacing: AppSpacing.md) {
                        DSButton("Top up", systemImage: "plus", iconPlacement: .top) {}
                        DSButton("Transfer", systemImage: "arrow.left.arrow.right", iconPlacement: .top) {}
                    }
                }
                .screenPadding()

                FormSection {
                    UniversalRow("Bank", icon: "building.columns", config: .info, accessory: .info("Kaspi"))
                    UniversalRow("Opened", icon: "calendar", config: .info, accessory: .info("12 March 2024"))
                    UniversalRow("Card", icon: "creditcard", config: .info, accessory: .info("•• 4417"))
                }
                .screenPadding()

                today
                    .screenPadding()
            }
            .padding(.vertical, AppSpacing.md)
            .readableWidth()
        }
        .heroAccentGlow(icon: icon, tint: tint)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Edit", systemImage: "pencil") {}
                    Button("Delete", systemImage: "trash", role: .destructive) {}
                } label: {
                    Image(systemName: "ellipsis")
                }
            }
        }
    }

    /// One day of the history: a card with the day and its total on top, a divider under each
    /// row's text.
    private var today: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                SectionHeader("Today")
                Spacer()
                FormattedAmountText(amount: 23_400, currency: "KZT", prefix: "-",
                                    fontSize: AppTypography.bodySmall, fontWeight: .semibold,
                                    color: AppColors.Text.secondary)
            }
            .padding(.top, AppSpacing.md)

            TransactionRow(
                .entry(title: "Groceries", details: "Vegetables, Bread", account: account),
                note: "Magnum",
                icon: .sfSymbol("cart.fill"), iconTint: .monochrome(.orange),
                iconBackground: AppColors.pale(.orange),
                amounts: [.init(18_500, currency: "KZT", prefix: "-")],
                accessibilityLabel: "Groceries, 18 500 tenge, Kaspi Gold"
            )
            RowDivider(inset: AppIconSize.Tile.sm + AppSpacing.md)
            TransactionRow(
                .entry(title: "Cafés", account: account),
                icon: .sfSymbol("cup.and.saucer.fill"), iconTint: .monochrome(.brown),
                iconBackground: AppColors.pale(.brown),
                amounts: [.init(4_900, currency: "KZT", prefix: "-")],
                accessibilityLabel: "Cafés, 4 900 tenge, Kaspi Gold"
            )
        }
        .padding(.horizontal, AppSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

// MARK: - Things a person keeps

/// docs/design-system.md §4, Lists, and "Empty, loading, error": a `CardList` with its toolbar
/// (a tap opens, a long press shows Edit and Delete, the toolbar selects, reorders and adds), its
/// skeleton while loading and `EmptyState` when there is nothing or it failed.
private struct KeptListPattern: View {
    struct Trip: Identifiable, Hashable {
        let id: Int
        let name: String
        let symbol: String
        let dates: String
        let distance: String
    }

    enum LoadState: String, CaseIterable, Identifiable {
        case loaded = "Loaded"
        case loading = "Loading"
        case empty = "Empty"
        case failed = "Error"

        var id: Self { self }
    }

    private static let samples: [Trip] = [
        Trip(id: 0, name: "Altai in June", symbol: "figure.hiking", dates: "12–18 Jun", distance: "64 km"),
        Trip(id: 1, name: "Kapchagay, pike", symbol: "figure.fishing", dates: "3 Aug", distance: "6 km"),
        Trip(id: 2, name: "Kolsai lakes", symbol: "tent.fill", dates: "22–24 Sep", distance: "21 km"),
        Trip(id: 3, name: "Charyn canyon", symbol: "mountain.2.fill", dates: "12 Oct", distance: "9 km"),
    ]

    @State private var trips: [Trip] = Self.samples
    @State private var state: LoadState = .loaded
    @State private var mode: CardListMode = .browsing
    @State private var selection: Set<Int> = []

    var body: some View {
        ScrollView {
            content
                .screenPadding()
                .padding(.vertical, AppSpacing.md)
                .readableWidth()
        }
        .navigationTitle("Trips")
        .cardListToolbar(
            mode: $mode,
            selection: $selection,
            allIDs: trips.map(\.id),
            addLabel: "New trip",
            onAdd: { add() },
            onDeleteSelected: {
                trips.removeAll { selection.contains($0.id) }
                selection.removeAll()
                mode = .browsing
            }
        )
        // The Gallery's own control: the states the screen goes through.
        .safeAreaBar(edge: .bottom) {
            if mode == .browsing {
                Picker("State", selection: $state) {
                    ForEach(LoadState.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .screenPadding()
                .padding(.bottom, AppSpacing.sm)
            }
        }
        .animation(AppAnimation.contentSpring, value: state)
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case .loading:
            CardListSkeleton(layout: .cards, count: 4)
        case .failed:
            EmptyState(title: "Trips did not load", description: "Check the connection and try again.",
                       actionTitle: "Try again", action: { state = .loaded }, style: .error)
        case .empty:
            empty
        case .loaded:
            if trips.isEmpty {
                empty
            } else {
                CardList(trips, layout: .cards, mode: mode, selection: $selection,
                         onMove: { trips.move(fromOffsets: $0, toOffset: $1) }) { trip in
                    ItemRow(trip.name, meta: [MetaLine([.text(trip.dates), .text(trip.distance)])],
                            leading: .symbol(trip.symbol), titleLineLimit: 1, verticalPadding: 0)
                        .contextMenu {
                            Button("Edit", systemImage: "pencil") {}
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                trips.removeAll { $0.id == trip.id }
                            }
                        }
                }
                .transition(.skeletonReveal)
            }
        }
    }

    private var empty: some View {
        EmptyState(icon: "map", title: "No trips yet",
                   description: "A trip keeps its places, its people and its packing list.",
                   actionTitle: "New trip", action: { add() })
    }

    private func add() {
        let next = (trips.map(\.id).max() ?? -1) + 1
        trips.append(Trip(id: next, name: "New trip", symbol: "map", dates: "Today", distance: "0 km"))
        state = .loaded
    }
}

// MARK: - Dashboard

/// docs/design-system.md §4, Dashboard: the summaries a home screen opens on (Tenra's Home and
/// Finances).
private struct DashboardPattern: View {
    private struct Account: Identifiable {
        let title: String
        let symbol: String
        let amount: Double

        var id: String { title }
    }

    private let accounts = [
        Account(title: "Kaspi Gold", symbol: "creditcard.fill", amount: 1_250_000),
        Account(title: "Halyk Deposit", symbol: "lock.fill", amount: 820_000),
        Account(title: "Cash", symbol: "banknote.fill", amount: 45_000),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                StatsStrip(items: [
                    .init(value: "2.1M ₸", title: "on accounts"),
                    .init(value: "312K ₸", title: "spent this month"),
                    .init(value: "14", title: "days in a row"),
                ])
                .screenPadding()

                UniversalCarousel(config: .cards) {
                    ForEach(accounts) { account in
                        BalanceCard(iconSource: .sfSymbol(account.symbol), title: account.title,
                                    amount: account.amount, currency: "KZT")
                    }
                }
                .screenPadding()

                CashFlowCard(title: "This month",
                             totals: .init(income: 450_000, expenses: 312_000),
                             currency: "KZT", emptyMessage: "No transactions yet")
                    .screenPadding()

                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    SectionHeader("Budgets")
                    ProgressRingTileGrid(items: GallerySamples.tileItems, currency: "KZT") { _ in }
                }
                .screenPadding()
            }
            .padding(.vertical, AppSpacing.md)
            .readableWidth()
        }
        .navigationTitle("Home")
    }
}

// MARK: - Conversation

/// An assistant's chat (Tenra's Ten, Platina's Plati): bubbles under a day, the reply in Markdown,
/// the dots while it thinks, suggestions and the field in a bar the messages scroll under.
private struct ConversationPattern: View {
    struct Message: Identifiable {
        let id = UUID()
        let text: String
        let role: MessageBubble.Role
        let time: Date
        var status: MessageBubble.Status? = nil
    }

    @State private var messages: [Message] = [
        Message(text: "How much did I spend on food this month?", role: .outgoing,
                time: .now.addingTimeInterval(-600), status: .read),
        Message(text: "**48 200 ₸** on food, 12% less than in October:\n\n- Groceries: 36 700 ₸\n- Cafés: 11 500 ₸",
                role: .incoming, time: .now.addingTimeInterval(-590)),
    ]
    @State private var text = ""
    @State private var isThinking = false

    var body: some View {
        ScrollView {
            LazyVStack(spacing: AppSpacing.sm) {
                ConversationDivider(date: .now)
                ForEach(messages) { message in
                    bubble(message)
                }
                if isThinking {
                    TypingIndicator()
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .screenPadding()
            .padding(.vertical, AppSpacing.md)
            .readableWidth()
        }
        .defaultScrollAnchor(.bottom)
        .scrollEdgeEffectStyle(.soft, for: .bottom)
        .safeAreaBar(edge: .bottom) {
            VStack(spacing: AppSpacing.sm) {
                if messages.count <= 2 && !isThinking {
                    SuggestionChips(["What is due this week?", "Where can I save?"],
                                    systemImage: "sparkles", inset: AppSpacing.lg) { send($0) }
                }
                MessageComposer(text: $text, placeholder: "Ask about your money…", isSending: isThinking) {
                    send(text)
                }
                .screenPadding()
            }
            .padding(.bottom, AppSpacing.sm)
            .readableWidth()
        }
        .navigationTitle("Assistant")
        .navigationBarTitleDisplayMode(.inline)
        .animation(AppAnimation.contentSpring, value: messages.count)
        .animation(AppAnimation.contentSpring, value: isThinking)
    }

    @ViewBuilder
    private func bubble(_ message: Message) -> some View {
        if message.role == .incoming {
            MessageBubble(markdown: message.text, time: message.time)
        } else {
            MessageBubble(message.text, role: .outgoing, time: message.time, status: message.status)
        }
    }

    private func send(_ line: String) {
        let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isThinking else { return }
        messages.append(Message(text: trimmed, role: .outgoing, time: .now, status: .sent))
        text = ""
        isThinking = true
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            isThinking = false
            messages.append(Message(text: "This is the Gallery, so the reply is a sample. In an app it comes from the assistant.",
                                    role: .incoming, time: .now))
        }
    }
}

// MARK: - Edit sheet

/// docs/design-system.md §4, Edit sheet: ✕ and ✓ in the toolbar over glass cards of rows, the
/// validation under them (Dalada's forms; Tenra's sheets add an `EditableHero` on top).
private struct EditSheetPattern: View {
    @Environment(\.dismiss) private var dismiss

    @State private var name = "Altai in June"
    @State private var kind = "hike"
    @State private var start = Date.now
    @State private var nights = 5
    @State private var shares = true
    @State private var notes = ""
    @State private var isSaving = false

    private var isNameMissing: Bool { name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        EditSheetContainer(
            title: "Edit trip",
            isSaveDisabled: isNameMissing,
            isSaving: isSaving,
            wrapInForm: false,
            onSave: { save() },
            onCancel: { dismiss() }
        ) {
            ScrollView {
                VStack(spacing: AppSpacing.xl) {
                    FormSection(header: "Trip") {
                        FormTextField(text: $name, placeholder: "Name", style: .row)
                        UniversalRow("Kind", icon: "figure.hiking",
                                     accessory: .menu($kind, options: [
                                         (label: "Hike", value: "hike"),
                                         (label: "Fishing", value: "fishing"),
                                         (label: "Camp", value: "camp"),
                                     ]))
                        UniversalRow("Start", icon: "calendar", accessory: .date($start))
                        UniversalRow("Nights", icon: "moon.stars", accessory: .stepper($nights, in: 1...30))
                    }
                    FormSection(footer: "Members see the plan and the packing list.") {
                        UniversalRow("Share with members", icon: "person.2", accessory: .toggle($shares))
                    }
                    FormSection(header: "Notes") {
                        FormTextField(text: $notes, placeholder: "What to remember",
                                      style: .rowMultiline(min: 3, max: 6))
                    }
                    if isNameMissing {
                        InlineStatusText(message: "A trip needs a name.", type: .warning)
                    }
                }
                .screenPadding()
                .padding(.vertical, AppSpacing.md)
            }
        }
    }

    private func save() {
        isSaving = true
        Task {
            try? await Task.sleep(for: .seconds(1))
            dismiss()
        }
    }
}

#Preview { NavigationStack { PatternsScreen() } }

// MARK: - Search

/// Search: the system field with DesignKit's suggestions under it (recent searches and
/// suggestions), the results as `ItemRow`s in a `FormSection`, `EmptyState` when nothing matches.
private struct SearchPattern: View {
    private struct Place: Identifiable {
        let id: String
        let title: String
        let kind: String
        let symbol: String
        let distance: String
    }

    private static let places = [
        Place(id: "bal", title: "Big Almaty Lake", kind: "Lake", symbol: "drop.fill", distance: "28 km"),
        Place(id: "kap", title: "Kapchagay", kind: "Reservoir", symbol: "water.waves", distance: "70 km"),
        Place(id: "med", title: "Medeu", kind: "Trail", symbol: "figure.hiking", distance: "15 km"),
        Place(id: "cha", title: "Charyn Canyon", kind: "Canyon", symbol: "mountain.2.fill", distance: "200 km"),
        Place(id: "kol", title: "Kolsai Lakes", kind: "Lake", symbol: "drop.fill", distance: "280 km"),
    ]

    @State private var query = ""
    @State private var recent = RecentSearches(["Kapchagay", "canyon"])

    private var suggestions: [SearchSuggestion] {
        Self.places.map { SearchSuggestion($0.title, subtitle: $0.kind, icon: .sfSymbol($0.symbol), id: $0.id) }
    }

    private var results: [Place] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return Self.places }
        return Self.places.filter { SearchMatch.matches(trimmed, $0.title, $0.kind) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xl) {
                if results.isEmpty {
                    EmptyState(icon: "magnifyingglass", title: "Nothing found",
                               description: "Try another name, or a kind of place: a lake, a trail.")
                } else {
                    FormSection(header: query.isEmpty ? "Nearby" : "Results") {
                        ForEach(results) { place in
                            ItemRow(place.title, detail: place.distance,
                                    meta: [MetaLine([.text(place.kind)])],
                                    leading: .symbol(place.symbol))
                        }
                    }
                }
            }
            .screenPadding()
            .padding(.vertical, AppSpacing.md)
            .readableWidth()
        }
        .navigationTitle("Search")
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Places and kinds")
        .dsSearchSuggestions(text: $query, recent: $recent, suggestions: suggestions)
        .animation(AppAnimation.contentSpring, value: results.isEmpty)
    }
}

// MARK: - Profile

/// A person's profile: who they are, their counters, their streak, their medals and their
/// friends (Platina's and Dalada's profiles).
struct ProfilePattern: View {
    private static let friends = [("Timur Abenov", "@timur"), ("Dana Serik", "@dana"), ("Marat Ospan", "@marat")]

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                VStack(spacing: AppSpacing.sm) {
                    Avatar(name: "Aida Nurlanovna", size: AppIconSize.Tile.xxl)
                    Text("Aida Nurlanovna")
                        .font(AppTypography.h3)
                    Text("@aida · Almaty")
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.Text.secondary)
                }
                .frame(maxWidth: .infinity)
                StatsStrip(items: [
                    .init(value: "42", title: "trips"),
                    .init(value: "318 km", title: "walked"),
                    .init(value: "12", title: "friends"),
                ])
                StreakCard(systemImage: "flame.fill", isActive: true, title: "3 weeks in a row",
                           subtitle: "A trip every week since November", value: "21", valueCaption: "days")
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    SectionHeader("Achievements")
                    HStack(alignment: .top, spacing: AppSpacing.lg) {
                        AchievementTile(title: "First summit", systemImage: "mountain.2.fill", color: .orange,
                                        isEarned: true, medalSize: 72)
                        AchievementTile(title: "Ten lakes", systemImage: "drop.fill", color: .teal,
                                        isEarned: true, medalSize: 72)
                        AchievementTile(title: "Night camp", systemImage: "moon.stars.fill", color: .indigo,
                                        isEarned: false, medalSize: 72, progressText: "2 of 5")
                    }
                    .frame(maxWidth: .infinity)
                }
                FormSection(header: "Friends") {
                    ForEach(Self.friends, id: \.1) { friend in
                        PersonRow(name: friend.0, subtitle: friend.1) { DisclosureChevron() }
                    }
                }
            }
            .screenPadding()
            .padding(.vertical, AppSpacing.md)
            .readableWidth()
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Activity

/// What happened, and what people said about it: a day as an `ActivityTimeline`, comments with
/// reactions, reviews that load page by page, and a field to reply (Dalada's trips).
private struct ActivityPattern: View {
    private struct Event: Identifiable {
        let id: Int
        let title: String
        let detail: String
        let symbol: String
    }

    private static let events = [
        Event(id: 0, title: "Left Almaty", detail: "06:10", symbol: "car.fill"),
        Event(id: 1, title: "Check-in: Big Almaty Lake", detail: "08:45 · clear, 12 °C", symbol: "mappin"),
        Event(id: 2, title: "Caught a pike, 2.1 kg", detail: "10:20 · released", symbol: "fish.fill"),
    ]

    @State private var likes = 12
    @State private var liked = true
    @State private var reviews = 1
    @State private var loadState: LoadMoreState = .more
    @State private var reply = ""

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    SectionHeader("Today")
                    ActivityTimeline(Self.events) { event in
                        TimelineMarker(systemImage: event.symbol)
                    } content: { event in
                        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                            Text(event.title).font(AppTypography.bodyEmphasis)
                            Text(event.detail)
                                .font(AppTypography.caption)
                                .foregroundStyle(AppColors.Text.secondary)
                        }
                    }
                    .padding(AppSpacing.lg)
                    .cardStyle()
                }
                FormSection(header: "Comments") {
                    CommentRow(author: "Timur", date: .now.addingTimeInterval(-3_600),
                               text: AttributedString("Thin ice near the north shore, fine in the bay.")) {
                        EmptyView()
                    } actions: {
                        ReactionButton(systemImage: "hand.thumbsup", selectedSystemImage: "hand.thumbsup.fill",
                                       count: likes, isSelected: liked, accessibilityLabel: "Like") {
                            liked.toggle()
                            likes += liked ? 1 : -1
                        }
                        Button("Reply") {}.buttonStyle(.borderless)
                    }
                    .padding(.vertical, AppSpacing.md)
                    CommentRow(author: "Dana", date: .now.addingTimeInterval(-600),
                               text: AttributedString("We are going on Saturday, who is in?")) {
                        EmptyView()
                    } actions: {
                        Button("Reply") {}.buttonStyle(.borderless)
                    }
                    .padding(.vertical, AppSpacing.md)
                }
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    SectionHeader("Reviews")
                    ForEach(0..<reviews, id: \.self) { index in
                        ReviewCard(author: index.isMultiple(of: 2) ? "Marat" : "Aru", rating: index.isMultiple(of: 2) ? 5 : 4,
                                   date: .now.addingTimeInterval(-86_400 * Double(index + 1)),
                                   text: "Quiet spot, clean water, a good road until the last two kilometres.")
                    }
                    LoadMoreFooter(state: loadState, rows: 1, onLoad: { await loadMore() }) {
                        ReviewCardSkeleton()
                    }
                }
            }
            .screenPadding()
            .padding(.vertical, AppSpacing.md)
            .readableWidth()
        }
        .scrollEdgeEffectStyle(.soft, for: .bottom)
        .safeAreaBar(edge: .bottom) {
            MessageComposer(text: $reply, placeholder: "Write a comment") { reply = "" }
                .screenPadding()
                .padding(.bottom, AppSpacing.sm)
                .readableWidth()
        }
        .navigationTitle("Trip to the lake")
        .navigationBarTitleDisplayMode(.inline)
        .animation(AppAnimation.contentSpring, value: reviews)
    }

    private func loadMore() async {
        loadState = .loading
        try? await Task.sleep(for: .seconds(1))
        reviews += 1
        loadState = reviews >= 3 ? .end : .more
    }
}

// MARK: - Article

/// A guide to read: its photos, title and facts, who went, the text in blocks, a long note that
/// opens, and a way to pass it on (Dalada's and Platina's guides).
private struct ArticlePattern: View {
    private static let blocks: [ArticleBody.Block] = [
        .paragraph("Ice on the lake holds from late December to early March. Check it before every trip: it is thinner near the inflows and over the springs."),
        .heading("What to take", level: 2),
        .bullets(["Ice picks around the neck", "A rope of 15 metres", "A spud bar to test the ice ahead"]),
        .heading("On the ice", level: 2),
        .steps(["Walk in single file, five metres apart.", "Test the ice ahead of you every few steps.", "Turn back at dark or wet ice."]),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                PhotoCarousel(Array(GalleryPhoto.samples.prefix(4))) { GalleryPhotoView(photo: $0) }
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("Safe on the ice")
                        .font(AppTypography.h2)
                    MetaLine([.label("Big Almaty Lake", systemImage: "mappin"), .text("6 min read")])
                    HStack(spacing: AppSpacing.sm) {
                        AvatarGroup(names: ["Ayan", "Dana", "Marat", "Aru", "Timur"], maxVisible: 3, size: 32)
                        Text("Five went in January")
                            .font(AppTypography.bodySmall)
                            .foregroundStyle(AppColors.Text.secondary)
                    }
                }
                ArticleBody(Self.blocks)
                ExpandableText("The lake is a protected area: the rangers at the gate ask for a fee, fires are allowed only at the marked spots, and the road closes after a heavy snowfall until it is cleared. Call the park office before you go in February.",
                               lineLimit: 2)
                DSButton("Share the guide", systemImage: "square.and.arrow.up", fullWidth: true) {}
            }
            .screenPadding()
            .padding(.vertical, AppSpacing.md)
            .readableWidth()
        }
        .navigationTitle("Guide")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Offline

/// Offline: a banner over what was saved, pull to refresh, and the part that needs the network
/// as a skeleton that gives way, or an error with Try again.
private struct OfflinePattern: View {
    enum Connection: String, CaseIterable, Identifiable {
        case offline = "Offline"
        case loading = "Loading"
        case failed = "Failed"
        case online = "Online"

        var id: String { rawValue }
    }

    private static let saved = [("Big Almaty Lake", "drop.fill"), ("Medeu trail", "figure.hiking"), ("Kolsai Lakes", "drop.fill")]

    @State private var connection: Connection = .offline

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                if connection == .offline {
                    StatusBanner("You are offline. Saved places still open.", status: .warning,
                                 systemImage: "wifi.slash")
                }
                FormSection(header: "Saved") {
                    ForEach(Self.saved, id: \.0) { place in
                        ItemRow(place.0, meta: [MetaLine([.text("Saved for offline")])], leading: .symbol(place.1))
                    }
                }
                if connection == .failed {
                    EmptyState(title: "Nearby did not load", description: "Check the connection and try again.",
                               actionTitle: "Try again", action: { connection = .loading }, style: .error)
                } else if connection != .offline {
                    SkeletonReveal(isLoading: connection == .loading) {
                        FormSection(header: "Nearby") {
                            ItemRow("Kapchagay", detail: "70 km", meta: [MetaLine([.text("Reservoir")])], leading: .symbol("water.waves"))
                            ItemRow("Charyn Canyon", detail: "200 km", meta: [MetaLine([.text("Canyon")])], leading: .symbol("mountain.2.fill"))
                        }
                    } skeleton: {
                        CardListSkeleton(layout: .section, count: 2)
                    }
                }
            }
            .screenPadding()
            .padding(.vertical, AppSpacing.md)
            .readableWidth()
        }
        .dsRefreshable {
            try? await Task.sleep(for: .seconds(1))
        }
        .navigationTitle("Places")
        // The Gallery's own control: the states the screen goes through.
        .safeAreaBar(edge: .bottom) {
            Picker("Connection", selection: $connection) {
                ForEach(Connection.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .screenPadding()
            .padding(.bottom, AppSpacing.sm)
        }
        .animation(AppAnimation.contentSpring, value: connection)
    }
}

// MARK: - Progress

/// Progress towards a goal: the whole in a ring, the days in a heatmap, the parts in bars, the
/// streak, and the medals on the way (Platina's trophies, Dalada's checklists).
private struct ProgressPattern: View {
    private static let parts: [(String, Double)] = [("Bronze", 0.9), ("Silver", 0.6), ("Gold", 0.35), ("Platinum", 0)]

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                HStack(spacing: AppSpacing.lg) {
                    ProgressRing(progress: 0.68, size: 96, lineWidth: 8, showsTrack: true)
                    VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                        Text("68%")
                            .font(AppTypography.h2)
                        Text("34 of 50 trophies")
                            .font(AppTypography.bodySmall)
                            .foregroundStyle(AppColors.Text.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .padding(AppSpacing.lg)
                .cardStyle()
                FormSection(header: "By grade") {
                    ForEach(Self.parts, id: \.0) { part in
                        VStack(alignment: .leading, spacing: AppSpacing.xs) {
                            HStack {
                                Text(part.0).font(AppTypography.body)
                                Spacer()
                                Text(part.1.formatted(.percent.precision(.fractionLength(0))))
                                    .font(AppTypography.bodySmall)
                                    .foregroundStyle(AppColors.Text.secondary)
                            }
                            LinearProgressBar(value: part.1, animatesOnAppear: false)
                        }
                        .padding(.vertical, AppSpacing.md)
                    }
                }
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    SectionHeader("Days played")
                    CalendarHeatmap(values: GallerySamples.spendingByDay(days: 112), weeks: 16)
                        .padding(AppSpacing.lg)
                        .cardStyle()
                }
                StreakCard(systemImage: "flame.fill", isActive: true, title: "5 days in a row",
                           subtitle: "Play today to keep it", value: "5", valueCaption: "days")
                AchievementProgressRow(label: "Up next:", title: "Night owl", progressText: "7 of 10 after midnight",
                                       fraction: 0.7, systemImage: "moon.stars.fill", color: .indigo)
                    .padding(AppSpacing.lg)
                    .cardStyle()
            }
            .screenPadding()
            .padding(.vertical, AppSpacing.md)
            .readableWidth()
        }
        .navigationTitle("Progress")
        .navigationBarTitleDisplayMode(.inline)
    }
}
