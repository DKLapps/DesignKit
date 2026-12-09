//
//  DataRowsScreen.swift
//  DesignKit Gallery
//
//  Rows that show data: balances, breakdowns, budgets, schedules, people, comments, checklists,
//  pictures.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct DataRowsScreen: View {
    static let title = "Rows: Data"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        AmountRowPage()
        AmountRowLimitListPage()
        NetAmountRowPage()
        ScheduleRowPage()
        PersonRowPage()
        CommentRowPage()
        ChecklistRowPage()
        ChecklistSummaryRowPage()
        ThumbnailRowPage()
        DownloadRowPage()
        TransactionRowPage()
        ItemRowPage()
        MetaLinePage()
    }
}

/// Data rows sit in a glass card in the apps; the preview does the same.
private struct InCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) { content }
            .cardContentPadding()
            .cardStyle()
    }
}

private struct AmountRowPage: View {
    @State private var style: AmountRow.Style = .info
    @State private var leading = 1
    @State private var value = 0
    @State private var spent = 185_000.0
    @State private var showsSubtitle = true
    @State private var detail = 0
    @State private var accessory = 0
    @State private var hidden = false
    @State private var state: SpecimenState = .content

    private var rowLeading: AmountRow.Leading {
        switch leading {
        case 0: .icon(.sfSymbol("banknote.fill"))
        case 1: .tinted(.sfSymbol("fork.knife"), AppColors.Status.warning)
        default: .none
        }
    }

    private var rowValue: AmountRow.Value {
        switch value {
        case 0: .amount(85_000, color: style == .list ? AppColors.Text.secondary : AppColors.Text.primary,
                        caption: style == .info ? "per month" : nil)
        case 1: .share(85_000, percentage: 42)
        case 2: .limit(LimitProgress(spent: spent, limit: 250_000))
        default: .limit(nil, placeholder: "No budget set")
        }
    }

    private var rowDetail: AmountRow.Detail? {
        switch detail {
        case 1: .init("Posting: 30 Oct  ·  ", amount: 12_400)
        case 2: .init("Next posting: 1 Nov")
        default: nil
        }
    }

    private var rowAccessory: AmountRow.Accessory {
        switch accessory {
        case 1: .chevron
        case 2: .systemImage("lock.square.stack.fill")
        default: .none
        }
    }

    var body: some View {
        ComponentPage(
            name: "AmountRow",
            summary: "A row about money: an icon, a name, and an amount, a share or a limit. List style (the value under the name) or info style (the value on the trailing edge).",
            since: "2.1.0",
            apps: [.tenra],
            canvas: .fill,
            notes: [
                "2.1.0 merged BalanceRow (list, .amount), ProgressRingRow (list, .limit), BreakdownRow (info, .share) and InsightEntityRow (info, .amount); the old names were removed in 3.0.0.",
                "A limit row keeps the ring's room around its icon with or without a limit, so a list of both lines up.",
                "The info style stacks the value under the name at accessibility text sizes.",
            ],
            styles: ["info", "list"],
            anatomy: [
                "Leading: a 44 pt icon or a symbol on a pale disc of its colour; `.limit` rings it in `.list` (`leading:`)",
                "Name: `body` in `style: .info`, `h4` in `style: .list` (the first argument)",
                "Subtitle, optional: a grey line under the name, or a view of its own (`subtitle:`, `subtitleLineLimit:`)",
                "Detail, optional: a caption line, its text then an amount in the row's currency (`detail:`)",
                "Value: an amount, a share or spent of a limit, trailing, or under the name in `.list` (`value:`, `currency:`)",
                "Accessory, optional: a chevron or a grey symbol, such as a lock (`accessory:`)",
            ],
            code: code,
            cases: cases
        ) {
            InCard {
                if state == .loading {
                    AmountRowSkeleton(style: style, showsRing: value >= 2 && style == .list,
                                      showsDetail: detail != 0)
                } else {
                    AmountRow(
                        value >= 2 ? "Food" : "Deposit",
                        subtitle: showsSubtitle ? "Groceries, Cafés" : nil,
                        subtitleLineLimit: 1,
                        leading: rowLeading,
                        value: rowValue,
                        currency: "KZT",
                        style: style,
                        detail: rowDetail,
                        accessory: rowAccessory
                    )
                    .amountsHidden(hidden)
                }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Style", selection: $style, options: [("Info", .info), ("List", .list)])
            ChoiceControl("Icon", selection: $leading, options: [("Icon", 0), ("Tinted", 1), ("None", 2)])
            ChoiceControl("Value", selection: $value, options: [("Amount", 0), ("Share", 1), ("Limit", 2), ("No limit", 3)])
            if value == 2 {
                SliderControl("Spent of 250 000", value: $spent, in: 0...400_000, step: 1_000)
            }
            ToggleControl("Subtitle", isOn: $showsSubtitle)
            ChoiceControl("Detail", selection: $detail, options: [("None", 0), ("With amount", 1), ("Text", 2)])
            ChoiceControl("Accessory", selection: $accessory, options: [("None", 0), ("Chevron", 1), ("Mark", 2)])
            ToggleControl("Amounts hidden", isOn: $hidden)
        }
    }

    /// The row as the controls set it, the defaults left out; the skeleton while loading.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("AmountRowSkeleton", [
                .option("style", ".\(style)", default: ".info"),
                .flag("showsRing", value >= 2 && style == .list),
                .flag("showsDetail", detail != 0),
            ])
        }
        let leadingCode: String
        switch leading {
        case 0: leadingCode = ".icon(.sfSymbol(\"banknote.fill\"))"
        case 1: leadingCode = ".tinted(.sfSymbol(\"fork.knife\"), AppColors.Status.warning)"
        default: leadingCode = ".none"
        }
        let valueCode: String
        switch value {
        case 0:
            let caption: SwiftCode.Argument? = style == .info ? .text("caption", "per month") : nil
            valueCode = SwiftCode.call(".amount", [
                .positional(SwiftCode.number(85_000)),
                .option("color", style == .list ? "AppColors.Text.secondary" : "AppColors.Text.primary",
                        default: "AppColors.Text.primary"),
                caption,
            ])
        case 1: valueCode = ".share(85_000, percentage: 42)"
        case 2: valueCode = ".limit(LimitProgress(spent: " + SwiftCode.number(spent) + ", limit: 250_000))"
        default: valueCode = ".limit(nil, placeholder: \"No budget set\")"
        }
        let detailArgument: SwiftCode.Argument?
        switch detail {
        case 1:
            detailArgument = .labeled("detail", "AmountRow.Detail(" + SwiftCode.string("Posting: 30 Oct  ·  ")
                                      + ", amount: 12_400)")
        case 2: detailArgument = .labeled("detail", "AmountRow.Detail(" + SwiftCode.string("Next posting: 1 Nov") + ")")
        default: detailArgument = nil
        }
        let accessoryCode: String
        switch accessory {
        case 1: accessoryCode = ".chevron"
        case 2: accessoryCode = ".systemImage(\"lock.square.stack.fill\")"
        default: accessoryCode = ".none"
        }
        let subtitle: SwiftCode.Argument? = showsSubtitle ? .text("subtitle", "Groceries, Cafés") : nil
        let row = SwiftCode.call("AmountRow", [
            .text(value >= 2 ? "Food" : "Deposit"),
            subtitle,
            .labeled("subtitleLineLimit", "1"),
            .labeled("leading", leadingCode),
            .labeled("value", valueCode),
            .text("currency", "KZT"),
            .option("style", ".\(style)", default: ".info"),
            detailArgument,
            .option("accessory", accessoryCode, default: ".none"),
        ])
        return hidden ? SwiftCode.modifier(row, "amountsHidden", [.positional("true")]) : row
    }

    /// Budgets and a deposit as Tenra lists them.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Budget") {
                style = .list; leading = 1; value = 2; spent = 185_000; showsSubtitle = true; detail = 0
                accessory = 1; hidden = false; state = .content
            },
            SpecimenCase("Over budget") {
                style = .list; leading = 1; value = 2; spent = 380_000; showsSubtitle = true; detail = 0
                accessory = 1; hidden = false; state = .content
            },
            SpecimenCase("No budget") {
                style = .list; leading = 1; value = 3; showsSubtitle = false; detail = 0
                accessory = 0; hidden = false; state = .content
            },
            SpecimenCase("Deposit") {
                style = .info; leading = 0; value = 0; showsSubtitle = false; detail = 1
                accessory = 2; hidden = false; state = .content
            },
        ]
    }
}

