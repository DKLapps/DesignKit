//
//  FeedbackScreen.swift
//  DesignKit Gallery
//
//  Status and feedback: badges, banners, inline status, empty states, steps, progress, and the
//  skeleton primitives every component skeleton is made of.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct FeedbackScreen: View {
    static let title = "Status & Feedback"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        BadgePage()
        TrendBadgePage()
        StatusIndicatorBadgePage()
        StatusBannerPage()
        MessageBannerPage()
        InlineStatusTextPage()
        TooltipPage()
        InfoTipPage()
        SpotlightPage()
        TypingIndicatorPage()
        EmptyStatePage()
        StepTrackerPage()
        ImportProgressSheetPage()
        ProgressOverlayPage()
        MomentOverlayPage()
        PendingItemCardPage()
        NoticeCardPage()
        LoadMoreFooterPage()
        RefreshablePage()
        SkeletonPrimitivesPage()
    }
}

/// `.dsRefreshable` live on a list, and `RefreshIndicator` in a phase you pick (8.21.0).
private struct RefreshablePage: View {
    @State private var showsPhase = false
    @State private var phase = 1
    @State private var progress = 0.7
    @State private var elapsed = 0.4
    @State private var source = RefreshIndicator.Source.island
    @State private var refreshes = 0

    private var drawnPhase: RefreshPhase {
        switch phase {
        case 0: .pulling(progress: progress, elapsed: elapsed)
        case 2: .finishing(elapsed: elapsed)
        default: .refreshing(elapsed: elapsed)
        }
    }

    var body: some View {
        ComponentPage(
            name: ".dsRefreshable · RefreshIndicator",
            summary: "Pull to refresh with mercury: black liquid runs out of the Dynamic Island as you pull, turns the accent, breaks into beads that circle while loading and flows back in.",
            since: "8.21.0",
            apps: [.dalada, .platina],
            canvas: .tall(minHeight: 340),
            notes: [
                "The same closure as .refreshable, on the List or ScrollView itself. The system's refresh does the work (the trigger, holding the content, the haptic, VoiceOver); its spinner is hidden app-wide.",
                "Out of the island on an iPhone that has one, with the list at the screen's top; from the top edge otherwise (this list in a page, a sheet, landscape, an iPad, a Mac).",
                "The beads circle at least 0.6 s, so a fast answer does not blink. Under Reduce Motion an accent ring.",
                "On a coloured hero the beads cast a soft shadow, so they do not melt into a colour like their own.",
            ],
            dos: [
                "Replace every .refreshable with .dsRefreshable: the apps' lint warns on .refreshable.",
            ],
            donts: [
                "Don't put it on a view around the scroll view: it reads the scroll view's pull.",
                "Don't add a spinner of your own while it refreshes: the beads are the spinner.",
            ],
            code: refreshCode,
            cases: refreshCases
        ) {
            if showsPhase {
                RefreshIndicator(phase: drawnPhase, source: source)
                    .frame(height: 160)
            } else {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("Pull the list down · refreshed \(refreshes) times")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.Text.tertiary)
                    List(0..<12, id: \.self) { index in
                        Text("Trip \(index + 1)")
                            .font(AppTypography.body)
                    }
                    .listStyle(.plain)
                    .frame(height: 300)
                    .dsRefreshable {
                        try? await Task.sleep(for: .seconds(1.5))
                        await MainActor.run { refreshes += 1 }
                    }
                }
            }
        } controls: {
            ChoiceControl("Show", selection: $showsPhase, options: [("A live list", false), ("A phase", true)])
            if showsPhase {
                ChoiceControl("Phase", selection: $phase, options: [("Pulling", 0), ("Refreshing", 1), ("Finishing", 2)])
                SliderControl("Pull", value: $progress, in: 0...1)
                SliderControl("Seconds", value: $elapsed, in: 0...1.2)
                ChoiceControl("Source", selection: $source, options: [("Island", .island), ("Top edge", .topEdge)])
            }
        }
    }

    /// The phase as the call writes it.
    private var phaseCode: String {
        let seconds = SwiftCode.number(elapsed)
        switch phase {
        case 0:
            let pull = SwiftCode.number(progress)
            return elapsed == 0 ? ".pulling(progress: \(pull))" : ".pulling(progress: \(pull), elapsed: \(seconds))"
        case 2:
            return ".finishing(elapsed: \(seconds))"
        default:
            return ".refreshing(elapsed: \(seconds))"
        }
    }

    /// The list with its refresh, or the indicator in the phase picked, the defaults left out.
    private var refreshCode: String {
        if showsPhase {
            return SwiftCode.call("RefreshIndicator", [
                .labeled("phase", phaseCode),
                .option("source", ".\(source)", default: ".automatic"),
            ])
        }
        let list = SwiftCode.call("List", [.positional("trips")], trailing: "TripRow(trip: $0)")
        return SwiftCode.modifier(list, "dsRefreshable", trailing: "await store.reload()")
    }

    /// Moments of a pull as the apps show them.
    private var refreshCases: [SpecimenCase] {
        [
            SpecimenCase("Live list") {
                showsPhase = false; refreshes = 0
            },
            SpecimenCase("Half pulled") {
                showsPhase = true; phase = 0; progress = 0.5; elapsed = 0.3; source = .island
            },
            SpecimenCase("Loading") {
                showsPhase = true; phase = 1; progress = 1; elapsed = 0.6; source = .island
            },
            SpecimenCase("In a sheet") {
                showsPhase = true; phase = 2; progress = 1; elapsed = 0.15; source = .topEdge
            },
        ]
    }
}

private struct LoadMoreFooterPage: View {
    @State private var state = 1
    @State private var showsMessage = false
    @State private var cardPlaceholder = false
    @State private var rows = 2
    @State private var loads = 0

    private var loadState: LoadMoreState {
        switch state {
        case 0: .more
        case 2: .failed(message: showsMessage ? "No connection" : nil)
        case 3: .end
        default: .loading
        }
    }

    var body: some View {
        ComponentPage(
            name: "LoadMoreFooter",
            summary: "The end of a list that loads in pages: it asks for the next page when it shows, placeholders while it comes, \"Couldn't load more\" with Retry, nothing at the end.",
            since: "4.1.0",
            apps: [.tenra, .dalada],
            canvas: .fill,
            notes: [
                "The app maps its flags to LoadMoreState and keeps one request in flight; the footer may ask again while it stays on screen.",
                ".onReachEnd(of:in:threshold:) asks a few rows before the end (a feed of tall cards).",
                "Strings: loadMore.failed, common.retry.",
            ],
            code: footerCode,
            cases: footerCases
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                ForEach(0..<2, id: \.self) { index in
                    ItemRow("Review \(index + 1)", meta: [MetaLine([.text("Aida"), .text("3 days ago")])],
                            leading: .symbol("star.bubble"), verticalPadding: 0)
                }
                LoadMoreFooter(state: loadState, rows: rows, onLoad: { loads += 1 }) {
                    if cardPlaceholder {
                        ReviewCardSkeleton()
                    } else {
                        SkeletonRow()
                    }
                }
                Text("onLoad called \(loads) times")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.tertiary)
            }
        } controls: {
            ChoiceControl("State", selection: $state, options: [("More", 0), ("Loading", 1), ("Failed", 2), ("End", 3)])
            ToggleControl("Reason", isOn: $showsMessage)
            ToggleControl("Card placeholder", isOn: $cardPlaceholder)
            ChoiceControl("Rows", selection: $rows, options: [("1", 1), ("2", 2), ("3", 3)])
        }
    }

    /// The state as the call writes it.
    private var stateCode: String {
        switch state {
        case 0: return ".more"
        case 2:
            let message = showsMessage ? SwiftCode.string("No connection") : "nil"
            return ".failed(message: \(message))"
        case 3: return ".end"
        default: return ".loading"
        }
    }

    /// The call as the controls set it, the defaults left out.
    private var footerCode: String {
        SwiftCode.call("LoadMoreFooter", [
            .labeled("state", stateCode),
            .number("rows", Double(rows), default: 2),
            .labeled("onLoad", "{ await loadMore() }"),
        ], trailing: cardPlaceholder ? "ReviewCardSkeleton()" : nil)
    }

    /// The ends of the apps' paged lists.
    private var footerCases: [SpecimenCase] {
        [
            SpecimenCase("Rows loading") {
                state = 1; rows = 3; cardPlaceholder = false; showsMessage = false; loads = 0
            },
            SpecimenCase("Review cards") {
                state = 1; rows = 1; cardPlaceholder = true; showsMessage = false; loads = 0
            },
            SpecimenCase("Offline") {
                state = 2; rows = 2; cardPlaceholder = false; showsMessage = true; loads = 0
            },
            SpecimenCase("No reason") {
                state = 2; rows = 2; cardPlaceholder = false; showsMessage = false; loads = 0
            },
            SpecimenCase("End of list") {
                state = 3; rows = 2; cardPlaceholder = false; showsMessage = false; loads = 0
            },
        ]
    }
}

