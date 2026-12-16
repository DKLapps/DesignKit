//
//  MotionScreen.swift
//  DesignKit Gallery
//
//  Motion: the springs by purpose (2.2.0) and the older tokens, each played on a ball you can
//  replay; SF Symbol motion, the transitions, text reveal, scroll reveal; chart draw-in,
//  skeleton reveal, the scroll hero and haptic cues (2.3.0); and the motion modifiers
//  (staggered entrance, chart appear, content reveal, blur-slide).
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct MotionScreen: View {
    static let title = "Motion"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per subject; the Updates screen links to them (ComponentIndex).
    @ViewBuilder static var pages: some View {
        MotionSpringsPage()
        SymbolMotionPage()
        MotionTransitionsPage()
        TextRevealPage()
        StreamingTextPage()
        CascadeInPage()
        ScrambleTextPage()
        ScrollRevealPage()
        ChartDrawInPage()
        SkeletonRevealPage()
        ScrollHeroPage()
        ZoomTransitionPage()
        HapticCuesPage()
        SpringsPage()
        DurationsPage()
        StaggeredEntrancePage()
        ChartAppearPage()
        ContentRevealPage()
        BlurSlidePage()
    }
}

/// The four springs by purpose (2.2.0), on balls that run together.
private struct MotionSpringsPage: View {
    @State private var isAtEnd = false

    private let springs: [(String, String, Animation)] = [
        ("snappy", "0.25 s, no bounce — a toggle, a selection, a press", AppAnimation.snappy),
        ("smooth", "0.35 s, no overshoot — a value, a list, a layout", AppAnimation.smooth),
        ("bouncy", "0.4 s, small overshoot — added, liked, done", AppAnimation.bouncy),
        ("expressive", "0.55 s, bounce 0.3 — a goal reached, a hero", AppAnimation.expressive),
        ("exit", "0.2 s, accelerating, no bounce — something leaving", AppAnimation.exit),
    ]

    var body: some View {
        ComponentPage(
            name: "Springs by purpose",
            summary: "Pick a spring by what the motion says: snappy answers a touch, smooth moves content, bouncy confirms, expressive celebrates.",
            since: "2.2.0",
            apps: [.tenra, .dalada],
            canvas: .fill,
            notes: [
                "AppAnimation.motion(_:reduceMotion:) returns nil under Reduce Motion: pair movement with a fade so the change still reads.",
                "Budgets (MotionBudget): feedback 0.25 s, entrance 0.35 s, exit 0.2 s, stagger 0.04 s per item, 0.3 s at most.",
                "AppAnimation.exit (8.27.0) is the one curve: leaving is quicker than arriving and does not bounce. A tooltip, a menu and a popover go at once.",
            ]
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                ForEach(springs, id: \.0) { name, detail, animation in
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        TokenLabel(name: name, value: detail)
                        GeometryReader { proxy in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(AppColors.Background.containerStrong)
                                    .frame(height: 4)
                                Circle()
                                    .fill(AppColors.accent)
                                    .frame(width: 20, height: 20)
                                    .offset(x: isAtEnd ? proxy.size.width - 20 : 0)
                                    .animation(animation, value: isAtEnd)
                            }
                            .frame(maxHeight: .infinity)
                        }
                        .frame(height: 24)
                    }
                }
            }
        } controls: {
            ActionControl("Play") { isAtEnd.toggle() }
        }
    }
}

/// SF Symbols' own motion by meaning: draw on, cues, pulses, Magic Replace.
private struct SymbolMotionPage: View {
    @State private var drawReplay = 0
    @State private var bounces = 0
    @State private var wiggles = 0
    @State private var isLive = true
    @State private var isWorking = true
    @State private var isOn = false
    @State private var motion = true

