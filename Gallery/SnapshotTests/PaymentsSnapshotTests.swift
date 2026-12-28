//
//  PaymentsSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  Money moving (9.17.0): PaymentCard in its states, SpendPaceChart on track, too fast and over
//  the limit, SlideToConfirm before and after; (9.19.0) TransferRoute, QuickAmountChips,
//  SplitEditor, UpcomingPayments and ReceiptCard. One card per snapshot.
//

import Foundation
import SwiftUI
import Testing
import DesignTokens
import DesignSupport
import DesignComponents

extension ComponentSnapshots {
    @MainActor
    @Suite("Payments")
    struct Payments {
        private static let details = PaymentCardDetails(number: "4400430212344417", expiry: "08/29", cvv: "381",
                                                         holder: "Aigerim Sadykova")

        @Test func paymentCards() async {
            await assertComponentSnapshot(
                PaymentCard(title: "Everyday", lastDigits: "4417", network: "VISA", tint: .indigo),
                named: "active",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                PaymentCard(title: "Everyday", lastDigits: "4417", network: "VISA", tint: .indigo, state: .frozen),
                named: "frozen",
                appearances: [.light, .dark]
            )
            await assertComponentSnapshot(
                PaymentCard(title: "Travel", lastDigits: "0932", network: "Mastercard", tint: .green, state: .locked),
                named: "locked",
                appearances: [.light, .dark]
            )
            await assertComponentSnapshot(
                PaymentCard(title: "Online", lastDigits: "4417", network: "VISA", tint: .red,
                            details: Self.details, isRevealed: true),
                named: "revealed",
                appearances: [.light, .dark]
            )
        }

        /// A month of 31 days with 800 000 to spend.
        private static func spent(days: Int, perDay: Double) -> [Double] {
            (1...days).map { Double($0) * perDay }
        }

        @Test func spendPaceCharts() async {
            await assertComponentSnapshot(
                SpendPaceChart(spent: Self.spent(days: 12, perDay: 20_000), limit: 800_000, days: 31,
                               currency: "KZT", title: "December"),
                named: "onTrack",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                SpendPaceChart(spent: Self.spent(days: 12, perDay: 34_000), limit: 800_000, days: 31,
                               currency: "KZT", title: "December"),
                named: "tooFast",
                appearances: [.light, .dark]
            )
            await assertComponentSnapshot(
                SpendPaceChart(spent: Self.spent(days: 24, perDay: 40_000), limit: 800_000, days: 31,
                               currency: "KZT", title: "December"),
                named: "over",
                appearances: [.light, .dark]
            )
        }

        @Test func slideToConfirm() async {
            await assertComponentSnapshot(
                SlideToConfirm("Slide to pay", isConfirmed: .constant(false)),
                named: "idle",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                SlideToConfirm("Slide to pay", confirmedTitle: "Paid", isConfirmed: .constant(true)),
                named: "confirmed",
                appearances: [.light, .dark]
            )
            await assertComponentSnapshot(
                SlideToConfirm("Slide to pay", isConfirmed: .constant(false)).disabled(true),
                named: "disabled",
                appearances: [.light, .dark]
            )
        }
        // MARK: Transfers, splits, payments ahead, receipts

        @Test func transferRoutes() async {
            await assertComponentSnapshot(
                TransferRoute(from: .init(title: "Kaspi Gold", iconSource: .sfSymbol("creditcard.fill"),
                                          amount: 412_300, currency: "KZT"),
                              to: .init(title: "Savings", iconSource: .sfSymbol("banknote.fill"),
                                        amount: 1_250_000, currency: "KZT"),
                              onSwap: {}),
                named: "accounts",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                TransferRoute(from: .init(title: "Kaspi Gold", iconSource: .sfSymbol("creditcard.fill"),
                                          amount: 412_300, currency: "KZT"),
                              to: .init(title: "Dana Akhmetova", caption: "Halyk •• 0932")),
                named: "person",
                appearances: [.light, .dark]
            )
        }

