//
//  IconsScreen.swift
//  DesignKit Gallery
//
//  Foundations → Icons (8.29.0): the Phosphor set DesignKit carries as custom symbols
//  (DesignSupport's Resources/Symbols.xcassets, written by scripts/build_symbols.py) next to the
//  Apple symbols it stands in for: side by side in every weight and scale, in text, in rows, in a
//  real tab bar, a menu, a toolbar and the symbol effects, and every pair of the table with the
//  names that stay Apple's. The canvas's Icons switch turns the components to Phosphor.
//  "Own style (pilot)" sets DesignKit's own line icons beside both (Icons/pilot,
//  scripts/build_pilot_icons.py, docs/plans/2026-12-11-icon-style-pilot.md).
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

/// The icons the page shows side by side, by Apple's name.
enum IconSamples {
    static let names = [
        "house", "magnifyingglass", "plus", "trash", "pencil", "bell", "gearshape",
        "square.and.arrow.up", "heart", "sparkles", "person.2", "chart.pie", "creditcard",
        "fork.knife", "car", "fish", "tent", "map", "trophy", "gamecontroller",
    ]

    /// Both sets, Apple first.
    static let sets: [SymbolSet] = [.apple, .phosphor]

    static let weights: [(String, Font.Weight)] = [
        ("Ultralight", .ultraLight), ("Thin", .thin), ("Light", .light), ("Regular", .regular),
        ("Medium", .medium), ("Semibold", .semibold), ("Bold", .bold), ("Heavy", .heavy),
        ("Black", .black),
    ]

    static func title(_ set: SymbolSet) -> String {
        set == .phosphor ? "Phosphor" : "Apple"
    }

    /// The Phosphor icon that draws `name`, or nil where Apple's stays.
    static func phosphorName(_ name: String) -> String? {
        guard case .custom(let custom) = DesignKitSymbols.resolve(name, in: .phosphor) else { return nil }
        return String(custom.dropFirst("ph.".count))
    }
}

/// The icon style pilot: DesignKit's own icons, custom symbols in the Gallery's
/// Assets.xcassets/Pilot (scripts/build_pilot_icons.py), named `dk.<Apple name>`. A symbol has
/// two layers, a light body (secondary) under its details in full ink (primary); the filled
/// set, `dk.<Apple name>.fill`, is one solid shape.
enum PilotIcons {
    static let names = [
        "house", "magnifyingglass", "plus", "xmark", "checkmark", "trash", "pencil", "bell",
        "gearshape", "square.and.arrow.up", "heart", "star", "sparkles", "person.2", "calendar",
        "chart.pie", "creditcard", "fork.knife", "car", "fish", "tent", "map", "trophy",
        "gamecontroller",
    ]

    /// The icons with no filled set: like Apple's, they draw their outline when filled.
    static let unfilled: Set<String> = ["magnifyingglass", "plus", "xmark", "checkmark"]

    static func image(_ name: String, fill: Bool = false) -> Image {
        Image(fill && !unfilled.contains(name) ? "dk.\(name).fill" : "dk.\(name)")
    }

    /// How the pilot's two layers are painted.
    enum Rendering: String, CaseIterable {
        case hierarchical = "Hierarchical", palette = "Palette", monochrome = "Monochrome"
    }
}

private extension View {
    /// The pilot's layers in `rendering`, the details in `ink`; in palette the body takes the accent.
    @ViewBuilder
    func pilotRendering(_ rendering: PilotIcons.Rendering, ink: Color) -> some View {
        switch rendering {
        case .hierarchical:
            symbolRenderingMode(.hierarchical).foregroundStyle(ink)
        case .palette:
            symbolRenderingMode(.palette).foregroundStyle(ink, AppColors.accent)
        case .monochrome:
            symbolRenderingMode(.monochrome).foregroundStyle(ink)
        }
    }
}

struct IconsScreen: View {
    @State private var weight: Font.Weight = .regular
    @State private var scale: Image.Scale = .medium
    @State private var fill = false
    @State private var pilotRendering: PilotIcons.Rendering = .hierarchical
    @State private var textSize: TextSize = .body
    @State private var boldText = false
    @State private var showsTabBar = false
    @State private var effectTrigger = 0
    @State private var replaced = false
    @State private var pulsing = false
    @State private var query = ""

    enum TextSize: String, CaseIterable {
        case caption = "Caption", body = "Body", title = "Title", large = "Large"