    var body: some View {
        ComponentPage(
            name: "Symbol motion",
            summary: "SF Symbols animate themselves: drawn on as they appear, a bounce or a wiggle when something happens, a loop while a state lasts, Magic Replace between two states.",
            since: "2.2.0",
            apps: [.dalada],
            canvas: .fill,
            notes: [
                ".drawOnAppear() — empty states, heroes, a completed step or checklist (iOS 26 Draw; symbols without draw data just appear).",
                ".symbolCue(.bounce / .wiggle, trigger:) — confirm / ask for attention. DSButton bounces its symbol on every press.",
                ".symbolPulse(.breathe / .working, isActive:) — live / in progress; a loop, so AmbientMotionGate stops it.",
                ".symbolMagicReplace() — eye ↔ eye.slash, circle ↔ checkmark.circle.fill: the slash or the check draws itself.",
                "All of it stands still under Reduce Motion and .designKitMotion(false).",
            ]
        ) {
            VStack(spacing: AppSpacing.xl) {
                HStack(spacing: AppSpacing.xxl) {
                    specimen("drawOnAppear") {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(AppColors.Status.positive)
                            .drawOnAppear()
                            .id(drawReplay)
                    }
                    specimen("bounce") {
                        Image(systemName: "hand.thumbsup.fill")
                            .foregroundStyle(AppColors.accent)
                            .symbolCue(.bounce, trigger: bounces)
                    }
                    specimen("wiggle") {
                        Image(systemName: "bell.fill")
                            .foregroundStyle(AppColors.Status.warning)
                            .symbolCue(.wiggle, trigger: wiggles)
                    }
                }
                HStack(spacing: AppSpacing.xxl) {
                    specimen("breathe") {
                        Image(systemName: "mic.fill")
                            .foregroundStyle(AppColors.Status.negative)
                            .symbolPulse(.breathe, isActive: isLive)
                    }
                    specimen("working") {
                        Image(systemName: "wifi")
                            .foregroundStyle(AppColors.accent)
                            .symbolPulse(.working, isActive: isWorking)
                    }
                    specimen("magicReplace") {
                        Image(systemName: isOn ? "eye.slash" : "eye")
                            .foregroundStyle(AppColors.Text.primary)
                            .symbolMagicReplace()
                            .animation(AppAnimation.snappy, value: isOn)
                    }
                }
            }
            .font(.system(size: AppIconSize.xl))
            .frame(maxWidth: .infinity)
            .designKitMotion(motion)
        } controls: {
            ActionControl("Draw on", systemImage: "pencil.and.scribble") { drawReplay += 1 }
            ActionControl("Bounce", systemImage: "arrow.up.and.down") { bounces += 1 }
            ActionControl("Wiggle", systemImage: "bell") { wiggles += 1 }
            ToggleControl("Live (breathe)", isOn: $isLive)
            ToggleControl("Working", isOn: $isWorking)
            ToggleControl("Eye slashed (Magic Replace)", isOn: $isOn)
            ToggleControl("DesignKit motion", isOn: $motion)
        }
    }

    private func specimen<Content: View>(_ name: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: AppSpacing.sm) {
            content()
                .frame(width: AppIconSize.Tile.lg, height: AppIconSize.Tile.lg)
            Text(name)
                .font(AppTypography.caption2.monospaced())
                .foregroundStyle(AppColors.Text.secondary)
        }
    }
}

/// .popIn and .riseIn: movement plus a fade; under Reduce Motion only the fade.
private struct MotionTransitionsPage: View {
    @State private var isShown = true
    @State private var kind = 0
    @State private var quickExit = true