/// Categories with and without a budget in one list: the names line up (2.1.0; before, a
/// row without a ring had its icon and name 8 pt to the left).
private struct AmountRowLimitListPage: View {
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "AmountRow: a list of limits",
            summary: "Categories with and without a budget: every limit row keeps the ring's room, so icons and names line up.",
            since: "2.1.0",
            apps: [.tenra],
            canvas: .fill,
            code: code
        ) {
            InCard {
                if state == .loading {
                    ForEach(0..<3, id: \.self) { _ in
                        AmountRowSkeleton(style: .list, showsRing: true)
                    }
                } else {
                    AmountRow("Food", leading: .tinted(.sfSymbol("fork.knife"), .orange),
                              value: .limit(LimitProgress(spent: 185_000, limit: 250_000)),
                              currency: "KZT", style: .list)
                    AmountRow("Transport", leading: .tinted(.sfSymbol("car.fill"), .blue),
                              value: .limit(nil, placeholder: "No budget set"),
                              currency: "KZT", style: .list)
                    AmountRow("Shopping", leading: .tinted(.sfSymbol("bag.fill"), AppColors.accent),
                              value: .limit(LimitProgress(spent: 320_000, limit: 300_000)),
                              currency: "KZT", style: .list)
                }
            }
        } controls: {
            StateControl(state: $state)
        }
    }

    /// The three rows, or their skeletons while the list loads.
    private var code: String {
        if state == .loading {
            return "ForEach(0..<3, id: \\.self) { _ in\n    AmountRowSkeleton(style: .list, showsRing: true)\n}"
        }
        let rows = [
            ("Food", "fork.knife", ".orange", ".limit(LimitProgress(spent: 185_000, limit: 250_000))"),
            ("Transport", "car.fill", ".blue", ".limit(nil, placeholder: \"No budget set\")"),
            ("Shopping", "bag.fill", "AppColors.accent", ".limit(LimitProgress(spent: 320_000, limit: 300_000))"),
        ]
        let lines: [String] = rows.map { title, symbol, color, value in
            let leading: String = ".tinted(.sfSymbol(" + SwiftCode.string(symbol) + "), " + color + ")"
            return SwiftCode.call("AmountRow", [
                .text(title),
                .labeled("leading", leading),
                .labeled("value", value),
                .text("currency", "KZT"),
                .labeled("style", ".list"),
            ])
        }
        return lines.joined(separator: "\n")
    }
}

private struct NetAmountRowPage: View {
    @State private var net = 210_000.0
    @State private var single = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "NetAmountRow",
            summary: "A period's net with what came in and went out; or a single value.",
            since: "1.1.0",
            apps: [.tenra],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            InCard {
                if state == .loading {
                    NetAmountRowSkeleton(showsFlows: !single)
                } else if single {
                    NetAmountRow(label: "March 2026", inflow: 0, outflow: 0, net: 0, currency: "KZT",
                                 singleValue: 410_000, singleColor: AppColors.Status.positive)
                } else {
                    NetAmountRow(label: "May 2026", inflow: 530_000, outflow: 530_000 - net, net: net, currency: "KZT")
                }
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Net", value: $net, in: -200_000...400_000, step: 1_000)
            ToggleControl("Single value", isOn: $single)
        }
    }

    /// The row as the controls set it, the defaults left out; the skeleton while loading.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("NetAmountRowSkeleton", [.flag("showsFlows", !single, default: true)])
        }
        if single {
            return SwiftCode.call("NetAmountRow", [
                .text("label", "March 2026"),
                .labeled("inflow", "0"),
                .labeled("outflow", "0"),
                .labeled("net", "0"),
                .text("currency", "KZT"),
                .labeled("singleValue", SwiftCode.number(410_000)),
                .labeled("singleColor", "AppColors.Status.positive"),
            ])
        }
        return SwiftCode.call("NetAmountRow", [
            .text("label", "May 2026"),
            .labeled("inflow", SwiftCode.number(530_000)),
            .labeled("outflow", SwiftCode.number(530_000 - net)),
            .labeled("net", SwiftCode.number(net)),
            .text("currency", "KZT"),
        ])
    }

    /// Months of a cash flow.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Saved") { net = 210_000; single = false; state = .content },
            SpecimenCase("Overspent") { net = -150_000; single = false; state = .content },
            SpecimenCase("Break even") { net = 0; single = false; state = .content },
            SpecimenCase("Single value") { single = true; state = .content },
        ]
    }
}

