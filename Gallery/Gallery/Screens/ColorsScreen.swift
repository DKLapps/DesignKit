//
//  ColorsScreen.swift
//  DesignKit Gallery
//
//  Semantic colours v2 (1.6.0): one page per group, each token with its swatch and what it is
//  for; then the flat 1.x names, the financial tokens and the category palette.
//

import SwiftUI
import UIKit
import DesignTokens

struct ColorsScreen: View {
    private struct Token: Identifiable {
        let name: String
        let color: Color
        let use: String
        var id: String { name }
    }

    private let text: [Token] = [
        .init(name: "Text.primary", color: AppColors.Text.primary, use: "Main text and icons"),
        .init(name: "Text.secondary", color: AppColors.Text.secondary, use: "Subtitles, metadata"),
        .init(name: "Text.tertiary", color: AppColors.Text.tertiary, use: "Hints, disclaimers, disabled"),
        .init(name: "Text.action", color: AppColors.Text.action, use: "Links, text buttons (accent)"),
        .init(name: "Text.positive", color: AppColors.Text.positive, use: "A rise, money in, done"),
        .init(name: "Text.negative", color: AppColors.Text.negative, use: "A fall, an error"),
        .init(name: "Text.warning", color: AppColors.Text.warning, use: "A warning"),
        .init(name: "Text.onAccent", color: AppColors.Text.onAccent, use: "On an accent fill"),
    ]

    private let background: [Token] = [
        .init(name: "Background.page", color: AppColors.Background.page, use: "The screen"),
        .init(name: "Background.card", color: AppColors.Background.card, use: "Opaque grey surface: a .fill card, a panel"),
        .init(name: "Background.container", color: SurfaceStyle.glass.container, use: "Field, plate, chip in a card (on glass)"),
        .init(name: "Background.container", color: SurfaceStyle.fill.container, use: "… in a grey .fill card"),
        .init(name: "Background.containerStrong", color: SurfaceStyle.glass.containerStrong, use: "Track, skeleton in a card (on glass)"),
        .init(name: "Background.containerStrong", color: SurfaceStyle.fill.containerStrong, use: "… in a grey .fill card"),
        .init(name: "Background.sheet", color: AppColors.Background.sheet, use: "Sheets, modal screens"),
        .init(name: "Background.floating", color: AppColors.Background.floating, use: "Tooltips, popovers"),
        .init(name: "Background.scrim", color: AppColors.Background.scrim, use: "Dims the app under a moment (8.18.0)"),
        .init(name: "Background.baseAlt", color: AppColors.Background.baseAlt, use: "A system grouped List only"),
        .init(name: "Background.baseAltCard", color: AppColors.Background.baseAltCard, use: "Its sections"),
    ]

    private let status: [Token] = [
        .init(name: "Status.info", color: AppColors.Status.info, use: "Information"),
        .init(name: "Status.positive", color: AppColors.Status.positive, use: "Success, a rise"),
        .init(name: "Status.negative", color: AppColors.Status.negative, use: "An error, a fall"),
        .init(name: "Status.warning", color: AppColors.Status.warning, use: "A warning"),
        .init(name: "Status.neutral", color: AppColors.Status.neutral, use: "Archived, paused"),
        .init(name: "Status.infoText", color: AppColors.Status.infoText, use: "Info text and icons, 4.5:1 (8.9.0)"),
        .init(name: "Status.positiveText", color: AppColors.Status.positiveText, use: "= Text.positive, 4.5:1"),
        .init(name: "Status.negativeText", color: AppColors.Status.negativeText, use: "= Text.negative, 4.5:1"),
        .init(name: "Status.warningText", color: AppColors.Status.warningText, use: "= Text.warning, 4.5:1"),
        .init(name: "Status.neutralText", color: AppColors.Status.neutralText, use: "Neutral text and icons, 4.5:1"),
    ]

