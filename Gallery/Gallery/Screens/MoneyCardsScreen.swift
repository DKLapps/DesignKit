//
//  MoneyCardsScreen.swift
//  DesignKit Gallery
//
//  Cards about money: balances, home sections, totals, comparisons, recurring payments,
//  calculations.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct MoneyCardsScreen: View {
    static let title = "Cards: Money"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        CardStackPage()
        WalletCardPage()
        PaymentCardPage()
        BalanceCardPage()
        SelectableBalanceCardPage()
        HoldingCardPage()
        FinanceCardPage()
        CashFlowCardPage()
        TotalsCardPage()
        ComparisonCardPage()
        RecurringPaymentCardPage()
        UpcomingPaymentsPage()
        ReceiptCardPage()
        CalculationCardPage()
        WeightBreakdownCardPage()
    }
}

struct GalleryAccount: Identifiable, Hashable {
    let id: String
    let bank: String
    let balance: Double
    let digits: String
    let color: Color

    static let samples = [
        GalleryAccount(id: "kaspi", bank: "Kaspi Gold", balance: 412_300, digits: "4417", color: .red),
        GalleryAccount(id: "halyk", bank: "Halyk", balance: 1_250_000, digits: "0932", color: .green),
        GalleryAccount(id: "freedom", bank: "Freedom", balance: 86_500, digits: "7781", color: .indigo),
        GalleryAccount(id: "cash", bank: "Cash", balance: 24_000, digits: "0000", color: .gray),
    ]
}

private struct CardStackPage: View {
    @State private var selection: String?
    @State private var count = 4
    @State private var peek = Double(CardStackMetrics.peek)
    @State private var opens = false
    @State private var opened: GalleryAccount?
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "CardStack",
            summary: "Accounts as physical cards in a stack: each shows its top edge, a pull down fans them apart, a tap lifts one to the top and the rest fold into a deck at its foot, or opens its own screen.",
            since: "9.6.0",
            apps: [.tenra],
            canvas: .standard,
            notes: [
                "The cards are the app's views, all of one height (cardHeight:).",
                "A tap on the lifted card or on the deck puts it back. The lift plays a selection tick.",
                "onOpen: a tap opens the card's own screen instead of lifting it (9.25.0).",
                "Under Reduce Motion the stack does not fan and the cards move without a bounce.",
            ],
            dos: [
                "Show what the person keeps as cards: accounts, bank cards, passes.",
                "Show the lifted card's details under the stack (its transactions, its actions).",
            ],
            donts: [
                "Don't stack more than about eight: a long list of accounts is a CardList.",
                "Don't mix card heights: the peeks stop lining up.",
            ],
            anatomy: [
                "Stack: each card peek below the one before, the last one whole.",
                "Lifted card: at the top, whole.",
                "Deck: the other cards under it, a little lower and smaller each.",
            ],
            code: code
        ) {
            if state == .loading {
                CardStackSkeleton(count: count, peek: peek)
            } else {
                stack
            }
        } controls: {
            StateControl(state: $state)
            StepperControl("Cards", value: $count, in: 1...4)
            SliderControl("Peek", value: $peek, in: 32...80, step: 4)
            ToggleControl("Opens a screen", isOn: $opens)
        }
        .sheet(item: $opened) { account in
            card(account, isWhole: true)
                .frame(height: CardStackMetrics.cardHeight)
                .padding(AppSpacing.lg)
                .presentationDetents([.medium])
        }
    }

    private var accounts: [GalleryAccount] { Array(GalleryAccount.samples.prefix(count)) }

    @ViewBuilder private var stack: some View {
        if opens {
            CardStack(accounts, peek: peek, onOpen: { opened = $0 }) { account in
                card(account, isWhole: account == accounts.last)
            }
        } else {
            CardStack(accounts, selection: $selection, peek: peek) { account in
                card(account, isWhole: account.id == (selection ?? accounts.last?.id))
            }
        }
    }

    private func card(_ account: GalleryAccount, isWhole: Bool) -> some View {
        WalletCard(title: account.bank, iconSource: .sfSymbol("creditcard.fill"), amount: account.balance,
                   currency: "KZT", caption: "•••• \(account.digits)", tint: account.color,
                   layout: isWhole ? .whole : .covered)
    }

    private var code: String {
        if state == .loading {
            return SwiftCode.call("CardStackSkeleton", [
                .number("count", Double(count), default: 3),
                .number("peek", peek, default: Double(CardStackMetrics.peek)),
            ])
        }
        return SwiftCode.call("CardStack", [
            .positional("accounts"),
            opens ? nil : SwiftCode.Argument.labeled("selection", "$picked"),
            .number("peek", peek, default: Double(CardStackMetrics.peek)),
            opens ? SwiftCode.Argument.labeled("onOpen", "{ path.append($0) }") : nil,
        ], trailing: "account in\nBankCard(account)")
    }
}

private struct WalletCardPage: View {
    private enum Look: String, CaseIterable {
        case logo = "Logo", white = "White logo", symbol = "Symbol", yellow = "Yellow"
    }

    @State private var look: Look = .logo
    @State private var layout: WalletCardLayout = .whole
    @State private var title = "Everyday"
    @State private var amount = 412_300.0
    @State private var state: SpecimenState = .content

    private var iconSource: IconSource {
        switch look {
        case .logo: .brandService("Cloudy")
        case .white: .brandService("Leafnote")
        case .symbol, .yellow: .sfSymbol("banknote.fill")
        }
    }