    var body: some View {
        ComponentPage(
            name: ".popIn · .riseIn",
            summary: "Transitions that know Reduce Motion: they move a little and fade, and under Reduce Motion they only fade.",
            since: "2.2.0",
            apps: [.tenra, .dalada, .platina],
            canvas: .tall(minHeight: 160),
            notes: [
                ".popIn: grows from 92 % — a chip, a badge, a toast, a tooltip, TypingIndicator.",
                ".riseIn: rises 12 pt and sharpens from a blur — a card, a section, a banner.",
                "Insert with an animation: withAnimation(AppAnimation.bouncy) { isShown = true }.",
                ".quickExit(_:) (8.27.0): .transition(.quickExit(.riseIn)) leaves on AppAnimation.exit, 0.2 s and accelerating, whatever spring brought it in.",
            ]
        ) {
            ZStack {
                if isShown {
                    if kind == 0 {
                        if quickExit {
                            badge.transition(.quickExit(.popIn))
                        } else {
                            badge.transition(.popIn)
                        }
                    } else if quickExit {
                        card.transition(.quickExit(.riseIn))
                    } else {
                        card.transition(.riseIn)
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 100)
        } controls: {
            ChoiceControl("Transition", selection: $kind, options: [(".popIn", 0), (".riseIn", 1)])
            ToggleControl(".quickExit(_:)", isOn: $quickExit)
            ActionControl(isShown ? "Hide" : "Show") {
                withAnimation(kind == 0 ? AppAnimation.bouncy : AppAnimation.smooth) { isShown.toggle() }
            }
        }
    }

    private var badge: some View {
        Badge("New", systemImage: "sparkles", style: .filled)
    }

    private var card: some View {
        Text("Spending is 12 % lower than last month")
            .font(AppTypography.bodySmall)
            .padding(AppSpacing.lg)
            .cardStyle()
    }
}

/// Text written in glyph by glyph (TextRenderer).
private struct TextRevealPage: View {
    @State private var replay = 0

    var body: some View {
        ComponentPage(
            name: ".textRevealOnAppear · .textReveal",
            summary: "Text that writes itself in: each glyph rises, sharpens and fades in after the one before. For text that arrives: an insight, an answer, a result.",
            since: "2.2.0",
            canvas: .tall(minHeight: 140),
            notes: [
                "One TextRenderer pass per frame: nothing is split into views, the text has its final size from the first frame.",
                "As a transition: if shown { Text(…).transition(.textReveal) }. Under Reduce Motion the text fades in whole.",
                ".blurSlideHero stays the transition for a block of text that replaces another.",
            ]
        ) {
            Text("You spent 18 % less on food this month. Most of it went on groceries.")
                .font(AppTypography.h4)
                .multilineTextAlignment(.center)
                .textRevealOnAppear()
                .id(replay)
                .frame(maxWidth: .infinity)
        } controls: {
            ActionControl("Replay") { replay += 1 }
        }
    }
}

/// Rows settling in as they scroll into view.
private struct ScrollRevealPage: View {
    var body: some View {
        ComponentPage(
            name: ".scrollReveal",
            summary: "Rows and cards settle in as they scroll into view and recede a little at the edges. Scroll inside the canvas.",
            since: "2.2.0",
            apps: [.tenra],
            canvas: .tall(minHeight: 320),
            notes: [
                "A scrollTransition: no state, no timers. Under Reduce Motion it keeps a light fade only.",
                "For a ScrollView's rows and cards; a List has its own row behaviour.",
            ]
        ) {
            ScrollView {
                VStack(spacing: AppSpacing.md) {
                    ForEach(0..<14, id: \.self) { index in
                        AmountRow(
                            "Item \(index + 1)",
                            subtitle: "Groceries",
                            leading: .tinted(.sfSymbol("cart.fill"), AppColors.Data.color(for: "row\(index)")),
                            value: .amount(Double(1_000 * (index + 3)), caption: nil),
                            currency: "KZT"
                        )
                        .padding(.horizontal, AppSpacing.lg)
                        .cardStyle()
                        .scrollReveal()
                    }
                }
                .padding(.vertical, AppSpacing.md)
            }
            .frame(height: 300)
        }
    }
}

/// A token played on a ball that runs from left to right; one replay button plays them all, so
/// the curves can be compared.
private struct SpringsPage: View {
    @State private var isAtEnd = false

    private let springs: [(String, String, Animation)] = [
        ("contentSpring", "0.3 s · damping 0.7 — content changes, chips", AppAnimation.contentSpring),
        ("gentleSpring", "0.4 s · damping 0.8 — sheets, steps", AppAnimation.gentleSpring),
        ("heroSpring", "0.6 s · damping 0.7 — hero entrances", AppAnimation.heroSpring),
        ("progressBarSpring", "0.55 s · damping 0.72 — bars filling", AppAnimation.progressBarSpring),
        ("facepileSpring", "0.4 s · damping 0.7 — avatars popping in", AppAnimation.facepileSpring),
        ("chartAppearAnimation", "0.55 s · damping 0.82 — charts", AppAnimation.chartAppearAnimation),
        ("carouselScroll", "ease in-out 0.3 s — carousel jumps", AppAnimation.carouselScroll),
    ]

    var body: some View {
        ComponentPage(
            name: "Springs",
            summary: "The named animations: tap Play to run every ball with its own curve and compare them.",
            apps: [.tenra, .dalada, .platina],
            canvas: .fill,
            notes: [
                "Never a hard-coded spring: pick a token. AppAnimation.adaptiveSpring and fastAnimation respect Reduce Motion.",
                "Continuous motion (orbs, waves, beams) runs only while AmbientMotionGate allows it: off under Reduce Motion and Low Power.",
            ]
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                ForEach(springs, id: \.0) { name, detail, animation in
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        TokenLabel(name: name, value: detail)
                        GeometryReader { proxy in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(AppColors.Background.containerStrong)
                                    .frame(height: 4)
                                Circle()
                                    .fill(AppColors.accent)
                                    .frame(width: 20, height: 20)
                                    .offset(x: isAtEnd ? proxy.size.width - 20 : 0)
                                    .animation(animation, value: isAtEnd)
                            }
                            .frame(maxHeight: .infinity)
                        }
                        .frame(height: 24)
                    }
                }
            }
        } controls: {
            ActionControl("Play") { isAtEnd.toggle() }
        }
    }
}