private struct PendingItemCardPage: View {
    @State private var state: SpecimenState = .content
    @State private var failed = true
    @State private var showsMessage = true
    @State private var showsContent = true
    @State private var showsSymbol = true
    @State private var showsTime = true
    @State private var ownQuestion = false
    @State private var log = ""

    var body: some View {
        ComponentPage(
            name: "PendingItemCard",
            summary: "Something made offline that is not on the server yet: its title and how long ago, waiting or failed with the reason, Retry and Delete (asks first), and its own content under it.",
            since: "3.6.0",
            apps: [.dalada],
            canvas: .fill,
            notes: [
                "The queue, the retry and the delete stay in the app: onRetry and onDiscard are async.",
                "discardConfirmation words Delete's question for the item (\"Delete the trip and its track?\"); pending.discard.confirm by default.",
                "Strings: pending.waiting, pending.failed, common.retry, pending.discard, pending.discard.confirm.",
            ],
            anatomy: [
                "Symbol, optional: a glyph in the accent before the title (`systemImage:`)",
                "Title: the item's name on one line (`title:`)",
                "Time, optional: how long ago it was made, running, on the trailing edge (`date:`)",
                "Status: waiting to upload in amber, or could not upload in red with the reason (`state:`)",
                "Retry and Delete: only once it failed; Delete asks first (`onRetry:`, `onDiscard:`)",
                "Content, optional: the item's own facts or note, under the status (`content:`)",
            ],
            code: pendingCode,
            cases: pendingCases
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                if state == .loading {
                    PendingItemCardSkeleton(contentLines: showsContent ? 1 : 0)
                } else {
                    PendingItemCard(
                        title: "Morning on Kapchagay",
                        systemImage: showsSymbol ? "figure.fishing" : nil,
                        date: showsTime ? Date().addingTimeInterval(-300) : nil,
                        state: failed ? .failed(message: showsMessage ? "No connection" : "") : .waiting,
                        discardConfirmation: ownQuestion ? "Delete the trip and its track? It won’t reach the server." : nil,
                        onRetry: { log = "Retry" },
                        onDiscard: { log = "Deleted" }
                    ) {
                        if showsContent {
                            MetaLine([.text("14.2 km"), .text("3 h 10 min"), .label("2", systemImage: "photo.on.rectangle")])
                                .font(AppTypography.caption)
                        }
                    }
                }
                if !log.isEmpty {
                    Text(log)
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.Text.secondary)
                }
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Failed", isOn: $failed)
            ToggleControl("Reason", isOn: $showsMessage)
            ToggleControl("Content", isOn: $showsContent)
            ToggleControl("Symbol", isOn: $showsSymbol)
            ToggleControl("Time", isOn: $showsTime)
            ToggleControl("Own Delete question", isOn: $ownQuestion)
        }
    }

    /// The item's state as the call writes it.
    private var pendingStateCode: String {
        guard failed else { return ".waiting" }
        let message = SwiftCode.string(showsMessage ? "No connection" : "")
        return ".failed(message: \(message))"
    }

    /// The facts under the status, as the call writes them.
    private var pendingContentCode: String {
        let facts = #"MetaLine([.text("14.2 km"), .text("3 h 10 min"), .label("2", systemImage: "photo.on.rectangle")])"#
        return SwiftCode.modifier(facts, "font", [.positional("AppTypography.caption")])
    }

    /// The call as the controls set it, the defaults left out.
    private var pendingCode: String {
        if state == .loading {
            return SwiftCode.call("PendingItemCardSkeleton", [
                .number("contentLines", showsContent ? 1 : 0, default: 1),
            ])
        }
        return SwiftCode.call("PendingItemCard", [
            .text("title", "Morning on Kapchagay"),
            showsSymbol ? .text("systemImage", "figure.fishing") : nil,
            .labeled("date", showsTime ? "trip.startedAt" : "nil"),
            .labeled("state", pendingStateCode),
            ownQuestion ? .text("discardConfirmation", "Delete the trip and its track? It won’t reach the server.") : nil,
            .labeled("onRetry", "{ await sync.retry(trip.id) }"),
            .labeled("onDiscard", "{ await sync.discard(trip.id) }"),
        ], trailing: showsContent ? pendingContentCode : nil)
    }

    /// Items in the apps' upload queues.
    private var pendingCases: [SpecimenCase] {
        [
            SpecimenCase("Waiting") {
                state = .content; failed = false; showsMessage = true; showsContent = true
                showsSymbol = true; showsTime = true; ownQuestion = false; log = ""
            },
            SpecimenCase("Trip failed") {
                state = .content; failed = true; showsMessage = true; showsContent = true
                showsSymbol = true; showsTime = true; ownQuestion = true; log = ""
            },
            SpecimenCase("No reason") {
                state = .content; failed = true; showsMessage = false; showsContent = false
                showsSymbol = false; showsTime = true; ownQuestion = false; log = ""
            },
            SpecimenCase("No date") {
                state = .content; failed = false; showsMessage = true; showsContent = false
                showsSymbol = true; showsTime = false; ownQuestion = false; log = ""
            },
        ]
    }
}

private struct BadgePage: View {
    @State private var filled = false
    @State private var showsIcon = true
    @State private var tone = 0
    @State private var text = "Free camping"
    @State private var state: SpecimenState = .content

    private let tones: [(String, Color)] = [
        ("Accent", AppColors.accent), ("Positive", AppColors.Status.positive),
        ("Warning", AppColors.Status.warning), ("Negative", AppColors.Status.negative),
    ]

    var body: some View {
        ComponentPage(
            name: "Badge",
            summary: "A short label in a capsule: tinted (pale background, coloured text) or filled.",
            since: "0.4.0",
            apps: [.tenra, .dalada, .platina],
            styles: ["tinted", "filled"],
            dos: [
                "Name a status or a tag in a word or two: “Paid”, “Overdue”.",
                "Use .filled only for a count that needs attention.",
            ],
            donts: [
                "Make it a button.",
                "Colour its text yourself: the tint is made readable for you.",
            ],
            code: badgeCode,
            cases: badgeCases
        ) {
            if state == .loading {
                BadgeSkeleton(width: 96)
            } else {
                Badge(text, systemImage: showsIcon ? "flame.fill" : nil, color: tones[tone].1,
                          style: filled ? .filled : .tinted)
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Colour", selection: $tone, options: tones.indices.map { (tones[$0].0, $0) })
            ToggleControl("Filled", isOn: $filled)
            ToggleControl("Icon", isOn: $showsIcon)
            TextControl("Text", text: $text)
        }
    }

    /// The colour as the call writes it.
    private var colorCode: String {
        switch tone {
        case 1: "AppColors.Status.positive"
        case 2: "AppColors.Status.warning"
        case 3: "AppColors.Status.negative"
        default: "AppColors.accent"
        }
    }

    /// The call as the controls set it, the defaults left out.
    private var badgeCode: String {
        if state == .loading {
            return SwiftCode.call("BadgeSkeleton", [.number("width", 96, default: 64)])
        }
        return SwiftCode.call("Badge", [
            .text(text),
            showsIcon ? .text("systemImage", "flame.fill") : nil,
            .option("color", colorCode, default: "AppColors.accent"),
            .option("style", filled ? ".filled" : ".tinted", default: ".tinted"),
        ])
    }

    /// Badges as the apps write them.
    private var badgeCases: [SpecimenCase] {
        [
            SpecimenCase("Paid") {
                text = "Paid"; tone = 1; filled = false; showsIcon = false; state = .content
            },
            SpecimenCase("Overdue") {
                text = "Overdue"; tone = 3; filled = false; showsIcon = false; state = .content
            },
            SpecimenCase("Count") {
                text = "12"; tone = 3; filled = true; showsIcon = false; state = .content
            },
            SpecimenCase("Long tag") {
                text = "Free camping with a fire pit and drinking water"; tone = 0; filled = false
                showsIcon = true; state = .content
            },
            SpecimenCase("Popular") {
                text = "Popular this week"; tone = 2; filled = false; showsIcon = true; state = .content
            },
        ]
    }
}

private struct TrendBadgePage: View {
    @State private var change = 12.4
    @State private var style: TrendBadge.Style = .pill
    @State private var onColor = false
    @State private var state: SpecimenState = .content

    private var direction: TrendBadge.Direction { change > 0.5 ? .up : change < -0.5 ? .down : .flat }