    var body: some View {
        ComponentPage(
            name: "WalletCard",
            summary: "An account as a card in the colour of its bank's logo: the logo and the name along the top, the balance large at the bottom, the logo once more, big and faint, at the side.",
            since: "9.25.0",
            apps: [.tenra],
            notes: [
                "tint: nil takes the logo's colour (DominantColorExtractor); without a logo, the accent.",
                "A light colour keeps its look under black text; any other is deepened until white text on it is 4.5:1.",
                "layout: .covered is the card under another one in a CardStack: only its top edge shows, so the balance moves up beside the name.",
            ],
            dos: [
                "Use it as the card of a CardStack and as the hero of the account's own screen.",
                "Give an account with no logo a symbol.",
            ],
            donts: [
                "Don't put buttons on it: a tap opens the account, its actions are there.",
                "Don't use it for a bank card with its digits and network: that is a PaymentCard.",
            ],
            anatomy: [
                "Icon: the bank's logo or a symbol (`iconSource:`)",
                "Name: one line (`title:`)",
                "Balance: large at the bottom, or beside the name when covered (`amount:`, `currency:`)",
                "Caption: the currency's name or a card's digits (`caption:`)",
                "Mark: the same logo, big and faint, over the lower right corner",
            ],
            code: code,
            cases: cases
        ) {
            Group {
                if state == .loading {
                    WalletCardSkeleton(layout: layout)
                } else {
                    WalletCard(title: title, iconSource: iconSource, amount: amount, currency: "KZT",
                               caption: "Tenge", tint: look == .yellow ? .yellow : nil, layout: layout)
                }
            }
            .frame(height: CardStackMetrics.cardHeight)
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Layout", selection: $layout, options: [("Whole", .whole), ("Covered", .covered)])
            ChoiceControl("Icon", selection: $look, options: Look.allCases.map { ($0.rawValue, $0) })
            TextControl("Name", text: $title)
        }
    }

    private var code: String {
        let layoutCode = layout == .whole ? ".whole" : ".covered"
        if state == .loading {
            return SwiftCode.call("WalletCardSkeleton", [
                .option("layout", layoutCode, default: ".whole"),
            ])
        }
        return SwiftCode.call("WalletCard", [
            .text("title", title),
            .labeled("iconSource", "account.icon"),
            .number("amount", amount),
            .text("currency", "KZT"),
            .text("caption", "Tenge"),
            look == .yellow ? SwiftCode.Argument.labeled("tint", ".yellow") : nil,
            .option("layout", layoutCode, default: ".whole"),
        ])
    }

    private var cases: [SpecimenCase] {
        [
            SpecimenCase("A bank") {
                look = .logo; title = "Everyday"; amount = 412_300; layout = .whole; state = .content
            },
            SpecimenCase("Long name, large sum") {
                look = .white; title = "Family savings for the house"; amount = 128_450_300.55
                layout = .covered; state = .content
            },
            SpecimenCase("Cash, below zero") {
                look = .symbol; title = "Cash"; amount = -24_000; layout = .whole; state = .content
            },
        ]
    }
}

private struct PaymentCardPage: View {
    @State private var cardState: PaymentCardState = .active
    @State private var revealed = false
    @State private var showsNetwork = true
    @State private var tint: Color = .indigo
    @State private var title = "Everyday"
    @State private var state: SpecimenState = .content

    private static let details = PaymentCardDetails(number: "4400 4302 1234 4417", expiry: "08/29", cvv: "381",
                                                     holder: "Aigerim Sadykova")

    var body: some View {
        ComponentPage(
            name: "PaymentCard",
            summary: "A bank card drawn as the card itself: its colour, a chip, the last digits and the network, a light band that slides as the phone tilts. Frozen, locked, or turned over to its number.",
            since: "9.17.0",
            notes: [
                "The app owns what the buttons do: it passes the state it has (state:) and turns the card over after Face ID (isRevealed:).",
                "A change of state plays a tick; turning over plays a selection tick.",
                "The light band follows the phone's tilt (followsTilt:); it stays still under Reduce Motion and on the Simulator.",
                "art: draws the card's face over its tint: a picture, a pattern.",
            ],
            dos: [
                "Put the card's actions (Freeze, Show details, PIN) as round buttons under it.",
                "Show the details only after Face ID, and turn the card back when the screen goes away.",
            ],
            donts: [
                "Don't put a card in a list row: a list of cards is a CardStack or a CardList.",
                "Don't print the whole number on the front: the front shows the last four digits.",
            ],
            anatomy: [
                "Title: the card's or account's name, top left (`title:`)",
                "State: frost and a “Frozen” badge, or a lock over a dimmed card (`state:`)",
                "Chip: the contact plate",
                "Digits: “•••• 4417” (`lastDigits:`)",
                "Network, optional: bottom right (`network:`)",
                "Back: the number, expiry, CVV and holder (`details:`, shown with `isRevealed:`)",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                PaymentCardSkeleton()
            } else {
                PaymentCard(title: title, lastDigits: "4417", network: showsNetwork ? "VISA" : nil, tint: tint,
                            state: cardState, details: Self.details, isRevealed: revealed)
                    .onTapGesture { revealed.toggle() }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Card", selection: $cardState, options: [
                ("Active", .active), ("Frozen", .frozen), ("Locked", .locked),
            ])
            ToggleControl("Show details", isOn: $revealed)
            ToggleControl("Network", isOn: $showsNetwork)
            ChoiceControl("Tint", selection: $tint, options: [
                ("Indigo", .indigo), ("Red", .red), ("Green", .green), ("Black", .black),
            ])
        }
    }

    private var code: String {
        if state == .loading {
            return SwiftCode.call("PaymentCardSkeleton")
        }
        let stateCode: String = switch cardState {
        case .active: ".active"
        case .frozen: ".frozen"
        case .locked: ".locked"
        }
        return SwiftCode.call("PaymentCard", [
            .text("title", title),
            .text("lastDigits", "4417"),
            showsNetwork ? SwiftCode.Argument.text("network", "VISA") : nil,
            .labeled("tint", tintCode),
            .option("state", stateCode, default: ".active"),
            .labeled("details", "details"),
            .flag("isRevealed", revealed),
        ])
    }

    private var tintCode: String {
        switch tint {
        case .red: ".red"
        case .green: ".green"
        case .black: ".black"
        default: ".indigo"
        }
    }

    /// A card in use, frozen, blocked, turned over, with a long name.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("In use") {
                title = "Everyday"; cardState = .active; revealed = false; state = .content
            },
            SpecimenCase("Frozen") {
                title = "Everyday"; cardState = .frozen; revealed = false; state = .content
            },
            SpecimenCase("Lost, blocked") {
                title = "Travel"; cardState = .locked; revealed = false; state = .content
            },
            SpecimenCase("Details shown") {
                title = "Online shopping"; cardState = .active; revealed = true; state = .content
            },
            SpecimenCase("Long name") {
                title = "Kaspi Gold for family purchases"; cardState = .active; revealed = false; state = .content
            },
        ]
    }
}