        /// Both ends as buttons that pick another account (9.25.0).
        @Test func transferRoutePicks() async {
            await assertComponentSnapshot(
                TransferRoute(from: .init(title: "Kaspi Gold", iconSource: .sfSymbol("creditcard.fill"),
                                          amount: 412_300, currency: "KZT"),
                              to: .init(title: "Savings for the house", iconSource: .sfSymbol("banknote.fill"),
                                        amount: 1_250_000, currency: "KZT"),
                              onSwap: {}, onSelectFrom: {}, onSelectTo: {}),
                appearances: [.light, .dark, .largeText]
            )
        }

        /// The swap button on its own (9.28.0), for ends one above the other and side by side.
        @Test func transferSwapButtons() async {
            await assertComponentSnapshot(
                HStack(spacing: AppSpacing.lg) {
                    TransferSwapButton {}
                    TransferSwapButton(axis: .horizontal) {}
                },
                appearances: [.light, .dark]
            )
        }

        @Test func quickAmountChips() async {
            await assertComponentSnapshot(
                QuickAmountChips([5_000, 10_000, 20_000], currency: "KZT", maximum: 12_000, selection: 10_000) { _ in },
                appearances: [.light, .dark, .largeText]
            )
        }

        @Test func splitEditors() async {
            await assertComponentSnapshot(
                SplitEditor(total: 12_400, currency: "KZT", participants: .constant([
                    SplitParticipant(id: "you", name: "You", caption: "Paid", amount: 4_134),
                    SplitParticipant(id: "alex", name: "Alex Kim", caption: "Owes you", amount: 4_133),
                    SplitParticipant(id: "dana", name: "Dana Akhmetova", caption: "Owes you", amount: 4_133),
                ]), mode: .constant(.equal), fractionDigits: 0),
                named: "equal",
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(
                SplitEditor(total: 12_400, currency: "KZT", participants: .constant([
                    SplitParticipant(id: "you", name: "You", caption: "Paid", amount: 5_000),
                    SplitParticipant(id: "alex", name: "Alex Kim", caption: "Owes you", amount: 4_000),
                    SplitParticipant(id: "dana", name: "Dana Akhmetova", caption: "Owes you", amount: 2_000),
                ]), mode: .constant(.amount), step: 500, fractionDigits: 0),
                named: "byAmount",
                appearances: [.light, .dark]
            )
        }

        private static func day(_ day: Int, hour: Int = 9) -> Date {
            Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour)) ?? Date()
        }

        @Test func upcomingPayments() async {
            await assertComponentSnapshot(
                UpcomingPayments([
                    UpcomingPayment(id: "tv", title: "Streaming", caption: "Monthly", iconSource: .sfSymbol("play.tv.fill"),
                                    amount: 4_990, currency: "KZT", date: Self.day(22), isPaid: true),
                    UpcomingPayment(id: "music", title: "Music", caption: "Monthly", iconSource: .sfSymbol("music.note"),
                                    amount: 1_490, currency: "KZT", date: Self.day(22, hour: 12)),
                    UpcomingPayment(id: "rent", title: "Rent", caption: "Kaspi Gold •• 4417",
                                    iconSource: .sfSymbol("house.fill"), amount: 250_000, currency: "KZT", date: Self.day(24)),
                ], today: Self.day(22, hour: 0)),
                appearances: [.light, .dark, .largeText]
            )
        }

        @Test func receiptCard() async {
            await assertComponentSnapshot(
                ReceiptCard(title: "Magnum", subtitle: "23 December, 18:40", iconSource: .sfSymbol("cart.fill"),
                            items: [
                                .init(title: "Milk 3.2%", detail: "2 × 650 ₸", amount: 1_300),
                                .init(title: "Bread", amount: 320),
                                .init(title: "Coffee beans", amount: 2_930),
                            ],
                            total: 4_550, currency: "KZT", footer: "Paid with Kaspi Gold •• 4417"),
                appearances: [.light, .dark, .largeText]
            )
        }
    }
}
