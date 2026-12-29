//
//  SheetsScreen.swift
//  DesignKit Gallery
//
//  Sheets and flows: a prompt, permission primers, onboarding and its pieces.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct SheetsScreen: View {
    static let title = "Sheets & Flows"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        PromptSheetPage()
        NotificationPermissionPromptPage()
        OnboardingPagerPage()
        OnboardingPagePage()
        OnboardingPageContainerPage()
        LoopOnboardingHeroPage()
        StoryPlayerPage()
        StoryStagePage()
        ShareCardSheetPage()
        DateRangePickerSheetPage()
        AmountEntrySheetPage()
        UnsavedChangesPage()
    }
}

/// A button that presents a sheet: the preview of a component that lives in one.
private struct PresentButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        DSButton(title, systemImage: "rectangle.portrait.bottomhalf.inset.filled",
                 appearance: .secondary, fullWidth: true, action: action)
    }
}

private struct PromptSheetPage: View {
    @State private var isPresented = false
    @State private var kind = 0
    @State private var working = true

    private struct Copy {
        let symbol, title, message, primary, secondary: String
    }

    private let copies = [
        Copy(symbol: "sparkles", title: "Enjoying the app?",
             message: "Your answer helps us decide what to improve next.",
             primary: "Love it!", secondary: "Not really"),
        Copy(symbol: "bell.badge", title: "Don't miss replies",
             message: "We'll tell you when a friend answers or a place you saved gets new rules.",
             primary: "Turn on", secondary: "Not now"),
    ]

    var body: some View {
        let copy = copies[kind]
        ComponentPage(
            name: "PromptSheet",
            summary: "A short question or a permission request in a sheet: a symbol on a disc, a title, a message, the main answer and a second one.",
            since: "1.5.0",
            apps: [.tenra, .dalada, .platina],
            notes: [
                "A permission primer is a PromptSheet (PermissionPrimerView before 2.0): onPrimary is async, the main button shows a spinner while it runs.",
                "The sheet is .medium by default and closes after either answer; detent: nil and dismissesOnAnswer: false leave both to the app.",
            ],
            code: promptCode,
            cases: promptCases
        ) {
            PresentButton(title: "Show the prompt") { isPresented = true }
                .sheet(isPresented: $isPresented) {
                    PromptSheet(
                        systemImage: copy.symbol,
                        title: copy.title,
                        message: copy.message,
                        primaryTitle: copy.primary,
                        secondaryTitle: copy.secondary,
                        onPrimary: {
                            if working { try? await Task.sleep(for: .seconds(1)) }
                        },
                        onSecondary: {}
                    )
                }
        } controls: {
            ChoiceControl("Copy", selection: $kind, options: [("Rating", 0), ("Permission", 1)])
            ToggleControl("Main answer takes a second", isOn: $working)
        }
    }

    /// The button and its sheet as the controls set them; the answers are the app's: an async
    /// main answer shows a spinner while it runs.
    private var promptCode: String {
        let copy = copies[kind]
        let primary = kind == 0 ? "askForReview()" : "requestNotifications()"
        let secondary = kind == 0 ? "openFeedback()" : "remindLater()"
        let onPrimary: String = "{ " + (working ? "await " : "") + primary + " }"
        let onSecondary: String = "{ " + secondary + " }"
        let prompt = SwiftCode.call("PromptSheet", [
            .text("systemImage", copy.symbol),
            .text("title", copy.title),
            .text("message", copy.message),
            .text("primaryTitle", copy.primary),
            .text("secondaryTitle", copy.secondary),
            .labeled("onPrimary", onPrimary),
            .labeled("onSecondary", onSecondary),
        ])
        let button = "Button(" + SwiftCode.string("Show the prompt") + ") { isPresented = true }"
        return SwiftCode.modifier(button, "sheet", [.labeled("isPresented", "$isPresented")], trailing: prompt)
    }

    /// A rating question and a permission primer that waits for the system.
    private var promptCases: [SpecimenCase] {
        [
            SpecimenCase("Rate the app") {
                kind = 0; working = false
            },
            SpecimenCase("Notifications") {
                kind = 1; working = true
            },
        ]
    }
}

private struct NotificationPermissionPromptPage: View {
    @State private var isPresented = false

    var body: some View {
        ComponentPage(
            name: "NotificationPermissionPrompt",
            summary: "Tenra's notification primer: a PromptSheet with the notification wording built in.",
            since: "2.0.0",
            apps: [.tenra],
            notes: ["NotificationPermissionView before 2.0."],
            code: promptCode
        ) {
            PresentButton(title: "Show it") { isPresented = true }
                .sheet(isPresented: $isPresented) {
                    NotificationPermissionPrompt(
                        onAllow: { isPresented = false },
                        onSkip: { isPresented = false }
                    )
                    .presentationDetents([.medium])
                }
        }
    }