private struct BalanceCardPage: View {
    @State private var amount = 1_250_000.0
    @State private var hidden = false
    @State private var isLive = false
    @State private var state: SpecimenState = .content
    /// The account's name, which the cases change.
    @State private var title = "Kaspi Gold"

    var body: some View {
        ComponentPage(
            name: "BalanceCard",
            summary: "An account in a carousel: icon, name, balance on Liquid Glass.",
            since: "1.5.0",
            apps: [.tenra],
            notes: [
                "Tappable: wrap in a Button with .buttonStyle(.bounce).",
                "isLive (2.7.0): the balance rolls up when the card appears and flashes green or red when it changes.",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                BalanceCardSkeleton()
            } else {
                BalanceCard(iconSource: .sfSymbol("creditcard.fill"), title: title,
                            amount: amount, currency: "KZT", isLive: isLive)
                    .amountsHidden(hidden)
                    // A new card when the toggle flips, so turning it on rolls the balance up.
                    .id(isLive)
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Balance", value: $amount, in: 0...5_000_000, step: 1_000)
            ToggleControl("Live", isOn: $isLive)
            ToggleControl("Amounts hidden", isOn: $hidden)
        }
    }

    /// The card (or its skeleton) as the controls set it, the defaults left out.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("BalanceCardSkeleton")
        }
        let card = SwiftCode.call("BalanceCard", [
            .labeled("iconSource", ".sfSymbol(" + SwiftCode.string("creditcard.fill") + ")"),
            .text("title", title),
            .labeled("amount", SwiftCode.number(amount)),
            .text("currency", "KZT"),
            .flag("isLive", isLive),
        ])
        return hidden ? SwiftCode.modifier(card, "amountsHidden") : card
    }

    /// Accounts from an empty card to a long name.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Empty card") {
                title = "Kaspi Gold"; amount = 0; hidden = false; state = .content
            },
            SpecimenCase("Large balance") {
                title = "Kaspi Gold"; amount = 5_000_000; hidden = false; state = .content
            },
            SpecimenCase("Long name") {
                title = "Freedom Bank multi-currency card"; amount = 1_250_000; hidden = false; state = .content
            },
            SpecimenCase("Hidden") {
                title = "Kaspi Gold"; amount = 1_250_000; hidden = true; state = .content
            },
        ]
    }
}

private struct SelectableBalanceCardPage: View {
    @State private var selected = "gold"
    @State private var state: SpecimenState = .content
    /// The cash balance, which the cases change.
    @State private var cash = 45_000.0
    /// What leaves the picked account, for what its balance becomes.
    @State private var spends = 0.0

    var body: some View {
        ComponentPage(
            name: "SelectableBalanceCard",
            summary: "An account to pick, e.g. the source of a transfer; the picked one is outlined.",
            since: "1.5.0",
            apps: [.tenra],
            canvas: .fill,
            notes: [
                "newAmount: what the balance becomes while an amount is typed, on the same line (9.28.0); too long, it is set smaller, then only the new balance stays.",
                "Below zero the new balance is in the warning colour with a warning sign, and keeps its minus.",
            ],
            code: code,
            cases: cases
        ) {
            VStack(spacing: AppSpacing.md) {
                if state == .loading {
                    SelectableBalanceCardSkeleton()
                    SelectableBalanceCardSkeleton()
                } else {
                    SelectableBalanceCard(iconSource: .sfSymbol("creditcard.fill"), title: "Kaspi Gold",
                                          amount: 1_250_000, currency: "KZT",
                                          newAmount: selected == "gold" ? after(1_250_000) : nil,
                                          isSelected: selected == "gold") { selected = "gold" }
                    SelectableBalanceCard(iconSource: .sfSymbol("banknote.fill"), title: "Cash",
                                          amount: cash, currency: "KZT",
                                          newAmount: selected == "cash" ? after(cash) : nil,
                                          isSelected: selected == "cash") { selected = "cash" }
                }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Spends", selection: $spends, options: [("Nothing", 0), ("10 000", 10_000), ("50 000", 50_000)])
        }
    }

    private func after(_ balance: Double) -> Double? {
        spends > 0 ? balance - spends : nil
    }

    /// The picked card (or its skeleton) as the controls set it.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("SelectableBalanceCardSkeleton")
        }
        let isCard = selected == "gold"
        return SwiftCode.call("SelectableBalanceCard", [
            .labeled("iconSource", ".sfSymbol(" + SwiftCode.string(isCard ? "creditcard.fill" : "banknote.fill") + ")"),
            .text("title", isCard ? "Kaspi Gold" : "Cash"),
            .labeled("amount", SwiftCode.number(isCard ? 1_250_000 : cash)),
            .text("currency", "KZT"),
            after(isCard ? 1_250_000 : cash).map { SwiftCode.Argument.labeled("newAmount", SwiftCode.number($0)) },
            .labeled("isSelected", "source == " + SwiftCode.string(selected)),
        ], trailing: "source = " + SwiftCode.string(selected))
    }

    /// The source of a transfer: the card, cash, cash with nothing left.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Card picked") {
                selected = "gold"; cash = 45_000; spends = 0; state = .content
            },
            SpecimenCase("Cash picked") {
                selected = "cash"; cash = 45_000; spends = 0; state = .content
            },
            SpecimenCase("What is left") {
                selected = "cash"; cash = 45_000; spends = 10_000; state = .content
            },
            SpecimenCase("Not enough") {
                selected = "cash"; cash = 45_000; spends = 50_000; state = .content
            },
            SpecimenCase("Empty cash") {
                selected = "cash"; cash = 0; spends = 0; state = .content
            },
        ]
    }
}

private struct HoldingCardPage: View {
    enum Kind: Hashable { case home, car, inherited }