private struct DurationsPage: View {
    @State private var isVisible = true

    private let durations: [(String, Double)] = [
        ("fast", AppAnimation.fast), ("standard", AppAnimation.standard), ("slow", AppAnimation.slow),
    ]

    var body: some View {
        ComponentPage(
            name: "Durations",
            summary: "fast 0.1 s, standard 0.25 s, slow 0.35 s: the same fade at each duration.",
            canvas: .fill
        ) {
            HStack(spacing: AppSpacing.lg) {
                ForEach(durations, id: \.0) { name, duration in
                    VStack(spacing: AppSpacing.xs) {
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .fill(AppColors.accent)
                            .frame(height: 56)
                            .opacity(isVisible ? 1 : 0.1)
                            .animation(.easeInOut(duration: duration), value: isVisible)
                        TokenLabel(name: name, value: "\(duration.formatted()) s")
                    }
                }
            }
        } controls: {
            ActionControl("Play") { isVisible.toggle() }
        }
    }
}

private struct StaggeredEntrancePage: View {
    @State private var replay = 0

    var body: some View {
        ComponentPage(
            name: ".staggeredEntrance",
            summary: "Items popping in one after another (facepileSpring, a 0.06 s stagger).",
            canvas: .tall(minHeight: 120)
        ) {
            HStack(spacing: -AppSpacing.sm) {
                ForEach(0..<6, id: \.self) { index in
                    Circle()
                        .fill(AppColors.Data.color(for: "icon\(index)"))
                        .frame(width: AppIconSize.xxl, height: AppIconSize.xxl)
                        .overlay(Image(systemName: "person.fill").foregroundStyle(.white))
                        .overlay(Circle().strokeBorder(AppColors.Background.page, lineWidth: 2))
                        .staggeredEntrance(delay: Double(index) * AppAnimation.facepileStagger)
                        .id("\(replay)-\(index)")
                }
            }
        } controls: {
            ActionControl("Replay") { replay += 1 }
        }
    }
}

private struct ChartAppearPage: View {
    @State private var replay = 0

    var body: some View {
        ComponentPage(
            name: ".chartAppear",
            summary: "A chart's entrance: it grows and fades in from the bottom.",
            apps: [.tenra],
            canvas: .tall(minHeight: 160)
        ) {
            HStack(alignment: .bottom, spacing: AppSpacing.sm) {
                ForEach(0..<7, id: \.self) { index in
                    RoundedRectangle(cornerRadius: AppRadius.xs)
                        .fill(AppColors.accent.opacity(0.7))
                        .frame(width: 24, height: CGFloat(20 + index * 14))
                        .chartAppear(delay: Double(index) * AppAnimation.chartAppearDelay)
                        .id("\(replay)-\(index)")
                }
            }
            .frame(height: 130, alignment: .bottom)
        } controls: {
            ActionControl("Replay") { replay += 1 }
        }
    }
}

private struct ContentRevealPage: View {
    @State private var isReady = false

