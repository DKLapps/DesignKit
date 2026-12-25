//
//  CardsSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  Home-screen cards, stat cards, entity rows, the filter carousel.
//

import SwiftUI
import Testing
import DesignTokens
import DesignSupport
import DesignComponents

extension ComponentSnapshots {
    @MainActor
    @Suite("Cards")
    struct Cards {
        /// The wow plan's stack (9.6.0): three cards by their top edges, then one lifted.
        @Test func cardStack() async {
            struct Account: Identifiable { let id: Int; let color: Color }
            let accounts = [Account(id: 0, color: .red), Account(id: 1, color: .green), Account(id: 2, color: .indigo)]
            let card = { (account: Account) in
                RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous).fill(account.color)
            }
            await assertComponentSnapshot(
                CardStack(accounts, selection: .constant(nil), card: card),
                named: "stack",
                appearances: [.light, .dark]
            )
            await assertComponentSnapshot(
                CardStack(accounts, selection: .constant(1), card: card),
                named: "lifted"
            )
            await assertComponentSnapshot(CardStackSkeleton(), named: "skeleton")
        }

        /// An account in its logo's colour (9.25.0): invented banks with logos (GalleryLogos; one on
        /// white), a symbol with a yellow of its own and black text, the card under another one.
        @Test func walletCard() async {
            for brand in ["Cloudy", "Leafnote", "Reelio"] {
                _ = await DominantColorExtractor.accentColor(forBrand: brand)
            }
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.md) {
                    WalletCard(title: "Everyday", iconSource: .brandService("Cloudy"), amount: 412_300,
                               currency: "KZT", caption: "Tenge")
                        .frame(height: CardStackMetrics.cardHeight)
                    WalletCard(title: "Travel", iconSource: .sfSymbol("banknote.fill"), amount: 1_250.5,
                               currency: "USD", caption: "US dollar", tint: .yellow)
                        .frame(height: CardStackMetrics.cardHeight)
                },
                named: "whole",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                CardStack(["Cloudy", "Leafnote", "Reelio"].map { CardsSample.Bank(id: $0) }, onOpen: { _ in }) { bank in
                    WalletCard(title: bank.id, iconSource: .brandService(bank.id), amount: 1_884_500,
                               currency: "KZT", caption: "Tenge",
                               layout: bank.id == "Reelio" ? .whole : .covered)
                },
                named: "stack",
                appearances: [.light, .dark, .largeText]
            )
        }

        @Test func financeCards() async {
            await assertComponentSnapshot(
                FinanceCard(title: "Accounts", isEmpty: false, emptyTitle: "No accounts", subtitle: "3 accounts") {
                    RedactableAmount(amount: 1_884_500, currency: "KZT", isLoading: false)
                } trailing: {
                    HStack(spacing: -AppSpacing.sm) {
                        ForEach(CardsSample.accountIcons) { icon in
                            Icon(
                                source: .sfSymbol(icon.symbol),
                                style: .circle(size: AppIconSize.xxl, tint: .monochrome(.white), backgroundColor: icon.color)
                            )
                            .overlay(Circle().strokeBorder(AppColors.Background.page, lineWidth: 2))
                        }
                    }
                },
                named: "financeCard",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                EmptyCard(sectionTitle: "Loans", emptyTitle: "No active loans"),
                named: "emptyCard",
                appearances: [.light, .dark, .largeText]
            )
        }

        @Test func statCards() async {
            // One card per snapshot, at the width each has in a two-column grid.
            await assertComponentSnapshot(
                InsightsStatCard(
                    title: "Income",
                    amount: 640_000,
                    currency: "KZT",
                    color: SampleColors.income,
                    previous: 580_000,
                    upIsGood: true
                ),
                named: "income",
                width: 174
            )
            await assertComponentSnapshot(
                InsightsStatCard(
                    title: "Expenses",
                    amount: 921_300,
                    currency: "KZT",
                    color: AppColors.Text.primary,
                    previous: 870_000,
                    upIsGood: false
                ) {
                    ProportionBar(
                        ratio: 0.7,
                        leftColor: AppColors.Status.negative,
                        rightColor: SurfaceStyle.glass.containerStrong,
                        height: 6,
                        animatesOnAppear: false
                    )
                    .padding(.top, AppSpacing.xxs)
                },
                named: "expenses",
                width: 174
            )
        }

        @Test func entityRowsAndFilters() async {
            await assertComponentSnapshot(
                // AmountRow with an amount and a caption (InsightEntityRow before 2.1).
                AmountRow(
                    "Streaming",
                    subtitle: "3 services",
                    leading: .icon(.sfSymbol("tv.fill")),
                    value: .amount(12_900, caption: "per month"),
                    currency: "KZT"
                )
                .cardContentPadding()
                .cardStyle(),
                named: "row",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                UniversalCarousel(config: .filter) {
                    UniversalFilterButton(title: "Week", onTap: {})
                    UniversalFilterButton(title: "Month", isSelected: true, onTap: {})
                    UniversalFilterButton(title: "Year", showChevron: false, onTap: {})
                }
                .frame(maxWidth: .infinity, alignment: .leading),
                named: "filters",
                appearances: [.light, .dark, .largeText]
            )
        }

        /// A FormSection of other rows (`FormSection(style: .glass)` in 5.0, `ListCard` in
        /// 4.14.0): items under a title, details without one; the dividers its own (8.0.0).
        /// One glass card per snapshot.
        @Test func listCards() async {
            await assertComponentSnapshot(
                FormSection(header: "Payments") {
                    ItemRow("Coffee House", meta: [MetaLine([.text("Cafés · 08:40")])], leading: .symbol("cup.and.saucer.fill"))
                    ItemRow("Magnum", meta: [MetaLine([.text("Groceries · 12:15")])], leading: .symbol("cart.fill"))
                },
                named: "items",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                FormSection {
                    UniversalRow("Amount", config: .info, accessory: .info("12 000 ₸"))
                    UniversalRow("Date", config: .info, accessory: .info("15 October"))
                },
                named: "details",
                appearances: [.light, .dark, .largeText]
            )
        }
    }
}

private enum CardsSample {
    struct Bank: Identifiable {
        let id: String
    }

    struct AccountIcon: Identifiable {
        let symbol: String
        let color: Color
        var id: String { symbol }
    }

    static let accountIcons = [
        AccountIcon(symbol: "creditcard.fill", color: AppColors.accent),
        AccountIcon(symbol: "banknote.fill", color: AppColors.Status.positive),
        AccountIcon(symbol: "wallet.bifold.fill", color: AppColors.Status.warning),
    ]
}
