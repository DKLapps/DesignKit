//
//  PaymentsSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  Money moving (9.17.0): PaymentCard in its states, SpendPaceChart on track, too fast and over
//  the limit, SlideToConfirm before and after. One card per snapshot.
//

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
    }
}
