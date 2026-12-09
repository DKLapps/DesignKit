//
//  DesignKitSymbolsTests.swift
//
//  An app passes Apple's symbol names; DesignKitSymbols decides what draws them. Under
//  `.phosphor` a name with a pair in Icons/phosphor/symbols.json is a custom symbol of the
//  package's catalog, its `.fill` the filled one; any other name stays Apple's symbol, so
//  nothing ever draws blank.
//

import Testing
import UIKit
import DesignTokens
@testable import DesignSupport

@Suite("DesignKit symbols")
struct DesignKitSymbolsTests {

    @Test func appleKeepsTheName() {
        #expect(DesignKitSymbols.resolve("heart.fill", in: .apple) == .system("heart.fill"))
        #expect(DesignKitSymbols.resolve("gearshape", in: .apple) == .system("gearshape"))
    }

    @Test func phosphorFindsOutlineAndFill() {
        #expect(DesignKitSymbols.resolve("heart", in: .phosphor) == .custom("ph.heart"))
        #expect(DesignKitSymbols.resolve("heart.fill", in: .phosphor) == .custom("ph.heart.fill"))
        #expect(DesignKitSymbols.resolve("gearshape", in: .phosphor) == .custom("ph.gear-six"))
    }

    @Test func unknownNameStaysApple() {
        #expect(DesignKitSymbols.resolve("not.a.symbol", in: .phosphor) == .system("not.a.symbol"))
        #expect(DesignKitSymbols.resolve("", in: .phosphor) == .system(""))
    }

    @Test func nullPairStaysApple() {
        #expect(DesignKitSymbols.resolve("wifi", in: .phosphor) == .system("wifi"))
        #expect(DesignKitSymbols.resolve("wifi.fill", in: .phosphor) == .system("wifi.fill"))
    }

    @Test func everyTableEntryIsInTheBundle() {
        let missing = Set(DesignKitSymbols.phosphor.values).sorted().filter { name in
            guard let image = UIImage(named: name, in: DesignKitSymbols.bundle, with: nil) else { return true }
            return !image.isSymbolImage
        }
        #expect(missing.isEmpty, "not in the catalog as symbols: \(missing.prefix(20))")
        #expect(DesignKitSymbols.phosphor.count > 1_000)
    }
}