    @State private var kind: Kind = .home
    @State private var showsBadge = false
    @State private var isLive = false
    @State private var hidden = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "HoldingCard",
            summary: "Something a person holds and what it is worth: the value, its change since it was bought, the values over time.",
            since: "8.2.0",
            apps: [.tenra],
            canvas: .fill,
            notes: [
                "change: a TrendBadge pill and a caption; nil without a price to compare with (an inheritance).",
                "history: the values over time, oldest first; fewer than two draw no sparkline.",
                "The sparkline takes the change's colour: green up, red down, the accent without one.",
                "isLive: the value rolls up when the card appears and flashes the direction of a change.",
            ],
            anatomy: [
                "Header: a 44 pt icon, the name up to two lines and a grey subtitle (`iconSource:`, `title:`, `subtitle:`)",
                "Accessory, optional: on the header's trailing edge, such as a status badge (`accessory:`)",
                "Value: large, formatted by the component; `isLive:` rolls it up (`amount:`, `currency:`)",
                "Change, optional: a trend pill and a caption the app formats (`change:`)",
                "Sparkline: the values over time, oldest first, in the change's colour; fewer than two, none (`history:`)",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                HoldingCardSkeleton(showsSparkline: kind != .inherited)
            } else {
                card
                    .amountsHidden(hidden)
                    // A new card when the toggle flips, so turning it on rolls the value up.
                    .id(isLive)
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Holding", selection: $kind, options: [
                ("Home, grown", .home), ("Car, fallen", .car), ("Inherited", .inherited),
            ])
            ToggleControl("Status badge", isOn: $showsBadge)
            ToggleControl("Live", isOn: $isLive)
            ToggleControl("Amounts hidden", isOn: $hidden)
        }
    }

    @ViewBuilder
    private var card: some View {
        switch kind {
        case .home:
            HoldingCard(
                iconSource: .sfSymbol("house.fill"), title: "Apartment", subtitle: "Valued 16 Oct",
                amount: 70_000_000, currency: "KZT",
                change: .init(direction: .up, percent: 191.7, caption: "+46M ₸ since purchase"),
                history: [24_000_000, 31_000_000, 45_000_000, 58_000_000, 70_000_000], isLive: isLive
            ) { badge }
        case .car:
            HoldingCard(
                iconSource: .sfSymbol("car.fill"), title: "Car", subtitle: "Valued 2 Sep",
                amount: 8_400_000, currency: "KZT",
                change: .init(direction: .down, percent: -16.0, caption: "−1.6M ₸ since purchase"),
                history: [10_000_000, 9_300_000, 8_400_000], isLive: isLive
            ) { badge }
        case .inherited:
            HoldingCard(
                iconSource: .sfSymbol("leaf.fill"), title: "Country house", subtitle: "Valued 3 Mar",
                amount: 18_000_000, currency: "KZT", isLive: isLive
            ) { badge }
        }
    }

    @ViewBuilder
    private var badge: some View {
        if showsBadge {
            Badge("Sold")
        }
    }

    /// The card (or its skeleton) as the controls set it, the defaults left out.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("HoldingCardSkeleton", [
                .flag("showsSparkline", kind != .inherited, default: true),
            ])
        }
        let arguments: [SwiftCode.Argument?]
        switch kind {
        case .home:
            let history: [Double] = [24_000_000, 31_000_000, 45_000_000, 58_000_000, 70_000_000]
            arguments = holdingArguments(symbol: "house.fill", title: "Apartment", subtitle: "Valued 16 Oct",
                                         amount: 70_000_000,
                                         change: changeCode(".up", percent: 191.7, caption: "+46M ₸ since purchase"),
                                         history: history)
        case .car:
            let history: [Double] = [10_000_000, 9_300_000, 8_400_000]
            arguments = holdingArguments(symbol: "car.fill", title: "Car", subtitle: "Valued 2 Sep",
                                         amount: 8_400_000,
                                         change: changeCode(".down", percent: -16.0, caption: "−1.6M ₸ since purchase"),
                                         history: history)
        case .inherited:
            arguments = holdingArguments(symbol: "leaf.fill", title: "Country house", subtitle: "Valued 3 Mar",
                                         amount: 18_000_000, change: nil, history: [])
        }
        let badgeCode: String? = showsBadge ? SwiftCode.call("Badge", [.text("Sold")]) : nil
        let card = SwiftCode.call("HoldingCard", arguments, trailing: badgeCode)
        return hidden ? SwiftCode.modifier(card, "amountsHidden") : card
    }

    /// The arguments of one holding, the change and the history left out when there are none.
    private func holdingArguments(symbol: String, title: String, subtitle: String, amount: Double,
                                  change: String?, history: [Double]) -> [SwiftCode.Argument?] {
        [
            .labeled("iconSource", ".sfSymbol(" + SwiftCode.string(symbol) + ")"),
            .text("title", title),
            .text("subtitle", subtitle),
            .labeled("amount", SwiftCode.number(amount)),
            .text("currency", "KZT"),
            change.map { SwiftCode.Argument.labeled("change", $0) },
            history.isEmpty ? nil : SwiftCode.Argument.labeled("history", SwiftCode.array(history.map(SwiftCode.number))),
            .flag("isLive", isLive),
        ]
    }

    /// A `HoldingCard.Change` as Swift writes it.
    private func changeCode(_ direction: String, percent: Double, caption: String) -> String {
        SwiftCode.call(".init", [
            .labeled("direction", direction),
            .labeled("percent", SwiftCode.number(percent)),
            .text("caption", caption),
        ])
    }

    /// Holdings that grew, fell, came without a price, and one that was sold.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Apartment") {
                kind = .home; showsBadge = false; hidden = false; state = .content
            },
            SpecimenCase("Car") {
                kind = .car; showsBadge = false; hidden = false; state = .content
            },
            SpecimenCase("Inheritance") {
                kind = .inherited; showsBadge = false; hidden = false; state = .content
            },
            SpecimenCase("Sold") {
                kind = .home; showsBadge = true; hidden = false; state = .content
            },
        ]
    }
}

private struct FinanceCardPage: View {
    @State private var state: SpecimenState = .content
    @State private var showsTrailing = true
    /// The hero amount, which the cases change.
    @State private var total = 1_884_500.0

