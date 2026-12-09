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

/// On the main actor and one at a time: two tests set `DesignKitTheme.symbols`, a global.
@MainActor
@Suite("DesignKit symbols", .serialized)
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
        func png(_ image: Image) -> Data? {
            ImageRenderer(content: image.font(.title)).uiImage?.pngData()
        }
        let explicit = png(Image(symbol: "heart", in: .phosphor))
        #expect(explicit != nil)
        #expect(explicit == png(Image("ph.heart", bundle: DesignKitSymbols.bundle)))
        #expect(explicit != png(Image(symbol: "heart", in: .apple)))
    }

    /// The `symbol:` controls with a literal title, as `migrate.py --rules symbols` writes them:
    /// a literal is a localized key, not ambiguous with a localized resource.
    @Test func symbolControlsTakeLiteralTitles() {
        let title = "Close"
        let views: [any View] = [
            Label("Edit", symbol: "pencil"),
            Label(title, symbol: "xmark"),
            Button("Delete", symbol: "trash", role: .destructive) {},
            Button(title, symbol: "xmark") {},
            Menu("More", symbol: "ellipsis") { Text("Item") },
            Toggle("Sounds", symbol: "bell", isOn: .constant(true)),
            ContentUnavailableView("No trips", symbol: "map"),
            TabView(selection: .constant(0)) { Tab("Home", symbol: "house", value: 0) { Text("Home") } },
        ]
        #expect(views.count == 8)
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