    var body: some View {
        ComponentPage(
            name: "TrendBadge",
            summary: "A change in per cent with an arrow: green up, red down, grey flat (or your colour).",
            since: "0.4.0",
            apps: [.tenra],
            canvas: onColor ? .bleed : .standard,
            notes: ["Inside .heroBackground (4.5.0) it is white, the pill a translucent white capsule."],
            styles: ["pill", "inline", "changeIndicator"],
            code: trendCode,
            cases: trendCases
        ) {
            if state == .loading {
                TrendBadgeSkeleton(style: style)
            } else {
                TrendBadge(direction: direction, changePercent: change, style: style)
                    .galleryHeroBackground(onColor, color: AppColors.accent)
            }
        } controls: {
            StateControl(state: $state)
            HeroBackgroundControl(onColor: $onColor)
            SliderControl("Change", value: $change, in: -50...50, step: 0.1) { "\($0.formatted(.number.precision(.fractionLength(1))))%" }
            ChoiceControl("Style", selection: $style, options: [("Pill", .pill), ("Inline", .inline), ("Indicator", .changeIndicator)])
        }
    }

    /// The call as the controls set it, the defaults left out.
    private var trendCode: String {
        let styleArgument: SwiftCode.Argument? = .option("style", ".\(style)", default: ".pill")
        if state == .loading {
            return SwiftCode.call("TrendBadgeSkeleton", [styleArgument])
        }
        let badge = SwiftCode.call("TrendBadge", [
            .labeled("direction", ".\(direction)"),
            .number("changePercent", change),
            styleArgument,
        ])
        return onColor ? SwiftCode.modifier(badge, "heroBackground", [.positional("AppColors.accent")]) : badge
    }

    /// Changes as the apps show them.
    private var trendCases: [SpecimenCase] {
        [
            SpecimenCase("Growth") {
                change = 12.4; style = .pill; onColor = false; state = .content
            },
            SpecimenCase("Decline") {
                change = -8.3; style = .inline; onColor = false; state = .content
            },
            SpecimenCase("Flat") {
                change = 0.2; style = .changeIndicator; onColor = false; state = .content
            },
            SpecimenCase("On a hero") {
                change = 4.5; style = .pill; onColor = true; state = .content
            },
        ]
    }
}

private struct StatusIndicatorBadgePage: View {
    @State private var status: EntityStatus = .active
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "StatusIndicatorBadge",
            summary: "The status of a subscription or loan: active, paused, archived, pending.",
            apps: [.tenra],
            code: statusCode,
            cases: statusCases
        ) {
            if state == .loading {
                StatusIndicatorBadgeSkeleton()
            } else {
                StatusIndicatorBadge(status: status)
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Status", selection: $status, options: [
                ("Active", .active), ("Paused", .paused), ("Archived", .archived), ("Pending", .pending),
            ])
        }
    }

    /// The call as the controls set it.
    private var statusCode: String {
        if state == .loading {
            return SwiftCode.call("StatusIndicatorBadgeSkeleton")
        }
        return SwiftCode.call("StatusIndicatorBadge", [.labeled("status", ".\(status)")])
    }

    /// Statuses of the apps' subscriptions and loans.
    private var statusCases: [SpecimenCase] {
        [
            SpecimenCase("Subscription on") {
                status = .active; state = .content
            },
            SpecimenCase("Paused") {
                status = .paused; state = .content
            },
            SpecimenCase("Closed loan") {
                status = .archived; state = .content
            },
            SpecimenCase("Awaiting") {
                status = .pending; state = .content
            },
        ]
    }
}

private struct StatusBannerPage: View {
    @State private var status: StatusBanner.Status = .info
    @State private var compact = false
    @State private var hasAction = false
    @State private var state: SpecimenState = .content
    /// The banner's text, which the cases change.
    @State private var message = "Offline. Changes will be sent when you are back online."

    var body: some View {
        ComponentPage(
            name: "StatusBanner",
            summary: "A status message in a pale box of its colour, or inline; an optional action.",
            since: "1.7.0",
            apps: [.tenra, .dalada, .platina],
            canvas: .fill,
            styles: ["standard", "compact"],
            dos: [
                "Keep a state on screen while it lasts: offline, a statement ready, a card expiring.",
            ],
            donts: [
                "Use it for the outcome of an action that comes and goes: that is MessageBanner.",
            ],
            code: bannerCode,
            cases: bannerCases
        ) {
            if state == .loading {
                StatusBannerSkeleton(style: compact ? .compact : .standard)
            } else {
                StatusBanner(message, status: status,
                             style: compact ? .compact : .standard, action: hasAction ? {} : nil)
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Status", selection: $status, options: [
                ("Info", .info), ("Positive", .positive), ("Warning", .warning), ("Negative", .negative), ("Neutral", .neutral),
            ])
            ToggleControl("Compact", isOn: $compact)
            ToggleControl("Action", isOn: $hasAction)
        }
    }

    /// The call as the controls set it, the defaults left out.
    private var bannerCode: String {
        let style: SwiftCode.Argument? = .option("style", compact ? ".compact" : ".standard", default: ".standard")
        if state == .loading {
            return SwiftCode.call("StatusBannerSkeleton", [style])
        }
        return SwiftCode.call("StatusBanner", [
            .text(message),
            .option("status", ".\(status)", default: ".info"),
            style,
        ], trailing: hasAction ? "openDetails()" : nil)
    }

    /// States the apps keep on screen.
    private var bannerCases: [SpecimenCase] {
        [
            SpecimenCase("Offline") {
                message = "Offline. Changes will be sent when you are back online."
                status = .warning; compact = false; hasAction = false; state = .content
            },
            SpecimenCase("Statement ready") {
                message = "Your March statement is ready to import."
                status = .positive; compact = false; hasAction = true; state = .content
            },
            SpecimenCase("Card expiring") {
                message = "The Visa card ending 4821 expires next month."
                status = .warning; compact = true; hasAction = true; state = .content
            },
            SpecimenCase("Rates failed") {
                message = "Couldn't refresh exchange rates. Amounts use yesterday's rates."
                status = .negative; compact = false; hasAction = true; state = .content
            },
            SpecimenCase("Long message") {
                message = "Sync is paused while Low Power Mode is on. Your trips, photos and comments stay on this iPhone and will be sent once it is off or the phone is charging."
                status = .neutral; compact = false; hasAction = false; state = .content
            },
        ]
    }
}

private struct MessageBannerPage: View {
    @State private var type: MessageBanner.MessageType = .success
    @State private var hasAction = false
    /// The text of the banner without an action, which the cases change.
    @State private var message = "Transaction saved."
    /// The sheet the banner shows over (8.27.0), and the message it shows.
    @State private var showsSheet = false
    @State private var shownMessage: String?

    var body: some View {
        ComponentPage(
            name: "MessageBanner",
            summary: "A floating banner on glass after something happened: saved, failed, a warning; with an action.",
            apps: [.tenra, .platina],
            canvas: .fill,
            notes: [
                ".messageBanner($message, type:) (8.27.0) shows it at the top of the screen over the whole app, an open sheet included, and sets the message back to nil when it goes: after four seconds (six with an action) or on a swipe up. MessageBannerPresenter.shared shows one from code.",
            ],
            dos: [
                "Confirm an action briefly (“Saved”), with Undo or Retry when there is one.",
            ],
            donts: [
                "Keep it for a state that lasts: that is StatusBanner.",
                "Announce it to VoiceOver yourself: it does on appear.",
            ],
            code: messageBannerCode,
            cases: messageBannerCases
        ) {
            if hasAction {
                MessageBanner(message: "Couldn't sync the last changes.", type: type, actionTitle: "Retry") {}
            } else {
                MessageBanner(message: message, type: type)
            }
        } controls: {
            ChoiceControl("Type", selection: $type, options: [
                ("Success", .success), ("Error", .error), ("Warning", .warning), ("Info", .info),
            ])
            ToggleControl("Action", isOn: $hasAction)
            ActionControl("Show over a sheet", systemImage: "rectangle.bottomhalf.inset.filled") { showsSheet = true }
        }
        .sheet(isPresented: $showsSheet) {
            BannerOverSheetDemo(message: $shownMessage, text: hasAction ? "Couldn't sync the last changes." : message)
        }
        .messageBanner($shownMessage, type: type)
    }

    /// The call as the controls set it.
    private var messageBannerCode: String {
        if hasAction {
            return SwiftCode.call("MessageBanner", [
                .text("message", "Couldn't sync the last changes."),
                .labeled("type", ".\(type)"),
                .text("actionTitle", "Retry"),
            ], trailing: "retry()")
        }
        return SwiftCode.call("MessageBanner", [.text("message", message), .labeled("type", ".\(type)")])
    }

    /// Outcomes as the apps report them.
    private var messageBannerCases: [SpecimenCase] {
        [
            SpecimenCase("Saved") {
                message = "Transaction saved."; type = .success; hasAction = false
            },
            SpecimenCase("Sync failed") {
                type = .error; hasAction = true
            },
            SpecimenCase("Rates updated") {
                message = "Exchange rates updated."; type = .info; hasAction = false
            },
            SpecimenCase("Long message") {
                message = "3 operations in the statement had no exchange rate for their day. They were saved at today's rate. Check them in History."
                type = .warning; hasAction = false
            },
        ]
    }
}