    var body: some View {
        ComponentPage(
            name: ".contentReveal",
            summary: "Loaded content fades in once it is ready; a delay staggers sections.",
            apps: [.tenra],
            canvas: .fill,
            notes: ["Prefer a component's skeleton while it loads; contentReveal is for the moment it is replaced."]
        ) {
            Text("Loaded content")
                .font(AppTypography.body)
                .frame(maxWidth: .infinity)
                .padding(AppSpacing.xl)
                .cardStyle()
                .contentReveal(isReady: isReady)
                .id(isReady)
        } controls: {
            ToggleControl("Ready", isOn: $isReady)
        }
    }
}

private struct BlurSlidePage: View {
    @State private var phase = 0

    private let titles = ["Blur-slide reveal", "One transition preset", "For hero text"]

    var body: some View {
        ComponentPage(
            name: ".blurSlideHero",
            summary: "The canonical text change of a hero: the old text slides and blurs out, the new one in.",
            apps: [.tenra],
            canvas: .tall(minHeight: 120)
        ) {
            Text(titles[phase])
                .font(AppTypography.h3)
                .id(phase)
                .transition(.blurSlideHero)
                .animation(AppAnimation.gentleSpring, value: phase)
        } controls: {
            ActionControl("Next") { withAnimation(AppAnimation.gentleSpring) { phase = (phase + 1) % titles.count } }
        }
    }
}

private struct StreamingTextPage: View {
    private enum Language: Hashable { case english, russian, japanese, korean }

    @State private var count = 3
    @State private var language = Language.english
    @State private var highlights = true
    @State private var state: SpecimenState = .content

    /// Eight pieces of a phrase in each language, the way a recogniser grows it; Japanese has no
    /// spaces between them.
    private var sample: (parts: [String], separator: String, amounts: [String]) {
        switch language {
        case .english:
            (["Coffee,", "2500", "tenge.", "Taxi", "1800", "from", "\"Kaspi\"", "too?"], " ", ["2500", "1800"])
        case .russian:
            (["Кофе,", "2500", "тенге.", "Такси", "1800", "с", "«Kaspi»,", "верно?"], " ", ["2500", "1800"])
        case .japanese:
            (["コンビニで", "500円", "使って、", "タクシーに", "1,800円", "払った。", "合計は", "いくら？"], "", ["500円", "1,800円"])
        case .korean:
            (["커피", "4,500원,", "점심", "12,000원,", "택시", "8,000원", "썼어.", "합계는?"], " ", ["4,500원", "12,000원", "8,000원"])
        }
    }

    private var text: String { sample.parts.prefix(count).joined(separator: sample.separator) }

    /// The amounts, tinted as a recogniser would its confident matches.
    private var tints: [StreamingText.Highlight] {
        guard highlights else { return [] }
        let string = text as NSString
        return sample.amounts.compactMap { amount in
            let range = string.range(of: amount)
            return range.location == NSNotFound ? nil : .init(range: range, color: AppColors.Status.positive)
        }
    }

    var body: some View {
        ComponentPage(
            name: "StreamingText",
            summary: "Text that arrives word by word, as speech is recognised: each new word slides up out of a blur, the words already shown keep still, recognised words are tinted.",
            since: "2.9.0",
            apps: [.tenra],
            canvas: .tall(minHeight: 160),
            notes: [
                "A word in the same place with the same text keeps its identity, so a recogniser's refinements do not replay the entrance.",
                "highlights tint every word overlapping a range (UTF-16, as NSString and Speech count).",
                "Every character of the text is drawn, punctuation included, with a gap only where the text has a space. A Japanese, Chinese or Thai line is cut into its words with no gap between them, so it still wraps (5.1.1).",
            ]
        ) {
            if state == .loading {
                StreamingTextSkeleton()
            } else {
                StreamingText(text, highlights: tints)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Language", selection: $language, options: [
                ("English", .english), ("Русский", .russian), ("日本語", .japanese), ("한국어", .korean),
            ])
            StepperControl("Words", value: $count, in: 0...sample.parts.count)
            ToggleControl("Highlights", isOn: $highlights)
        }
    }
}

private struct CascadeInPage: View {
    @State private var replay = 0