private struct ScheduleRowPage: View {
    @State private var isDone = false
    @State private var showsDetail = true
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ScheduleRow",
            summary: "A schedule entry (a loan payment): number, date, amount, a detail; done ones are muted.",
            since: "1.1.0",
            apps: [.tenra],
            canvas: .fill,
            anatomy: [
                "Mark: a 24 pt check in `doneColor:` once done; before, an empty circle and the row dimmed (`isDone:`)",
                "Title: the entry, such as “#3” (`title:`)",
                "Subtitle: its date, in grey under the title (`subtitle:`)",
                "Amount: on the trailing edge, formatted by the component (`amount:`, `currency:`)",
                "Detail, optional: a line under the amount, such as the interest part (`detail:`, `detailColor:`)",
            ],
            code: code,
            cases: cases
        ) {
            InCard {
                if state == .loading {
                    ScheduleRowSkeleton()
                } else {
                    ScheduleRow(title: "#4", subtitle: "12 Apr 2026", amount: 45_000, currency: "KZT",
                                detail: showsDetail ? "int: 2 950 ₸" : nil, isDone: isDone)
                }
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Done", isOn: $isDone)
            ToggleControl("Detail", isOn: $showsDetail)
        }
    }

    /// The row as the controls set it, the defaults left out; the skeleton while loading.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("ScheduleRowSkeleton")
        }
        let detail: SwiftCode.Argument? = showsDetail ? .text("detail", "int: 2 950 ₸") : nil
        return SwiftCode.call("ScheduleRow", [
            .text("title", "#4"),
            .text("subtitle", "12 Apr 2026"),
            .labeled("amount", SwiftCode.number(45_000)),
            .text("currency", "KZT"),
            detail,
            .labeled("isDone", isDone ? "true" : "false"),
        ])
    }

    /// Payments of a loan's schedule.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Next payment") { isDone = false; showsDetail = true; state = .content },
            SpecimenCase("Paid") { isDone = true; showsDetail = true; state = .content },
            SpecimenCase("No interest") { isDone = false; showsDetail = false; state = .content },
        ]
    }
}

private struct ItemRowPage: View {
    /// The first row's title, which the cases change.
    @State private var title = "Morning on Kapchagay"
    @State private var style: ItemRowStyle = .standard
    @State private var leading = 1
    @State private var showsBadge = false
    @State private var showsDetail = false
    @State private var showsNote = true
    @State private var accessory = 1
    @State private var verticalPadding = AppSpacing.md
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ItemRow",
            summary: "A row for an item of the app's own: a symbol, the title with a badge, a description, lines of facts joined by \"·\" and an accessory. Dalada's trips, places, articles, checklists and gear; Tenra's backups, subcategories and what its assistant remembers; Platina's play sessions and walkthroughs.",
            since: "3.6.0",
            apps: [.tenra, .dalada, .platina],
            canvas: .fill,
            notes: [
                "standard: title in bodyEmphasis, facts in caption. large: title in body, facts in bodySmall, more air.",
                "Leading .symbol is a pale circle centred on the row; .glyph a bare symbol at the top, next to a description.",
                "A row of a glass section (8.1.0): it pads itself 12 pt above and below (verticalPadding), and the divider under it starts at its text. verticalPadding: 0 in a stack that spaces its rows or a List.",
                "Inside a Button or NavigationLink the divider's inset stays in the label: put .rowDividerInset(ItemRowStyle.standard.symbolDividerInset) on the link.",
            ],
            styles: ["standard", "large"],
            anatomy: [
                "Leading, optional: `.symbol` on a 40 pt pale circle, or `.glyph`, a bare symbol at the top (`leading:`)",
                "Title: `bodyEmphasis`, or `body` with `style: .large`, a `Badge` after it (the first argument, `badge:`)",
                "Detail, optional: a description under the title, up to two lines (`detail:`)",
                "Meta, optional: lines of short facts, each a `MetaLine` joined by “·” (`meta:`)",
                "Accessory, optional: on the trailing edge, a chevron, a status symbol or a button (`accessory:`)",
            ],
            code: code,
            cases: cases
        ) {
            FormSection {
                if state == .loading {
                    ItemRowSkeleton(style: style, showsLeading: leading != 0, showsDetail: showsDetail,
                                    metaLines: showsNote ? 2 : 1, verticalPadding: verticalPadding)
                    ItemRowSkeleton(style: style, showsLeading: leading != 0, verticalPadding: verticalPadding)
                } else {
                    ItemRow(
                        title,
                        badge: showsBadge ? "Auto" : nil,
                        detail: showsDetail ? "Pike on the north shore, a light wind from the hills." : nil,
                        meta: metaLines,
                        leading: leadingValue,
                        style: style,
                        titleLineLimit: 1,
                        verticalPadding: verticalPadding
                    ) {
                        switch accessory {
                        case 1: DisclosureChevron()
                        case 2:
                            Image(systemName: "wrench.and.screwdriver")
                                .foregroundStyle(AppColors.Status.warning)
                        default: EmptyView()
                        }
                    }
                    // A second row, for the divider between them.
                    ItemRow("Evening at Bartogay", meta: [MetaLine([.text("13 Oct"), .text("6.8 km")])],
                            leading: leadingValue, style: style, titleLineLimit: 1,
                            verticalPadding: verticalPadding)
                }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Style", selection: $style, options: [("Standard", .standard), ("Large", .large)])
            ChoiceControl("Leading", selection: $leading, options: [("None", 0), ("Symbol", 1), ("Glyph", 2)])
            ToggleControl("Badge", isOn: $showsBadge)
            ToggleControl("Description", isOn: $showsDetail)
            ToggleControl("Second line", isOn: $showsNote)
            ChoiceControl("Accessory", selection: $accessory, options: [("None", 0), ("Chevron", 1), ("Status", 2)])
            ChoiceControl("Vertical padding", selection: $verticalPadding,
                          options: [("Section (12)", AppSpacing.md), ("None (0)", 0)])
        }
    }

    private var leadingValue: ItemRowLeading? {
        switch leading {
        case 1: .symbol("figure.fishing")
        case 2: .glyph("book")
        default: nil
        }
    }

    private var metaLines: [MetaLine] {
        var lines = [MetaLine([.text("12 Oct"), .text("14.2 km"), .text("3 h 10 min")])]
        if showsNote {
            lines.append(MetaLine([.label("with @aida", systemImage: "person.2")], tint: AppColors.Text.tertiary))
        }
        return lines
    }

    /// The first row as the controls set it, the defaults left out.
    private var code: String {
        var meta = ["MetaLine([.text(\"12 Oct\"), .text(\"14.2 km\"), .text(\"3 h 10 min\")])"]
        if showsNote {
            meta.append("MetaLine([.label(\"with @aida\", systemImage: \"person.2\")], tint: AppColors.Text.tertiary)")
        }
        let badge: SwiftCode.Argument? = showsBadge ? .text("badge", "Auto") : nil
        let detail: SwiftCode.Argument? = showsDetail
            ? .text("detail", "Pike on the north shore, a light wind from the hills.") : nil
        let leadingArgument: SwiftCode.Argument?
        switch leading {
        case 1: leadingArgument = .labeled("leading", ".symbol(\"figure.fishing\")")
        case 2: leadingArgument = .labeled("leading", ".glyph(\"book\")")
        default: leadingArgument = nil
        }
        let accessoryCode: String?
        switch accessory {
        case 1: accessoryCode = "DisclosureChevron()"
        case 2:
            accessoryCode = SwiftCode.modifier("Image(systemName: \"wrench.and.screwdriver\")", "foregroundStyle",
                                               [.positional("AppColors.Status.warning")])
        default: accessoryCode = nil
        }
        let padding = verticalPadding == 0 ? "0" : "AppSpacing.md"
        return SwiftCode.call("ItemRow", [
            .positional(SwiftCode.string(title)),
            badge,
            detail,
            .labeled("meta", SwiftCode.array(meta)),
            leadingArgument,
            .option("style", ".\(style)", default: ".standard"),
            .labeled("titleLineLimit", "1"),
            .option("verticalPadding", padding, default: "AppSpacing.md"),
        ], trailing: accessoryCode)
    }

    /// Rows as the apps draw them.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Trip") {
                title = "Morning on Kapchagay"; style = .standard; leading = 1; showsBadge = false
                showsDetail = false; showsNote = true; accessory = 1; verticalPadding = AppSpacing.md; state = .content
            },
            SpecimenCase("Long title") {
                title = "Three days along Charyn Canyon and the Black Gorge with the whole family"; style = .standard
                leading = 1; showsBadge = false; showsDetail = false; showsNote = false; accessory = 1
                verticalPadding = AppSpacing.md; state = .content
            },
            SpecimenCase("Article") {
                title = "How to read the ice"; style = .standard; leading = 2; showsBadge = false
                showsDetail = true; showsNote = false; accessory = 0; verticalPadding = AppSpacing.md; state = .content
            },
            SpecimenCase("No symbol") {
                title = "Evening walk"; style = .large; leading = 0; showsBadge = true
                showsDetail = false; showsNote = false; accessory = 1; verticalPadding = AppSpacing.md; state = .content
            },
            SpecimenCase("Needs repair") {
                title = "Kayak to Kolsay"; style = .standard; leading = 1; showsBadge = false
                showsDetail = false; showsNote = true; accessory = 2; verticalPadding = AppSpacing.md; state = .content
            },
        ]
    }
}