    /// The button and its sheet; the prompt closes after either answer, the app sets the detent.
    private var promptCode: String {
        let prompt = SwiftCode.call("NotificationPermissionPrompt", [
            .labeled("onAllow", "{ await requestNotifications() }"),
            .labeled("onSkip", "{ remindLater() }"),
        ])
        let sheet = SwiftCode.modifier(prompt, "presentationDetents", [.positional("[.medium]")])
        let button = "Button(" + SwiftCode.string("Show it") + ") { isPresented = true }"
        return SwiftCode.modifier(button, "sheet", [.labeled("isPresented", "$isPresented")], trailing: sheet)
    }
}

private struct OnboardingPagerPage: View {
    @State private var isPresented = false

    var body: some View {
        ComponentPage(
            name: "OnboardingPager",
            summary: "Onboarding pages with dots, Skip where allowed and each page's own buttons.",
            since: "0.7.0",
            apps: [.dalada],
            notes: [
                "Parallax (2.3.0): as a page swipes, its HeroSymbol moves slower than the text and shrinks and fades a little. Off under Reduce Motion.",
            ],
            code: pagerCode
        ) {
            PresentButton(title: "Show onboarding") { isPresented = true }
                .fullScreenCover(isPresented: $isPresented) {
                    SampleOnboarding { isPresented = false }
                }
        }
    }

    /// The pager in its cover; `Page` is the app's enum of pages, with a symbol, a title and a
    /// message each, `next()` moves `page` on and `finish()` closes the cover.
    private var pagerCode: String {
        let pager = SwiftCode.call("OnboardingPager", [
            .labeled("pages", "Page.allCases"),
            .labeled("selection", "$page"),
            .labeled("canSkip", "{ $0 != .location && $0 != .done }"),
            .labeled("onSkip", "finish"),
        ])
        let page = "OnboardingPage(systemImage: page.symbol, title: page.title, message: page.message)"
        let button = "DSButton(page == .done ? \"Start\" : \"Next\", fullWidth: true) { next() }"
        var content: String = pager + " { page in\n" + SwiftCode.indent(page)
        content += "\n} actions: { page in\n" + SwiftCode.indent(button) + "\n}"
        let cover = "Button(" + SwiftCode.string("Show onboarding") + ") { isPresented = true }"
        return SwiftCode.modifier(cover, "fullScreenCover", [.labeled("isPresented", "$isPresented")], trailing: content)
    }
}

private struct OnboardingPagePage: View {
    @State private var showsAccessory = true
    @State private var ownHero = false

    private static let title = "Places"
    private static let message = "Lakes, rivers and camps with reviews from people who were there."

    var body: some View {
        ComponentPage(
            name: "OnboardingPage",
            summary: "One onboarding page: a hero symbol or the app's own picture, a title, a message and an accessory.",
            since: "0.7.0",
            apps: [.dalada],
            canvas: .tall(minHeight: 420),
            code: pageCode,
            cases: pageCases
        ) {
            page
        } controls: {
            ToggleControl("Own hero", isOn: $ownHero)
            ToggleControl("Accessory", isOn: $showsAccessory)
        }
    }

    @ViewBuilder private var page: some View {
        switch (ownHero, showsAccessory) {
        case (false, true):
            OnboardingPage(systemImage: "mappin.and.ellipse", title: Self.title, message: Self.message) {
                chips
            }
        case (false, false):
            OnboardingPage(systemImage: "mappin.and.ellipse", title: Self.title, message: Self.message)
        case (true, true):
            OnboardingPage(title: Self.title, message: Self.message) { size in
                creature(size)
            } accessory: {
                chips
            }
        case (true, false):
            OnboardingPage(title: Self.title, message: Self.message) { size in
                creature(size)
            }
        }
    }

    private var chips: some View {
        FlowLayout {
            ForEach(["Lake", "River", "Camp"], id: \.self) { Badge($0) }
        }
    }

    private func creature(_ size: CGFloat) -> some View {
        ParticleCreature(mood: .happy, style: .hero)
            .frame(width: size, height: size)
    }

    /// The page as the controls set it: the hero in a trailing closure when it is the app's
    /// own, then the accessory.
    private var pageCode: String {
        let badges = "ForEach([\"Lake\", \"River\", \"Camp\"], id: \\.self) { Badge($0) }"
        let chips = "FlowLayout {\n" + SwiftCode.indent(badges) + "\n}"
        var arguments: [SwiftCode.Argument?] = [
            .text("title", Self.title),
            .text("message", Self.message),
        ]
        guard ownHero else {
            arguments.insert(.text("systemImage", "mappin.and.ellipse"), at: 0)
            return SwiftCode.call("OnboardingPage", arguments, trailing: showsAccessory ? chips : nil)
        }
        let creature = "ParticleCreature(mood: .happy, style: .hero)\n    .frame(width: size, height: size)"
        var code = SwiftCode.call("OnboardingPage", arguments)
        code += " { size in\n" + SwiftCode.indent(creature) + "\n}"
        if showsAccessory { code += " accessory:" + SwiftCode.closure(chips) }
        return code
    }