    private let border: [Token] = [
        .init(name: "Border.normal", color: AppColors.Border.normal, use: "Separators, outlines"),
        .init(name: "Border.opaque", color: AppColors.Border.opaque, use: "Overlapping outlines"),
        .init(name: "Border.selected", color: AppColors.Border.selected, use: "A selected element"),
        .init(name: "Border.darkModeOnly", color: AppColors.Border.darkModeOnly, use: "Shows in dark only"),
    ]

    private let accentTokens: [Token] = [
        .init(name: "accent", color: AppColors.accent, use: "Tints, outlines, tracks (DesignKitTheme.accent)"),
        .init(name: "accentFill", color: AppColors.accentFill, use: "Under white text, 4.5:1 (8.10.0)"),
        .init(name: "Text.action", color: AppColors.Text.action, use: "As text and icons, 4.5:1 (8.21.0)"),
    ]

    var body: some View {
        ShowcasePage(title: "Colors") {
            ShowcaseSection(title: "Text", subtitle: "AppColors.Text · follows the theme") {
                tokenList(text)
            }
            ShowcaseSection(title: "On dark / on light", subtitle: "Text on photos and headers · the same in both themes") {
                onDarkOnLight
            }
            ShowcaseSection(title: "Background", subtitle: "AppColors.Background · levels and containers") {
                elevationDemo
                tokenList(background)
            }
            ShowcaseSection(title: "Status", subtitle: "AppColors.Status · solid and pale") {
                statusDemo
                tokenList(status)
            }
            ShowcaseSection(title: "Border", subtitle: "AppColors.Border") {
                tokenList(border)
                darkModeOnlyDemo
            }
            ShowcaseSection(title: "Accent", subtitle: "The app's brand: DesignKitTheme.accent · the only flat names") {
                tokenList(accentTokens)
            }
            ShowcaseSection(title: "Data", subtitle: "AppColors.Data · 30 picker colours, the first 14 also hashed by name") {
                paletteDemo
            }
            ShowcaseSection(title: "Data for charts (8.27.0)", subtitle: "AppColors.Data · categorical(_:) for series, sequential(_:step:) for amounts, neutral for the rest") {
                chartColorsDemo
            }
            ShowcaseSection(title: "Palette (3.7.0)", subtitle: "AppColors.Palette · deep hues for markers, lines and zones · the same in both themes") {
                deepPaletteDemo
            }
        }
    }

    // MARK: Lists

