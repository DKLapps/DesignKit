//
//  PagePalette+Photo.swift
//  DesignKit
//
//  The palette of a photo shown by key (9.23.0): the picture comes from the app's cache through
//  `DesignKitPhotoLoader`, as `RemotePhoto`'s does, so nothing is downloaded twice, and the answer
//  is kept, so a screen opened again has its colour from the first frame.
//

import SwiftUI
import UIKit
import DesignTokens

@MainActor
public extension PagePalette {
    /// The palette of the photo for `key`, without waiting: worked out before, or from the photo if
    /// the app holds it (`DesignKitPhotoLoader.cached`). For a state's first value.
    static func cached(key: String, colorScheme: ColorScheme) -> PagePalette? {
        if let known = PagePaletteCache.palettes[.init(key: key, isDark: colorScheme == .dark)] { return known }
        guard let picture = DesignKitPhotoLoader.cached?(key)?.cgImage else { return nil }
        return PagePaletteCache.keep(make(from: picture, colorScheme: colorScheme), key: key, colorScheme: colorScheme)
    }

    /// The palette of the photo for `key`, loaded from `url` the way `RemotePhoto` loads it; nil when
    /// there is no photo. Give it the key and the address the page's picture has. The colours are
    /// worked out off the main thread.
    static func load(key: String, url: URL?, colorScheme: ColorScheme) async -> PagePalette? {
        if let known = cached(key: key, colorScheme: colorScheme) { return known }
        guard let url, let picture = await DesignKitPhotoLoader.load(key: key, url: url)?.cgImage else { return nil }
        let palette = await Task.detached(priority: .userInitiated) {
            make(from: picture, colorScheme: colorScheme)
        }.value
        return PagePaletteCache.keep(palette, key: key, colorScheme: colorScheme)
    }
}

/// The palettes worked out so far: a few numbers each, for as long as the app runs.
@MainActor
private enum PagePaletteCache {
    struct Key: Hashable {
        let key: String
        let isDark: Bool
    }

    static var palettes: [Key: PagePalette] = [:]

    static func keep(_ palette: PagePalette?, key: String, colorScheme: ColorScheme) -> PagePalette? {
        if let palette { palettes[Key(key: key, isDark: colorScheme == .dark)] = palette }
        return palette
    }
}
