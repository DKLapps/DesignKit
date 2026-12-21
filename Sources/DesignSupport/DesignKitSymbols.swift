//
//  DesignKitSymbols.swift
//  DesignKit
//
//  What draws a symbol asked for by Apple's name (8.29.0). Under `SymbolSet.phosphor` a name
//  with a pair in Icons/phosphor/symbols.json is a custom symbol of the Phosphor catalog
//  (the `DesignKitPhosphor` product, 8.30.0; written by scripts/build_symbols.py):
//  `ph.<Phosphor name>` for the outline, `ph.<Phosphor name>.fill` for `<name>.fill`. Any other
//  name, every name under `.apple`, and every name when the target does not link the catalog,
//  stays Apple's symbol, so a symbol never draws blank.
//

import Foundation
import os
import DesignTokens

public enum DesignKitSymbols {
    /// A symbol's drawing: Apple's by its name, or a custom symbol of `bundle` by its name.
    public enum Resolved: Equatable, Sendable {
        case system(String)
        case custom(String)
    }

    /// The bundle of the Phosphor catalog, `DesignKit_DesignKitPhosphor.bundle`, when the
    /// target links the `DesignKitPhosphor` product; `Bundle.main` otherwise (and then
    /// `resolve` never returns `.custom`).
    public static var bundle: Bundle { catalog ?? .main }

    /// Whether the target links the `DesignKitPhosphor` product, so `.phosphor` can draw it.
    public static var isCatalogLinked: Bool { catalog != nil }

    /// The catalog's bundle, found by name where SwiftPM's `Bundle.module` looks (the app's or
    /// extension's resources, this code's bundle, the test products' folder), then among the
    /// loaded bundles. DesignSupport cannot import the target above it, and an app should not
    /// need a second line next to `DesignKitTheme.symbols`.
    static let catalog: Bundle? = {
        let name = DesignKitSymbols.catalogName
        let here = Bundle(for: DesignKitSymbols.Marker.self)
        let roots: [URL?] = [Bundle.main.resourceURL, here.resourceURL, Bundle.main.bundleURL,
                             here.bundleURL, here.bundleURL.deletingLastPathComponent()]
        for case let root? in roots {
            if let bundle = Bundle(url: root.appendingPathComponent(name)) { return bundle }
        }
        return (Bundle.allBundles + Bundle.allFrameworks).first { bundle in
            bundle.bundleURL.lastPathComponent == name
        }
    }()

    static let catalogName = "DesignKit_DesignKitPhosphor.bundle"

    /// The app's own pictures, drawn where a symbol of the same name is asked for (9.12.0): a
    /// name here draws the image of that name in its bundle (an asset catalog's), in its own
    /// colours, at the size the symbol would take (`Icon` and every component make it
    /// resizable). For a mark that is a picture, not a glyph: Platina's trophy cups. Set once
    /// in `App.init()`, and in each extension that shows it:
    /// `DesignKitSymbols.images["trophy.gold"] = .main`.
    nonisolated(unsafe) public static var images: [String: Bundle] = [:]

    private final class Marker {}

    /// Logged once in a debug build: `.phosphor` is set but the catalog is not linked.
    private static let warnMissingCatalog: Void = {
        #if DEBUG
        Logger(subsystem: "DesignKit", category: "symbols").warning(
            "DesignKitTheme.symbols is .phosphor (the default since 9.0.0), but this target does not link the DesignKitPhosphor product: symbols stay Apple's. Link it, or set DesignKitTheme.symbols = .apple."
        )
        #endif
    }()

    /// Every Apple name the table knows, without `.fill`, in order: those with a Phosphor pair
    /// and those that stay Apple's (the Gallery's list of pairs).
    public static let names: [String] = (phosphor.keys.filter { !$0.hasSuffix(".fill") } + withoutPair).sorted()

    /// What draws `name` in `set` (the app's `DesignKitTheme.symbols` by default).
    public static func resolve(_ name: String, in set: SymbolSet = DesignKitTheme.symbols) -> Resolved {
        resolve(name, in: set, catalogLinked: isCatalogLinked)
    }

    static func resolve(_ name: String, in set: SymbolSet, catalogLinked: Bool) -> Resolved {
        guard set == .phosphor else { return .system(name) }
        guard catalogLinked else {
            _ = warnMissingCatalog
            return .system(name)
        }
        guard let custom = phosphor[name] else { return .system(name) }
        return .custom(custom)
    }
}