/// A sheet with a button that sets the page's message: the banner shows over the sheet,
/// though the page under it keeps the message (8.27.0).
private struct BannerOverSheetDemo: View {
    @Binding var message: String?
    let text: String

    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            Text(verbatim: "The page under this sheet keeps the message; the banner shows over the sheet.")
                .font(AppTypography.body)
                .foregroundStyle(AppColors.Text.secondary)
                .multilineTextAlignment(.center)
            DSButton("Show the banner") { message = text }
        }
        .padding(AppSpacing.xl)
        .presentationDetents([.medium])
    }
}

private struct InlineStatusTextPage: View {
    @State private var type: InlineStatusText.StatusType = .error
    /// The line's text, which the cases change.
    @State private var message = "Amount must be positive"

    var body: some View {
        ComponentPage(
            name: "InlineStatusText",
            summary: "A one-line status under a form or a field: error, warning, info, success.",
            apps: [.tenra, .dalada],
            canvas: .fill,
            code: inlineStatusCode,
            cases: inlineStatusCases
        ) {
            InlineStatusText(message: message, type: type)
        } controls: {
            ChoiceControl("Type", selection: $type, options: [
                ("Error", .error), ("Warning", .warning), ("Info", .info), ("Success", .success),
            ])
        }
    }

    /// The call as the controls set it.
    private var inlineStatusCode: String {
        SwiftCode.call("InlineStatusText", [.text("message", message), .labeled("type", ".\(type)")])
    }

    /// Lines under the apps' forms.
    private var inlineStatusCases: [SpecimenCase] {
        [
            SpecimenCase("Invalid amount") {
                message = "Amount must be positive"; type = .error
            },
            SpecimenCase("No rate") {
                message = "No exchange rate for this day. Today's rate is used."; type = .warning
            },
            SpecimenCase("Saved") {
                message = "Saved to iCloud"; type = .success
            },
            SpecimenCase("Long message") {
                message = "This card pays 3 subscriptions. They move to the account you pick when the card is deleted."
                type = .info
            },
        ]
    }
}

private struct TooltipPage: View {
    @State private var text = "1 250 000 ₸"
    @State private var below = false
    @State private var amountStyle = true
    @State private var arrowAlignment: TooltipArrowAlignment = .center

    var body: some View {
        ComponentPage(
            name: "Tooltip",
            summary: "A short value or hint in an opaque bubble with a tail pointing at its target: the amount over a tapped bar.",
            since: "2.0.0",
            apps: [],
            notes: [
                "Put it in an overlay of its target with .tooltipAnchor(.top) (or .bottom with arrowEdge: .top), so it never moves the layout.",
                "A target by the edge of the screen takes arrowAlignment: .leading or .trailing (5.5.0): the tail sits by that corner, still over the target's middle, and the bubble runs on to the side with room.",
                "A hint longer than 280 pt wraps into lines (5.5.0); a value stays on one line.",
                "Give the target a higher zIndex than its neighbours while the tooltip shows.",
                "It shows a value already on screen, on a tap, so it has no skeleton.",
            ],
            dos: [
                "Show a short value over what was tapped: the amount of a bar.",
                "Anchor it in an overlay with .tooltipAnchor so it never moves the layout.",
            ],
            donts: [
                "Write paragraphs in it: an explanation is an InfoTip.",
            ],
            code: tooltipCode,
            cases: tooltipCases
        ) {
            RoundedRectangle(cornerRadius: AppRadius.md)
                .fill(AppColors.accent)
                .frame(width: 64, height: 80)
                .overlay(alignment: below ? .bottom : .top) {
                    tooltip
                        .tooltipAnchor(below ? .bottom : .top)
                }
                .padding(.vertical, AppSpacing.xxxl + AppSpacing.lg)
                // A corner tail is for a target by that edge: the target goes there.
                .frame(maxWidth: .infinity, alignment: targetAlignment)
        } controls: {
            ChoiceControl("Tail", selection: $below, options: [("Bottom (above the target)", false), ("Top (below the target)", true)])
            ChoiceControl("Tail position", selection: $arrowAlignment, options: [("Leading", .leading), ("Center", .center), ("Trailing", .trailing)])
            ToggleControl("Amount style", isOn: $amountStyle)
            TextControl("Text", text: $text)
        }
    }

    private var targetAlignment: Alignment {
        switch arrowAlignment {
        case .leading: .leading
        case .center: .center
        case .trailing: .trailing
        }
    }

    @ViewBuilder
    private var tooltip: some View {
        if amountStyle {
            Tooltip(arrowEdge: below ? .top : .bottom, arrowAlignment: arrowAlignment) {
                Text(text)
                    .font(AppTypography.numbers(AppTypography.bodySmall.bold()))
                    .foregroundStyle(AppColors.accent)
            }
        } else {
            Tooltip(text, arrowEdge: below ? .top : .bottom, arrowAlignment: arrowAlignment)
        }
    }

    /// The tooltip in its target's overlay, as the controls set it, the defaults left out.
    private var tooltipCode: String {
        let edge: SwiftCode.Argument? = .option("arrowEdge", below ? ".top" : ".bottom", default: ".bottom")
        let alignment: SwiftCode.Argument? = .option("arrowAlignment", ".\(arrowAlignment)", default: ".center")
        let tooltip: String
        if amountStyle {
            let value = SwiftCode.modifier(SwiftCode.call("Text", [.text(text)]), "font",
                                           [.positional("AppTypography.numbers(AppTypography.bodySmall.bold())")])
            let label = SwiftCode.modifier(value, "foregroundStyle", [.positional("AppColors.accent")])
            tooltip = SwiftCode.call("Tooltip", [edge, alignment], trailing: label)
        } else {
            tooltip = SwiftCode.call("Tooltip", [.text(text), edge, alignment])
        }
        let anchored = SwiftCode.modifier(tooltip, "tooltipAnchor", [.positional(below ? ".bottom" : ".top")])
        return SwiftCode.modifier("bar", "overlay", [.labeled("alignment", below ? ".bottom" : ".top")],
                                  trailing: anchored)
    }

    /// Values and hints over what was tapped.
    private var tooltipCases: [SpecimenCase] {
        [
            SpecimenCase("Bar amount") {
                text = "1 250 000 ₸"; amountStyle = true; below = false; arrowAlignment = .center
            },
            SpecimenCase("Huge amount") {
                text = "1 284 500 000 ₸"; amountStyle = true; below = false; arrowAlignment = .center
            },
            SpecimenCase("Corner button") {
                text = "Map layers"; amountStyle = false; below = true; arrowAlignment = .trailing
            },
            SpecimenCase("Long hint") {
                text = "Hold a day to see its payments, then drag across the week to compare the days."
                amountStyle = false; below = false; arrowAlignment = .leading
            },
        ]
    }
}

private struct InfoTipPage: View {
    @State private var message = "Your savings rate, debts and spending against your limits, from 0 to 100. Recomputed every night."
    @State private var hasTitle = true
    @State private var asModifier = true

    var body: some View {
        ComponentPage(
            name: "InfoTip",
            summary: "An ⓘ next to the name of a value; a tap opens a popover that explains it.",
            since: "8.9.0",
            apps: [.dalada, .platina],
            notes: [
                "Text(\"Health score\").infoTip(message, title: \"Health score\") puts it after the label on its first line; InfoTip(message) stands anywhere.",
                "A sentence or two: what the value means and how it is counted. A value the person tapped is a Tooltip.",
                "The 16 pt glyph has a 44 pt target that takes no room. On iPhone the popover stays a popover and closes on a tap anywhere.",
                "VoiceOver: “About <title>” (or “More information”), then the text.",
            ],
            dos: [
                "Explain what a number means or how it is counted, in a sentence or two.",
                "Put it after the label it explains: Text(label).infoTip(text, title: label).",
            ],
            donts: [
                "Hide something the person needs to act: say it on the screen.",
                "Use it for a value the person tapped (that is a Tooltip) or for errors.",
            ],
            code: infoTipCode,
            cases: infoTipCases
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                if asModifier {
                    Text("Health score")
                        .font(AppTypography.bodySmall)
                        .foregroundStyle(AppColors.Text.secondary)
                        .infoTip(message, title: hasTitle ? "Health score" : nil)
                } else {
                    HStack(spacing: AppSpacing.xs) {
                        Text("Health score")
                            .font(AppTypography.bodySmall)
                            .foregroundStyle(AppColors.Text.secondary)
                        InfoTip(message, title: hasTitle ? "Health score" : nil)
                    }
                }
                Text("72")
                    .font(AppTypography.numbers(AppTypography.h2))
                    .foregroundStyle(AppColors.Text.primary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AppSpacing.lg)
            .cardStyle()
        } controls: {
            ChoiceControl("Placement", selection: $asModifier, options: [(".infoTip modifier", true), ("InfoTip in an HStack", false)])
            ToggleControl("Title", isOn: $hasTitle)
            TextControl("Text", text: $message)
        }
    }