        var font: Font {
            switch self {
            case .caption: AppTypography.caption
            case .body: AppTypography.body
            case .title: AppTypography.h2
            case .large: AppTypography.display
            }
        }
    }

    var body: some View {
        ShowcasePage(title: "Icons") {
            sideBySide
            ownStyle
            inText
            inRows
            system
            motion
            everySymbol
        }
        .fullScreenCover(isPresented: $showsTabBar) {
            PhosphorTabBar()
        }
    }

    // MARK: Side by side

    private var sideBySide: some View {
        ShowcaseSection(title: "Side by side",
                        subtitle: "Apple on the left, Phosphor on the right, at the same font, weight and scale") {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                ChoiceControl("Weight", selection: $weight, options: IconSamples.weights)
                ChoiceControl("Scale", selection: $scale,
                              options: [("Small", .small), ("Medium", .medium), ("Large", .large)])
                ChoiceControl("Text", selection: $textSize, options: TextSize.allCases.map { ($0.rawValue, $0) })
                ToggleControl("Fill", isOn: $fill)
            }
            .padding(AppSpacing.lg)
            .cardStyle()

            VStack(spacing: 0) {
                ForEach(IconSamples.names, id: \.self) { name in
                    HStack(spacing: AppSpacing.md) {
                        Text(verbatim: name)
                            .font(AppTypography.caption.monospaced())
                            .foregroundStyle(AppColors.Text.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        pair(name)
                    }
                    .padding(.vertical, AppSpacing.sm)
                    if name != IconSamples.names.last { Divider() }
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .cardStyle()

            Text("Phosphor has four line weights and a fill: Ultralight and Thin show its thin, Light its light, Regular and Medium its regular, Semibold to Black its bold. Apple's weights change smoothly.")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func pair(_ name: String) -> some View {
        HStack(spacing: AppSpacing.lg) {
            ForEach(IconSamples.sets, id: \.self) { set in
                Image(symbol: name, in: set)
                    .symbolVariant(fill ? .fill : .none)
                    .font(textSize.font)
                    .fontWeight(weight)
                    .imageScale(scale)
                    .foregroundStyle(AppColors.Text.primary)
                    .frame(minWidth: AppIconSize.xxl)
            }
        }
    }

    // MARK: Own style (pilot)

    private var ownStyle: some View {
        ShowcaseSection(title: "Own style (pilot)",
                        subtitle: "DesignKit's own icons beside Apple and Phosphor, at the weight, scale and text set above") {
            ChoiceControl("Rendering", selection: $pilotRendering,
                          options: PilotIcons.Rendering.allCases.map { ($0.rawValue, $0) })
                .padding(AppSpacing.lg)
                .cardStyle()

            HStack(spacing: AppSpacing.md) {
                Spacer(minLength: 0)
                ForEach(["Apple", "Phosphor", "Own"], id: \.self) { title in
                    Text(verbatim: title)
                        .font(AppTypography.caption2.weight(.semibold))
                        .foregroundStyle(AppColors.Text.tertiary)
                        .frame(minWidth: AppIconSize.xxl)
                }
            }
            .padding(.horizontal, AppSpacing.lg)

            VStack(spacing: 0) {
                ForEach(PilotIcons.names, id: \.self) { name in
                    HStack(spacing: AppSpacing.md) {
                        Text(verbatim: name)
                            .font(AppTypography.caption.monospaced())
                            .foregroundStyle(AppColors.Text.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        HStack(spacing: AppSpacing.md) {
                            ForEach(IconSamples.sets, id: \.self) { set in
                                styled(Image(symbol: name, in: set).symbolVariant(fill ? .fill : .none))
                            }
                            styled(PilotIcons.image(name, fill: fill))
                                .pilotRendering(pilotRendering, ink: AppColors.Text.primary)
                        }
                    }
                    .padding(.vertical, AppSpacing.sm)
                    if name != PilotIcons.names.last { Divider() }
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .cardStyle()

            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text("Own")
                    .font(AppTypography.caption.weight(.semibold))
                    .foregroundStyle(AppColors.Text.secondary)
                pilotLabel("Coffee and lunch", icon: "fork.knife", font: AppTypography.body)
                pilotLabel("Petrol", icon: "car", font: AppTypography.bodyEmphasis)
                pilotLabel("First platinum", icon: "trophy", font: AppTypography.h3)
                pilotLabel("Trip to the lake", icon: "tent", font: AppTypography.h1)
                HStack(spacing: AppSpacing.lg) {
                    ForEach(["house", "magnifyingglass", "plus", "bell", "person.2"], id: \.self) { name in
                        PilotIcons.image(name, fill: fill)
                            .font(.system(size: AppIconSize.md, weight: .medium))
                            .pilotRendering(pilotRendering == .palette ? .hierarchical : pilotRendering,
                                            ink: AppColors.accent)
                            .frame(width: AppIconSize.Tile.sm, height: AppIconSize.Tile.sm)
                            .background(AppColors.pale(AppColors.accent), in: Circle())
                    }
                }
            }
            .foregroundStyle(AppColors.Text.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AppSpacing.lg)
            .cardStyle()

            Text("A pilot, in the Gallery only: 24 icons drawn once as centre lines on Phosphor's grid, round caps and joins, a stroke of 18 units at Regular. Each symbol has two layers, as Bulk icons do: a solid light body with no outline, and its details in full ink laid over it. Hierarchical paints the body lighter, Palette in a second colour, Monochrome all in one. Each of the nine weights is its own stroke of the same lines, from 6 units at Ultralight to 32 at Black; the large scale draws a thinner line. Fill shows the filled set, one solid shape.")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func pilotLabel(_ title: String, icon: String, font: Font) -> some View {
        Label {
            Text(title)
        } icon: {
            PilotIcons.image(icon).pilotRendering(pilotRendering, ink: AppColors.Text.primary)
        }
        .font(font)
    }

    private func styled(_ image: some View) -> some View {
        image
            .font(textSize.font)
            .fontWeight(weight)
            .imageScale(scale)
            .foregroundStyle(AppColors.Text.primary)
            .frame(minWidth: AppIconSize.xxl)
    }

    // MARK: In text

    private var inText: some View {
        ShowcaseSection(title: "In text",
                        subtitle: "A symbol takes the size, weight and baseline of the text around it") {
            ToggleControl("Bold Text (accessibility)", isOn: $boldText)
                .padding(AppSpacing.lg)
                .cardStyle()

            ForEach(IconSamples.sets, id: \.self) { set in
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text(IconSamples.title(set))
                        .font(AppTypography.caption.weight(.semibold))
                        .foregroundStyle(AppColors.Text.secondary)
                    label("Coffee and lunch", icon: "fork.knife", in: set, font: AppTypography.caption)
                    label("Coffee and lunch", icon: "fork.knife", in: set, font: AppTypography.body)
                    label("Petrol", icon: "car", in: set, font: AppTypography.bodyEmphasis)
                    label("First platinum", icon: "trophy", in: set, font: AppTypography.h3)
                    label("Trip to the lake", icon: "tent", in: set, font: AppTypography.h1)
                    HStack(spacing: AppSpacing.xs) {
                        Text("Tap")
                        Image(symbol: "plus", in: set)
                        Text("to add an expense, then")
                        Image(symbol: "square.and.arrow.up", in: set)
                    }
                    .font(AppTypography.body)
                }
                .foregroundStyle(AppColors.Text.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(AppSpacing.lg)
                .cardStyle()
            }
            .environment(\.legibilityWeight, boldText ? .bold : .regular)
        }
    }

    private func label(_ title: String, icon: String, in set: SymbolSet, font: Font) -> some View {
        Label {
            Text(title)
        } icon: {
            Image(symbol: icon, in: set)
        }
        .font(font)
    }

    // MARK: In rows

    private var inRows: some View {
        ShowcaseSection(title: "In rows", subtitle: "A glyph on a tile, as DesignKit's rows draw a category") {
            ForEach(IconSamples.sets, id: \.self) { set in
                VStack(spacing: 0) {
                    row("Coffee and lunch", "Cafe", icon: "fork.knife", in: set)
                    Divider().padding(.leading, AppIconSize.Tile.sm + AppSpacing.md)
                    row("Petrol", "Car", icon: "car", in: set)
                    Divider().padding(.leading, AppIconSize.Tile.sm + AppSpacing.md)
                    row("Morning on the lake", "Fishing", icon: "fish", in: set)
                    Divider().padding(.leading, AppIconSize.Tile.sm + AppSpacing.md)
                    row("Platinum in two weeks", "Trophies", icon: "trophy", in: set)
                }
                .padding(.horizontal, AppSpacing.lg)
                .cardStyle()
                .overlay(alignment: .topTrailing) {
                    Text(IconSamples.title(set))
                        .font(AppTypography.caption2.weight(.semibold))
                        .foregroundStyle(AppColors.Text.tertiary)
                        .padding(AppSpacing.sm)
                }
            }
        }
    }

    private func row(_ title: String, _ subtitle: String, icon: String, in set: SymbolSet) -> some View {
        HStack(spacing: AppSpacing.md) {
            Image(symbol: icon, in: set)
                .font(.system(size: AppIconSize.md, weight: .medium))
                .foregroundStyle(AppColors.accent)
                .frame(width: AppIconSize.Tile.sm, height: AppIconSize.Tile.sm)
                .background(AppColors.pale(AppColors.accent), in: Circle())
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(title).font(AppTypography.bodyEmphasis)
                Text(subtitle).font(AppTypography.caption).foregroundStyle(AppColors.Text.secondary)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(AppColors.Text.primary)
        .padding(.vertical, AppSpacing.md)
    }

    // MARK: System

    private var system: some View {
        ShowcaseSection(title: "Tab bar and menus",
                        subtitle: "Where iOS draws the symbol itself: the tab bar fills the selected tab") {
            DSButton("Open a tab bar") { showsTabBar = true }

            ForEach(IconSamples.sets, id: \.self) { set in
                HStack(spacing: AppSpacing.lg) {
                    Text(IconSamples.title(set))
                        .font(AppTypography.bodyEmphasis)
                    Spacer(minLength: 0)
                    Menu {
                        Button { } label: { Label { Text("Edit") } icon: { Image(symbol: "pencil", in: set) } }
                        Button { } label: { Label { Text("Share") } icon: { Image(symbol: "square.and.arrow.up", in: set) } }
                        Button { } label: { Label { Text("Favourite") } icon: { Image(symbol: "heart", in: set) } }
                        Button(role: .destructive) { } label: { Label { Text("Delete") } icon: { Image(symbol: "trash", in: set) } }
                    } label: {
                        Label { Text("Menu") } icon: { Image(symbol: "gearshape", in: set) }
                    }
                    .buttonStyle(.glass)
                    Button { } label: {
                        Image(symbol: "bell", in: set)
                    }
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                }
                .padding(AppSpacing.lg)
                .cardStyle()
            }

            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                Text("symbolVariant(.fill) on a custom symbol")
                    .font(AppTypography.bodyEmphasis)
                HStack(spacing: AppSpacing.lg) {
                    ForEach(["house", "heart", "bell", "trophy"], id: \.self) { name in
                        Image(symbol: name, in: .phosphor)
                            .symbolVariant(.fill)
                            .font(AppTypography.h2)
                    }
                }
                Text("Filled here if iOS finds the set's .fill by the variant, as a tab bar does.")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.secondary)
            }
            .foregroundStyle(AppColors.Text.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AppSpacing.lg)
            .cardStyle()
        }
    }

    // MARK: Motion

    private var motion: some View {
        ShowcaseSection(title: "Motion",
                        subtitle: "Bounce and wiggle move the whole symbol; pulse and replace need layers or pairs") {
            DSButton("Play") {
                effectTrigger += 1
                replaced.toggle()
                pulsing.toggle()
            }

            ForEach(IconSamples.sets, id: \.self) { set in
                HStack(spacing: AppSpacing.xl) {
                    effect("Bounce") {
                        Image(symbol: "bell", in: set)
                            .symbolEffect(.bounce, value: effectTrigger)
                    }
                    effect("Wiggle") {
                        Image(symbol: "heart", in: set)
                            .symbolEffect(.wiggle, value: effectTrigger)
                    }
                    effect("Pulse") {
                        Image(symbol: "sparkles", in: set)
                            .symbolEffect(.pulse, isActive: pulsing)
                    }
                    effect("Replace") {
                        Image(symbol: "house", in: set)
                            .symbolVariant(replaced ? .fill : .none)
                            .contentTransition(.symbolEffect(.replace))
                    }
                }
                .font(AppTypography.h2)
                .foregroundStyle(AppColors.Text.primary)
                .frame(maxWidth: .infinity)
                .padding(AppSpacing.lg)
                .cardStyle()
                .overlay(alignment: .topLeading) {
                    Text(IconSamples.title(set))
                        .font(AppTypography.caption2.weight(.semibold))
                        .foregroundStyle(AppColors.Text.tertiary)
                        .padding(AppSpacing.sm)
                }
            }
        }
    }

    private func effect<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: AppSpacing.xs) {
            content()
                .frame(height: AppIconSize.xxl)
            Text(title)
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.Text.secondary)
        }
    }

    // MARK: Every symbol

    private var matches: [String] {
        let words = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !words.isEmpty else { return DesignKitSymbols.names }
        return DesignKitSymbols.names.filter { name in
            name.contains(words) || (IconSamples.phosphorName(name)?.contains(words) ?? false)
        }
    }

    private var everySymbol: some View {
        let total = DesignKitSymbols.names.count
        let apple = DesignKitSymbols.names.filter { IconSamples.phosphorName($0) == nil }.count
        return ShowcaseSection(title: "Every symbol",
                               subtitle: "\(total) names the apps draw: \(total - apple) with a Phosphor pair, \(apple) stay Apple's") {
            HStack(spacing: AppSpacing.sm) {
                Image(symbol: "magnifyingglass")
                    .foregroundStyle(AppColors.Text.secondary)
                TextField("Apple or Phosphor name", text: $query)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            .font(AppTypography.body)
            .padding(AppSpacing.lg)
            .cardStyle()

            LazyVStack(spacing: 0) {
                ForEach(matches, id: \.self) { name in
                    pairRow(name)
                    if name != matches.last { Divider() }
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .cardStyle()
        }
    }

    private func pairRow(_ name: String) -> some View {
        let phosphor = IconSamples.phosphorName(name)
        return HStack(spacing: AppSpacing.md) {
            Image(symbol: name, in: .apple)
                .frame(minWidth: AppIconSize.xxl)
            Group {
                if phosphor != nil {
                    Image(symbol: name, in: .phosphor)
                } else {
                    Text("Apple")
                        .font(AppTypography.caption2.weight(.semibold))
                        .foregroundStyle(AppColors.Text.tertiary)
                }
            }
            .frame(minWidth: AppIconSize.xxl)
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(verbatim: name)
                    .font(AppTypography.caption.monospaced())
                if let phosphor {
                    Text(verbatim: phosphor)
                        .font(AppTypography.caption2.monospaced())
                        .foregroundStyle(AppColors.Text.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .font(AppTypography.h3)
        .foregroundStyle(AppColors.Text.primary)
        .padding(.vertical, AppSpacing.sm)
    }
}

/// A real tab bar with the Phosphor symbols: the system picks the selected tab's fill.
private struct PhosphorTabBar: View {
    @Environment(\.dismiss) private var dismiss
    @State private var set: SymbolSet = .phosphor
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            Tab(value: 0) { page("Home") } label: { tabLabel("Home", "house") }
            Tab(value: 1) { page("Shares") } label: { tabLabel("Shares", "chart.pie") }
            Tab(value: 2) { page("Assistant") } label: { tabLabel("Assistant", "sparkles") }
            Tab(value: 3) { page("Settings") } label: { tabLabel("Settings", "gearshape") }
        }
    }

    private func tabLabel(_ title: String, _ icon: String) -> some View {
        Label { Text(title) } icon: { Image(symbol: icon, in: set) }
    }

    private func page(_ title: String) -> some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.lg) {
                    Picker("Set", selection: $set) {
                        Text("Phosphor").tag(SymbolSet.phosphor)
                        Text("Apple").tag(SymbolSet.apple)
                    }
                    .pickerStyle(.segmented)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: AppSpacing.lg) {
                        ForEach(IconSamples.names, id: \.self) { name in
                            Image(symbol: name, in: set)
                                .font(AppTypography.h3)
                                .foregroundStyle(AppColors.Text.primary)
                        }
                    }
                    .padding(AppSpacing.lg)
                    .cardStyle()
                }
                .padding(AppSpacing.lg)
            }
            .background(AppColors.Background.page)
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Label { Text("Close") } icon: { Image(symbol: "xmark") }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { } label: {
                        Label { Text("Search") } icon: { Image(symbol: "magnifyingglass", in: set) }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { } label: {
                        Label { Text("Add") } icon: { Image(symbol: "plus", in: set) }
                    }
                }
            }
        }
    }
}

#Preview { NavigationStack { IconsScreen() } }
