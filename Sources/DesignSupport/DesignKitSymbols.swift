//
//  DesignKitSymbols.swift
//  DesignKit
//
//  What draws a symbol asked for by Apple's name (8.29.0). Under `SymbolSet.phosphor` a name
//  with a pair in Icons/phosphor/symbols.json is a custom symbol of this module's catalog
//  (Resources/Symbols.xcassets, written by scripts/build_symbols.py): `ph.<Phosphor name>` for
//  the outline, `ph.<Phosphor name>.fill` for `<name>.fill`. Any other name, and every name
//  under `.apple`, stays Apple's symbol, so a symbol never draws blank.
//

import Foundation
import DesignTokens

public enum DesignKitSymbols {
    /// A symbol's drawing: Apple's by its name, or a custom symbol of `bundle` by its name.
    public enum Resolved: Equatable, Sendable {
        case system(String)
        case custom(String)
    }

    /// The bundle of the Phosphor catalog.
    public static let bundle: Bundle = .module

    /// Every Apple name the table knows, without `.fill`, in order: those with a Phosphor pair
    /// and those that stay Apple's (the Gallery's list of pairs).
    public static let names: [String] = (phosphor.keys.filter { !$0.hasSuffix(".fill") } + withoutPair).sorted()

    /// What draws `name` in `set` (the app's `DesignKitTheme.symbols` by default).
    public static func resolve(_ name: String, in set: SymbolSet = DesignKitTheme.symbols) -> Resolved {
        guard set == .phosphor, let custom = phosphor[name] else { return .system(name) }
        return .custom(custom)
    }
}