    /// A page with chips under its text, one with the text alone, and one with the app's own
    /// picture.
    private var pageCases: [SpecimenCase] {
        [
            SpecimenCase("With chips") {
                ownHero = false
                showsAccessory = true
            },
            SpecimenCase("Text only") {
                ownHero = false
                showsAccessory = false
            },
            SpecimenCase("Own hero") {
                ownHero = true
                showsAccessory = false
            },
        ]
    }
}

private struct OnboardingPageContainerPage: View {
    @State private var isPresented = false
    @State private var content: OnboardingStepSample.Content = .list

    var body: some View {
        ComponentPage(
            name: "OnboardingPageContainer",
            summary: "Tenra's onboarding step: the step indicator, a title, content, Continue and Skip.",
            apps: [.tenra],
            notes: [
                "Put it in a NavigationStack: the step indicator and Skip are toolbar items.",
                "The content sits at the top of the screen and pads itself; a long one scrolls under the title.",
            ],
            code: stepCode,
            cases: stepCases
        ) {
            PresentButton(title: "Show a step") { isPresented = true }
                .fullScreenCover(isPresented: $isPresented) {
                    OnboardingStepSample(content: content) { isPresented = false }
                }
        } controls: {
            ChoiceControl("Content", selection: $content, options: [("List", .list), ("Chips", .chips)])
        }
    }

    /// The step in its cover; `next()` and `skip()` are the app's flow.
    private var stepCode: String {
        let step = SwiftCode.call("OnboardingPageContainer", [
            .labeled("progressStep", "1"),
            .text("title", OnboardingStepSample.title),
            .text("subtitle", OnboardingStepSample.subtitle),
            .text("primaryButtonTitle", "Continue"),
            .labeled("onPrimaryTap", "{ next() }"),
            .labeled("onSkip", "{ skip() }"),
        ], trailing: contentCode)
        let button = "Button(" + SwiftCode.string("Show a step") + ") { isPresented = true }"
        let stack = "NavigationStack {\n" + SwiftCode.indent(step) + "\n}"
        return SwiftCode.modifier(button, "fullScreenCover", [.labeled("isPresented", "$isPresented")], trailing: stack)
    }

    private var contentCode: String {
        switch content {
        case .list:
            return SwiftCode.call("CurrencyList", [.labeled("selection", "currency")], trailing: "currency = $0")
        case .chips:
            let badge = SwiftCode.indent("Badge($0, color: AppColors.accent)")
            let badges: String = "ForEach([\"KZT\", \"USD\", \"EUR\", \"RUB\"], id: \\.self) {\n" + badge + "\n}"
            let chips: String = "FlowLayout(alignment: .center) {\n" + SwiftCode.indent(badges) + "\n}"
            return SwiftCode.modifier(chips, "screenPadding")
        }
    }

    /// A list that scrolls under the title, and content shorter than the screen.
    private var stepCases: [SpecimenCase] {
        [
            SpecimenCase("A long list") { content = .list },
            SpecimenCase("A few chips") { content = .chips },
        ]
    }
}

/// The step OnboardingPageContainer's page presents (also GalleryPagesSnapshotTests).
struct OnboardingStepSample: View {
    enum Content: Hashable { case list, chips }

    static let title = "Main currency"
    static let subtitle = "Totals and charts are shown in it. You can change it later."

    let content: Content
    let onFinish: () -> Void
    @State private var currency = "KZT"

    init(content: Content, onFinish: @escaping () -> Void) {
        self.content = content
        self.onFinish = onFinish
    }

    var body: some View {
        NavigationStack {
            OnboardingPageContainer(
                progressStep: 1,
                title: Self.title,
                subtitle: Self.subtitle,
                primaryButtonTitle: "Continue",
                onPrimaryTap: onFinish,
                onSkip: onFinish
            ) {
                switch content {
                case .list:
                    CurrencyList(selection: currency) { currency = $0 }
                case .chips:
                    FlowLayout(alignment: .center) {
                        ForEach(["KZT", "USD", "EUR", "RUB"], id: \.self) {
                            Badge($0, color: AppColors.accent)
                        }
                    }
                    .screenPadding()
                }
            }
        }
    }
}

private struct LoopOnboardingHeroPage: View {
    @State private var phase = 0

    private let symbols = ["sparkles", "chart.pie.fill", "bell.badge.fill"]

    var body: some View {
        ComponentPage(
            name: "LoopOnboardingHero",
            summary: "An onboarding hero symbol with a pulsing ring; .blurSlideHero reveals the text under it.",
            apps: [.tenra],
            canvas: .tall(minHeight: 280),
            code: heroCode,
            cases: heroCases
        ) {
            LoopOnboardingHero(symbol: symbols[phase])
                .id(phase)
        } controls: {
            ChoiceControl("Symbol", selection: $phase, options: [("Sparkles", 0), ("Chart", 1), ("Bell", 2)])
        }
    }