    var body: some View {
        ComponentPage(
            name: ".cascadeIn(index:)",
            summary: "Cards that arrive together cascade in: each fades in and rises into place 80 ms after the one before.",
            since: "2.9.0",
            apps: [.tenra],
            canvas: .tall(minHeight: 260),
            notes: [
                "Not .staggeredEntrance, which scales avatars in (a facepile).",
                "Removal is the container's transition. Under Reduce Motion the cards fade in on the same cadence without rising.",
            ]
        ) {
            VStack(spacing: AppSpacing.sm) {
                ForEach(0..<3, id: \.self) { index in
                    Text(["Coffee · 2 500 ₸", "Taxi · 1 800 ₸", "Lunch · 4 200 ₸"][index])
                        .font(AppTypography.bodyEmphasis)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .cardContentPadding()
                        .cardStyle()
                        .cascadeIn(index: index)
                }
            }
            .id(replay)
        } controls: {
            ActionControl("Replay") { replay += 1 }
        }
    }
}

#Preview { NavigationStack { MotionScreen() } }

/// Charts drawn in from left to right (2.3.0).
private struct ChartDrawInPage: View {
    @State private var replay = 0
    @State private var kind = 0

    var body: some View {
        ComponentPage(
            name: ".chartDrawIn",
            summary: "A chart drawn in from its leading edge as it first appears: the line is traced, the bars rise one after another. LineChart, BarChart and HeroSparkline do it on their own.",
            since: "2.3.0",
            notes: [
                "One mask whose width animates once, with a soft front edge; the chart's marks and data are untouched.",
                "For your own chart: Chart { … }.chartDrawIn(). Under Reduce Motion the chart is simply there.",
            ]
        ) {
            Group {
                if kind == 0 {
                    LineChart(dataPoints: GallerySamples.months, series: [GallerySamples.income, GallerySamples.expenses],
                              valueFormat: .currency("KZT"), todayText: "Today")
                } else {
                    BarChart(dataPoints: GallerySamples.months, series: GallerySamples.distance,
                             valueFormat: .custom({ "\($0.formatted(.number.precision(.fractionLength(0)))) km" }),
                             todayText: "Today")
                }
            }
            .id("\(kind)-\(replay)")
        } controls: {
            ChoiceControl("Chart", selection: $kind, options: [("Line", 0), ("Bars", 1)])
            ActionControl("Replay") { replay += 1 }
        }
    }
}

/// The skeleton turning into the content (2.3.0).
private struct SkeletonRevealPage: View {
    @State private var isLoading = true

    var body: some View {
        ComponentPage(
            name: "SkeletonReveal",
            summary: "Loading ends softly: the skeleton fades out while the content comes into focus from a light blur in the same place, instead of a jump.",
            since: "2.3.0",
            apps: [.tenra, .dalada, .platina],
            canvas: .fill,
            notes: [
                "SkeletonReveal(isLoading:) { content } skeleton: { <Name>Skeleton() }. Give both the same size; a component and its skeleton already have it.",
                "As a transition on its own: .transition(.skeletonReveal). FinanceCard reveals its amount this way.",
                "Under Reduce Motion the two cross-fade without the blur.",
            ]
        ) {
            SkeletonReveal(isLoading: isLoading) {
                BalanceCard(iconSource: .sfSymbol("creditcard.fill"), title: "Kaspi Gold",
                            amount: 1_250_000, currency: "KZT")
            } skeleton: {
                BalanceCardSkeleton()
            }
        } controls: {
            ToggleControl("Loading", isOn: $isLoading)
        }
    }
}

/// A hero that stretches on pull and drifts away on scroll (2.3.0).
/// A cover the zoom page opens: its photo and its title.
private struct ZoomCover: Identifiable, Hashable {
    let id: Int
    let title: String
}

private struct ZoomTransitionPage: View {
    @Namespace private var zoom
    @State private var opened: ZoomCover?
    @State private var cornerRadius = Double(AppRadius.card)

    private let covers = [
        ZoomCover(id: 0, title: "Lake trail"), ZoomCover(id: 1, title: "Ridge walk"),
        ZoomCover(id: 2, title: "Old town"), ZoomCover(id: 3, title: "Pine valley"),
    ]