    var body: some View {
        ComponentPage(
            name: "FinanceCard",
            summary: "A home-screen section: title, a hero amount, a subtitle and a trailing slot; an empty state of its own.",
            apps: [.tenra],
            canvas: .fill,
            anatomy: [
                "Title: the section's name in `h3` (`title:`)",
                "Hero: the main value, usually a `RedactableAmount` (`hero:`)",
                "Subtitle: a count or context line under the hero (`subtitle:`)",
                "Trailing: an icon facepile on the right, in the width the amount leaves (`trailing:`)",
                "Empty state: with `isEmpty:`, a compact `EmptyState` alone under the title (`emptyTitle:`)",
            ],
            code: code,
            cases: cases
        ) {
            switch state {
            case .loading:
                FinanceCardSkeleton(showsTrailing: showsTrailing)
            default:
                FinanceCard(title: "Accounts", isEmpty: state == .empty, emptyTitle: "No accounts",
                            subtitle: "3 accounts") {
                    RedactableAmount(amount: total, currency: "KZT", isLoading: false)
                } trailing: {
                    if showsTrailing {
                        HStack(spacing: -AppSpacing.sm) {
                            ForEach(0..<3, id: \.self) { index in
                                Icon(source: .sfSymbol(["creditcard.fill", "banknote.fill", "wallet.bifold.fill"][index]),
                                         style: .circle(size: AppIconSize.xxl, tint: .monochrome(.white),
                                                        backgroundColor: [AppColors.accent, AppColors.Status.positive, AppColors.Status.warning][index]))
                                    .overlay(Circle().strokeBorder(AppColors.Background.page, lineWidth: 2))
                            }
                        }
                    }
                }
            }
        } controls: {
            StateControl(state: $state, states: [.content, .loading, .empty])
            ToggleControl("Trailing", isOn: $showsTrailing)
        }
    }

    /// The section (or its skeleton) as the controls set it; `accountIcons` is the app's view.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("FinanceCardSkeleton", [.flag("showsTrailing", showsTrailing, default: true)])
        }
        let hero = SwiftCode.call("RedactableAmount", [
            .labeled("amount", SwiftCode.number(total)),
            .text("currency", "KZT"),
            .labeled("isLoading", "false"),
        ])
        let card = SwiftCode.call("FinanceCard", [
            .text("title", "Accounts"),
            .labeled("isEmpty", state == .empty ? "true" : "false"),
            .text("emptyTitle", "No accounts"),
            .text("subtitle", "3 accounts"),
        ], trailing: hero)
        return card + " trailing:" + SwiftCode.closure(showsTrailing ? "accountIcons" : "EmptyView()")
    }

    /// Accounts from none to a fortune.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Three accounts") {
                total = 1_884_500; showsTrailing = true; state = .content
            },
            SpecimenCase("Huge balance") {
                total = 1_284_500_000; showsTrailing = true; state = .content
            },
            SpecimenCase("No accounts") {
                total = 0; showsTrailing = false; state = .empty
            },
            SpecimenCase("No icons") {
                total = 1_884_500; showsTrailing = false; state = .content
            },
        ]
    }
}

private struct CashFlowCardPage: View {
    @State private var state: SpecimenState = .content
    @State private var showsExtra = true
    /// The period's income and expenses, which the cases change.
    @State private var income = 50_000.0
    @State private var expenses = 35_000.0

    var body: some View {
        ComponentPage(
            name: "CashFlowCard",
            summary: "Income and expenses of a period with an extra line; loading and empty are cross-faded.",
            since: "1.2.0",
            apps: [.tenra],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            CashFlowCard(
                title: "History",
                totals: state == .content
                    ? .init(income: income, expenses: expenses,
                            extra: showsExtra ? .init(label: "Planned", amount: 5_000) : nil)
                    : nil,
                currency: "KZT",
                isEmpty: state == .empty,
                emptyMessage: "No transactions yet"
            )
        } controls: {
            StateControl(state: $state, states: [.content, .loading, .empty])
            ToggleControl("Extra line", isOn: $showsExtra)
        }
    }

    /// The card as the controls set it: `totals: nil` while loading draws its skeleton.
    private var code: String {
        var totals = "nil"
        if state == .content {
            let extra: SwiftCode.Argument? = showsExtra
                ? SwiftCode.Argument.labeled("extra", SwiftCode.call(".init", [
                    .text("label", "Planned"),
                    .labeled("amount", SwiftCode.number(5_000)),
                ]))
                : nil
            totals = SwiftCode.call(".init", [
                .labeled("income", SwiftCode.number(income)),
                .labeled("expenses", SwiftCode.number(expenses)),
                extra,
            ])
        }
        return SwiftCode.call("CashFlowCard", [
            .text("title", "History"),
            .labeled("totals", totals),
            .text("currency", "KZT"),
            .flag("isEmpty", state == .empty),
            .text("emptyMessage", "No transactions yet"),
        ])
    }

    /// Months that went well, went over, brought a bonus, or had nothing.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Typical month") {
                income = 50_000; expenses = 35_000; showsExtra = true; state = .content
            },
            SpecimenCase("Overspent") {
                income = 50_000; expenses = 82_000; showsExtra = false; state = .content
            },
            SpecimenCase("Bonus month") {
                income = 1_250_000; expenses = 640_000; showsExtra = true; state = .content
            },
            SpecimenCase("No transactions") {
                income = 0; expenses = 0; showsExtra = false; state = .empty
            },
        ]
    }
}

private struct TotalsCardPage: View {
    @State private var count = 3
    @State private var showsTitle = true
    @State private var showsChange = true
    @State private var state: SpecimenState = .content

    private var items: [TotalsCard.Item] {
        let all: [TotalsCard.Item] = [
            .init(title: "Income", amount: 530_000, previous: showsChange ? 480_000 : nil, color: AppColors.Status.positive),
            .init(title: "Expenses", amount: 320_000, previous: showsChange ? 350_000 : nil,
                  color: AppColors.Status.negative, increaseIsGood: false),
            .init(title: "Net", amount: 210_000, previous: showsChange ? 130_000 : nil),
        ]
        return Array(all.prefix(count))
    }

    var body: some View {
        ComponentPage(
            name: "TotalsCard",
            summary: "Totals side by side with change badges; stacks at large text sizes.",
            since: "1.1.0",
            apps: [.tenra],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            if state == .loading {
                TotalsCardSkeleton(count: count, showsTitle: showsTitle)
            } else {
                TotalsCard(items, currency: "KZT", title: showsTitle ? "May 2026" : nil)
            }
        } controls: {
            StateControl(state: $state)
            StepperControl("Totals", value: $count, in: 1...3)
            ToggleControl("Title", isOn: $showsTitle)
            ToggleControl("Change badges", isOn: $showsChange)
        }
    }