private struct MetaLinePage: View {
    @State private var separator = 0
    @State private var tinted = true
    @State private var faint = false
    @State private var oneLine = false

    var body: some View {
        ComponentPage(
            name: "MetaLine",
            summary: "Short facts on one line: text, text with a symbol, a symbol alone, joined by \"·\" or set side by side. It takes the font around it; ItemRow sets it.",
            since: "3.6.0",
            apps: [.tenra, .dalada, .platina],
            canvas: .fill,
            notes: [
                "dot: facts of one kind (a date, a distance). space: labels with symbols (\"Friends\", \"Pending\").",
                "A long fact wraps; .lineLimit(1) on the line keeps each to one line.",
                "At accessibility text sizes the facts go one under another, without dots; a symbol alone stays after its fact.",
            ],
            code: code,
            cases: cases
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                MetaLine(
                    [.text("Lake"), .text("2.4 km"), .label("4.6", systemImage: "star.fill"),
                     .symbol("bookmark.fill", accessibilityLabel: "Saved")],
                    separator: separator == 0 ? .dot : .space,
                    tint: lineTint
                )
                MetaLine(
                    [.label("Friends", systemImage: "person.2"),
                     .label("Pending", systemImage: "hourglass", tint: tinted ? AppColors.Status.warning : nil)],
                    separator: separator == 0 ? .dot : .space,
                    tint: lineTint
                )
                MetaLine([.text("Kapchagay reservoir, north shore"), .text("12 Oct 2026")], tint: lineTint)
            }
            .font(AppTypography.caption)
            .lineLimit(oneLine ? 1 : nil)
        } controls: {
            ChoiceControl("Separator", selection: $separator, options: [("Dot", 0), ("Space", 1)])
            ToggleControl("Tinted item", isOn: $tinted)
            ToggleControl("Fainter line (tint)", isOn: $faint)
            ToggleControl("One line", isOn: $oneLine)
        }
    }

    private var lineTint: Color {
        faint ? AppColors.Text.tertiary : AppColors.Text.secondary
    }

    /// The second line (the one every control changes), in the font the preview gives it.
    private var code: String {
        let pending = tinted
            ? ".label(\"Pending\", systemImage: \"hourglass\", tint: AppColors.Status.warning)"
            : ".label(\"Pending\", systemImage: \"hourglass\")"
        let items = SwiftCode.array([".label(\"Friends\", systemImage: \"person.2\")", pending])
        let tint = faint ? "AppColors.Text.tertiary" : "AppColors.Text.secondary"
        var line = SwiftCode.call("MetaLine", [
            .positional(items),
            .option("separator", separator == 0 ? ".dot" : ".space", default: ".dot"),
            .option("tint", tint, default: "AppColors.Text.secondary"),
        ])
        line = SwiftCode.modifier(line, "font", [.positional("AppTypography.caption")])
        if oneLine {
            line = SwiftCode.modifier(line, "lineLimit", [.positional("1")])
        }
        return line
    }

    /// Lines as the apps write them.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Pending request") {
                separator = 1; tinted = true; faint = false; oneLine = false
            },
            SpecimenCase("Accepted friend") {
                separator = 1; tinted = false; faint = false; oneLine = false
            },
            SpecimenCase("Note under facts") {
                separator = 0; tinted = false; faint = true; oneLine = false
            },
            SpecimenCase("Narrow cell") {
                separator = 0; tinted = true; faint = false; oneLine = true
            },
        ]
    }
}

