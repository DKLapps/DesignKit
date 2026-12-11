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
import DesignKitPhosphor

/// On the main actor and one at a time: two tests set `DesignKitTheme.symbols`, a global.
@MainActor
@Suite("DesignKit symbols", .serialized)
struct DesignKitSymbolsTests {

    /// 9.0.0: an app draws Phosphor unless it sets `.apple` (the tests that change the set put
    /// it back).
    @Test func phosphorIsTheDefault() {
        #expect(DesignKitTheme.symbols == .phosphor)
        #expect(DesignKitSymbols.resolve("heart") == .custom("ph.heart"))
    }

    @Test func appleKeepsTheName() {
        #expect(DesignKitSymbols.resolve("heart.fill", in: .apple) == .system("heart.fill"))
        #expect(DesignKitSymbols.resolve("gearshape", in: .apple) == .system("gearshape"))
    }

    @Test func phosphorFindsOutlineAndFill() {
        #expect(DesignKitSymbols.resolve("heart", in: .phosphor) == .custom("ph.heart"))
        #expect(DesignKitSymbols.resolve("heart.fill", in: .phosphor) == .custom("ph.heart.fill"))
        #expect(DesignKitSymbols.resolve("gearshape", in: .phosphor) == .custom("ph.gear-six"))
    }

    /// Apple draws these solid and has no `.fill` of them: Phosphor's fill stands in (8.33.0).
    @Test func solidAppleNamesTakeTheFill() {
        #expect(DesignKitSymbols.resolve("fork.knife", in: .phosphor) == .custom("ph.fork-knife.fill"))
        #expect(DesignKitSymbols.resolve("airplane", in: .phosphor) == .custom("ph.airplane.fill"))
        #expect(DesignKitSymbols.resolve("sparkles", in: .phosphor) == .custom("ph.sparkle.fill"))
        #expect(DesignKitSymbols.resolve("figure.walk", in: .phosphor) == .custom("ph.person-simple-walk.fill"))
        #expect(DesignKitSymbols.resolve("car", in: .phosphor) == .custom("ph.car"))
    }

    @Test func unknownNameStaysApple() {
        #expect(DesignKitSymbols.resolve("not.a.symbol", in: .phosphor) == .system("not.a.symbol"))
        #expect(DesignKitSymbols.resolve("", in: .phosphor) == .system(""))
    }

    @Test func nullPairStaysApple() {
        #expect(DesignKitSymbols.resolve("wifi", in: .phosphor) == .system("wifi"))
        #expect(DesignKitSymbols.resolve("wifi.fill", in: .phosphor) == .system("wifi.fill"))
    }

    /// The catalog is its own product (8.30.0); DesignKitSymbols finds its bundle by name.
    @Test func catalogIsFoundByName() {
        #expect(DesignKitSymbols.isCatalogLinked, "\(DesignKitSymbols.catalogName) not found")
        #expect(DesignKitSymbols.bundle.bundleURL.standardizedFileURL.resolvingSymlinksInPath()
                == DesignKitPhosphor.bundle.bundleURL.standardizedFileURL.resolvingSymlinksInPath())
    }

    /// A target without the `DesignKitPhosphor` product draws Apple's symbols under `.phosphor`.
    @Test func missingCatalogStaysApple() {
        #expect(DesignKitSymbols.resolve("heart", in: .phosphor, catalogLinked: false) == .system("heart"))
        #expect(DesignKitSymbols.resolve("gearshape", in: .phosphor, catalogLinked: false) == .system("gearshape"))
        #expect(DesignKitSymbols.resolve("heart", in: .phosphor, catalogLinked: true) == .custom("ph.heart"))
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

    /// A shipped set draws five weights of an outline and one of a fill (build_symbols.py);
    /// iOS takes the nearest for the rest. Full templates of the same icons, all 27 variants,
    /// must draw the same at every weight and scale.
    @Test func reducedSetsDrawLikeFullTemplates() throws {
        let fixtures = try #require(Fixtures.bundle, "DesignKit_DesignSupportTests.bundle not found: \(Fixtures.searched)")
        let weights: [(String, Font.Weight)] = [
            ("ultraLight", .ultraLight), ("thin", .thin), ("light", .light), ("regular", .regular),
            ("medium", .medium), ("semibold", .semibold), ("bold", .bold), ("heavy", .heavy), ("black", .black),
        ]
        let scales: [(String, Image.Scale)] = [("small", .small), ("medium", .medium), ("large", .large)]
        func png(_ image: Image, _ weight: Font.Weight, _ scale: Image.Scale) -> Data? {
            ImageRenderer(content: image.font(.system(size: 22, weight: weight)).imageScale(scale))
                .uiImage?.pngData()
        }
        var differ: [String] = []
        var compared = 0
        for icon in ["export", "gear-six", "heart"] {
            for suffix in ["", ".fill"] {
                for (weightName, weight) in weights {
                    for (scaleName, scale) in scales {
                        let shipped = png(Image("ph.\(icon)\(suffix)", bundle: DesignKitSymbols.bundle), weight, scale)
                        let full = png(Image("full.\(icon)\(suffix)", bundle: fixtures), weight, scale)
                        compared += 1
                        if shipped == nil || full == nil || shipped != full {
                            differ.append("\(icon)\(suffix) \(weightName) \(scaleName)")
                        }
                    }
                }
            }
        }
        #expect(compared == 162)
        #expect(differ.isEmpty, "\(differ.count) of \(compared) differ: \(differ)")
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

/// DesignSupportTests' resource bundle (Fixtures.xcassets), found by name: `Bundle.module` would
/// be ambiguous here, DesignSupport's own being visible through `@testable import`.
private enum Fixtures {
    private final class Marker {}
    static let name = "DesignKit_DesignSupportTests.bundle"

    static var places: [URL] {
        let here = Bundle(for: Marker.self)
        let roots = [here.resourceURL, here.bundleURL, here.bundleURL.deletingLastPathComponent(),
                     Bundle.main.resourceURL, Bundle.main.bundleURL]
        return roots.compactMap { $0?.appendingPathComponent(name) }
    }

    static let bundle: Bundle? = places.lazy.compactMap { Bundle(url: $0) }.first
        ?? (Bundle.allBundles + Bundle.allFrameworks).first { $0.bundleURL.lastPathComponent == name }

    static var searched: String { places.map(\.path).joined(separator: ", ") }
}