    /// The hero as the control sets it.
    private var heroCode: String {
        SwiftCode.call("LoopOnboardingHero", [.text("symbol", symbols[phase])])
    }

    /// The heroes of onboarding's steps: the welcome, the analytics, the reminders.
    private var heroCases: [SpecimenCase] {
        [
            SpecimenCase("Welcome") {
                phase = 0
            },
            SpecimenCase("Analytics") {
                phase = 1
            },
            SpecimenCase("Reminders") {
                phase = 2
            },
        ]
    }
}

// MARK: - Sample onboarding

/// Also the Onboarding pattern (PatternsScreen).
struct SampleOnboarding: View {
    enum Page: Hashable, CaseIterable { case welcome, places, location, done }

    let onFinish: () -> Void
    @State private var page: Page = .welcome

    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
    }

    var body: some View {
        OnboardingPager(
            pages: Page.allCases,
            selection: $page,
            canSkip: { $0 != .location && $0 != .done },
            onSkip: onFinish
        ) { page in
            switch page {
            case .welcome:
                OnboardingPage(systemImage: "figure.fishing", title: "Welcome",
                               message: "Places, rules and trips for anglers and hikers.")
            case .places:
                OnboardingPage(systemImage: "mappin.and.ellipse", title: "Places",
                               message: "Lakes, rivers and camps with reviews from people who were there.") {
                    FlowLayout {
                        ForEach(["Lake", "River", "Camp"], id: \.self) { Badge($0) }
                    }
                }
            case .location:
                OnboardingPage(systemImage: "location.circle", title: "Your location",
                               message: "To show what is near you. Only while you use the app.")
            case .done:
                OnboardingPage(systemImage: "checkmark.seal", title: "All set", message: "Have a good trip.")
            }
        } actions: { page in
            VStack(spacing: AppSpacing.sm) {
                DSButton(page == .location ? "Allow" : page == .done ? "Start" : "Next", fullWidth: true) {
                    next()
                }
                if page == .location {
                    DSButton("Later", appearance: .secondary, fullWidth: true) { next() }
                }
            }
        }
        .background(AppColors.Background.card.ignoresSafeArea())
    }

    private func next() {
        let all = Page.allCases
        guard let index = all.firstIndex(of: page), index + 1 < all.count else { return onFinish() }
        withAnimation { page = all[index + 1] }
    }
}

/// The recap the StoryPlayer page plays: a trophy year in four slides.
private struct GalleryRecap: View {
    let index: Int
    let tint: Color

    var body: some View {
        switch index {
        case 0:
            StorySlide(eyebrow: "2026", title: "Your year in trophies", message: "Tap to go on, hold to pause.", tint: tint)
        case 1:
            StorySlide(eyebrow: "Earned", title: "Trophies this year", message: "68 more than last year.", tint: tint) {
                StoryNumber(value: 412)
            }
        case 2:
            StorySlide(eyebrow: "Most played", title: "Your top games", tint: AppColors.Status.positive) {
                StoryRanking([
                    .init("Astro Bot", value: "96 h"),
                    .init("Elden Ring", value: "71 h"),
                    .init("Hades II", value: "38 h"),
                ])
            }
        default:
            StorySlide(eyebrow: "Rarest", title: "Platinum: Astro Bot", message: "Only 4 % of players have it.", tint: AppColors.Status.warning) {
                UnlockMedal(systemImage: "trophy.fill", tier: .platinum, size: 140)
            }
        }
    }
}