private struct PersonRowPage: View {
    /// The person's name, which the cases change.
    @State private var name = "Aida Nurlanovna"
    @State private var showsSubtitle = true
    @State private var showsDetail = false
    @State private var style: PersonRowStyle = .list
    @State private var trailing = 1
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "PersonRow",
            summary: "A person in a list: avatar, name, a line under it, a trailing slot. The app passes its photo avatar. The card style is the person at the top of their profile.",
            since: "1.12.0",
            apps: [.dalada, .platina],
            canvas: .fill,
            notes: ["style: .card (2.8.0): a 64 pt avatar, the name in h4, the @username and a third line (detail), in a card that pads itself."],
            styles: ["list", "card"],
            anatomy: [
                "Avatar: the app's picture or the name's initials, 40 pt in a list, 64 pt in a card (`avatar:`)",
                "Name: one line in a list, wrapping with `style: .card` (`name:`)",
                "Subtitle, optional: in grey under the name, the @username or a status (`subtitle:`)",
                "Detail, optional: a third line in the fainter grey, such as the city (`detail:`)",
                "Trailing, optional: a chevron, friend request buttons or a relationship mark (`trailing:`)",
            ],
            code: code,
            cases: cases
        ) {
            if style == .card {
                specimen
            } else {
                InCard { specimen }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Style", selection: $style, options: [("List", .list), ("Card", .card)])
            ToggleControl("Subtitle", isOn: $showsSubtitle)
            ToggleControl("Detail", isOn: $showsDetail)
            ChoiceControl("Trailing", selection: $trailing, options: [("None", 0), ("Chevron", 1), ("Button", 2)])
        }
    }

    @ViewBuilder
    private var specimen: some View {
        if state == .loading {
            PersonRowSkeleton(showsSubtitle: showsSubtitle, style: style)
        } else {
            PersonRow(name: name, subtitle: showsSubtitle ? "@aida" : nil,
                      detail: showsDetail ? "Almaty" : nil, style: style) {
                switch trailing {
                case 1: DisclosureChevron()
                case 2: DSButton("Accept", size: .small) {}
                default: EmptyView()
                }
            }
        }
    }

    /// The row as the controls set it, the defaults left out.
    private var code: String {
        let subtitle: SwiftCode.Argument? = showsSubtitle ? .text("subtitle", "@aida") : nil
        let detail: SwiftCode.Argument? = showsDetail ? .text("detail", "Almaty") : nil
        let trailingCode: String?
        switch trailing {
        case 1: trailingCode = "DisclosureChevron()"
        case 2: trailingCode = "DSButton(\"Accept\", size: .small) { accept() }"
        default: trailingCode = nil
        }
        return SwiftCode.call("PersonRow", [
            .text("name", name),
            subtitle,
            detail,
            .option("style", ".\(style)", default: ".list"),
        ], trailing: trailingCode)
    }

    /// People as the apps show them.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Friend") {
                name = "Aida Nurlanovna"; showsSubtitle = true; showsDetail = false; style = .list; trailing = 1
                state = .content
            },
            SpecimenCase("Friend request") {
                name = "Aida Nurlanovna"; showsSubtitle = true; showsDetail = false; style = .list; trailing = 2
                state = .content
            },
            SpecimenCase("Long name") {
                name = "Aida Nurlanovna Kassymova-Zhanibekova"; showsSubtitle = true; showsDetail = true
                style = .list; trailing = 1; state = .content
            },
            SpecimenCase("No username") {
                name = "Aida"; showsSubtitle = false; showsDetail = false; style = .list; trailing = 0
                state = .content
            },
            SpecimenCase("Profile") {
                name = "Aida Nurlanovna"; showsSubtitle = true; showsDetail = true; style = .card; trailing = 0
                state = .content
            },
        ]
    }
}

private struct CommentRowPage: View {
    @State private var showsQuote = true
    @State private var showsActions = true
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "CommentRow",
            summary: "A comment or a reply: small avatar, author, time, a menu, the quoted message, the text, actions.",
            since: "1.12.0",
            apps: [.dalada],
            canvas: .fill,
            anatomy: [
                "Avatar: the author's picture or initials, 32 pt, at the top (`avatar:`)",
                "Header: the author on one line, then how long ago and the app's menu (`author:`, `date:`, `menu:`)",
                "Quote, optional: the message this one answers, behind a grey bar, up to three lines (`quote:`)",
                "Text: selectable; an `AttributedString` keeps links and mentions (`text:`)",
                "Actions, optional: reactions, Reply, edited, in a caption row under the text (`actions:`)",
            ],
            code: code,
            cases: cases
        ) {
            InCard {
                if state == .loading {
                    CommentRowSkeleton()
                } else if showsActions {
                    CommentRow(
                        author: "Timur",
                        date: Date().addingTimeInterval(-120),
                        text: AttributedString("Thin near the north shore, fine in the bay."),
                        quote: showsQuote ? MessageQuote(title: "Aida", text: "Was anyone on the lake this weekend?") : nil
                    ) {
                        Image(systemName: "ellipsis").foregroundStyle(AppColors.Text.tertiary)
                    } actions: {
                        ReactionButton(systemImage: "hand.thumbsup", selectedSystemImage: "hand.thumbsup.fill",
                                       count: 12, isSelected: true, accessibilityLabel: "12") {}
                        Button("Reply") {}.buttonStyle(.borderless)
                    }
                } else {
                    CommentRow(
                        author: "Timur",
                        date: Date().addingTimeInterval(-120),
                        text: AttributedString("Thin near the north shore, fine in the bay."),
                        quote: showsQuote ? MessageQuote(title: "Aida", text: "Was anyone on the lake this weekend?") : nil
                    )
                }
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Quote", isOn: $showsQuote)
            ToggleControl("Actions and menu", isOn: $showsActions)
        }
    }

    /// The comment as the controls set it, the defaults left out; the skeleton while loading.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("CommentRowSkeleton")
        }
        let quote: SwiftCode.Argument? = showsQuote
            ? .labeled("quote", "MessageQuote(title: \"Aida\", text: \"Was anyone on the lake this weekend?\")")
            : nil
        let row = SwiftCode.call("CommentRow", [
            .text("author", "Timur"),
            .labeled("date", "comment.createdAt"),
            .labeled("text", "AttributedString(" + SwiftCode.string("Thin near the north shore, fine in the bay.") + ")"),
            quote,
        ], trailing: showsActions ? "Image(systemName: \"ellipsis\").foregroundStyle(AppColors.Text.tertiary)" : nil)
        guard showsActions else { return row }
        let reaction = SwiftCode.call("ReactionButton", [
            .text("systemImage", "hand.thumbsup"),
            .text("selectedSystemImage", "hand.thumbsup.fill"),
            .labeled("count", "12"),
            .labeled("isSelected", "true"),
            .text("accessibilityLabel", "12"),
        ], trailing: "react()")
        let reply = SwiftCode.modifier("Button(\"Reply\") { reply() }", "buttonStyle", [.positional(".borderless")])
        return row + " actions:" + SwiftCode.closure(reaction + "\n" + reply)
    }

    /// Comments of a thread.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Reply") { showsQuote = true; showsActions = true; state = .content },
            SpecimenCase("Comment") { showsQuote = false; showsActions = true; state = .content },
            SpecimenCase("Read only") { showsQuote = false; showsActions = false; state = .content },
        ]
    }
}

