//
//  DesignKitPhosphor.swift
//  DesignKit
//
//  The Phosphor symbol catalog (Resources/Symbols.xcassets, written by scripts/build_symbols.py),
//  a product of its own since 8.30.0: only the targets that link it carry its ~21 MB. An app that
//  sets `DesignKitTheme.symbols = .phosphor` adds the `DesignKitPhosphor` product to its app
//  target and to each extension that sets it; `DesignKitSymbols` (DesignSupport) finds this
//  bundle by name, so no code has to import this module.
//

import Foundation

public enum DesignKitPhosphor {
    /// The catalog's resource bundle (`DesignKit_DesignKitPhosphor.bundle`).
    public static let bundle: Bundle = .module
}
