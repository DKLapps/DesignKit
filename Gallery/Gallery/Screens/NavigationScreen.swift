//
//  NavigationScreen.swift
//  DesignKit Gallery
//
//  Headers and navigation: section headers, a detail screen's hero, the carousel, onboarding
//  steps, the tab bar's plus.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct NavigationScreen: View {
    static let title = "Headers & Navigation"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        SectionHeaderPage()
        HeroSectionPage()
        UniversalCarouselPage()
        OnboardingStepIndicatorPage()
        PlusTabLabelPage()
        CreatureTabLabelPage()
        LiveSessionBarPage()
        PagerArrowsPage()
    }
}

private struct SectionHeaderPage: View {
    @State private var style: SectionHeader.Style = .default
    @State private var showsIcon = true
    @State private var trailingSymbol = ""
    @State private var tinted = false
    @State private var trailing = 1
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "SectionHeader",
            summary: "The title over a section in three styles: default (a form, a card, a List section, a screen's with the screen padding), large (a screen's own sections) and card (a day in a transaction list), with symbols around the title and an optional action at the end of the line.",
            apps: [.tenra, .dalada, .platina],
            canvas: .fill,
            notes: [
                "Both symbols show in every style (3.2.0), in the title's font: the one before the title in the accent, the one right after it in the tertiary grey. Tint colours both.",
                "The symbol after the title says what the header does: chevron.forward for one that leads somewhere (wrap it in a NavigationLink), info.circle for one that explains.",
                "The action (1.15.0) is any view: a NavigationLink “All”, a button, a spinner, a day's total. It takes bodySmall and sits inside the style's padding.",
                "9.28.2: a flat DSButton as the action ends at the header's edge, over the edge of the card under it; it takes the same taps.",
                "8.0.0: one look for a section's title, bold and in sentence case, in a List's header too. compact, the small grey uppercase label, is removed (docs/migration-8.0.md); default has no padding of its own, so on a screen add .screenPadding().",
                "2.0.0: SectionHeaderView before; DateSectionHeaderView is the card style with the day's total as the action.",
            ],
            styles: ["default", "large", "card"],
            code: headerCode,
            cases: headerCases
        ) {
            if state == .loading {
                SectionHeaderSkeleton(style: style, showsTrailing: trailing != 0, showsIcon: showsIcon)
            } else {
                switch trailing {
                case 1:
                    header(leading: "map") {
                        NavigationLink("All") { Text("All trips").navigationTitle("Trips") }
                    }
                case 2:
                    header(leading: "icloud.and.arrow.up") {
                        ProgressView()
                    }
                case 3:
                    header(leading: "calendar") {
                        FormattedAmountText(amount: 45_000, currency: "KZT", prefix: "-",
                                            fontSize: AppTypography.bodySmall, fontWeight: .semibold,
                                            color: AppColors.Text.tertiary)
                    }
                default:
                    SectionHeader(title, systemImage: showsIcon ? "map" : nil,
                                  trailingSystemImage: trailingSymbol.isEmpty ? nil : trailingSymbol,
                                  tint: tinted ? AppColors.Status.positive : nil, style: style)
                }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Style", selection: $style, options: [
                ("Default", .default), ("Large", .large), ("Card", .card),
            ])
            ChoiceControl("Action", selection: $trailing, options: [("None", 0), ("All", 1), ("Spinner", 2), ("Total", 3)])
            ToggleControl("Icon before the title", isOn: $showsIcon)
            ChoiceControl("Icon after the title (3.2.0)", selection: $trailingSymbol, options: [
                ("None", ""), ("Chevron", "chevron.forward"), ("Info", "info.circle"),
            ])
            ToggleControl("Tint (green)", isOn: $tinted)
        }
    }

    private func header<Trailing: View>(leading: String, @ViewBuilder trailing: () -> Trailing) -> SectionHeader {
        SectionHeader(title, systemImage: showsIcon ? leading : nil,
                      trailingSystemImage: trailingSymbol.isEmpty ? nil : trailingSymbol,
                      tint: tinted ? AppColors.Status.positive : nil, style: style, trailing: trailing)
    }

    private var title: String {
        switch style {
        case .card: "Yesterday"
        default: "Recent trips"
        }
    }

    /// The symbol before the title, as the preview picks it for the action.
    private var leadingSymbol: String {
        switch trailing {
        case 2: "icloud.and.arrow.up"
        case 3: "calendar"
        default: "map"
        }
    }

    /// The action at the end of the line, as the call writes it; nil without one.
    private var actionCode: String? {
        switch trailing {
        case 1:
            return SwiftCode.call("NavigationLink", [.text("All")], trailing: "TripsView()")
        case 2:
            return "ProgressView()"
        case 3:
            return SwiftCode.call("FormattedAmountText", [
                .labeled("amount", "45_000"),
                .text("currency", "KZT"),
                .text("prefix", "-"),
                .labeled("fontSize", "AppTypography.bodySmall"),
                .labeled("color", "AppColors.Text.tertiary"),
            ])
        default:
            return nil
        }
    }

    /// The call as the controls set it, the defaults left out.
    private var headerCode: String {
        if state == .loading {
            return SwiftCode.call("SectionHeaderSkeleton", [
                .option("style", ".\(style)", default: ".default"),
                .flag("showsTrailing", trailing != 0),
                .flag("showsIcon", showsIcon),
            ])
        }
        return SwiftCode.call("SectionHeader", [
            .text(title),
            showsIcon ? .text("systemImage", leadingSymbol) : nil,
            trailingSymbol.isEmpty ? nil : .text("trailingSystemImage", trailingSymbol),
            tinted ? .labeled("tint", "AppColors.Status.positive") : nil,
            .option("style", ".\(style)", default: ".default"),
        ], trailing: actionCode)
    }

    /// Headers as the apps' screens use them.
    private var headerCases: [SpecimenCase] {
        [
            SpecimenCase("Recent trips") {
                style = .default; showsIcon = true; trailingSymbol = ""; tinted = false; trailing = 1
                state = .content
            },
            SpecimenCase("Day total") {
                style = .card; showsIcon = false; trailingSymbol = ""; tinted = false; trailing = 3
                state = .content
            },
            SpecimenCase("Syncing") {
                style = .large; showsIcon = true; trailingSymbol = ""; tinted = false; trailing = 2
                state = .content
            },
            SpecimenCase("With info") {
                style = .default; showsIcon = false; trailingSymbol = "info.circle"; tinted = false; trailing = 0
                state = .content
            },
            SpecimenCase("Leads on") {
                style = .large; showsIcon = true; trailingSymbol = "chevron.forward"; tinted = true; trailing = 0
                state = .content
            },
        ]
    }
}