private struct StoryPlayerPage: View {
    @State private var duration = StoryPlayerMetrics.duration
    @State private var hasFooter = true
    @State private var hasTitle = true
    @State private var replays = 0
    @State private var isFull = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "StoryPlayer",
            summary: "A year, a month or a trip told as stories: a segment per slide across the top, tap right or left to step, hold to pause, swipe down to close.",
            since: "9.6.0",
            apps: [.platina],
            canvas: .bleed,
            notes: [
                "StorySlide lays out a slide on its tint's aurora: a line over the title, the title, a hero, a line under it, rising in one after another.",
                "StoryNumber counts up from zero; StoryRanking shows a top three; any view can be the hero (an UnlockMedal, a chart).",
                "A finger held down stops the slide's time and its motion; lifted, they go on from the same place. A slide's own motion reads the same clock, \\.storyClock.",
                "While VoiceOver runs the slides do not move on by themselves: swipe up or down to step. Under Reduce Motion they cross-fade.",
            ],
            dos: [
                "Show it full screen (.fullScreenCover), once a year, a month or a trip is over.",
                "One fact a slide; three to seven slides; a share button in the footer.",
            ],
            donts: [
                "Don't use it for onboarding: OnboardingPager waits for the person.",
                "Don't put a form or a list in a slide: it moves on by itself.",
            ],
            anatomy: [
                "Segments: one per slide, the shown one filling with its time.",
                "Title: what the stories are about, over every slide.",
                "Close: top trailing.",
                "Slide: the whole screen; the leading third steps back, the rest forward.",
                "Footer: over the slide's bottom, a share or next button.",
            ],
            code: code
        ) {
            Group {
                if state == .loading {
                    StoryPlayerSkeleton(count: 4)
                } else {
                    player
                }
            }
            .frame(height: 620)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous))
            .padding(.horizontal, AppSpacing.lg)
            .fullScreenCover(isPresented: $isFull) {
                player
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Seconds a slide", value: $duration, in: 2...10, step: 1)
            ToggleControl("Title", isOn: $hasTitle)
            ToggleControl("Share button", isOn: $hasFooter)
            ActionControl("Replay", systemImage: "arrow.counterclockwise") { replays += 1 }
            ActionControl("Show full screen", systemImage: "arrow.up.left.and.arrow.down.right") { isFull = true }
        }
    }

    private var player: some View {
        StoryPlayer(count: 4, duration: duration, title: hasTitle ? "2026 in review" : nil, onClose: { isFull = false; replays += 1 }) { index in
            GalleryRecap(index: index, tint: AppColors.accent)
        } footer: { _ in
            if hasFooter {
                DSButton("Share", systemImage: "square.and.arrow.up", appearance: .secondary, fullWidth: true) {}
            }
        }
        .id("\(replays)\(duration)")
    }

    private var code: String {
        if state == .loading {
            return SwiftCode.call("StoryPlayerSkeleton", [.number("count", 4, default: 5)])
        }
        let slides = """
        switch index {
        case 0: StorySlide(eyebrow: "2026", title: "Your year in trophies", tint: accent)
        case 1: StorySlide(title: "Trophies this year", tint: accent) { StoryNumber(value: 412) }
        case 2: StorySlide(title: "Your top games", tint: green) { StoryRanking(topGames) }
        default: StorySlide(title: "Platinum: Astro Bot", tint: orange) { UnlockMedal(systemImage: "trophy.fill", tier: .platinum) }
        }
        """
        var call = SwiftCode.call("StoryPlayer", [
            .number("count", 4),
            .number("duration", duration, default: StoryPlayerMetrics.duration),
            .labeled("title", hasTitle ? "\"2026 in review\"" : "nil"),
            .labeled("onClose", "{ showsYear = false }"),
        ], trailing: "index in\n" + slides)
        if hasFooter {
            call += " footer: { _ in\n" + SwiftCode.indent(SwiftCode.call("DSButton", [.positional("\"Share\""), .text("systemImage", "square.and.arrow.up"), .labeled("appearance", ".secondary"), .flag("fullWidth", true)], trailing: "share()")) + "\n}"
        }
        return call
    }
}

/// The scenes of the StoryStage page: a year of trophies.
private enum StageScene: Hashable {
    case number, two, words, bars, figure
}

private struct StoryStagePage: View {
    @State private var scene = StageScene.number
    @State private var replays = 0

