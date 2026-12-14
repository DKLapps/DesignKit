//
//  WideWindowSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  Components that span a screen, in a window as wide as an iPad's (vNext). Built with the iOS 27
//  SDK, an iPhone-only app (Tenra, Dalada) runs on an iPad in a window of any width and in iPhone
//  Mirroring, so a hero, a strip of figures or a row of cards meets widths no phone has
//  (docs/benchmark.md, round 5, item 30). 820 pt: an iPad Air in portrait.
//

import SwiftUI
import Testing
import DesignTokens
import DesignSupport
import DesignComponents

extension ComponentSnapshots {
    @MainActor
    @Suite("Wide window")
    struct WideWindow {
        static let width: CGFloat = 820

        /// A hero's amount and trend stay centred, at the size they have on a phone.
        @Test func heroSectionWide() async {
            await assertComponentSnapshot(
                HeroSection(icon: nil, title: "Spending", showsIcon: false, primaryAmount: 284_000,
                            primaryCurrency: "KZT", subtitle: "September against August") {
                    TrendBadge(direction: .up, changePercent: 12.4)
                },
                width: Self.width,
                appearances: [.light]
            )
        }

        /// The cards of a picker keep their width; more of them show.
        @Test func snapCardPickerWide() async {
            await assertComponentSnapshot(
                SnapCardPicker(["Kaspi Gold", "Cash", "Deposit"], id: \.self, selection: .constant("Kaspi Gold")) { name, isSelected, select in
                    SelectableBalanceCard(iconSource: .sfSymbol("creditcard.fill"), title: name, amount: 1_284_500,
                                          currency: "KZT", isSelected: isSelected, action: select)
                },
                width: Self.width,
                appearances: [.light]
            )
        }

        /// Four figures share the width evenly.
        @Test func statsStripWide() async {
            await assertComponentSnapshot(
                StatsStrip(items: [
                    .init(value: "42", title: "days outdoors"),
                    .init(value: "17", title: "trips"),
                    .init(value: "384", title: "km"),
                    .init(value: "9", title: "catches"),
                ]),
                width: Self.width,
                appearances: [.light]
            )
        }
    }
}