    /// The card (or its skeleton) as the controls set it, the defaults left out.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("TotalsCardSkeleton", [
                .number("count", Double(count), default: 2),
                .flag("showsTitle", showsTitle),
            ])
        }
        // The colours `items` passes, as Swift writes them.
        let colors = ["AppColors.Status.positive", "AppColors.Status.negative", "AppColors.Text.primary"]
        var rows: [String] = []
        for (index, item) in items.enumerated() {
            rows.append(SwiftCode.call(".init", [
                .text("title", item.title),
                .labeled("amount", SwiftCode.number(item.amount)),
                item.previous.map { SwiftCode.Argument.labeled("previous", SwiftCode.number($0)) },
                .option("color", colors[index], default: "AppColors.Text.primary"),
                .flag("increaseIsGood", item.increaseIsGood, default: true),
            ]))
        }
        let title: SwiftCode.Argument? = showsTitle ? SwiftCode.Argument.text("title", "May 2026") : nil
        return SwiftCode.call("TotalsCard", [
            .positional(SwiftCode.array(rows)),
            .text("currency", "KZT"),
            title,
        ])
    }

    /// A month with its change, the first month, income and expenses alone.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Month") {
                count = 3; showsTitle = true; showsChange = true; state = .content
            },
            SpecimenCase("First month") {
                count = 3; showsTitle = true; showsChange = false; state = .content
            },
            SpecimenCase("Two totals") {
                count = 2; showsTitle = false; showsChange = true; state = .content
            },
        ]
    }
}

private struct ComparisonCardPage: View {
    @State private var current = 120_000.0
    @State private var increaseIsGood = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ComparisonCard",
            summary: "Before and now with the change; a rise is good or bad as you say.",
            since: "1.2.0",
            apps: [.tenra],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            if state == .loading {
                ComparisonCardSkeleton()
            } else {
                ComparisonCard(previousLabel: "Jan 2026", previousAmount: 95_000,
                               currentLabel: "Feb 2026", currentAmount: current,
                               currency: "KZT", increaseIsGood: increaseIsGood)
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Now (before: 95 000)", value: $current, in: 0...200_000, step: 1_000)
            ToggleControl("A rise is good", isOn: $increaseIsGood)
        }
    }

    /// The card (or its skeleton) as the controls set it, the defaults left out.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("ComparisonCardSkeleton")
        }
        return SwiftCode.call("ComparisonCard", [
            .text("previousLabel", "Jan 2026"),
            .labeled("previousAmount", SwiftCode.number(95_000)),
            .text("currentLabel", "Feb 2026"),
            .labeled("currentAmount", SwiftCode.number(current)),
            .text("currency", "KZT"),
            .flag("increaseIsGood", increaseIsGood, default: true),
        ])
    }

    /// Spending that rose or fell, savings that grew, a month with nothing.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Spent more") {
                current = 120_000; increaseIsGood = false; state = .content
            },
            SpecimenCase("Spent less") {
                current = 61_000; increaseIsGood = false; state = .content
            },
            SpecimenCase("Saved more") {
                current = 180_000; increaseIsGood = true; state = .content
            },
            SpecimenCase("Nothing yet") {
                current = 0; increaseIsGood = false; state = .content
            },
        ]
    }
}

private struct RecurringPaymentCardPage: View {
    @State private var status: EntityStatus? = .active
    @State private var foreign = true
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "RecurringPaymentCard",
            summary: "A subscription or a bill: logo, name, amount (≈ in the base currency), next charge, status.",
            since: "1.2.0",
            apps: [.tenra],
            canvas: .fill,
            anatomy: [
                "Icon: a 44 pt tile, a brand's logo or a symbol (`iconSource:`)",
                "Title: the payment's name (`title:`)",
                "Amount: in grey under the name, formatted by the component (`amount:`, `currency:`)",
                "Converted, optional: in the base currency when it differs, by the host's converter (`baseCurrency:`)",
                "Caption, optional: a line at the bottom, such as “Next charge on 12 Oct” (`caption:`)",
                "Status, optional: a mark on the trailing edge (`status:`)",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                RecurringPaymentCardSkeleton()
            } else {
                RecurringPaymentCard(iconSource: .brandService("Netflix"), title: "Netflix",
                                     amount: foreign ? 9.99 : 4_990, currency: foreign ? "USD" : "KZT",
                                     baseCurrency: foreign ? "KZT" : nil,
                                     caption: "Next charge on 12 Oct", status: status)
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Status", selection: $status, options: [
                ("None", nil), ("Active", .active), ("Paused", .paused), ("Pending", .pending),
            ])
            ToggleControl("Foreign currency", isOn: $foreign)
        }
    }

    /// The card (or its skeleton) as the controls set it, the defaults left out.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("RecurringPaymentCardSkeleton")
        }
        let baseCurrency: SwiftCode.Argument? = foreign ? SwiftCode.Argument.text("baseCurrency", "KZT") : nil
        let statusCode = status.map { ".\($0)" } ?? "nil"
        return SwiftCode.call("RecurringPaymentCard", [
            .labeled("iconSource", ".brandService(" + SwiftCode.string("Netflix") + ")"),
            .text("title", "Netflix"),
            .labeled("amount", SwiftCode.number(foreign ? 9.99 : 4_990)),
            .text("currency", foreign ? "USD" : "KZT"),
            baseCurrency,
            .text("caption", "Next charge on 12 Oct"),
            .option("status", statusCode, default: "nil"),
        ])
    }

    /// A subscription charged in dollars or tenge, running, paused or without a status.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("In dollars") {
                status = .active; foreign = true; state = .content
            },
            SpecimenCase("In tenge") {
                status = .active; foreign = false; state = .content
            },
            SpecimenCase("Paused") {
                status = .paused; foreign = true; state = .content
            },
            SpecimenCase("No status") {
                status = nil; foreign = false; state = .content
            },
        ]
    }
}