    var body: some View {
        ComponentPage(
            name: ".zoomSource · .zoomDestination",
            summary: "A cover opens into its screen: it grows out of its place in the grid into the next screen's hero and shrinks back into it, following the finger on the way back. Tap a cover.",
            since: "vNext",
            canvas: .standard,
            notes: [
                "iOS's zoom transition with DesignKit's shapes: the source keeps its corners in flight.",
                "The destination is a pushed screen (navigationDestination), a sheet or a full-screen cover.",
                "Under Reduce Motion iOS cross-fades instead.",
            ],
            dos: [
                "Zoom from a picture into a screen that starts with the same picture: a cover into .heroBackground(picture:).",
                "One namespace per screen, the item's id as the zoom's id.",
            ],
            donts: [
                "Don't zoom from a list row of text: the push is the right motion there.",
                "Don't give two sources the same id on one screen.",
            ],
            code: code
        ) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: AppSpacing.md), GridItem(.flexible())],
                      spacing: AppSpacing.md) {
                ForEach(covers) { cover in
                    Button { opened = cover } label: {
                        RemotePhoto(key: GalleryPhotos.key(cover.id), url: GalleryPhotos.url(cover.id))
                            .frame(height: 140)
                            .overlay(alignment: .bottomLeading) {
                                Text(cover.title)
                                    .font(AppTypography.bodySmall.weight(.semibold))
                                    .foregroundStyle(AppColors.Text.primaryOnDark)
                                    .padding(AppSpacing.md)
                            }
                            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                            .zoomSource(id: cover.id, in: zoom, cornerRadius: cornerRadius)
                    }
                    .buttonStyle(.plain)
                }
            }
            .fullScreenCover(item: $opened) { cover in
                ZoomCoverScreen(cover: cover) { opened = nil }
                    .zoomDestination(id: cover.id, in: zoom)
            }
        } controls: {
            SliderControl("Corners", value: $cornerRadius, in: 0...32, step: 2)
        }
    }

    private var code: String {
        let source = SwiftCode.modifier(
            SwiftCode.call("ThumbnailCard", [.labeled("title", "trail.name")]),
            "zoomSource", [.labeled("id", "trail.id"), .labeled("in", "zoom"),
                           .number("cornerRadius", cornerRadius, default: Double(AppRadius.card))]
        )
        let destination = SwiftCode.modifier(
            SwiftCode.call("TrailScreen", [.labeled("trail", "trail")]),
            "zoomDestination", [.labeled("id", "trail.id"), .labeled("in", "zoom")]
        )
        return source + "\n\n.navigationDestination(for: Trail.self)" + SwiftCode.closure("trail in\n" + destination)
    }
}

/// The screen a cover opens: its photo as the hero, a few lines of text, a close button.
private struct ZoomCoverScreen: View {
    let cover: ZoomCover
    let close: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Spacer().frame(height: HeroPictureMetrics.clearHeight)
                    Text(cover.title)
                        .font(AppTypography.h1)
                    Text("11 km · 4 h · 620 m up")
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.Text.secondary)
                }
                .padding(AppSpacing.lg)
                .heroBackground { RemotePhoto(key: GalleryPhotos.key(cover.id), url: GalleryPhotos.url(cover.id)) }
                Text("Pull down or swipe from the edge: the screen shrinks back into its cover, following the finger.")
                    .font(AppTypography.body)
                    .padding(.horizontal, AppSpacing.lg)
            }
        }
        .heroScrollEdge()
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .topTrailing) {
            DSButton("Close", systemImage: "xmark", iconPlacement: .only, appearance: .secondary, action: close)
                .padding(AppSpacing.lg)
        }
    }
}

private struct ScrollHeroPage: View {
    @State private var parallax = Double(ScrollHeroMetrics.parallax)
    @State private var fades = true