    /// The label and its ⓘ as the controls set them.
    private var infoTipCode: String {
        let arguments: [SwiftCode.Argument?] = [
            .text(message),
            hasTitle ? .text("title", "Health score") : nil,
        ]
        let label = SwiftCode.call("Text", [.text("Health score")])
        if asModifier {
            return SwiftCode.modifier(label, "infoTip", arguments)
        }
        return SwiftCode.call("HStack", [.labeled("spacing", "AppSpacing.xs")],
                              trailing: label + "\n" + SwiftCode.call("InfoTip", arguments))
    }

    /// Explanations as the apps write them.
    private var infoTipCases: [SpecimenCase] {
        [
            SpecimenCase("Health score") {
                message = "Your savings rate, debts and spending against your limits, from 0 to 100. Recomputed every night."
                hasTitle = true; asModifier = true
            },
            SpecimenCase("One line") {
                message = "From 0 to 100. Higher is better."
                hasTitle = true; asModifier = true
            },
            SpecimenCase("Long text") {
                message = "Your savings rate, your debts against your income and your spending against the limits you set, each from 0 to 100, weighed together. Recomputed every night from the last 90 days, so one big purchase moves it only a little."
                hasTitle = true; asModifier = true
            },
            SpecimenCase("No title") {
                message = "Your savings rate, debts and spending against your limits, from 0 to 100. Recomputed every night."
                hasTitle = false; asModifier = false
            },
        ]
    }
}

private struct TypingIndicatorPage: View {
    @State private var isTyping = true
    @State private var tint = 0

    var body: some View {
        ComponentPage(
            name: "TypingIndicator",
            summary: "Three dots rising in a wave in a bubble: a reply is on its way, an assistant is thinking.",
            since: "2.2.0",
            apps: [.tenra, .platina],
            canvas: .tall(minHeight: 120),
            notes: [
                "Insert it with .transition(.popIn) under the last message.",
                "30 fps from the time, only while AmbientMotionGate allows; otherwise the dots stand still. VoiceOver: “Typing”.",
            ],
            code: typingCode,
            cases: typingCases
        ) {
            ZStack {
                if isTyping {
                    TypingIndicator(tint: tint == 0 ? AppColors.Text.secondary : AppColors.accent)
                        .transition(.popIn)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
        } controls: {
            ActionControl(isTyping ? "Reply arrived" : "Start typing") {
                withAnimation(AppAnimation.bouncy) { isTyping.toggle() }
            }
            ChoiceControl("Dots", selection: $tint, options: [("Secondary", 0), ("Accent", 1)])
        }
    }

    /// The indicator under the last message, as the controls set it, the defaults left out.
    private var typingCode: String {
        let tintCode = tint == 0 ? "AppColors.Text.secondary" : "AppColors.accent"
        let indicator = SwiftCode.call("TypingIndicator", [
            .option("tint", tintCode, default: "AppColors.Text.secondary"),
        ])
        return "if isReplying" + SwiftCode.closure(SwiftCode.modifier(indicator, "transition", [.positional(".popIn")]))
    }

    /// A reply on its way, and the moment it arrives.
    private var typingCases: [SpecimenCase] {
        [
            SpecimenCase("Assistant thinks") {
                tint = 1
                withAnimation(AppAnimation.bouncy) { isTyping = true }
            },
            SpecimenCase("Friend typing") {
                tint = 0
                withAnimation(AppAnimation.bouncy) { isTyping = true }
            },
            SpecimenCase("Reply arrived") {
                tint = 0
                withAnimation(AppAnimation.bouncy) { isTyping = false }
            },
        ]
    }
}

private struct EmptyStatePage: View {
    @State private var style: EmptyState.Style = .standard
    @State private var hasAction = true
    @State private var hasDescription = true
    @State private var mascot = false
    @State private var greeted = 0

    var body: some View {
        ComponentPage(
            name: "EmptyState",
            summary: "Nothing to show yet, or a failure: an icon, a title, a line of explanation and an action.",
            apps: [.tenra, .dalada, .platina],
            canvas: .tall(minHeight: 280),
            notes: [
                "The icon draws itself on (2.2.0) in an SF Symbols 7 gradient (2.3.0); the error icon wiggles once.",
                "Artwork (4.13.0): EmptyState(title:description:actionTitle:action:) { … } puts any picture in place of the icon, such as an app's mascot pointing at the button.",
            ],
            styles: ["standard", "compact", "error"],
            dos: [
                "Say what is missing and the one action that fixes it.",
                "Use style: .error with Retry when loading failed.",
            ],
            donts: [
                "Show it while the list is loading: that is the skeleton.",
            ],
            anatomy: [
                "Icon or artwork: an 80 pt symbol on its plate, or any picture; none in `.compact` (`icon:`, `artwork:`)",
                "Title: what is missing, in `h3`, red with `style: .error` (`title:`)",
                "Description, optional: a centred line in grey (`description:`)",
                "Button, optional: shown with both `actionTitle:` and `action:`, with a retry arrow in `.error`",
            ],
            code: emptyStateCode,
            cases: emptyStateCases
        ) {
            if mascot {
                EmptyState(
                    title: "No goals yet",
                    description: hasDescription ? "Save towards something and see how close it is." : nil,
                    actionTitle: hasAction ? "New goal" : nil,
                    action: hasAction ? {} : nil
                ) {
                    ParticleCreature(mood: .happy, speech: CreatureSpeech("Shall we save for something?", id: greeted))
                        .creatureGesture(.point(.down), trigger: greeted)
                        .frame(width: 140, height: 140)
                        .padding(.top, 60)
                        .task { greeted += 1 }
                }
            } else {
                EmptyState(
                    icon: style == .error ? "wifi.slash" : "tray",
                    title: style == .error ? "Couldn't load" : "No transactions yet",
                    description: hasDescription ? (style == .error ? "Check the connection and try again." : "Add the first one with +.") : nil,
                    actionTitle: hasAction ? (style == .error ? "Retry" : "Add") : nil,
                    action: hasAction ? {} : nil,
                    style: style
                )
            }
        } controls: {
            ChoiceControl("Style", selection: $style, options: [("Standard", .standard), ("Compact", .compact), ("Error", .error)])
            ToggleControl("Description", isOn: $hasDescription)
            ToggleControl("Action", isOn: $hasAction)
            ToggleControl("Mascot artwork", isOn: $mascot)
        }
    }

    /// The call as the controls set it, the defaults left out.
    private var emptyStateCode: String {
        if mascot {
            let speech = SwiftCode.call("CreatureSpeech", [.text("Shall we save for something?")])
            let creature = SwiftCode.call("ParticleCreature", [.labeled("mood", ".happy"), .labeled("speech", speech)])
            let artwork = SwiftCode.modifier(creature, "frame", [.labeled("width", "140"), .labeled("height", "140")])
            return SwiftCode.call("EmptyState", [
                .text("title", "No goals yet"),
                hasDescription ? .text("description", "Save towards something and see how close it is.") : nil,
                hasAction ? .text("actionTitle", "New goal") : nil,
                hasAction ? .labeled("action", "{ addGoal() }") : nil,
            ], trailing: artwork)
        }
        let isError = style == .error
        let icon = isError ? "wifi.slash" : "tray"
        let title = isError ? "Couldn't load" : "No transactions yet"
        let description = isError ? "Check the connection and try again." : "Add the first one with +."
        let actionTitle = isError ? "Retry" : "Add"
        let action = isError ? "{ retry() }" : "{ add() }"
        return SwiftCode.call("EmptyState", [
            .text("icon", icon),
            .text("title", title),
            hasDescription ? .text("description", description) : nil,
            hasAction ? .text("actionTitle", actionTitle) : nil,
            hasAction ? .labeled("action", action) : nil,
            .option("style", ".\(style)", default: ".standard"),
        ])
    }

    /// Empty lists and failures as the apps show them.
    private var emptyStateCases: [SpecimenCase] {
        [
            SpecimenCase("First run") {
                style = .standard; hasDescription = true; hasAction = true; mascot = false
            },
            SpecimenCase("Load failed") {
                style = .error; hasDescription = true; hasAction = true; mascot = false
            },
            SpecimenCase("No button") {
                style = .standard; hasDescription = true; hasAction = false; mascot = false
            },
            SpecimenCase("Title only") {
                style = .compact; hasDescription = false; hasAction = false; mascot = false
            },
            SpecimenCase("Mascot") {
                style = .standard; hasDescription = true; hasAction = true; mascot = true
            },
        ]
    }
}

private struct StepTrackerPage: View {
    @State private var current = 1
    @State private var showsLabels = true

    var body: some View {
        ComponentPage(
            name: "StepTracker",
            summary: "Where a multi-step process is: done, current, upcoming.",
            since: "0.6.0",
            apps: [.tenra, .dalada],
            canvas: .fill,
            code: stepsCode,
            cases: stepsCases
        ) {
            StepTracker(steps: ["Place", "Details", "Photos", "Publish"], current: current, showsLabels: showsLabels)
        } controls: {
            StepperControl("Current step", value: $current, in: 0...3)
            ToggleControl("Labels", isOn: $showsLabels)
        }
    }

    /// The call as the controls set it, the defaults left out.
    private var stepsCode: String {
        let steps = SwiftCode.array(["Place", "Details", "Photos", "Publish"].map(SwiftCode.string))
        return SwiftCode.call("StepTracker", [
            .labeled("steps", steps),
            .number("current", Double(current)),
            .flag("showsLabels", showsLabels, default: true),
        ])
    }

    /// Where a new place is in its steps.
    private var stepsCases: [SpecimenCase] {
        [
            SpecimenCase("Just started") {
                current = 0; showsLabels = true
            },
            SpecimenCase("Halfway") {
                current = 2; showsLabels = true
            },
            SpecimenCase("Last step") {
                current = 3; showsLabels = true
            },
            SpecimenCase("No labels") {
                current = 1; showsLabels = false
            },
        ]
    }
}

private struct ImportProgressSheetPage: View {
    @State private var progress = 0.4

    var body: some View {
        ComponentPage(
            name: "ImportProgressSheet",
            summary: "A long import's progress: rows done of the total, a bar, Cancel.",
            apps: [.tenra],
            canvas: .tall(minHeight: 240),
            code: importCode,
            cases: importCases
        ) {
            ImportProgressSheet(currentRow: Int(progress * 250), totalRows: 250, progress: progress) {}
        } controls: {
            SliderControl("Progress", value: $progress, in: 0...1, step: 0.01) { "\(Int($0 * 100))%" }
        }
    }

    /// The call as the controls set it.
    private var importCode: String {
        SwiftCode.call("ImportProgressSheet", [
            .number("currentRow", Double(Int(progress * 250))),
            .number("totalRows", 250),
            .number("progress", progress),
        ], trailing: "importer.cancel()")
    }

    /// A statement's import from start to end.
    private var importCases: [SpecimenCase] {
        [
            SpecimenCase("Starting") {
                progress = 0.02
            },
            SpecimenCase("Halfway") {
                progress = 0.5
            },
            SpecimenCase("Almost done") {
                progress = 0.98
            },
        ]
    }
}

private struct SkeletonPrimitivesPage: View {
    @State private var shimmers = true

    var body: some View {
        ComponentPage(
            name: "Skeleton primitives",
            summary: "The shapes every component skeleton is made of: a block, a line of text by its style, a circle, a capsule, a row.",
            since: "0.6.0",
            apps: [.tenra, .dalada, .platina],
            canvas: .fill,
            notes: [
                "Each component's own skeleton is its “Loading” state on its page.",
                "A skeleton keeps its component's container and corner; a shape with no corner of its own takes AppRadius.soft.",
            ],
            code: primitivesCode,
            cases: primitivesCases
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Skeleton(height: 48)
                SkeletonText(AppTypography.h3, width: 160)
                SkeletonText(AppTypography.body, lines: 2)
                HStack(spacing: AppSpacing.md) {
                    Skeleton.circle(AppIconSize.Tile.sm)
                    IconSkeleton(style: .roundedSquare(size: AppIconSize.Tile.sm))
                    Skeleton.capsule(height: 32, width: 96)
                }
                SkeletonRow()
            }
            .skeletonShimmer(shimmers)
        } controls: {
            ToggleControl("Shimmer", isOn: $shimmers)
        }
    }

    /// The shapes as a skeleton writes them: one shimmer and one loading label on the whole.
    private var primitivesCode: String {
        let shapes = SwiftCode.call("HStack", [.labeled("spacing", "AppSpacing.md")], trailing: [
            "Skeleton.circle(AppIconSize.Tile.sm)",
            "IconSkeleton(style: .roundedSquare(size: AppIconSize.Tile.sm))",
            "Skeleton.capsule(height: 32, width: 96)",
        ].joined(separator: "\n"))
        let stack = SwiftCode.call("VStack", [.labeled("alignment", ".leading"), .labeled("spacing", "AppSpacing.md")], trailing: [
            "Skeleton(height: 48)",
            "SkeletonText(AppTypography.h3, width: 160)",
            "SkeletonText(AppTypography.body, lines: 2)",
            shapes,
            "SkeletonRow()",
        ].joined(separator: "\n"))
        let skeleton = SwiftCode.modifier(SwiftCode.modifier(stack, "shimmer"), "skeletonLoadingLabel")
        return shimmers ? skeleton : SwiftCode.modifier(skeleton, "skeletonShimmer", [.positional("false")])
    }

    /// Placeholders on a screen, and still for a screenshot.
    private var primitivesCases: [SpecimenCase] {
        [
            SpecimenCase("Loading") {
                shimmers = true
            },
            SpecimenCase("Screenshot") {
                shimmers = false
            },
        ]
    }
}

private struct ProgressOverlayPage: View {
    @State private var isPresented = false
    @State private var showsMessage = true
    @State private var withHero = false
    @State private var progress = 0.6