private struct ChecklistRowPage: View {
    /// The first item, which the cases change.
    @State private var title = "Tent"
    @State private var isChecked = false
    @State private var showsMark = true
    @State private var verticalPadding = AppSpacing.sm
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ChecklistRow",
            summary: "An item to tick off; struck through once done, an optional mark on the right.",
            since: "1.12.0",
            apps: [.dalada, .platina],
            canvas: .fill,
            notes: [
                "A row of a glass section (8.1.0): it pads itself 12 pt above and below (verticalPadding), and the divider under it starts at its title, after the circle. verticalPadding: 0 in a stack that spaces its rows or a List.",
            ],
            anatomy: [
                "Circle: empty, or a check in `tint:` once checked; a tap anywhere on the row toggles it (`isChecked:`)",
                "Title: struck through and grey once checked (the first argument)",
                "Mark, optional: a grey symbol on the trailing edge, where the item came from (`accessorySystemImage:`)",
            ],
            code: code,
            cases: cases
        ) {
            FormSection {
                if state == .loading {
                    ChecklistRowSkeleton(verticalPadding: verticalPadding)
                    ChecklistRowSkeleton(verticalPadding: verticalPadding)
                } else {
                    ChecklistRow(title, isChecked: isChecked,
                                 accessorySystemImage: showsMark ? "backpack" : nil,
                                 accessoryLabel: showsMark ? "From gear" : nil,
                                 verticalPadding: verticalPadding) { isChecked.toggle() }
                    // A second row, for the divider between them.
                    ChecklistRow("Headlamp", isChecked: false, verticalPadding: verticalPadding) {}
                }
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Checked", isOn: $isChecked)
            ToggleControl("Mark", isOn: $showsMark)
            ChoiceControl("Vertical padding", selection: $verticalPadding,
                          options: [("Section (8)", AppSpacing.sm), ("None (0)", 0)])
        }
    }

    /// The first row as the controls set it, the defaults left out.
    private var code: String {
        let image: SwiftCode.Argument? = showsMark ? .text("accessorySystemImage", "backpack") : nil
        let label: SwiftCode.Argument? = showsMark ? .text("accessoryLabel", "From gear") : nil
        let padding: String
        if verticalPadding == 0 {
            padding = "0"
        } else if verticalPadding == AppSpacing.sm {
            padding = "AppSpacing.sm"
        } else {
            padding = "AppSpacing.md"
        }
        return SwiftCode.call("ChecklistRow", [
            .positional(SwiftCode.string(title)),
            .labeled("isChecked", isChecked ? "true" : "false"),
            image,
            label,
            .option("verticalPadding", padding, default: "AppSpacing.md"),
        ], trailing: "toggle()")
    }

    /// Items of a packing list.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("To pack") {
                title = "Tent"; isChecked = false; showsMark = true; verticalPadding = AppSpacing.sm; state = .content
            },
            SpecimenCase("Packed") {
                title = "Tent"; isChecked = true; showsMark = true; verticalPadding = AppSpacing.sm; state = .content
            },
            SpecimenCase("Long item") {
                title = "Spare batteries for the headlamp and the GPS navigator"; isChecked = true; showsMark = false
                verticalPadding = AppSpacing.sm; state = .content
            },
            SpecimenCase("Added by hand") {
                title = "Thermos"; isChecked = false; showsMark = false; verticalPadding = AppSpacing.sm
                state = .content
            },
        ]
    }
}

private struct ChecklistSummaryRowPage: View {
    @State private var checked = 12
    @State private var total = 20
    @State private var showsDate = true
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ChecklistSummaryRow",
            summary: "A checklist in a list: its title (a seal once complete), the day, the bar and “12 of 20”.",
            since: "1.12.0",
            apps: [.dalada, .platina],
            canvas: .fill,
            anatomy: [
                "Title: the checklist's name (`title:`)",
                "Seal: green, on the trailing edge, once every item is checked; drawn by the row, not passed",
                "Subtitle, optional: a caption with a calendar symbol, the day it is for (`subtitle:`)",
                "Bar: checked of total, in the accent, green once complete (`checked:`, `total:`)",
                "Progress: “12 of 20” under the bar; with no items, “No items yet” instead (`progressText:`, `emptyText:`)",
            ],
            code: code,
            cases: cases
        ) {
            InCard {
                if state == .loading {
                    ChecklistSummaryRowSkeleton()
                } else {
                    ChecklistSummaryRow(title: "Weekend at the lake", subtitle: showsDate ? "Sat, 12 Oct" : nil,
                                        checked: min(checked, total), total: total)
                }
            }
        } controls: {
            StateControl(state: $state)
            StepperControl("Checked", value: $checked, in: 0...30)
            StepperControl("Total", value: $total, in: 0...30)
            ToggleControl("Date", isOn: $showsDate)
        }
    }

    /// The row as the controls set it, the defaults left out; the skeleton while loading.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("ChecklistSummaryRowSkeleton")
        }
        let subtitle: SwiftCode.Argument? = showsDate ? .text("subtitle", "Sat, 12 Oct") : nil
        return SwiftCode.call("ChecklistSummaryRow", [
            .text("title", "Weekend at the lake"),
            subtitle,
            .labeled("checked", "\(min(checked, total))"),
            .labeled("total", "\(total)"),
        ])
    }

    /// Packing lists at different points.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Half packed") { checked = 12; total = 20; showsDate = true; state = .content },
            SpecimenCase("All packed") { checked = 20; total = 20; showsDate = true; state = .content },
            SpecimenCase("Not started") { checked = 0; total = 15; showsDate = true; state = .content },
            SpecimenCase("Empty list") { checked = 0; total = 0; showsDate = false; state = .content },
        ]
    }
}