    var body: some View {
        ComponentPage(
            name: ".scrollHero",
            summary: "The image or header at the top of a detail screen lives with the scroll: pulled down it stretches to fill the gap, scrolled away it drifts slower than the content and fades. Scroll and pull inside the canvas.",
            since: "2.3.0",
            apps: [.tenra],
            canvas: .tall(minHeight: 380),
            notes: [
                "For the first view in a vertical ScrollView. One visualEffect; nothing re-renders while scrolling.",
                "Under Reduce Motion there is no parallax; the stretch stays, because it follows the finger.",
            ]
        ) {
            ScrollView {
                VStack(spacing: AppSpacing.lg) {
                    ZStack(alignment: .bottomLeading) {
                        AuroraBackground(intensity: 0.9)
                        Text("Weekend at the lake")
                            .font(AppTypography.h3)
                            .foregroundStyle(.white)
                            .padding(AppSpacing.lg)
                    }
                    .frame(height: 200)
                    .clipped()
                    .scrollHero(parallax: parallax, fades: fades)

                    ForEach(0..<8, id: \.self) { index in
                        AmountRow(
                            "Stop \(index + 1)",
                            subtitle: "Day \(index / 3 + 1)",
                            leading: .tinted(.sfSymbol("mappin"), AppColors.Data.color(for: "stop\(index)")),
                            value: .amount(Double(2_500 * (index + 1)), caption: nil),
                            currency: "KZT"
                        )
                        .padding(.horizontal, AppSpacing.lg)
                    }
                }
            }
            .frame(height: 360)
            .clipShape(.rect(cornerRadius: AppRadius.xl))
        } controls: {
            SliderControl("Parallax", value: $parallax, in: 0...0.8, step: 0.05)
            ToggleControl("Fades", isOn: $fades)
        }
    }
}

/// Haptics named by meaning (2.3.0).
private struct HapticCuesPage: View {
    @State private var segment = 0
    @State private var steps = 3.0
    @State private var level = 0.5

    private let cues: [(HapticCue, String, String)] = [
        (.tap, "tap", "A light press that does something small"),
        (.select, "select", "A choice moved: a segment, a chip"),
        (.tick, "tick", "A step or a detent passed"),
        (.confirm, "confirm", "It worked"),
        (.warn, "warn", "Careful"),
        (.fail, "fail", "It did not work"),
        (.celebrate, "celebrate", "Success, then two rising taps: a goal reached"),
    ]

    var body: some View {
        ComponentPage(
            name: "HapticCue",
            summary: "Haptics named by what they mean, to play with the motion that says the same thing: a selection with the segment that moves, a tick with each step, the celebration pattern with the confetti. Try it on a device.",
            since: "2.3.0",
            notes: [
                ".hapticCue(.select, trigger: selection) in a view; HapticManager.play(.confirm) in an action.",
                "Built in: SegmentedPicker (select), UniversalRow's slider (a tick per step, or at either end), .celebration (celebrate), .completionMoment (confirm).",
                "Haptics are not motion: Reduce Motion leaves them on; the system's haptics switch turns them off.",
            ]
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                SegmentedPicker(title: "Period", selection: $segment, options: [("Week", 0), ("Month", 1), ("Year", 2)])
                UniversalRow("Stepped", config: .settings,
                             accessory: .slider($steps, in: 0...10, step: 1, valueText: "\(Int(steps))"))
                UniversalRow("Smooth (ticks at the ends)", config: .settings,
                             accessory: .slider($level, in: 0...1, valueText: "\(Int((level * 100).rounded()))%"))
            }
        } controls: {
            ForEach(cues, id: \.1) { cue, name, detail in
                ActionControl(".\(name): \(detail)", systemImage: "hand.tap") { HapticManager.play(cue) }
            }
        }
    }
}

/// Text that decodes itself (2.6.0).
private struct ScrambleTextPage: View {
    @State private var score = 78

    var body: some View {
        ComponentPage(
            name: "ScrambleText",
            summary: "Text that decodes itself: each character flickers through random ones of its kind and settles, left to right. For a result just worked out: an analysis total, a code, a score.",
            since: "2.6.0",
            notes: [
                "The final text sets the width, so nothing around it moves; VoiceOver reads the final text.",
                "30 fps only while it decodes (0.7 s); under Reduce Motion the text simply appears.",
            ]
        ) {
            VStack(spacing: AppSpacing.sm) {
                ScrambleText("\(score) / 100")
                    .font(AppTypography.h1)
                ScrambleText("CODE-\(score * 37)")
                    .font(AppTypography.body.monospaced())
                    .foregroundStyle(AppColors.Text.secondary)
            }
            .frame(maxWidth: .infinity)
        } controls: {
            ActionControl("New result", systemImage: "arrow.clockwise") { score = Int.random(in: 40...99) }
        }
    }
}