    var body: some View {
        ComponentPage(
            name: ".progressOverlay",
            summary: "The screen waits for something it cannot do without: it dims, and a material panel shows a spinner, what is happening and what it means.",
            since: "2.9.0",
            apps: [.tenra],
            canvas: .tall(minHeight: 340),
            notes: [
                "For a restore, a migration, an import that must finish first. Disable the screen under it at the call site.",
                "hero: (8.18.0) takes the spinner's place: a view that shows the progress itself, such as a ParticleCreature in .working(progress:), sized by the host.",
            ],
            code: overlayCode,
            cases: overlayCases
        ) {
            let screen = VStack(spacing: AppSpacing.md) {
                Text("Settings")
                    .font(AppTypography.h3)
                Button(isPresented ? "Finish" : "Restore a backup") { isPresented.toggle() }
                    .dsButton(.secondary)
                    .zIndex(3)
            }
            .frame(maxWidth: .infinity, minHeight: 300)
            let message = showsMessage ? "Your data will be back in a moment." : nil
            Group {
                if withHero {
                    screen.progressOverlay(isPresented: isPresented, title: "Restoring the backup", message: message) {
                        ParticleCreature(mood: .working(progress: progress))
                            .frame(width: 120, height: 120)
                    }
                } else {
                    screen.progressOverlay(isPresented: isPresented, title: "Restoring the backup", message: message)
                }
            }
            .animation(AppAnimation.gentleSpring, value: isPresented)
        } controls: {
            ToggleControl("Shown", isOn: $isPresented)
            ToggleControl("Message", isOn: $showsMessage)
            ToggleControl("With hero", isOn: $withHero)
            if withHero {
                SliderControl("Progress", value: $progress, in: 0...1)
            }
        }
    }

    /// The screen under the overlay, as the controls set it, the defaults left out.
    private var overlayCode: String {
        let screen = SwiftCode.modifier("SettingsList()", "disabled", [.positional("isRestoring")])
        let arguments: [SwiftCode.Argument?] = [
            .labeled("isPresented", "isRestoring"),
            .text("title", "Restoring the backup"),
            showsMessage ? .text("message", "Your data will be back in a moment.") : nil,
        ]
        guard withHero else {
            return SwiftCode.modifier(screen, "progressOverlay", arguments)
        }
        let creature = SwiftCode.call("ParticleCreature", [.labeled("mood", ".working(progress: restore.progress)")])
        let hero = SwiftCode.modifier(creature, "frame", [.labeled("width", "120"), .labeled("height", "120")])
        return SwiftCode.modifier(screen, "progressOverlay", arguments, trailing: hero)
    }

    /// A restore as the apps show it.
    private var overlayCases: [SpecimenCase] {
        [
            SpecimenCase("Restoring") {
                isPresented = true; showsMessage = true; withHero = false; progress = 0.6
            },
            SpecimenCase("With mascot") {
                isPresented = true; showsMessage = true; withHero = true; progress = 0.35
            },
            SpecimenCase("Title only") {
                isPresented = true; showsMessage = false; withHero = false; progress = 0.6
            },
            SpecimenCase("Almost done") {
                isPresented = true; showsMessage = false; withHero = true; progress = 0.95
            },
        ]
    }
}

private struct MomentOverlayPage: View {
    @State private var title = "Goal reached"
    @State private var showsMessage = true
    @State private var celebrates = true
    @State private var hasPrimary = true
    @State private var hasReward = false
    @State private var mood: ParticleCreature.Mood = .celebrating
    @State private var isShown = true
    @State private var replays = 0
    @State private var log = ""