private struct HeroSectionPage: View {
    @State private var showsProgress = true
    @State private var showsIcon = true
    @State private var spent = 185_000.0
    @State private var onColor = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "HeroSection",
            summary: "The top of a detail screen: the icon, the name, the main amount, a subtitle and progress.",
            apps: [.tenra],
            canvas: onColor ? .bleed : .tall(minHeight: 300),
            notes: ["Inside .heroBackground (4.5.0) its text is white and the subtitle semibold."],
            anatomy: [
                "Icon: an 80 pt glass circle that springs in; `nil` draws a placeholder, `showsIcon: false` none (`icon:`)",
                "Progress ring, optional: around the icon, with its label and percent at the bottom (`progress:`)",
                "Title: centred, in `h1` (`title:`)",
                "Amount, optional: formatted, or a metric as text in its place (`primaryAmount:`, `primaryText:`)",
                "Accessory, optional: centred under the amount, such as a trend badge (`accessory:`)",
                "Subtitle, optional: a line under it all, white and semibold on a hero background (`subtitle:`)",
            ],
            code: heroCode,
            cases: heroCases
        ) {
            if state == .loading {
                HeroSectionSkeleton(showsIcon: showsIcon, showsProgress: showsProgress)
            } else {
                HeroSection(
                    icon: .sfSymbol("fork.knife"),
                    title: "Food",
                    iconTint: .monochrome(.orange),
                    showsIcon: showsIcon,
                    primaryAmount: spent,
                    primaryCurrency: "KZT",
                    subtitle: "This month",
                    progress: showsProgress ? ProgressConfig(current: spent, total: 250_000, label: "Budget", color: .orange) : nil
                )
                .galleryHeroBackground(onColor, color: AppColors.Status.warning)
            }
        } controls: {
            StateControl(state: $state)
            HeroBackgroundControl(onColor: $onColor)
            ToggleControl("Icon", isOn: $showsIcon)
            ToggleControl("Progress", isOn: $showsProgress)
            SliderControl("Spent of 250 000", value: $spent, in: 0...400_000, step: 1_000)
        }
    }

    /// The call as the controls set it, the defaults left out.
    private var heroCode: String {
        if state == .loading {
            return SwiftCode.call("HeroSectionSkeleton", [
                .flag("showsIcon", showsIcon, default: true),
                .flag("showsProgress", showsProgress),
            ])
        }
        let amount = SwiftCode.number(spent)
        let progress = SwiftCode.call("ProgressConfig", [
            .labeled("current", amount),
            .labeled("total", "250_000"),
            .text("label", "Budget"),
            .labeled("color", "category.color"),
        ])
        let hero = SwiftCode.call("HeroSection", [
            .labeled("icon", #".sfSymbol("fork.knife")"#),
            .text("title", "Food"),
            .labeled("iconTint", ".monochrome(category.color)"),
            .flag("showsIcon", showsIcon, default: true),
            .labeled("primaryAmount", amount),
            .text("primaryCurrency", "KZT"),
            .text("subtitle", "This month"),
            showsProgress ? .labeled("progress", progress) : nil,
        ])
        return onColor ? SwiftCode.modifier(hero, "heroBackground", [.positional("AppColors.Status.warning")]) : hero
    }

    /// A category's month as Tenra's detail screen shows it.
    private var heroCases: [SpecimenCase] {
        [
            SpecimenCase("Under budget") {
                spent = 120_000; showsProgress = true; showsIcon = true; onColor = false; state = .content
            },
            SpecimenCase("Over budget") {
                spent = 320_000; showsProgress = true; showsIcon = true; onColor = false; state = .content
            },
            SpecimenCase("Nothing spent") {
                spent = 0; showsProgress = false; showsIcon = true; onColor = false; state = .content
            },
            SpecimenCase("On colour") {
                spent = 185_000; showsProgress = true; showsIcon = true; onColor = true; state = .content
            },
        ]
    }
}

