//
//  Image+Symbol.swift
//  DesignKit
//
//  A symbol by Apple's name, drawn in the app's set (8.29.0): Phosphor's pair under
//  `DesignKitTheme.symbols = .phosphor`, Apple's symbol otherwise (DesignKitSymbols.resolve).
//  The same image as `Image(systemName:)` gives: it scales with the font, takes its weight, and
//  takes `.symbolVariant`, `.symbolEffect` and `.foregroundStyle`.
//

import SwiftUI
import UIKit
import DesignTokens

public extension Image {
    /// `Image(systemName:)` in the app's symbol set, or in `set` (to show both side by side).
    /// A name in `DesignKitSymbols.images` draws the app's own picture (9.12.0), in its colours.
    nonisolated init(symbol name: String, in set: SymbolSet = DesignKitTheme.symbols) {
        if let bundle = DesignKitSymbols.images[name] {
            self.init(name, bundle: bundle)
            return
        }
        switch DesignKitSymbols.resolve(name, in: set) {
        case .system(let system):
            self.init(systemName: system)
        case .custom(let custom):
            self.init(custom, bundle: DesignKitSymbols.bundle)
        }
    }
}

public extension UIImage {
    /// `UIImage(systemName:withConfiguration:)` in the app's symbol set.
    static func symbol(_ name: String, withConfiguration configuration: UIImage.Configuration? = nil) -> UIImage? {
        if let bundle = DesignKitSymbols.images[name] {
            return UIImage(named: name, in: bundle, with: configuration)
        }
        switch DesignKitSymbols.resolve(name) {
        case .system(let system):
            return UIImage(systemName: system, withConfiguration: configuration) // design-lint:ignore the system's symbol, by design
        case .custom(let custom):
            return UIImage(named: custom, in: DesignKitSymbols.bundle, with: configuration)
        }
    }
}
