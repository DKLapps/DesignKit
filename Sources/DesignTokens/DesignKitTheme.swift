//
//  DesignKitTheme.swift
//  DesignKit
//
//  Per-app brand values. DesignKit is shared by several apps (Tenra, Dalada, Platina); the
//  tokens stay common, the brand accent is the host app's choice.
//

import SwiftUI

public enum DesignKitTheme {
    /// Brand accent behind `AppColors.accent` — interactive tint, primary CTA,
    /// selection, onboarding glow. Default: system indigo (Tenra).
    ///
    /// Set it once, first thing in `App.init()`, before any view renders:
    /// ```swift
    /// init() {
    ///     DesignKitTheme.accent = .green
    ///     DesignKitFonts.registerIfNeeded()
    /// }
    /// ```
    /// Also set the asset-catalog `AccentColor` to the same colour: it drives
    /// system chrome (active tab tint, default buttons, text cursor) that never
    /// reads `AppColors`.
    nonisolated(unsafe) public static var accent: Color = .indigo

    /// How the app's surfaces draw (8.12.0): `.glass` (Liquid Glass, the default: Tenra) or
    /// `.fill`, a grey card on the white page with no glass (Platina, Dalada). It reaches every
    /// `cardStyle()` card and what is built on it (`FormSection`, `CardList`, the cards), filter
    /// chips, tiles, an `Icon`'s glass plate and `MessageBanner`; buttons and floating chrome stay
    /// glass (`SurfaceStyle`).
    ///
    /// Set it once, next to the accent, before any view renders:
    /// ```swift
    /// init() {
    ///     DesignKitTheme.accent = .teal
    ///     DesignKitTheme.surface = .fill
    /// }
    /// ```
    /// A subtree can differ with `.surfaceStyle(_:)`.
    nonisolated(unsafe) public static var surface: SurfaceStyle = .glass

    /// The icons every symbol draws with (8.29.0): `.phosphor` (the default since 9.0.0), the
    /// Phosphor set DesignKit carries, or `.apple` (SF Symbols). Names stay Apple's in code and
    /// data; what DesignKit draws by name (its components, `Image(symbol:)`, `Label(_:symbol:)`)
    /// is Phosphor's pair for it, or Apple's symbol where Phosphor has none.
    ///
    /// Phosphor draws only in a target that links the `DesignKitPhosphor` product (the app and
    /// each extension that shows symbols: widgets, a Live Activity); a target that does not link
    /// it draws Apple's symbols whatever this says. To keep Apple's, set it once, next to the
    /// accent, before any view renders, and in each extension's entry point too:
    /// ```swift
    /// init() {
    ///     DesignKitTheme.accent = .teal
    ///     DesignKitTheme.symbols = .apple
    /// }
    /// ```
    nonisolated(unsafe) public static var symbols: SymbolSet = .phosphor

    /// How much larger every `AppTypography` style is on a Mac running the iPad app (9.14.0):
    /// `1` (the default) keeps a phone's sizes, which the Mac draws at 77 %, so an 18 pt body
    /// reads as 14 pt; `1.25` gives a body of about 17 pt on the Mac's screen. A phone and an
    /// iPad never read it (an iPad grows by `.largeScreenTypeSize()`).
    ///
    /// Set it once, next to the accent:
    /// ```swift
    /// init() {
    ///     DesignKitTheme.accent = .teal
    ///     DesignKitTheme.macTextScale = 1.25
    /// }
    /// ```
    nonisolated(unsafe) public static var macTextScale: CGFloat = 1

    /// How dark `AppColors.Text.secondary` is (9.23.0): `.system` (the default), the system's grey,
    /// 3.4:1 on white, or `.readable`, the same grey a step darker in light mode, 4.5:1 on the page
    /// and on a grey card, on a light page of a picture's colour (`.pagePalette(_:)`) too. Dark mode
    /// is the same in both.
    ///
    /// Set it once, next to the accent, before any view renders, and in each extension:
    /// ```swift
    /// init() {
    ///     DesignKitTheme.accent = .teal
    ///     DesignKitTheme.secondaryText = .readable
    /// }
    /// ```
    nonisolated(unsafe) public static var secondaryText: SecondaryTextTone = .system

    /// What the app's character, `ParticleCreature`, is made of (9.18.0): `.drop` (the default), a
    /// drop of glass, `.slime` (Platina), `.aquarium`, `.spark`, or `.particles`, the sphere of
    /// particles it was before. Everything else about it stays: the moods, the face, the
    /// gestures, the words, what it wears, and its tab icon follows (`CreatureTabLabel`).
    ///
    /// Set it once, next to the accent, before any view renders, and in each extension that
    /// shows the character. A subtree can differ with `.creatureBody(_:)`.
    nonisolated(unsafe) public static var creature: CreatureBody = .drop
}

/// How dark DesignKit's secondary text is (9.23.0): `DesignKitTheme.secondaryText`.
public enum SecondaryTextTone: Hashable, Sendable {
    /// The system's grey.
    case system
    /// At least 4.5:1 in light mode too.
    case readable
}