    var body: some View {
        ComponentPage(
            name: "MomentOverlay · MomentPresenter",
            summary: "A moment of success over the whole screen, without a card: the screen dims and blurs, the hero springs in with a title and a line under it, confetti for a celebration, buttons at the bottom.",
            since: "8.18.0",
            // Tenra takes it with its stage-1 commit after this release; the badge follows then.
            apps: [.tenra, .platina],
            canvas: .fill,
            notes: [
                "MomentPresenter.shared.present { MomentOverlay(…) } shows it over the whole app, sheets, tab bar and navigation included, in a window of its own; it refuses while another moment is up.",
                "Every close plays the exit first. The primary button runs primary.action; any other close (the dismiss button, a tap outside the hero and the buttons, a swipe down, VoiceOver's escape) runs onDismiss. In the presenter the window goes before the action, so the action may navigate or open a sheet.",
                "celebrates: confetti behind the hero and the success haptic; otherwise a light tap. Under Reduce Motion it comes and goes by opacity only; the haptic stays.",
                "The hero is sized by the host and read by VoiceOver with the title. The title and the message are announced, and focus moves into the moment.",
                "No skeleton: a moment shows no data that loads. No strings of its own: every text comes from the host.",
                "The blur is a material over the app's windows; check it on a device.",
            ],
            dos: [
                "Only good news: a goal reached, a debt settled, a month inside the budgets, a reward earned.",
                "One at a time: queue the next moment in the presenter's onDismissed.",
                "A title of a few words and a line or two; the hero and the reward say the rest.",
            ],
            donts: [
                "A warning, an error or anything the person must act on: that is a StatusBanner, a MessageBanner or an alert.",
                "A moment for every small step: a like or a saved form is a .sparkleBurst or a MessageBanner.",
                "Buttons inside the hero: the action is primary:, what the moment gives is reward:.",
            ],
            code: momentCode,
            cases: momentCases
        ) {
            ZStack {
                backdrop
                if isShown {
                    moment { outcome in
                        log = outcome
                        isShown = false
                    }
                    .id(replays)
                } else {
                    DSButton("Show the moment", appearance: .secondary) {
                        replays += 1
                        isShown = true
                    }
                }
            }
            .frame(height: 560)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
            if !log.isEmpty {
                Text(log)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.tertiary)
            }
        } controls: {
            TextControl("Title", text: $title)
            ToggleControl("Message", isOn: $showsMessage)
            ToggleControl("Celebrates", isOn: $celebrates)
            ToggleControl("Primary button", isOn: $hasPrimary)
            ToggleControl("Reward", isOn: $hasReward)
            ChoiceControl("Hero mood", selection: $mood, options: [
                ("Celebrating", .celebrating), ("Proud", .proud), ("Love", .love), ("Happy", .happy),
            ])
            ActionControl("Replay", systemImage: "arrow.counterclockwise") {
                replays += 1
                isShown = true
            }
            ActionControl("Show over everything", systemImage: "rectangle.stack") {
                let shown = MomentPresenter.shared.present(onDismissed: { log += ", then onDismissed" }) {
                    moment { outcome in log = outcome }
                }
                if !shown { log = "Not shown: another moment is up" }
            }
        }
    }

    /// The moment in the page's controls; `closed` hears which way it closed.
    @ViewBuilder
    private func moment(closed: @escaping (String) -> Void) -> some View {
        let primary = hasPrimary ? MomentAction("See the goal") { closed("primary.action") } : nil
        let message = showsMessage ? "A new bike: 250 000 saved, two months early." : nil
        if hasReward {
            MomentOverlay(
                title: title,
                message: message,
                celebrates: celebrates,
                primary: primary,
                dismissTitle: "Close",
                onDismiss: { closed("onDismiss") }
            ) {
                hero
            } reward: {
                HStack(spacing: AppSpacing.md) {
                    Icon(source: .sfSymbol("crown.fill"), size: AppIconSize.Tile.sm)
                    VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                        Text("A crown")
                            .font(AppTypography.bodyEmphasis)
                        Text("Earned for the goal")
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.Text.secondary)
                    }
                }
                .padding(AppSpacing.md)
                .cardStyle(radius: AppRadius.lg)
            }
        } else {
            MomentOverlay(
                title: title,
                message: message,
                celebrates: celebrates,
                primary: primary,
                dismissTitle: "Close",
                onDismiss: { closed("onDismiss") }
            ) {
                hero
            }
        }
    }

    private var hero: some View {
        ParticleCreature(mood: mood)
            .frame(width: 200, height: 200)
    }

    /// A screen of the app under the moment.
    private var backdrop: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Goals")
                .font(AppTypography.h1)
            ForEach(["New bike", "Holiday", "Laptop"], id: \.self) { name in
                ItemRow(name, meta: [MetaLine([.text("250 000 ₸"), .text("Due in May")])],
                        leading: .symbol("target"), verticalPadding: 0)
            }
            Spacer(minLength: 0)
        }
        .padding(AppSpacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AppColors.Background.page)
    }

    /// The hero's mood as the call writes it.
    private var moodCode: String {
        switch mood {
        case .celebrating: ".celebrating"
        case .proud: ".proud"
        case .love: ".love"
        default: ".happy"
        }
    }

    /// The reward under the text, as the preview draws it.
    private var rewardCode: String {
        let name = SwiftCode.modifier(SwiftCode.call("Text", [.text("A crown")]), "font",
                                      [.positional("AppTypography.bodyEmphasis")])
        let reason = SwiftCode.modifier(
            SwiftCode.modifier(SwiftCode.call("Text", [.text("Earned for the goal")]), "font",
                               [.positional("AppTypography.caption")]),
            "foregroundStyle", [.positional("AppColors.Text.secondary")])
        let texts = SwiftCode.call("VStack", [.labeled("alignment", ".leading"), .labeled("spacing", "AppSpacing.xxs")],
                                   trailing: name + "\n" + reason)
        let icon = #"Icon(source: .sfSymbol("crown.fill"), size: AppIconSize.Tile.sm)"#
        let row = SwiftCode.call("HStack", [.labeled("spacing", "AppSpacing.md")], trailing: icon + "\n" + texts)
        let padded = SwiftCode.modifier(row, "padding", [.positional("AppSpacing.md")])
        return SwiftCode.modifier(padded, "cardStyle", [.labeled("radius", "AppRadius.lg")])
    }

    /// The moment as an app presents it over everything, the defaults left out.
    private var momentCode: String {
        let creature = SwiftCode.call("ParticleCreature", [.labeled("mood", moodCode)])
        let hero = SwiftCode.modifier(creature, "frame", [.labeled("width", "200"), .labeled("height", "200")])
        let primary = SwiftCode.call("MomentAction", [.text("See the goal")], trailing: "router.open(goal)")
        var overlay = SwiftCode.call("MomentOverlay", [
            .text("title", title),
            showsMessage ? .text("message", "A new bike: 250 000 saved, two months early.") : nil,
            .flag("celebrates", celebrates),
            hasPrimary ? .labeled("primary", primary) : nil,
            .text("dismissTitle", "Close"),
        ], trailing: hero)
        if hasReward {
            overlay += " reward:" + SwiftCode.closure(rewardCode)
        }
        return SwiftCode.call("MomentPresenter.shared.present", trailing: overlay)
    }

    /// Good news as the apps celebrate it.
    private var momentCases: [SpecimenCase] {
        [
            SpecimenCase("Goal reached") {
                title = "Goal reached"; showsMessage = true; celebrates = true; hasPrimary = true
                hasReward = false; mood = .celebrating; log = ""; replays += 1; isShown = true
            },
            SpecimenCase("Reward earned") {
                title = "Reward earned"; showsMessage = true; celebrates = true; hasPrimary = true
                hasReward = true; mood = .proud; log = ""; replays += 1; isShown = true
            },
            SpecimenCase("Debt settled") {
                title = "Debt settled"; showsMessage = false; celebrates = false; hasPrimary = false
                hasReward = false; mood = .happy; log = ""; replays += 1; isShown = true
            },
            SpecimenCase("Long title") {
                title = "A whole month inside every budget you set"; showsMessage = true; celebrates = true
                hasPrimary = true; hasReward = false; mood = .love; log = ""; replays += 1; isShown = true
            },
        ]
    }
}

private struct NoticeCardPage: View {
    @State private var showsLeading = true
    @State private var hasAction = true
    @State private var hasSecondAction = false
    @State private var hasChoices = false
    @State private var canHide = true
    @State private var state: SpecimenState = .content
    @State private var log = ""