    var body: some View {
        ComponentPage(
            name: "StoryStage",
            summary: "A story's slide as a lit stage: a title, one big figure, and what it is about standing on the floor in a pool of light, with a few words under it.",
            since: "9.30.0",
            apps: [.platina],
            canvas: .bleed,
            notes: [
                "Every slide's floor is at the same height, so a story reads as one place. The heights are shares of the room, so a small phone gets the same scene, smaller.",
                "standsOnStage() gives a hero its reflection and its touch on the floor: cut a picture's empty margin first.",
                "StoryFigure is a number as the hero, StoryBars a row of bars; StoryCaption(size: .column) goes under each of several things.",
                "The light comes on as the slide opens, on the slide's clock: a held finger stops it too.",
            ],
            dos: [
                "Give each slide its own bright tint: the room stays near-black.",
                "One figure a slide; name what stands there under it.",
            ],
            donts: [
                "Don't stand more than three or four things on it: say how many more in the caption.",
                "Don't mix it with StorySlide in one story.",
            ],
            anatomy: [
                "Title: what the slide is about.",
                "Headline: a number that counts up, a figure or a word or two.",
                "Hero: on the floor, in its light.",
                "Caption: a line and a quieter one.",
            ],
            code: code
        ) {
            stage
                .id("\(replays)\(scene)")
                .frame(height: 760)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous))
                .padding(.horizontal, AppSpacing.lg)
        } controls: {
            ChoiceControl("Scene", selection: $scene, options: [
                ("Number", .number), ("Two things", .two), ("Words", .words), ("Bars", .bars), ("Figure", .figure),
            ])
            ActionControl("Replay", systemImage: "arrow.counterclockwise") { replays += 1 }
        }
    }

    @ViewBuilder
    private var stage: some View {
        switch scene {
        case .number:
            StoryStage(title: "Trophies this year", headline: .number(191), tint: AppColors.Data.categorical(3)) { cup } caption: {
                StoryCaption("Games: 8", detail: "Days with trophies: 62")
            }
        case .two:
            StoryStage(title: "Longest games", headline: .number(224, unit: "h"), tint: AppColors.Palette.blue.color, lights: [0.25, 0.75]) {
                HStack(spacing: 0) { cup; cup }
            } caption: {
                HStack(alignment: .top, spacing: AppSpacing.sm) {
                    StoryCaption("Astro Bot", detail: "96 h", size: .column).frame(maxWidth: .infinity)
                    StoryCaption("Elden Ring", detail: "128 h", size: .column).frame(maxWidth: .infinity)
                }
            }
        case .words:
            StoryStage(headline: .words("Your year\nin trophies"), tint: AppColors.Palette.blue.color) { cup } caption: {
                StoryCaption("dkicekeeper")
            }
        case .bars:
            StoryStage(title: "Best month", headline: .words("October"), tint: AppColors.Palette.pink.color) {
                StoryBars(values: [9, 4, 12, 6, 21, 14, 8, 11, 28, 46, 19, 13], labels: ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"],
                          tint: AppColors.Palette.pink.color)
            } caption: {
                StoryCaption("Trophies: 46")
            }
        case .figure:
            StoryStage(title: "Best streak", tint: AppColors.Palette.orange.color) {
                StoryFigure(9, tint: AppColors.Palette.orange.color)
            } caption: {
                StoryCaption("days in a row")
            }
        }
    }

    private var cup: some View {
        Image(symbol: "trophy.fill")
            .resizable()
            .scaledToFit()
            .foregroundStyle(.white)
            .standsOnStage(height: 150)
            .frame(maxWidth: .infinity)
    }

    private var code: String {
        """
        StoryStage(title: "Trophies this year", headline: .number(191), tint: gold) {
            Image("cup").resizable().scaledToFit().standsOnStage()
        } caption: {
            StoryCaption("Games: 8", detail: "Days with trophies: 62")
        }
        """
    }
}

private struct ShareCardSheetPage: View {
    @State private var isPresented = false
    @State private var fails = false
    /// The formats the sheet offers; the cases set it (one format hides the picker).
    @State private var formats: [ShareCard.Format] = ShareCard.Format.allCases

    var body: some View {
        ComponentPage(
            name: "ShareCardSheet",
            summary: "Turns something into a picture to share: pick Stories or post, see the picture, send it with the system share sheet.",
            since: "2.8.0",
            apps: [.tenra, .dalada, .platina],
            notes: [
                "The data loads when the sheet opens (the card's skeleton meanwhile); the picture is drawn on the phone with ImageRenderer, 1080 px wide.",
                "load returning nil shows the error state.",
            ],
            code: sheetCode,
            cases: sheetCases
        ) {
            PresentButton(title: "Share a picture") { isPresented = true }
                .sheet(isPresented: $isPresented) {
                    ShareCardSheet(previewTitle: "Gallery", formats: formats) { () async -> String? in
                        try? await Task.sleep(for: .seconds(1))
                        return fails ? nil : "Kapchagay weekend"
                    } message: { (title: String) in
                        "\(title) https://example.com"
                    } card: { _, format in
                        ShareCardFrame(format: format, brand: "Gallery", site: "example.com") {
                            GalleryShareCardContent(format: format)
                        }
                    }
                }
        } controls: {
            ToggleControl("Loading fails", isOn: $fails)
        }
    }

    /// The button and its sheet as the controls set them; the data, the link and the card's
    /// content are the app's.
    private var sheetCode: String {
        let allFormats = "ShareCard.Format.allCases"
        let formatsCode = formats == ShareCard.Format.allCases
            ? allFormats
            : SwiftCode.array(formats.map { "." + $0.rawValue })
        let frameCall = SwiftCode.call("ShareCardFrame", [
            .labeled("format", "format"),
            .text("brand", "Gallery"),
            .text("site", "example.com"),
        ], trailing: "TripCardContent(trip: trip, format: format)")
        let call = SwiftCode.call("ShareCardSheet", [
            .text("previewTitle", "Gallery"),
            .option("formats", formatsCode, default: allFormats),
        ])
        let message = "\"\\(trip.title) https://example.com\""
        var sheetCall = call + " {\n" + SwiftCode.indent("try? await loadTrip()")
        sheetCall += "\n} message: { trip in\n" + SwiftCode.indent(message)
        sheetCall += "\n} card: { trip, format in\n" + SwiftCode.indent(frameCall) + "\n}"
        let button = "Button(" + SwiftCode.string("Share a picture") + ") { isPresented = true }"
        return SwiftCode.modifier(button, "sheet", [.labeled("isPresented", "$isPresented")], trailing: sheetCall)
    }