private struct UniversalCarouselPage: View {
    @State private var cards = true
    @State private var dims = true
    @State private var filter = "month"

    var body: some View {
        ComponentPage(
            name: "UniversalCarousel",
            summary: "The only horizontal scroller: filter chips or cards; .carouselItemTransition() dims cards as they scroll off.",
            apps: [.tenra],
            canvas: .bleed,
            notes: ["Presets: .standard, .filter, .cards (spacing, padding, snapping)."],
            code: carouselCode,
            cases: carouselCases
        ) {
            if cards {
                UniversalCarousel(config: .cards) {
                    ForEach(["Kaspi Gold", "Halyk", "Freedom", "Jusan"], id: \.self) { name in
                        BalanceCard(iconSource: .sfSymbol("creditcard.fill"), title: name,
                                    amount: 120_000, currency: "KZT")
                            .carouselItemTransition(isEnabled: dims)
                    }
                }
            } else {
                UniversalCarousel(config: .filter) {
                    ForEach(["week", "month", "year", "all"], id: \.self) { key in
                        UniversalFilterButton(title: key.capitalized, isSelected: filter == key, onTap: { filter = key })
                    }
                }
            }
        } controls: {
            ChoiceControl("Content", selection: $cards, options: [("Cards", true), ("Filters", false)])
            ToggleControl("Dim cards off-screen", isOn: $dims)
        }
    }

    /// The call as the controls set it.
    private var carouselCode: String {
        if cards {
            let card = SwiftCode.call("BalanceCard", [
                .labeled("iconSource", "account.icon"),
                .labeled("title", "account.name"),
                .labeled("amount", "account.balance"),
                .labeled("currency", "account.currency"),
            ])
            let item = dims ? SwiftCode.modifier(card, "carouselItemTransition") : card
            return SwiftCode.call("UniversalCarousel", [.labeled("config", ".cards")],
                                  trailing: "ForEach(accounts) { account in\n" + SwiftCode.indent(item) + "\n}")
        }
        let chip = SwiftCode.call("UniversalFilterButton", [
            .labeled("title", "period.title"),
            .labeled("isSelected", "selection == period"),
            .labeled("onTap", "{ selection = period }"),
        ])
        return SwiftCode.call("UniversalCarousel", [.labeled("config", ".filter")],
                              trailing: "ForEach(periods) { period in\n" + SwiftCode.indent(chip) + "\n}")
    }

    /// The carousels of Tenra's screens.
    private var carouselCases: [SpecimenCase] {
        [
            SpecimenCase("Accounts") {
                cards = true; dims = true; filter = "month"
            },
            SpecimenCase("No dimming") {
                cards = true; dims = false; filter = "month"
            },
            SpecimenCase("Periods") {
                cards = false; dims = true; filter = "month"
            },
            SpecimenCase("Whole year") {
                cards = false; dims = true; filter = "year"
            },
        ]
    }
}

private struct OnboardingStepIndicatorPage: View {
    @State private var step = 1