    var body: some View {
        ComponentPage(
            name: "NoticeCard",
            summary: "A message the app writes to the person: a picture, a title and a line or two, a hide button and an action under the text, in line with it.",
            since: "4.14.0",
            apps: [.tenra, .platina],
            canvas: .fill,
            notes: [
                "What the message is, when it shows and what the action does stay in the app.",
                "The leading view comes at its own size, NoticeCardMetrics.leadingSize (48 pt) for a mascot or an icon; hide it from VoiceOver when it says nothing.",
                "5.2.0: the action moved into the text's column, so it starts where the text does.",
                "8.11.0: a second action in the neutral colour after the first (secondaryActionTitle, secondaryAction), for what the person can do about the message without opening anything; under the first when the two do not fit in a line.",
                "9.33.0: answers to the message as chips with their own icons (choices, onChoose), under the text and before the actions.",
                "Strings: common.hide (the hide button's VoiceOver name, unless hideLabel is given).",
            ],
            code: noticeCode,
            cases: noticeCases
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                if state == .loading {
                    NoticeCardSkeleton(leadingSize: showsLeading ? NoticeCardMetrics.leadingSize : nil, showsAction: hasAction)
                } else {
                    NoticeCard(
                        title: hasChoices ? "Your first expense?" : "A payment is due tomorrow",
                        message: hasChoices ? "Pick what it was for." : "Internet, 12 000 ₸. There is enough on the card.",
                        actionTitle: hasAction ? "Go through it" : nil,
                        actionSystemImage: "sparkles",
                        action: hasAction ? { log = "Go through it" } : nil,
                        secondaryActionTitle: hasSecondAction ? "Pause" : nil,
                        secondaryActionSystemImage: "pause",
                        secondaryAction: hasSecondAction ? { log = "Pause" } : nil,
                        choices: hasChoices ? choices : [],
                        onChoose: { log = $0.title },
                        onHide: canHide ? { log = "Hidden" } : nil
                    ) {
                        if showsLeading {
                            ParticleCreature(mood: .worried, style: .compact)
                                .frame(width: NoticeCardMetrics.leadingSize, height: NoticeCardMetrics.leadingSize)
                                .accessibilityHidden(true)
                        }
                    }
                }
                if !log.isEmpty {
                    Text(log)
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.Text.secondary)
                }
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Picture", isOn: $showsLeading)
            ToggleControl("Action", isOn: $hasAction)
            ToggleControl("Second action", isOn: $hasSecondAction)
            ToggleControl("Choices", isOn: $hasChoices)
            ToggleControl("Hide button", isOn: $canHide)
        }
    }

    private let choices = [
        SuggestionChip("Groceries", icon: .sfSymbol("cart.fill"), tint: .green),
        SuggestionChip("Cafés", icon: .sfSymbol("cup.and.saucer.fill"), tint: .orange),
        SuggestionChip("Transport", icon: .sfSymbol("car.fill"), tint: .blue),
    ]

    /// The mascot before the text, as the call writes it.
    private var leadingCode: String {
        let creature = SwiftCode.call("ParticleCreature", [.labeled("mood", ".worried"), .labeled("style", ".compact")])
        let framed = SwiftCode.modifier(creature, "frame", [
            .labeled("width", "NoticeCardMetrics.leadingSize"),
            .labeled("height", "NoticeCardMetrics.leadingSize"),
        ])
        return SwiftCode.modifier(framed, "accessibilityHidden", [.positional("true")])
    }

    /// The call as the controls set it, the defaults left out.
    private var noticeCode: String {
        if state == .loading {
            return SwiftCode.call("NoticeCardSkeleton", [
                showsLeading ? nil : .labeled("leadingSize", "nil"),
                .flag("showsAction", hasAction, default: true),
            ])
        }
        return SwiftCode.call("NoticeCard", [
            .text("title", hasChoices ? "Your first expense?" : "A payment is due tomorrow"),
            .text("message", hasChoices ? "Pick what it was for." : "Internet, 12 000 ₸. There is enough on the card."),
            hasAction ? .text("actionTitle", "Go through it") : nil,
            hasAction ? .text("actionSystemImage", "sparkles") : nil,
            hasAction ? .labeled("action", "{ goThrough() }") : nil,
            hasSecondAction ? .text("secondaryActionTitle", "Pause") : nil,
            hasSecondAction ? .text("secondaryActionSystemImage", "pause") : nil,
            hasSecondAction ? .labeled("secondaryAction", "{ pause() }") : nil,
            hasChoices ? .labeled("choices", "categories") : nil,
            hasChoices ? .labeled("onChoose", "{ add(in: $0.id) }") : nil,
            canHide ? .labeled("onHide", "{ hide() }") : nil,
        ], trailing: showsLeading ? leadingCode : nil)
    }

    /// Messages as the apps write them.
    private var noticeCases: [SpecimenCase] {
        [
            SpecimenCase("Payment due") {
                showsLeading = true; hasAction = true; hasSecondAction = false; hasChoices = false; canHide = true
                state = .content; log = ""
            },
            SpecimenCase("Two actions") {
                showsLeading = true; hasAction = true; hasSecondAction = true; hasChoices = false; canHide = true
                state = .content; log = ""
            },
            SpecimenCase("Choices") {
                showsLeading = true; hasAction = false; hasSecondAction = false; hasChoices = true; canHide = true
                state = .content; log = ""
            },
            SpecimenCase("No picture") {
                showsLeading = false; hasAction = true; hasSecondAction = false; hasChoices = false; canHide = true
                state = .content; log = ""
            },
            SpecimenCase("Message only") {
                showsLeading = true; hasAction = false; hasSecondAction = false; hasChoices = false; canHide = false
                state = .content; log = ""
            },
        ]
    }
}

#Preview { NavigationStack { FeedbackScreen() } }

/// A coach mark: the screen dims except one view (2.6.0).
private struct SpotlightPage: View {
    private enum Step: Int, CaseIterable {
        case filter, balance, add, insights

        var message: String {
            switch self {
            case .filter: "Filter by account or period. Here too: which transfers count and which accounts the totals take."
            case .balance: "Your balance across every account."
            case .add: "Add an expense or an income here."
            case .insights: "See where the money went."
            }
        }
    }

    @State private var step: Step?

    var body: some View {
        ComponentPage(
            name: ".spotlight",
            summary: "A coach mark: everything dims except a cut-out round one view, with a message beside it. For a new feature or the steps of a tour on the real screen.",
            since: "2.6.0",
            apps: [.tenra, .dalada],
            canvas: .tall(minHeight: 340),
            notes: [
                "Mark views with .spotlightAnchor(id); put .spotlight($current, message:) on the screen. Another id moves the cut-out there on a spring; nil lifts it.",
                "A tap anywhere calls onTap (the next step), or lifts it. VoiceOver reads the message; the escape gesture dismisses it.",
                "By the edge of the screen the message keeps off it and its tail moves to stay over the view (5.5.0): the filter button in the corner. A long message wraps inside the screen's margins.",
            ],
            code: spotlightCode,
            cases: spotlightCases
        ) {
            VStack(spacing: AppSpacing.md) {
                HStack {
                    Text(verbatim: "Home")
                        .font(AppTypography.h3)
                    Spacer()
                    DSButton("Filter", systemImage: "line.3.horizontal.decrease", iconPlacement: .only, appearance: .secondary) {}
                        .spotlightAnchor(Step.filter)
                }
                BalanceCard(iconSource: .sfSymbol("creditcard.fill"), title: "Kaspi Gold", amount: 1_250_000, currency: "KZT")
                    .spotlightAnchor(Step.balance)
                HStack(spacing: AppSpacing.md) {
                    DSButton("Add", systemImage: "plus") {}
                        .spotlightAnchor(Step.add)
                    DSButton("Insights", systemImage: "chart.pie", appearance: .secondary) {}
                        .spotlightAnchor(Step.insights)
                }
            }
            .padding(AppSpacing.md)
            .spotlight($step, message: { $0.message }) {
                step = step.flatMap { Step(rawValue: $0.rawValue + 1) }
            }
        } controls: {
            ActionControl(step == nil ? "Start the tour" : "End the tour", systemImage: "lightbulb") {
                step = step == nil ? .filter : nil
            }
        }
    }

    /// The marked views and the spotlight over the screen, as an app writes them.
    private var spotlightCode: String {
        let anchors = [
            SwiftCode.modifier("filterButton", "spotlightAnchor", [.positional("TourStep.filter")]),
            SwiftCode.modifier("balanceCard", "spotlightAnchor", [.positional("TourStep.balance")]),
            SwiftCode.modifier("addButton", "spotlightAnchor", [.positional("TourStep.add")]),
            SwiftCode.modifier("insightsButton", "spotlightAnchor", [.positional("TourStep.insights")]),
        ]
        let screen = SwiftCode.call("VStack", [.labeled("spacing", "AppSpacing.md")],
                                    trailing: anchors.joined(separator: "\n"))
        return SwiftCode.modifier(screen, "spotlight", [
            .positional("$tourStep"),
            .labeled("message", "{ $0.message }"),
        ], trailing: "tourStep = tourStep?.next")
    }

    /// Steps of the first-launch tour.
    private var spotlightCases: [SpecimenCase] {
        [
            SpecimenCase("Corner button") {
                step = .filter
            },
            SpecimenCase("A card") {
                step = .balance
            },
            SpecimenCase("Last step") {
                step = .insights
            },
        ]
    }
}