    /// The formats an app offers, and a load that fails.
    private var sheetCases: [SpecimenCase] {
        [
            SpecimenCase("Stories and post") {
                formats = ShareCard.Format.allCases; fails = false
            },
            SpecimenCase("Stories only") {
                formats = [.story]; fails = false
            },
            SpecimenCase("Post only") {
                formats = [.post]; fails = false
            },
            SpecimenCase("Loading fails") {
                formats = ShareCard.Format.allCases; fails = true
            },
        ]
    }
}

private struct DateRangePickerSheetPage: View {
    @State private var isPresented = false
    @State private var range: ClosedRange<Date> = {
        let today = Calendar.current.startOfDay(for: .now)
        return (Calendar.current.date(byAdding: .day, value: -6, to: today) ?? today)...today
    }()

    var body: some View {
        ComponentPage(
            name: "DateRangePickerSheet",
            summary: "A period of days on one calendar: the period written on top, its ends in filled circles and the days between on a band. Cancel or Apply.",
            since: "2.9.0",
            apps: [.tenra],
            notes: [
                "A tap sets From, the next one To; a day before the start starts the period there. Tapping a field on top picks which end the next tap sets.",
                "5.2.0: DesignKit's own calendar in place of the system's two, which showed neither the period nor which end was picked.",
                "Apply hands the range (both ends at the start of their day) to onApply; the app dismisses the sheet there.",
            ],
            code: rangeCode,
            cases: rangeCases
        ) {
            VStack(spacing: AppSpacing.md) {
                Text("\(range.lowerBound.formatted(date: .abbreviated, time: .omitted)) – \(range.upperBound.formatted(date: .abbreviated, time: .omitted))")
                    .font(AppTypography.bodyEmphasis)
                PresentButton(title: "Pick a period") { isPresented = true }
            }
            .sheet(isPresented: $isPresented) {
                DateRangePickerSheet(range: range) { picked in
                    range = picked
                    isPresented = false
                }
            }
        } controls: {
            EmptyView()
        }
    }

    /// The button and its sheet; `range` is the app's `@State` of the period.
    private var rangeCode: String {
        let call = SwiftCode.call("DateRangePickerSheet", [.labeled("range", "range")])
        let body = SwiftCode.indent("range = picked\nisPresented = false")
        let sheet: String = call + " { picked in\n" + body + "\n}"
        let button = "Button(" + SwiftCode.string("Pick a period") + ") { isPresented = true }"
        return SwiftCode.modifier(button, "sheet", [.labeled("isPresented", "$isPresented")], trailing: sheet)
    }

    /// Periods a person picks: a week, this month, one day, a year.
    private var rangeCases: [SpecimenCase] {
        [
            SpecimenCase("Last 7 days") {
                range = Self.lastDays(7)
            },
            SpecimenCase("This month") {
                let today = Calendar.current.startOfDay(for: .now)
                range = (Calendar.current.dateInterval(of: .month, for: today)?.start ?? today)...today
            },
            SpecimenCase("One day") {
                range = Self.lastDays(1)
            },
            SpecimenCase("Last year") {
                range = Self.lastDays(365)
            },
        ]
    }

    /// The `days` days up to today, both ends at the start of their day.
    private static func lastDays(_ days: Int) -> ClosedRange<Date> {
        let today = Calendar.current.startOfDay(for: .now)
        return (Calendar.current.date(byAdding: .day, value: 1 - days, to: today) ?? today)...today
    }
}

private struct AmountEntrySheetPage: View {
    @State private var isPresented = false
    @State private var suggests = false
    @State private var saved = ""

    var body: some View {
        ComponentPage(
            name: "AmountEntrySheet",
            summary: "Money put towards something: its hero, the amount on the calculator keypad, a note, the date buttons and Save. Another currency converts on save.",
            since: "4.14.0",
            apps: [.tenra],
            notes: [
                "onSave gets the amount in the sheet's currency (through DesignKitCurrencyConverter.convertSync), the date and the trimmed note; the sheet dismisses itself.",
                "Strings: moneyEntry.notePlaceholder, moneyEntry.invalidAmount, currency.error.conversionFailed; the bar is EditSheetContainer's (button.cancel, button.save; 5.0.0).",
                "A typed amount or note is asked about before the sheet closes without saving (9.29.0): unsavedChanges.title, .message, .close, .stay.",
            ],
            code: entryCode,
            cases: entryCases
        ) {
            VStack(spacing: AppSpacing.md) {
                if !saved.isEmpty {
                    Text(saved)
                        .font(AppTypography.bodyEmphasis)
                }
                PresentButton(title: "Put money towards the car") { isPresented = true }
            }
            .sheet(isPresented: $isPresented) {
                AmountEntrySheet(
                    title: "Car",
                    icon: .sfSymbol("car.fill"),
                    subtitle: "1 800 000 ₸ left",
                    currency: "KZT",
                    baseCurrency: "KZT",
                    currencies: ["KZT", "USD", "EUR"],
                    suggestedAmount: suggests ? 50_000 : nil
                ) { amount, date, note in
                    saved = "\(Int(amount)) KZT · \(date.formatted(date: .abbreviated, time: .omitted))" + (note.map { " · \($0)" } ?? "")
                }
            }
        } controls: {
            ToggleControl("Suggested amount", isOn: $suggests)
        }
    }