private struct CalculationCardPage: View {
    @State private var showsHero = true
    @State private var showsRecommendation = true
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "CalculationCard",
            summary: "How a figure is calculated: a hero value, the rows that make it, an explanation and advice.",
            since: "1.1.0",
            apps: [.tenra],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            if state == .loading {
                CalculationCardSkeleton(rows: 3, showsHero: showsHero)
            } else {
                CalculationCard(
                    systemImage: "banknote.fill",
                    color: AppColors.Status.positive,
                    title: "How it's calculated",
                    heroLabel: showsHero ? "Savings rate" : nil,
                    heroValue: showsHero ? "18.4%" : nil,
                    rows: [
                        .init(label: "Income", value: .amount(640_000, currency: "KZT")),
                        .init(label: "Expenses", value: .amount(522_240, currency: "KZT")),
                        .init(label: "Savings rate", value: .text("18.4%"), isEmphasised: true),
                    ],
                    explanation: "The share of income you did not spend this month.",
                    recommendation: showsRecommendation ? "Aim for 20% or more: set aside the difference on payday." : nil
                )
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Hero value", isOn: $showsHero)
            ToggleControl("Recommendation", isOn: $showsRecommendation)
        }
    }

    /// The card (or its skeleton) as the controls set it, the defaults left out.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("CalculationCardSkeleton", [.flag("showsHero", showsHero, default: true)])
        }
        let rows = [
            SwiftCode.call(".init", [.text("label", "Income"), .labeled("value", amountCode(640_000))]),
            SwiftCode.call(".init", [.text("label", "Expenses"), .labeled("value", amountCode(522_240))]),
            SwiftCode.call(".init", [
                .text("label", "Savings rate"),
                .labeled("value", ".text(" + SwiftCode.string("18.4%") + ")"),
                .labeled("isEmphasised", "true"),
            ]),
        ]
        let heroLabel: SwiftCode.Argument? = showsHero ? SwiftCode.Argument.text("heroLabel", "Savings rate") : nil
        let heroValue: SwiftCode.Argument? = showsHero ? SwiftCode.Argument.text("heroValue", "18.4%") : nil
        let recommendation: SwiftCode.Argument? = showsRecommendation
            ? SwiftCode.Argument.text("recommendation", "Aim for 20% or more: set aside the difference on payday.")
            : nil
        return SwiftCode.call("CalculationCard", [
            .text("systemImage", "banknote.fill"),
            .labeled("color", "AppColors.Status.positive"),
            .text("title", "How it's calculated"),
            heroLabel,
            heroValue,
            .labeled("rows", SwiftCode.array(rows)),
            .text("explanation", "The share of income you did not spend this month."),
            recommendation,
        ])
    }

    /// A row's amount as Swift writes it: `.amount(640_000, currency: "KZT")`.
    private func amountCode(_ amount: Double) -> String {
        ".amount(" + SwiftCode.number(amount) + ", currency: " + SwiftCode.string("KZT") + ")"
    }

    /// The full card, the rows alone, the figure without advice.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Full") {
                showsHero = true; showsRecommendation = true; state = .content
            },
            SpecimenCase("No advice") {
                showsHero = true; showsRecommendation = false; state = .content
            },
            SpecimenCase("Rows only") {
                showsHero = false; showsRecommendation = false; state = .content
            },
        ]
    }
}

private struct WeightBreakdownCardPage: View {
    @State private var segments = 4
    @State private var state: SpecimenState = .content

    private let all: [WeightBreakdownCard.Segment] = [
        .init(title: "Savings", systemImage: "banknote.fill", color: AppColors.Status.positive, weight: 40),
        .init(title: "Regular payments", systemImage: "repeat.circle", color: AppColors.accent, weight: 27),
        .init(title: "Safety cushion", systemImage: "shield.lefthalf.filled", color: GallerySamples.incomeColor, weight: 20),
        .init(title: "Cash flow", systemImage: "chart.line.uptrend.xyaxis", color: AppColors.Status.negative, weight: 13),
    ]

    var body: some View {
        ComponentPage(
            name: "WeightBreakdownCard",
            summary: "A whole split into weighted parts: a stacked bar and a row per part.",
            since: "1.1.0",
            apps: [.tenra],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            if state == .loading {
                WeightBreakdownCardSkeleton(segments: segments)
            } else {
                WeightBreakdownCard(
                    title: "How the score works",
                    message: "Each part counts by how much it matters for the whole.",
                    caption: "Based on the last 3 months",
                    segments: Array(all.prefix(segments)),
                    footnote: "No budgets set, so their weight is shared among the other parts."
                )
            }
        } controls: {
            StateControl(state: $state)
            StepperControl("Parts", value: $segments, in: 1...4)
        }
    }

    /// The card (or its skeleton) as the controls set it; `incomeColor` is the app's own.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("WeightBreakdownCardSkeleton", [.number("segments", Double(segments), default: 3)])
        }
        // The colours `all` passes, as Swift writes them.
        let colors = ["AppColors.Status.positive", "AppColors.accent", "incomeColor", "AppColors.Status.negative"]
        var parts: [String] = []
        for (index, segment) in all.prefix(segments).enumerated() {
            parts.append(SwiftCode.call(".init", [
                .text("title", segment.title),
                .text("systemImage", segment.systemImage),
                .labeled("color", colors[index]),
                .labeled("weight", SwiftCode.number(segment.weight)),
            ]))
        }
        return SwiftCode.call("WeightBreakdownCard", [
            .text("title", "How the score works"),
            .text("message", "Each part counts by how much it matters for the whole."),
            .text("caption", "Based on the last 3 months"),
            .labeled("segments", SwiftCode.array(parts)),
            .text("footnote", "No budgets set, so their weight is shared among the other parts."),
        ])
    }

    /// A score made of four parts, of two, of one.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Four parts") { segments = 4; state = .content },
            SpecimenCase("Two parts") { segments = 2; state = .content },
            SpecimenCase("One part") { segments = 1; state = .content },
        ]
    }
}

#Preview { NavigationStack { MoneyCardsScreen() } }

private struct UpcomingPaymentsPage: View {
    @State private var showsWeek = true
    @State private var paidFirst = false
    @State private var count = 4
    @State private var state: SpecimenState = .content

    private static func date(_ days: Int, hour: Int = 9) -> Date {
        let start = Calendar.current.startOfDay(for: Date())
        let day = Calendar.current.date(byAdding: .day, value: days, to: start) ?? start
        return Calendar.current.date(byAdding: .hour, value: hour, to: day) ?? day
    }