private struct ThumbnailRowPage: View {
    @State private var isVerified = true
    @State private var isSaved = true
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ThumbnailRow",
            summary: "Something with a picture in a list: a 64 pt picture, the title with a seal and a bookmark, details.",
            since: "1.12.0",
            apps: [.dalada, .platina],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            InCard {
                if state == .loading {
                    ThumbnailRowSkeleton()
                } else {
                    ThumbnailRow(title: "Big Almaty Lake", isVerified: isVerified, isSaved: isSaved) {
                        ThumbnailPlaceholder(systemImage: "drop.fill")
                    } details: {
                        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                            Text("Lake · 28 km · ★ 4.6")
                            Text("Last report 2 days ago")
                        }
                    }
                }
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Verified", isOn: $isVerified)
            ToggleControl("Saved", isOn: $isSaved)
        }
    }

    /// The row as the controls set it, the defaults left out; the skeleton while loading.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("ThumbnailRowSkeleton")
        }
        let details = SwiftCode.call("VStack", [
            .labeled("alignment", ".leading"),
            .labeled("spacing", "AppSpacing.xxs"),
        ], trailing: "Text(\"Lake · 28 km · ★ 4.6\")\nText(\"Last report 2 days ago\")")
        let row = SwiftCode.call("ThumbnailRow", [
            .text("title", "Big Almaty Lake"),
            .flag("isVerified", isVerified),
            .flag("isSaved", isSaved),
        ], trailing: "ThumbnailPlaceholder(systemImage: \"drop.fill\")")
        return row + " details:" + SwiftCode.closure(details)
    }

    /// Places as a list shows them.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Verified place") { isVerified = true; isSaved = true; state = .content },
            SpecimenCase("New spot") { isVerified = false; isSaved = false; state = .content },
            SpecimenCase("Saved") { isVerified = false; isSaved = true; state = .content },
        ]
    }
}

private struct DownloadRowPage: View {
    @State private var status = 1
    @State private var progress = 0.4
    @State private var state: SpecimenState = .content

    private var rowStatus: DownloadRow.Status {
        switch status {
        case 0: .available
        case 1: .downloading(progress)
        case 2: .paused
        case 3: .downloaded
        default: .failed
        }
    }

    private var caption: String {
        switch status {
        case 0: "About 80 MB"
        case 1: "\(Int(progress * 100))% · \(Int(progress * 80)) MB"
        case 2: "Paused at \(Int(progress * 100))%"
        case 3: "Downloaded · 80 MB"
        default: "No connection. Try again."
        }
    }

    var body: some View {
        ComponentPage(
            name: "DownloadRow",
            summary: "Something to download for offline use: its name, its size or progress, and the action that fits (download, pause, resume); a check mark once it is here.",
            since: "2.8.0",
            apps: [.dalada],
            canvas: .fill,
            notes: [
                "The app formats the caption (sizes, percent) and puts Delete in a long press (.contextMenu): no swipe actions since 8.0.0.",
                "Its own padding is a List row's (AppSpacing.xxs): in a FormSection card give it .padding(.vertical, AppSpacing.md), as Dalada's offline maps do.",
            ],
            code: code,
            cases: cases
        ) {
            InCard {
                if state == .loading {
                    DownloadRowSkeleton()
                } else {
                    DownloadRow("Almaty region", status: rowStatus, caption: caption,
                                onDownload: { status = 1 }, onPause: { status = 2 })
                }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Status", selection: $status, options: [
                ("Available", 0), ("Downloading", 1), ("Paused", 2), ("Downloaded", 3), ("Failed", 4),
            ])
            SliderControl("Progress", value: $progress, in: 0...1, step: 0.05)
        }
    }

    /// The row as the controls set it, the defaults left out; the skeleton while loading.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("DownloadRowSkeleton")
        }
        let statusCode: String
        switch status {
        case 0: statusCode = ".available"
        case 1: statusCode = ".downloading(" + SwiftCode.number(progress) + ")"
        case 2: statusCode = ".paused"
        case 3: statusCode = ".downloaded"
        default: statusCode = ".failed"
        }
        return SwiftCode.call("DownloadRow", [
            .text("Almaty region"),
            .labeled("status", statusCode),
            .text("caption", caption),
            .labeled("onDownload", "{ download() }"),
            .labeled("onPause", "{ pause() }"),
        ])
    }

    /// An offline map at each step.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Available") { status = 0; state = .content },
            SpecimenCase("Halfway") { status = 1; progress = 0.5; state = .content },
            SpecimenCase("Downloaded") { status = 3; state = .content },
            SpecimenCase("Failed") { status = 4; state = .content },
        ]
    }
}

private struct TransactionRowPage: View {
    @State private var kind = 0
    @State private var showsEquivalent = false
    @State private var isPending = false
    @State private var showsBadge = false
    @State private var state: SpecimenState = .content

    private let kaspi = TransactionRow.Account(name: "Kaspi Gold", icon: .sfSymbol("creditcard.fill"))
    private let deposit = TransactionRow.Account(name: "Halyk Deposit", icon: .sfSymbol("lock.fill"))

