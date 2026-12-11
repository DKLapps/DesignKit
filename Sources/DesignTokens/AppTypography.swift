//
//  AppTypography.swift
//  Tenra
//
//  Typography tokens using Inter variable font.
//

import SwiftUI

// MARK: - Inter Font Helper

/// Centralizes Inter variable font family name (as registered in UIAppFonts).
/// Weight axis (wght 100–900) is set via .weight() modifier.
/// Optical size axis (opsz) is set automatically from pointSize.
/// Verify with: UIFont.fontNames(forFamilyName: "Inter")
public enum AppInterFont {
    public static let family = "Inter"
}

// MARK: - Typography System

/// Консистентная система типографики с уровнями.
/// Использует Inter variable font (Google Fonts, SIL OFL) с Dynamic Type.
/// Ось opsz применяется автоматически — iOS передаёт pointSize как значение opsz.
/// Веса задаются через .weight(), который маппируется на ось wght (100–900).
public enum AppTypography {
    /// Font family name for use in `Font.custom()` calls outside the design system
    /// (e.g., AmountInputView's dynamic font sizing).
    public static let fontFamily = AppInterFont.family

    // MARK: Display

    /// Display — the one number a screen is about, in a hero (72pt semibold, scales with
    /// largeTitle; 4.2.0): `ScoreGaugeCard(style: .hero)`'s score. Not for titles.
    public static let display = Font.custom(AppInterFont.family, size: 72, relativeTo: .largeTitle).weight(.semibold)

    // MARK: Headers

    /// H1 - Screen titles (34pt bold, scales with largeTitle)
    public static let h1 = Font.custom(AppInterFont.family, size: 34, relativeTo: .largeTitle).weight(.bold)

    /// H2 - Major section titles (28pt semibold, scales with title)
    public static let h2 = Font.custom(AppInterFont.family, size: 28, relativeTo: .title).weight(.semibold)

    /// H3 - Card headers, modal titles (24pt semibold, scales with title2)
    public static let h3 = Font.custom(AppInterFont.family, size: 24, relativeTo: .title2).weight(.semibold)

    /// H4 - Row titles, list item headers (20pt semibold, scales with title3)
    public static let h4 = Font.custom(AppInterFont.family, size: 20, relativeTo: .title3).weight(.semibold)

    // MARK: Body Text

    /// Body Emphasis — акцентированный body (18pt medium).
    /// Отличается от `body` ВЕСОМ (medium vs regular), не размером.
    /// Используй для: названия строк, лейблы кнопок, section subheaders.
    public static let bodyEmphasis = Font.custom(AppInterFont.family, size: 18, relativeTo: .body).weight(.semibold)

    /// Body - Default text (18pt regular, scales with body)
    public static let body = Font.custom(AppInterFont.family, size: 18, relativeTo: .body).weight(.regular)

    /// Body Small - Secondary text (16pt regular, scales with subheadline)
    public static let bodySmall = Font.custom(AppInterFont.family, size: 16, relativeTo: .subheadline).weight(.regular)

    // MARK: Captions

    /// Caption - Helper text, timestamps, metadata (14pt regular, scales with caption)
    public static let caption = Font.custom(AppInterFont.family, size: 14, relativeTo: .caption).weight(.regular)

    /// Caption 2 - Very small text (12pt regular, scales with caption2).
    /// Примечание: системный iOS caption2 = 11pt; наши 12pt намеренно выше минимума.
    /// Применяй только для не-критичного декоративного текста (бейджи, мета-информация).
    public static let caption2 = Font.custom(AppInterFont.family, size: 12, relativeTo: .caption2).weight(.regular)

    // MARK: Numbers

    /// The font of amounts and other figures: amounts (`FormattedAmountText`, the amount
    /// input), trend percentages and chart readouts go through it, so their figures are styled
    /// in one place.
    ///
    /// Proportional figures, Inter's own (3.4.0). From 1.8.0 to 3.3.0 this was tabular
    /// (`.monospacedDigit()`): every digit as wide as the others, which made amounts read as
    /// a monospaced font; the owner asked for the amounts as they were before. A counter that
    /// must keep its width while it changes (`StatTile`, a stepper row, a clock) uses
    /// `.monospacedDigit()` itself.
    ///
    /// ```swift
    /// Text(count, format: .number).font(AppTypography.numbers(AppTypography.h3))
    /// ```
    public static func numbers(_ font: Font) -> Font {
        font
    }

}

// MARK: - Larger type on a large screen

/// How much larger the type is on a large screen (vNext): the steps of Dynamic Type that
/// `.largeScreenTypeSize()` adds to the person's own setting.
///
/// The text styles are a phone's sizes; on an iPad the same 18 pt body reads small at arm's
/// length, and a Mac draws an iPad app at 77 %, so its body is about 14 pt in a large window.
public enum LargeScreenTypeSize {
    /// On a page regular in both directions: an iPad in full screen or a wide split.
    public static let padSteps = 1
    /// On a Mac running the iPad app ("Designed for iPad") or a Mac Catalyst app.
    public static let macSteps = 2

    /// `base` moved up by `steps`, at most to the largest accessibility size.
    public static func size(_ base: DynamicTypeSize, steps: Int) -> DynamicTypeSize {
        let sizes = DynamicTypeSize.allCases
        guard steps > 0, let index = sizes.firstIndex(of: base) else { return base }
        return sizes[min(index + steps, sizes.count - 1)]
    }

    /// Whether this process is an iPad or iPhone app drawn on a Mac.
    public static var isOnMac: Bool {
        ProcessInfo.processInfo.isiOSAppOnMac || ProcessInfo.processInfo.isMacCatalystApp
    }
}

public extension View {
    /// Larger type on an iPad and a Mac (vNext): one step of Dynamic Type more on a page that is
    /// regular in both directions, two on a Mac; a phone, a narrow split and Slide Over keep the
    /// person's size. Every `AppTypography` style scales with it, so the whole app grows.
    ///
    /// Apply once, at the root of the app's main screens (the `TabView`), so its sheets and
    /// pushed screens get it too; applied twice it adds twice.
    ///
    /// ```swift
    /// TabView { … }
    ///     .tabViewStyle(.sidebarAdaptable)
    ///     .largeScreenTypeSize()
    /// ```
    func largeScreenTypeSize(
        padSteps: Int = LargeScreenTypeSize.padSteps,
        macSteps: Int = LargeScreenTypeSize.macSteps
    ) -> some View {
        modifier(LargeScreenTypeSizeModifier(padSteps: padSteps, macSteps: macSteps))
    }
}

private struct LargeScreenTypeSizeModifier: ViewModifier {
    let padSteps: Int
    let macSteps: Int

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        content.dynamicTypeSize(LargeScreenTypeSize.size(dynamicTypeSize, steps: steps))
    }

    /// An iPhone in landscape is regular wide but compact tall: it keeps its size.
    private var steps: Int {
        guard horizontalSizeClass == .regular, verticalSizeClass == .regular else { return 0 }
        return LargeScreenTypeSize.isOnMac ? macSteps : padSteps
    }
}