    private var payments: [UpcomingPayment] {
        let all = [
            UpcomingPayment(id: "tv", title: "Netflix", caption: "Monthly", iconSource: .brandService("Netflix"),
                            amount: 4_990, currency: "KZT", date: Self.date(0), isPaid: paidFirst),
            UpcomingPayment(id: "music", title: "Music", caption: "Monthly", iconSource: .sfSymbol("music.note"),
                            amount: 1_490, currency: "KZT", date: Self.date(0, hour: 12)),
            UpcomingPayment(id: "rent", title: "Rent", caption: "Kaspi Gold •• 4417", iconSource: .sfSymbol("house.fill"),
                            amount: 250_000, currency: "KZT", date: Self.date(2)),
            UpcomingPayment(id: "loan", title: "Car loan", caption: "Halyk Bank", iconSource: .sfSymbol("car.fill"),
                            amount: 96_000, currency: "KZT", date: Self.date(5)),
        ]
        return Array(all.prefix(count))
    }

    var body: some View {
        ComponentPage(
            name: "UpcomingPayments",
            summary: "The payments ahead by day: a strip of the next seven days with a dot on each day that has a payment, then the days down a dashed line with their payments.",
            since: "9.19.0",
            apps: [.tenra],
            notes: [
                "Today and Tomorrow are named; other days show their date. A day of several payments in one currency shows their sum.",
                "A paid payment is ticked and greyed (isPaid:).",
                "onSelect: makes the rows buttons.",
            ],
            dos: [
                "Show the next week or two of subscriptions, loans and bills.",
            ],
            donts: [
                "Don't use it for past transactions: that is a list of TransactionRows.",
            ],
            anatomy: [
                "Week, optional: seven days from today, today in the accent, dots on days with payments (`showsWeek:`)",
                "Day: a dot on the line, the date and the day's sum",
                "Payment: icon, name, caption, amount, a tick when paid",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                UpcomingPaymentsSkeleton(showsWeek: showsWeek)
            } else {
                UpcomingPayments(payments, showsWeek: showsWeek)
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Week", isOn: $showsWeek)
            ToggleControl("First one paid", isOn: $paidFirst)
            StepperControl("Payments", value: $count, in: 1...4)
        }
    }

    private var code: String {
        if state == .loading {
            return SwiftCode.call("UpcomingPaymentsSkeleton", [.flag("showsWeek", showsWeek, default: true)])
        }
        return SwiftCode.call("UpcomingPayments", [
            .positional("payments"),
            .flag("showsWeek", showsWeek, default: true),
        ])
    }

    private var cases: [SpecimenCase] {
        [
            SpecimenCase("A busy week") {
                count = 4; paidFirst = false; showsWeek = true; state = .content
            },
            SpecimenCase("One paid today") {
                count = 2; paidFirst = true; showsWeek = true; state = .content
            },
            SpecimenCase("Just one") {
                count = 1; paidFirst = false; showsWeek = false; state = .content
            },
        ]
    }
}

private struct ReceiptCardPage: View {
    @State private var lines = 3
    @State private var showsIcon = true
    @State private var showsFooter = true
    @State private var state: SpecimenState = .content

    private static let allItems: [ReceiptCard.Item] = [
        .init(title: "Milk 3.2%", detail: "2 × 650 ₸", amount: 1_300),
        .init(title: "Bread", amount: 320),
        .init(title: "Apples", detail: "1.2 kg × 1 100 ₸", amount: 1_320),
        .init(title: "Coffee beans", amount: 2_930),
        .init(title: "Bag", amount: 50),
    ]

    private var items: [ReceiptCard.Item] { Array(Self.allItems.prefix(lines)) }

    var body: some View {
        ComponentPage(
            name: "ReceiptCard",
            summary: "A receipt on a paper slip with a torn edge: the merchant and time, the lines bought, a dashed rule and the total.",
            since: "9.19.0",
            notes: [
                "The total is given, not summed: a receipt can have discounts and fees the lines don't show.",
                "ReceiptShape is the slip on its own, for a view of the app's.",
            ],
            dos: [
                "Show it on a transaction's detail when the app has the receipt's lines.",
            ],
            donts: [
                "Don't use it for a transfer: a transfer has no lines.",
            ],
            anatomy: [
                "Header: the merchant's icon, name, time (`iconSource:`, `title:`, `subtitle:`)",
                "Lines: name, detail, amount (`items:`)",
                "Total (`total:`)",
                "Footer, optional: how it was paid, the number (`footer:`)",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                ReceiptCardSkeleton(lines: lines)
            } else {
                ReceiptCard(title: "Magnum", subtitle: "23 December, 18:40",
                            iconSource: showsIcon ? .sfSymbol("cart.fill") : nil,
                            items: items, total: items.reduce(0) { $0 + $1.amount }, currency: "KZT",
                            footer: showsFooter ? "Paid with Kaspi Gold •• 4417" : nil)
            }
        } controls: {
            StateControl(state: $state)
            StepperControl("Lines", value: $lines, in: 1...5)
            ToggleControl("Icon", isOn: $showsIcon)
            ToggleControl("Footer", isOn: $showsFooter)
        }
    }

    private var code: String {
        if state == .loading {
            return SwiftCode.call("ReceiptCardSkeleton", [.number("lines", Double(lines), default: 3)])
        }
        return SwiftCode.call("ReceiptCard", [
            .text("title", "Magnum"),
            .text("subtitle", "23 December, 18:40"),
            showsIcon ? SwiftCode.Argument.labeled("iconSource", ".sfSymbol(" + SwiftCode.string("cart.fill") + ")") : nil,
            .labeled("items", "items"),
            .labeled("total", SwiftCode.number(items.reduce(0) { $0 + $1.amount })),
            .text("currency", "KZT"),
            showsFooter ? SwiftCode.Argument.text("footer", "Paid with Kaspi Gold •• 4417") : nil,
        ])
    }

    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Groceries") {
                lines = 5; showsIcon = true; showsFooter = true; state = .content
            },
            SpecimenCase("One coffee") {
                lines = 1; showsIcon = true; showsFooter = false; state = .content
            },
        ]
    }
}