    var body: some View {
        ComponentPage(
            name: "TransactionRow",
            summary: "A money movement: its icon, the category and its details, the account and a note, the amount and its equivalent; a transfer from one account to another with both legs.",
            since: "2.9.0",
            apps: [.tenra],
            canvas: .fill,
            notes: [
                "The app passes what to show (the category's colours, the account's logo, the amount lines); its model and maths stay in the app.",
                "A deleted account keeps its name in italic, without a logo (TransactionRow.Account.deleted).",
            ],
            anatomy: [
                "Icon: a 44 pt circle, a category's symbol in its colour or a merchant's logo (`icon:`, `iconTint:`)",
                "Badge, optional: a small symbol on the icon's corner, for a repeating payment to come (`badgeSystemImage:`)",
                "Subject: `.entry`, the title, details and account, or `.transfer`, the two accounts (the first argument)",
                "Note, optional: a caption line under everything (`note:`)",
                "Amounts: on the trailing edge, the amount over its equivalent, or a transfer's two legs (`amounts:`)",
            ],
            code: code,
            cases: cases
        ) {
            InCard {
                if state == .loading {
                    TransactionRowSkeleton()
                } else {
                    row
                }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Kind", selection: $kind, options: [("Expense", 0), ("Income", 1), ("Transfer", 2), ("Deleted account", 3)])
            ToggleControl("Equivalent", isOn: $showsEquivalent)
            ToggleControl("Future", isOn: $isPending)
            ToggleControl("Recurring badge", isOn: $showsBadge)
        }
    }

    @ViewBuilder
    private var row: some View {
        switch kind {
        case 1:
            TransactionRow(
                .entry(title: "Salary", account: kaspi),
                icon: .sfSymbol("banknote.fill"), iconTint: .monochrome(GallerySamples.incomeColor),
                iconBackground: AppColors.pale(GallerySamples.incomeColor),
                badgeSystemImage: showsBadge ? "arrow.clockwise" : nil,
                amounts: [.init(450_000, currency: "KZT", prefix: "+", color: GallerySamples.incomeColor)],
                isPending: isPending,
                accessibilityLabel: "Salary, 450 000 tenge, Kaspi Gold"
            )
        case 2:
            TransactionRow(
                .transfer(from: kaspi, to: deposit),
                icon: .sfSymbol("arrow.left.arrow.right"), iconTint: .monochrome(GallerySamples.transferColor),
                iconBackground: AppColors.pale(GallerySamples.transferColor),
                amounts: [
                    .init(100_000, currency: "KZT", prefix: "-", color: AppColors.Text.primary),
                    .init(100_000, currency: "KZT", prefix: "+", color: GallerySamples.incomeColor),
                ],
                isPending: isPending,
                accessibilityLabel: "Transfer, 100 000 tenge, from Kaspi Gold to Halyk Deposit"
            )
        default:
            TransactionRow(
                .entry(title: "Groceries", details: "Vegetables, Bread",
                       account: kind == 3 ? .deleted("Old card") : kaspi),
                note: "Magnum",
                icon: .sfSymbol("cart.fill"), iconTint: .monochrome(.orange), iconBackground: AppColors.pale(.orange),
                badgeSystemImage: showsBadge ? "arrow.clockwise" : nil,
                amounts: expenseAmounts,
                isPending: isPending,
                accessibilityLabel: "Groceries, 18 500 tenge, Kaspi Gold"
            )
        }
    }

    /// The amount, and its equivalent in the account's currency under it.
    private var expenseAmounts: [TransactionRow.Amount] {
        var lines = [TransactionRow.Amount(18_500, currency: "KZT", prefix: "-", color: AppColors.Text.primary)]
        if showsEquivalent {
            lines.append(TransactionRow.Amount(36.5, currency: "USD", color: AppColors.Text.primary))
        }
        return lines
    }

    /// The row as the controls set it, the defaults left out; the skeleton while loading. The
    /// income and transfer colours are the app's own.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("TransactionRowSkeleton")
        }
        let kaspiCode = "TransactionRow.Account(name: \"Kaspi Gold\", icon: .sfSymbol(\"creditcard.fill\"))"
        let badge: SwiftCode.Argument? = showsBadge ? .text("badgeSystemImage", "arrow.clockwise") : nil
        let pending = SwiftCode.Argument.flag("isPending", isPending)
        switch kind {
        case 1:
            let amounts = SwiftCode.array([".init(450_000, currency: \"KZT\", prefix: \"+\", color: incomeColor)"])
            return SwiftCode.call("TransactionRow", [
                .positional(SwiftCode.call(".entry", [.text("title", "Salary"), .labeled("account", kaspiCode)])),
                .labeled("icon", ".sfSymbol(\"banknote.fill\")"),
                .labeled("iconTint", ".monochrome(incomeColor)"),
                .labeled("iconBackground", "AppColors.pale(incomeColor)"),
                badge,
                .labeled("amounts", amounts),
                pending,
                .text("accessibilityLabel", "Salary, 450 000 tenge, Kaspi Gold"),
            ])
        case 2:
            let depositCode = "TransactionRow.Account(name: \"Halyk Deposit\", icon: .sfSymbol(\"lock.fill\"))"
            let amounts = SwiftCode.array([
                ".init(100_000, currency: \"KZT\", prefix: \"-\")",
                ".init(100_000, currency: \"KZT\", prefix: \"+\", color: incomeColor)",
            ])
            return SwiftCode.call("TransactionRow", [
                .positional(SwiftCode.call(".transfer", [.labeled("from", kaspiCode), .labeled("to", depositCode)])),
                .labeled("icon", ".sfSymbol(\"arrow.left.arrow.right\")"),
                .labeled("iconTint", ".monochrome(transferColor)"),
                .labeled("iconBackground", "AppColors.pale(transferColor)"),
                .labeled("amounts", amounts),
                pending,
                .text("accessibilityLabel", "Transfer, 100 000 tenge, from Kaspi Gold to Halyk Deposit"),
            ])
        default:
            let account = kind == 3 ? ".deleted(\"Old card\")" : kaspiCode
            var amountLines = [".init(18_500, currency: \"KZT\", prefix: \"-\")"]
            if showsEquivalent {
                amountLines.append(".init(36.5, currency: \"USD\")")
            }
            return SwiftCode.call("TransactionRow", [
                .positional(SwiftCode.call(".entry", [
                    .text("title", "Groceries"),
                    .text("details", "Vegetables, Bread"),
                    .labeled("account", account),
                ])),
                .text("note", "Magnum"),
                .labeled("icon", ".sfSymbol(\"cart.fill\")"),
                .labeled("iconTint", ".monochrome(.orange)"),
                .labeled("iconBackground", "AppColors.pale(.orange)"),
                badge,
                .labeled("amounts", SwiftCode.array(amountLines)),
                pending,
                .text("accessibilityLabel", "Groceries, 18 500 tenge, Kaspi Gold"),
            ])
        }
    }

    /// Movements of money as History lists them.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Groceries") {
                kind = 0; showsEquivalent = false; isPending = false; showsBadge = false; state = .content
            },
            SpecimenCase("Paid in dollars") {
                kind = 0; showsEquivalent = true; isPending = false; showsBadge = false; state = .content
            },
            SpecimenCase("Monthly salary") {
                kind = 1; showsEquivalent = false; isPending = false; showsBadge = true; state = .content
            },
            SpecimenCase("Planned transfer") {
                kind = 2; showsEquivalent = false; isPending = true; showsBadge = false; state = .content
            },
        ]
    }
}

#Preview { NavigationStack { DataRowsScreen() } }