    /// Two columns of large swatches. Each swatch is split: the token in the light theme on the
    /// left, in the dark theme on the right, with both hex values under the name.
    private func tokenList(_ tokens: [Token]) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: AppSpacing.md), GridItem(.flexible(), spacing: AppSpacing.md)],
                  alignment: .leading, spacing: AppSpacing.lg) {
            ForEach(tokens) { token in
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    HStack(spacing: 0) {
                        swatchHalf(token.color, scheme: .light)
                        swatchHalf(token.color, scheme: .dark)
                    }
                    .frame(height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            .strokeBorder(AppColors.Border.normal, lineWidth: 0.5)
                    )
                    Text(token.name)
                        .font(AppTypography.bodySmall.weight(.semibold))
                        .foregroundStyle(AppColors.Text.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(token.use)
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.Text.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(Self.hex(token.color, .light)) · \(Self.hex(token.color, .dark))")
                        .font(AppTypography.caption2.monospaced())
                        .foregroundStyle(AppColors.Text.tertiary)
                }
            }
        }
    }

    /// One theme's half of a swatch, labelled ☀︎ or ☾ in its corner.
    private func swatchHalf(_ color: Color, scheme: ColorScheme) -> some View {
        Rectangle()
            .fill(color)
            .overlay(alignment: .bottomLeading) {
                Image(systemName: scheme == .light ? "sun.max.fill" : "moon.fill")
                    .font(AppTypography.caption2)
                    .foregroundStyle(scheme == .light ? Color.black.opacity(0.35) : Color.white.opacity(0.5))
                    .padding(AppSpacing.xs)
            }
            .background(scheme == .light ? Color.white : Color.black)
            .environment(\.colorScheme, scheme)
    }

    /// The token's colour in a theme as #RRGGBB (with the alpha when it is translucent).
    private static func hex(_ color: Color, _ scheme: ColorScheme) -> String {
        let traits = UITraitCollection(userInterfaceStyle: scheme == .dark ? .dark : .light)
        let resolved = UIColor(color).resolvedColor(with: traits)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return "—" }
        let rgb = String(format: "#%02X%02X%02X", Int(red * 255), Int(green * 255), Int(blue * 255))
        return alpha < 0.999 ? "\(rgb) \(Int(alpha * 100))%" : rgb
    }

    // MARK: Demos

    private var onDarkOnLight: some View {
        VStack(spacing: AppSpacing.md) {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text("Primary on dark").font(AppTypography.h4).foregroundStyle(AppColors.Text.primaryOnDark)
                Text("Secondary on dark").font(AppTypography.body).foregroundStyle(AppColors.Text.secondaryOnDark)
                Text("Tertiary on dark").font(AppTypography.bodySmall).foregroundStyle(AppColors.Text.tertiaryOnDark)
                Text("fillOnDark")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.primaryOnDark)
                    .padding(.horizontal, AppSpacing.sm)
                    .padding(.vertical, AppSpacing.xxs)
                    .background(AppColors.Background.fillOnDark, in: Capsule())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AppSpacing.lg)
            .background(
                LinearGradient(colors: [.indigo, .black], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: AppRadius.lg)
            )

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text("Primary on light").font(AppTypography.h4).foregroundStyle(AppColors.Text.primaryOnLight)
                Text("Secondary on light").font(AppTypography.body).foregroundStyle(AppColors.Text.secondaryOnLight)
                Text("Tertiary on light").font(AppTypography.bodySmall).foregroundStyle(AppColors.Text.tertiaryOnLight)
                Text("fillOnLight")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.primaryOnLight)
                    .padding(.horizontal, AppSpacing.sm)
                    .padding(.vertical, AppSpacing.xxs)
                    .background(AppColors.Background.fillOnLight, in: Capsule())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AppSpacing.lg)
            .background(
                LinearGradient(colors: [.yellow.opacity(0.5), .orange.opacity(0.35)], startPoint: .topLeading, endPoint: .bottomTrailing),
                in: RoundedRectangle(cornerRadius: AppRadius.lg)
            )

            ZStack(alignment: .bottomLeading) {
                LinearGradient(colors: [.teal, .green], startPoint: .top, endPoint: .bottom)
                AppColors.Background.overlayOnImage
                Text("overlayOnImage under text")
                    .font(AppTypography.bodyEmphasis)
                    .foregroundStyle(AppColors.Text.primaryOnDark)
                    .padding(AppSpacing.lg)
            }
            .frame(height: 96)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
        }
    }

    private var elevationDemo: some View {
        ZStack(alignment: .topLeading) {
            level("page", AppColors.Background.page, offset: 0)
            level("card", AppColors.Background.card, offset: 1)
            level("sheet", AppColors.Background.sheet, offset: 2)
            level("floating", AppColors.Background.floating, offset: 3)
        }
        .frame(height: 200, alignment: .topLeading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.md)
        .background(AppColors.Background.baseAlt, in: RoundedRectangle(cornerRadius: AppRadius.lg))
    }

    private func level(_ name: String, _ color: Color, offset: Int) -> some View {
        Text(name)
            .font(AppTypography.caption)
            .foregroundStyle(AppColors.Text.secondary)
            .padding(AppSpacing.sm)
            .frame(width: 150, height: 96, alignment: .topLeading)
            .background(color, in: RoundedRectangle(cornerRadius: AppRadius.md))
            .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
            .offset(x: CGFloat(offset) * 36, y: CGFloat(offset) * 28)
    }

    private var statusDemo: some View {
        VStack(spacing: AppSpacing.sm) {
            statusRow("info.circle.fill", "Statement is ready", AppColors.Status.infoText, AppColors.Status.infoPale)
            statusRow("checkmark.circle.fill", "Payment sent", AppColors.Status.positiveText, AppColors.Status.positivePale)
            statusRow("exclamationmark.triangle.fill", "Card expires soon", AppColors.Status.warningText, AppColors.Status.warningPale)
            statusRow("xmark.octagon.fill", "Transfer failed", AppColors.Status.negativeText, AppColors.Status.negativePale)
            statusRow("pause.circle.fill", "Subscription paused", AppColors.Status.neutralText, AppColors.Status.neutralPale)
        }
    }

    /// The status's readable colour (8.9.0) on its pale container: the icon, and a word in it.
    private func statusRow(_ symbol: String, _ text: String, _ readable: Color, _ pale: Color) -> some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: symbol).foregroundStyle(readable)
            Text(text).font(AppTypography.bodySmall).foregroundStyle(AppColors.Text.primary)
            Text("4.5:1").font(AppTypography.caption.weight(.semibold)).foregroundStyle(readable)
            Spacer()
        }
        .padding(AppSpacing.md)
        .background(pale, in: RoundedRectangle(cornerRadius: AppRadius.md))
    }

    private var darkModeOnlyDemo: some View {
        HStack(spacing: AppSpacing.md) {
            ForEach([Color.black, .indigo, .red], id: \.self) { color in
                Circle()
                    .fill(color)
                    .frame(width: 44, height: 44)
                    .overlay(Circle().strokeBorder(AppColors.Border.darkModeOnly, lineWidth: 1))
            }
            Text("Border.darkModeOnly: switch the Gallery to dark")
                .font(AppTypography.caption2)
                .foregroundStyle(AppColors.Text.secondary)
        }
    }

    /// The 30 colours a user picks from (`AppColors.Data.pickerPalette`, `UniversalRow(accessory: .colors)`'s
    /// default). The first 14, marked "#", are the hash palette too: the colour of a name that
    /// has none stored (`AppColors.Data.color(for:)`: an insight's item, a letter avatar,
    /// a category before the user picks one). Under them, a few names and the colour they hash to.
    private var paletteDemo: some View {
        let hashed = AppColors.Data.palette.count
        let names = ["Food", "Travel", "Bills", "Health", "Shopping", "Salary", "Gifts", "Home"]
        return VStack(alignment: .leading, spacing: AppSpacing.lg) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.sm), count: 6), spacing: AppSpacing.sm) {
                ForEach(Array(AppColors.Data.pickerPalette.enumerated()), id: \.offset) { index, hex in
                    VStack(spacing: AppSpacing.xxs) {
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: 36, height: 36)
                            .overlay {
                                if index < hashed {
                                    Text(verbatim: "#")
                                        .font(AppTypography.caption.weight(.bold))
                                        .foregroundStyle(AppColors.Text.primaryOnDark)
                                }
                            }
                        Text(verbatim: hex)
                            .font(AppTypography.caption2.monospaced())
                            .foregroundStyle(AppColors.Text.tertiary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                }
            }
            Text("# = also in the hash palette (\(hashed) of \(AppColors.Data.pickerPalette.count)). Its size and order are frozen: a new colour goes to the picker only.")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 76), spacing: AppSpacing.sm)], spacing: AppSpacing.sm) {
                ForEach(names, id: \.self) { name in
                    let color = AppColors.Data.color(for: name)
                    Text(name)
                        .font(AppTypography.caption.weight(.medium))
                        .foregroundStyle(color)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppSpacing.sm)
                        .background(AppColors.pale(color), in: RoundedRectangle(cornerRadius: AppRadius.md))
                }
            }
        }
    }
}