    var body: some View {
        ComponentPage(
            name: "OnboardingStepIndicator",
            summary: "Where onboarding is: a symbol per step, the current one in the accent.",
            apps: [.tenra, .dalada],
            code: indicatorCode,
            cases: indicatorCases
        ) {
            OnboardingStepIndicator(currentStep: step, symbols: ["map", "tent.fill", "person.2.fill", "checkmark.seal.fill"])
        } controls: {
            StepperControl("Step", value: $step, in: 0...3)
        }
    }

    /// The call as the controls set it.
    private var indicatorCode: String {
        let symbols = SwiftCode.array(["map", "tent.fill", "person.2.fill", "checkmark.seal.fill"].map(SwiftCode.string))
        return SwiftCode.call("OnboardingStepIndicator", [
            .number("currentStep", Double(step)),
            .labeled("symbols", symbols),
        ])
    }

    /// Steps of Dalada's first sign-in.
    private var indicatorCases: [SpecimenCase] {
        [
            SpecimenCase("First step") {
                step = 0
            },
            SpecimenCase("Halfway") {
                step = 2
            },
            SpecimenCase("Last step") {
                step = 3
            },
        ]
    }
}

private struct PlusTabLabelPage: View {
    @State private var isExpanded = false

    var body: some View {
        ComponentPage(
            name: "PlusTabLabel",
            summary: "The tab bar's “+” that turns into × while its menu is open.",
            apps: [.tenra],
            code: plusCode,
            cases: plusCases
        ) {
            PlusTabLabel(isExpanded: isExpanded)
                .font(AppTypography.bodyEmphasis)
                .onTapGesture { withAnimation(AppAnimation.contentSpring) { isExpanded.toggle() } }
        } controls: {
            ToggleControl("Expanded", isOn: $isExpanded)
        }
    }

    /// The call as the controls set it.
    private var plusCode: String {
        SwiftCode.call("PlusTabLabel", [.labeled("isExpanded", isExpanded ? "true" : "false")])
    }

    /// The tab with its menu closed and open.
    private var plusCases: [SpecimenCase] {
        [
            SpecimenCase("Closed") {
                isExpanded = false
            },
            SpecimenCase("Menu open") {
                isExpanded = true
            },
        ]
    }
}

private struct CreatureTabLabelPage: View {
    @State private var title = "Assistant"

    var body: some View {
        ComponentPage(
            name: "CreatureTabLabel",
            summary: "An assistant's tab: ParticleCreature's still glyph (twelve dots and two eyes) over a title, tinted by the bar.",
            since: "4.8.0",
            apps: [.tenra, .platina],
            notes: [
                "A tab item takes only an image and a text, so the live creature waits inside the screen the tab opens.",
                "The glyph is CreatureGlyph.symbol: a symbol, so the bar and the sidebar size, line up and tint it like the other tabs.",
            ],
            code: creatureTabCode,
            cases: creatureTabCases
        ) {
            CreatureTabLabel(title: title)
                .foregroundStyle(AppColors.accent)
        } controls: {
            TextControl("Title", text: $title)
        }
    }

    /// The call as the controls set it.
    private var creatureTabCode: String {
        SwiftCode.call("CreatureTabLabel", [.text("title", title)])
    }

    /// The assistants' tab titles.
    private var creatureTabCases: [SpecimenCase] {
        [
            SpecimenCase("Assistant") {
                title = "Assistant"
            },
            SpecimenCase("Short name") {
                title = "Ten"
            },
            SpecimenCase("Long name") {
                title = "Ask your assistant"
            },
        ]
    }
}