    /// The button and its sheet as the control sets it, the defaults left out; `save` is the
    /// app's.
    private var entryCode: String {
        let suggested: SwiftCode.Argument? = suggests ? .number("suggestedAmount", 50_000) : nil
        let icon: String = ".sfSymbol(" + SwiftCode.string("car.fill") + ")"
        let currencies = SwiftCode.array(["KZT", "USD", "EUR"].map { SwiftCode.string($0) })
        let call = SwiftCode.call("AmountEntrySheet", [
            .text("title", "Car"),
            .labeled("icon", icon),
            .text("subtitle", "1 800 000 ₸ left"),
            .text("currency", "KZT"),
            .text("baseCurrency", "KZT"),
            .labeled("currencies", currencies),
            suggested,
        ])
        let save = SwiftCode.indent("save(amount, date, note)")
        let sheet: String = call + " { amount, date, note in\n" + save + "\n}"
        let button = "Button(" + SwiftCode.string("Put money towards the car") + ") { isPresented = true }"
        return SwiftCode.modifier(button, "sheet", [.labeled("isPresented", "$isPresented")], trailing: sheet)
    }

    /// A goal with a monthly payment to suggest, and one with any amount.
    private var entryCases: [SpecimenCase] {
        [
            SpecimenCase("Monthly payment") {
                suggests = true
            },
            SpecimenCase("Any amount") {
                suggests = false
            },
        ]
    }
}

private struct UnsavedChangesPage: View {
    @State private var isPresented = false

    var body: some View {
        ComponentPage(
            name: ".confirmsUnsavedChanges · .backSwipeFromEdge",
            summary: "A screen that does not close by a missed swipe: with changes it asks \"Close without saving?\", and with something dragged sideways it goes back from its edge alone.",
            since: "9.29.0",
            apps: [.tenra],
            notes: [
                ".confirmsUnsavedChanges(hasChanges): a sheet's swipe down, the back button and the swipe back from the edge ask first. With nothing changed the screen closes as the system does it. A save closes with dismiss() and never asks.",
                "EditSheetContainer(hasChanges:) and AmountEntrySheet have it inside. A form with a bar of its own passes its cross through request: the cross sets it to true.",
                ".backSwipeFromEdge(): since iOS 26 a swipe to the right from anywhere goes back, so a miss beside a slider, a carousel or a chart closes the screen. This leaves the edge and the back button.",
                "Strings: unsavedChanges.title, .message, .close, .stay.",
            ],
            dos: [
                "Compare the fields with what the form opened with: FormBaseline.",
                "Keep a close or back button on every screen: a swipe is a shortcut, not the way out.",
            ],
            donts: [
                "Open a form, or a screen with a slider or a chart, by a zoom: its swipe closes from anywhere and cannot be held.",
                "Ask when nothing was typed.",
            ],
            code: closingCode
        ) {
            DSButton("Open the form", appearance: .secondary, fullWidth: true) { isPresented = true }
                .fullScreenCover(isPresented: $isPresented) { UnsavedChangesDemo { isPresented = false } }
        }
    }

    private var closingCode: String {
        """
        form
            .confirmsUnsavedChanges(baseline.isChanged(fields))
            .backSwipeFromEdge()
            .onAppear { baseline.set(fields) }
        """
    }
}

/// A home with a form to push: swipe it back untouched, then with a changed name.
private struct UnsavedChangesDemo: View {
    let close: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                FormSection {
                    UniversalRow("Edit the budget", accessory: .navigation { UnsavedChangesForm() })
                }
                .screenPadding()
            }
            .navigationTitle("Budgets")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", symbol: "xmark", action: close)
                }
            }
        }
    }
}

private struct UnsavedChangesForm: View {
    private struct Fields: Equatable { var name: String; var limit: Double }

    @State private var name = "Groceries"
    @State private var limit = 120.0
    @State private var baseline = FormBaseline<Fields>()

    private var fields: Fields { Fields(name: name, limit: limit) }

    var body: some View {
        ScrollView {
            FormSection {
                FormTextField(text: $name, placeholder: "Name", style: .row)
                UniversalRow("Limit", accessory: .slider($limit, in: 0...500, valueText: "\(Int(limit)) €"))
            }
            .screenPadding()
        }
        .navigationTitle("Edit the budget")
        .navigationBarTitleDisplayMode(.inline)
        .confirmsUnsavedChanges(baseline.isChanged(fields))
        .backSwipeFromEdge()
        .onAppear { baseline.set(fields) }
    }
}

#Preview { NavigationStack { SheetsScreen() } }
