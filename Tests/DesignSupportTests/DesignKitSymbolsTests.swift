//
//  DesignKitSymbolsTests.swift
//
//  An app passes Apple's symbol names; DesignKitSymbols decides what draws them. Under
//  `.phosphor` a name with a pair in Icons/phosphor/symbols.json is a custom symbol of the
//  package's catalog, its `.fill` the filled one; any other name stays Apple's symbol, so
//  nothing ever draws blank.
//

import Testing
import SwiftUI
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

    @Test func namesListEveryBaseOnce() {
        let names = DesignKitSymbols.names
        #expect(names.contains("heart"))
        #expect(names.contains("wifi"))
        #expect(!names.contains("heart.fill"))
        #expect(names == names.sorted())
        #expect(Set(names).count == names.count)
    }

    @Test func imageTakesAnExplicitSet() {
        #expect(DesignKitSymbols.resolve("heart", in: .phosphor) != DesignKitSymbols.resolve("heart", in: .apple))
        let explicit = ImageRenderer(content: Image(symbol: "heart", in: .phosphor).font(.title))
        let viaTheme: ImageRenderer<some View> = {
            let saved = DesignKitTheme.symbols
            DesignKitTheme.symbols = .phosphor
            defer { DesignKitTheme.symbols = saved }
            return ImageRenderer(content: Image(symbol: "heart").font(.title))
        }()
        #expect(explicit.uiImage?.pngData() != nil)
        #expect(explicit.uiImage?.pngData() == viaTheme.uiImage?.pngData())
    }

    @Test func uiImageFollowsTheSet() {
        let saved = DesignKitTheme.symbols
        defer { DesignKitTheme.symbols = saved }

        DesignKitTheme.symbols = .phosphor
        let phosphor = UIImage.symbol("heart")
        #expect(phosphor != nil)
        #expect(phosphor?.pngData() == UIImage(named: "ph.heart", in: DesignKitSymbols.bundle, with: nil)?.pngData())
        #expect(phosphor?.pngData() != UIImage(systemName: "heart")?.pngData())
        #expect(UIImage.symbol("not.a.symbol") == nil)

        DesignKitTheme.symbols = .apple
        let apple = UIImage.symbol("heart")
        #expect(apple != nil)
        #expect(apple?.pngData() == UIImage(systemName: "heart")?.pngData())
    }
}
