//
//  AmountEntryChangesTests.swift
//  DesignKit
//
//  9.29.0: what `AmountEntrySheet` asks about before it closes without saving.
//

import Testing
@testable import DesignComponents

@MainActor
@Suite("Unsaved changes of AmountEntrySheet")
struct AmountEntryChangesTests {
    private func hasChanges(_ amount: String, suggested: Double? = nil, note: String = "") -> Bool {
        AmountEntrySheet.hasChanges(amountText: amount, suggestedAmount: suggested, note: note)
    }

    @Test("Nothing typed, or a zero, is nothing to lose", arguments: ["", "0", "0.00"])
    func empty(amount: String) {
        #expect(!hasChanges(amount))
        #expect(!hasChanges(amount, note: "  \n"))
    }

    @Test("An amount or a note is")
    func typed() {
        #expect(hasChanges("1500"))
        #expect(hasChanges("", note: "for the holiday"))
    }

    @Test("The suggested amount as it stands is not, another one is")
    func suggested() {
        #expect(!hasChanges("50000", suggested: 50_000))
        #expect(!hasChanges("12.50", suggested: 12.5))
        #expect(!hasChanges("", suggested: 50_000))
        #expect(hasChanges("5000", suggested: 50_000))
    }
}