extension ColorsScreen {
    /// A chart's colours by their job (8.27.0): the eight series in their fixed order and the
    /// neutral a ninth folds into, a sequential scale of five steps, and the series side by side
    /// as bars, the way a chart puts neighbours next to each other.
    var chartColorsDemo: some View {
        let names = ["blue", "orange", "pink", "yellow", "cyan", "green", "violet", "rose"]
        let heights: [CGFloat] = [56, 40, 48, 32, 52, 36, 44, 28, 20]
        return VStack(alignment: .leading, spacing: AppSpacing.lg) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.sm), count: 5), spacing: AppSpacing.md) {
                ForEach(0..<9, id: \.self) { index in
                    VStack(spacing: AppSpacing.xxs) {
                        Circle()
                            .fill(AppColors.Data.categorical(index))
                            .frame(width: 36, height: 36)
                        Text(verbatim: index < names.count ? "\(index) \(names[index])" : "neutral")
                            .font(AppTypography.caption2)
                            .foregroundStyle(AppColors.Text.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
            }
            HStack(alignment: .bottom, spacing: AppSpacing.xxs) {
                ForEach(0..<9, id: \.self) { index in
                    UnevenRoundedRectangle(topLeadingRadius: AppRadius.xs, topTrailingRadius: AppRadius.xs)
                        .fill(AppColors.Data.categorical(index))
                        .frame(height: heights[index])
                }
            }
            .frame(height: 56, alignment: .bottom)
            HStack(spacing: AppSpacing.xxs) {
                ForEach(0..<5, id: \.self) { step in
                    RoundedRectangle(cornerRadius: AppRadius.xs)
                        .fill(AppColors.Data.sequential(AppColors.accent, step: step))
                        .frame(height: 28)
                }
            }
            Text("Series take categorical(0…7) in order, never cycled: a ninth is neutral, folded into \"Other\". Neighbours stay apart with colour blindness; for a scatter keep to the first three.")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// `AppColors.Palette`: each hue as a map marker (a white symbol on it), its name, hex and
    /// the contrast of white on it, and as a line and a pale zone fill.
    var deepPaletteDemo: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.sm), count: 4), spacing: AppSpacing.md) {
                ForEach(AppColors.Palette.allCases, id: \.self) { hue in
                    VStack(spacing: AppSpacing.xxs) {
                        Circle()
                            .fill(hue.color)
                            .frame(width: 36, height: 36)
                            .overlay {
                                Image(systemName: "mappin")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(.white)
                            }
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                        Text(verbatim: hue.rawValue)
                            .font(AppTypography.caption.weight(.medium))
                        Text(verbatim: String(format: "#%06X · %.1f", hue.rgb, Self.whiteContrast(hue.rgb)))
                            .font(AppTypography.caption2.monospaced())
                            .foregroundStyle(AppColors.Text.tertiary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                }
            }
            HStack(spacing: AppSpacing.xs) {
                ForEach(AppColors.Palette.allCases, id: \.self) { hue in
                    Capsule()
                        .fill(hue.color)
                        .frame(height: 4)
                }
            }
            HStack(spacing: AppSpacing.xs) {
                ForEach(AppColors.Palette.allCases, id: \.self) { hue in
                    RoundedRectangle(cornerRadius: AppRadius.xs)
                        .fill(hue.color.opacity(0.2))
                        .overlay(RoundedRectangle(cornerRadius: AppRadius.xs).stroke(hue.color, lineWidth: 1))
                        .frame(height: 24)
                }
            }
            Text("The number after the hex is white on the hue (3:1 is the minimum for a symbol). `.uiColor` for MapLibre, MapKit and Core Graphics; which thing gets which hue stays in the app.")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// WCAG contrast of white on `rgb`.
    static func whiteContrast(_ rgb: UInt32) -> Double {
        func channel(_ shift: UInt32) -> Double {
            let c = Double((rgb >> shift) & 0xFF) / 255
            return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        let luminance = 0.2126 * channel(16) + 0.7152 * channel(8) + 0.0722 * channel(0)
        return 1.05 / (luminance + 0.05)
    }
}

#Preview { NavigationStack { ColorsScreen() } }