private struct LiveSessionBarPage: View {
    @State private var isPaused = false
    @State private var showsDetail = true
    @State private var startedAt = Date.now.addingTimeInterval(-754)
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "LiveSessionBar",
            summary: "Something going on above the tabs: a recording dot (a pause sign when paused), the running time, a detail; a tap opens it.",
            since: "2.8.0",
            apps: [.dalada],
            canvas: .fill,
            notes: [
                ".liveSessionAccessory(isEnabled:) puts it in the tab bar's bottom accessory (iOS 26.1). On iOS 26.0 nothing is shown: offer another way back (LiveSessionAccessory.isAvailable).",
                "The dot beats three times when the bar appears and when the session resumes, then stays still; the system counts the clock (“12:05”, “1:02:34”). Nothing redraws the bar's glass every frame for the hours a session runs (8.23.0). Turn “Paused” off to see the beats.",
            ],
            anatomy: [
                "State: a red recording dot that beats a few times, or an amber pause sign (`isPaused:`)",
                "Clock: the time since it started, counted by the system (`startedAt:`)",
                "Detail, optional: after the clock in grey, such as “3.2 km” (`detail:`)",
                "Chevron: up, on the trailing edge; a tap anywhere on the bar opens the session (`onOpen:`)",
            ],
            code: sessionCode,
            cases: sessionCases
        ) {
            if state == .loading {
                LiveSessionBarSkeleton()
                    .padding(.vertical, AppSpacing.md)
            } else {
                LiveSessionBar(startedAt: startedAt, isPaused: isPaused, detail: showsDetail ? "3.2 km" : nil,
                               accessibilityLabel: "Trip recording in progress") {}
                    .padding(.vertical, AppSpacing.md)
                    .glassEffect(.regular, in: Capsule())
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Paused", isOn: $isPaused)
            ToggleControl("Detail", isOn: $showsDetail)
            ActionControl("Restart the clock") { startedAt = .now }
        }
    }

    /// The bar in the tab bar's accessory, as the controls set it, the defaults left out.
    private var sessionCode: String {
        if state == .loading {
            return SwiftCode.call("LiveSessionBarSkeleton")
        }
        let bar = SwiftCode.call("LiveSessionBar", [
            .labeled("startedAt", "recorder.startedAt"),
            .flag("isPaused", isPaused),
            showsDetail ? .text("detail", "3.2 km") : nil,
            .text("accessibilityLabel", "Trip recording in progress"),
        ], trailing: "showsRecording = true")
        return SwiftCode.modifier("TabView { … }", "liveSessionAccessory", [.labeled("isEnabled", "recorder.isActive")],
                                  trailing: bar)
    }

    /// Sessions as the apps record them.
    private var sessionCases: [SpecimenCase] {
        [
            SpecimenCase("Recording") {
                isPaused = false; showsDetail = true; startedAt = Date.now.addingTimeInterval(-754); state = .content
            },
            SpecimenCase("Paused") {
                isPaused = true; showsDetail = true; startedAt = Date.now.addingTimeInterval(-754); state = .content
            },
            SpecimenCase("Over an hour") {
                isPaused = false; showsDetail = true; startedAt = Date.now.addingTimeInterval(-3_754); state = .content
            },
            SpecimenCase("No detail") {
                isPaused = false; showsDetail = false; startedAt = Date.now.addingTimeInterval(-42); state = .content
            },
        ]
    }
}

private struct PagerArrowsPage: View {
    @State private var index = 2
    @State private var showsArrows = true

    private let months = ["July", "August", "September", "October"]

    var body: some View {
        ComponentPage(
            name: "PagerArrows",
            summary: "Step through pages with arrows as well as a swipe: a chevron on each side of the content, greyed at either end.",
            since: "2.9.0",
            apps: [.tenra],
            canvas: .fill,
            notes: ["Put it over a paged TabView's content: the swipe animates itself, an arrow animates the page change."],
            code: pagerCode,
            cases: pagerCases
        ) {
            PagerArrows(index: $index, count: months.count, showsArrows: showsArrows) {
                TabView(selection: $index) {
                    ForEach(months.indices, id: \.self) { page in
                        Text(months[page])
                            .font(AppTypography.h3)
                            .frame(maxWidth: .infinity, minHeight: 120)
                            .tag(page)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 140)
            }
        } controls: {
            ToggleControl("Arrows", isOn: $showsArrows)
            StepperControl("Page", value: $index, in: 0...3)
        }
    }

    /// The call as the controls set it, the defaults left out.
    private var pagerCode: String {
        let page = SwiftCode.modifier(SwiftCode.call("MonthView", [.labeled("month", "months[page]")]),
                                      "tag", [.positional("page")])
        let pages = "ForEach(months.indices, id: \\.self) { page in\n" + SwiftCode.indent(page) + "\n}"
        let tabs = SwiftCode.modifier(SwiftCode.call("TabView", [.labeled("selection", "$month")], trailing: pages),
                                      "tabViewStyle", [.positional(".page(indexDisplayMode: .never)")])
        return SwiftCode.call("PagerArrows", [
            .labeled("index", "$month"),
            .labeled("count", "months.count"),
            .flag("showsArrows", showsArrows, default: true),
        ], trailing: tabs)
    }

    /// Months of a period pager.
    private var pagerCases: [SpecimenCase] {
        [
            SpecimenCase("First month") {
                index = 0; showsArrows = true
            },
            SpecimenCase("Last month") {
                index = 3; showsArrows = true
            },
            SpecimenCase("Swipe only") {
                index = 1; showsArrows = false
            },
        ]
    }
}

#Preview { NavigationStack { NavigationScreen() } }
