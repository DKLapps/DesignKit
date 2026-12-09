//
//  IconsScreen.swift
//  DesignKit Gallery
//
//  Foundations → Icons: the Phosphor set (docs/plans/2026-12-08-icon-set-design.md) as custom
//  symbols (Assets.xcassets/Phosphor, written by scripts/build_symbols.py from Icons/phosphor)
//  next to the Apple symbols they would replace: side by side in every weight and scale, in text,
//  in rows, in a real tab bar, a menu, a toolbar and the symbol effects. The components still
//  draw Apple's symbols; the set grows here as the plan's phases add icons.
//

import SwiftUI
import DesignTokens
import DesignComponents

/// The Phosphor icons in the Gallery: each Apple symbol and its stand-in, `ph.<Apple name>`.
enum PhosphorIcons {
    static let names = [
        "house", "magnifyingglass", "plus", "trash", "pencil", "bell", "gearshape",
        "square.and.arrow.up", "heart", "sparkles", "person.2", "chart.pie", "creditcard",
        "fork.knife", "car", "fish", "tent", "map", "trophy", "gamecontroller",
    ]

    /// `name` in one set. Apple's fill goes through `symbolVariant`, which falls back to the
    /// outline where Apple has no fill; Phosphor's is named, as every icon has one.
    @ViewBuilder
    static func image(_ name: String, phosphor: Bool, fill: Bool = false) -> some View {
        if phosphor {
            Image(fill ? "ph.\(name).fill" : "ph.\(name)")
        } else {
            Image(systemName: name)
                .symbolVariant(fill ? .fill : .none)
        }
    }

    /// `name` as a bare `Image`, which tab bars, menus and toolbars read without modifiers.
    static func plain(_ name: String, phosphor: Bool) -> Image {
        phosphor ? Image("ph.\(name)") : Image(systemName: name)
    }

    static let weights: [(String, Font.Weight)] = [
        ("Ultralight", .ultraLight), ("Thin", .thin), ("Light", .light), ("Regular", .regular),
        ("Medium", .medium), ("Semibold", .semibold), ("Bold", .bold), ("Heavy", .heavy),
        ("Black", .black),
    ]
}

struct IconsScreen: View {
    @State private var weight: Font.Weight = .regular
    @State private var scale: Image.Scale = .medium
    @State private var fill = false
    @State private var textSize: TextSize = .body
    @State private var boldText = false
    @State private var showsTabBar = false
    @State private var effectTrigger = 0
    @State private var replaced = false
    @State private var pulsing = false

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
            inText
            inRows
            system
            motion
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
                ChoiceControl("Weight", selection: $weight, options: PhosphorIcons.weights)
                ChoiceControl("Scale", selection: $scale,
                              options: [("Small", .small), ("Medium", .medium), ("Large", .large)])
                ChoiceControl("Text", selection: $textSize, options: TextSize.allCases.map { ($0.rawValue, $0) })
                ToggleControl("Fill", isOn: $fill)
            }
            .padding(AppSpacing.lg)
            .cardStyle()

            VStack(spacing: 0) {
                ForEach(PhosphorIcons.names, id: \.self) { name in
                    HStack(spacing: AppSpacing.md) {
                        Text(verbatim: name)
                            .font(AppTypography.caption.monospaced())
                            .foregroundStyle(AppColors.Text.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        pair(name)
                    }
                    .padding(.vertical, AppSpacing.sm)
                    if name != PhosphorIcons.names.last { Divider() }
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
            ForEach([false, true], id: \.self) { phosphor in
                PhosphorIcons.image(name, phosphor: phosphor, fill: fill)
                    .font(textSize.font)
                    .fontWeight(weight)
                    .imageScale(scale)
                    .foregroundStyle(AppColors.Text.primary)
                    .frame(minWidth: AppIconSize.xxl)
            }
        }
    }

    // MARK: In text

    private var inText: some View {
        ShowcaseSection(title: "In text",
                        subtitle: "A symbol takes the size, weight and baseline of the text around it") {
            ToggleControl("Bold Text (accessibility)", isOn: $boldText)
                .padding(AppSpacing.lg)
                .cardStyle()

            ForEach([false, true], id: \.self) { phosphor in
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text(phosphor ? "Phosphor" : "Apple")
                        .font(AppTypography.caption.weight(.semibold))
                        .foregroundStyle(AppColors.Text.secondary)
                    label("Coffee and lunch", icon: "fork.knife", phosphor: phosphor, font: AppTypography.caption)
                    label("Coffee and lunch", icon: "fork.knife", phosphor: phosphor, font: AppTypography.body)
                    label("Petrol", icon: "car", phosphor: phosphor, font: AppTypography.bodyEmphasis)
                    label("First platinum", icon: "trophy", phosphor: phosphor, font: AppTypography.h3)
                    label("Trip to the lake", icon: "tent", phosphor: phosphor, font: AppTypography.h1)
                    HStack(spacing: AppSpacing.xs) {
                        Text("Tap")
                        PhosphorIcons.plain("plus", phosphor: phosphor)
                        Text("to add an expense, then")
                        PhosphorIcons.plain("square.and.arrow.up", phosphor: phosphor)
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

    private func label(_ title: String, icon: String, phosphor: Bool, font: Font) -> some View {
        Label {
            Text(title)
        } icon: {
            PhosphorIcons.plain(icon, phosphor: phosphor)
        }
        .font(font)
    }

    // MARK: In rows

    private var inRows: some View {
        ShowcaseSection(title: "In rows", subtitle: "A glyph on a tile, as DesignKit's rows draw a category") {
            ForEach([false, true], id: \.self) { phosphor in
                VStack(spacing: 0) {
                    row("Coffee and lunch", "Cafe", icon: "fork.knife", phosphor: phosphor)
                    Divider().padding(.leading, AppIconSize.Tile.sm + AppSpacing.md)
                    row("Petrol", "Car", icon: "car", phosphor: phosphor)
                    Divider().padding(.leading, AppIconSize.Tile.sm + AppSpacing.md)
                    row("Morning on the lake", "Fishing", icon: "fish", phosphor: phosphor)
                    Divider().padding(.leading, AppIconSize.Tile.sm + AppSpacing.md)
                    row("Platinum in two weeks", "Trophies", icon: "trophy", phosphor: phosphor)
                }
                .padding(.horizontal, AppSpacing.lg)
                .cardStyle()
                .overlay(alignment: .topTrailing) {
                    Text(phosphor ? "Phosphor" : "Apple")
                        .font(AppTypography.caption2.weight(.semibold))
                        .foregroundStyle(AppColors.Text.tertiary)
                        .padding(AppSpacing.sm)
                }
            }
        }
    }

    private func row(_ title: String, _ subtitle: String, icon: String, phosphor: Bool) -> some View {
        HStack(spacing: AppSpacing.md) {
            PhosphorIcons.plain(icon, phosphor: phosphor)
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

            ForEach([false, true], id: \.self) { phosphor in
                HStack(spacing: AppSpacing.lg) {
                    Text(phosphor ? "Phosphor" : "Apple")
                        .font(AppTypography.bodyEmphasis)
                    Spacer(minLength: 0)
                    Menu {
                        Button { } label: { Label { Text("Edit") } icon: { PhosphorIcons.plain("pencil", phosphor: phosphor) } }
                        Button { } label: { Label { Text("Share") } icon: { PhosphorIcons.plain("square.and.arrow.up", phosphor: phosphor) } }
                        Button { } label: { Label { Text("Favourite") } icon: { PhosphorIcons.plain("heart", phosphor: phosphor) } }
                        Button(role: .destructive) { } label: { Label { Text("Delete") } icon: { PhosphorIcons.plain("trash", phosphor: phosphor) } }
                    } label: {
                        Label { Text("Menu") } icon: { PhosphorIcons.plain("gearshape", phosphor: phosphor) }
                    }
                    .buttonStyle(.glass)
                    Button { } label: {
                        PhosphorIcons.plain("bell", phosphor: phosphor)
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
                        Image("ph.\(name)")
                            .symbolVariant(.fill)
                            .font(AppTypography.h2)
                    }
                }
                Text("Filled here if iOS finds ph.<name>.fill by the variant, as a tab bar would.")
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

            ForEach([false, true], id: \.self) { phosphor in
                HStack(spacing: AppSpacing.xl) {
                    effect("Bounce") {
                        PhosphorIcons.plain("bell", phosphor: phosphor)
                            .symbolEffect(.bounce, value: effectTrigger)
                    }
                    effect("Wiggle") {
                        PhosphorIcons.plain("heart", phosphor: phosphor)
                            .symbolEffect(.wiggle, value: effectTrigger)
                    }
                    effect("Pulse") {
                        PhosphorIcons.plain("sparkles", phosphor: phosphor)
                            .symbolEffect(.pulse, isActive: pulsing)
                    }
                    effect("Replace") {
                        PhosphorIcons.image("house", phosphor: phosphor, fill: replaced)
                            .contentTransition(.symbolEffect(.replace))
                    }
                }
                .font(AppTypography.h2)
                .foregroundStyle(AppColors.Text.primary)
                .frame(maxWidth: .infinity)
                .padding(AppSpacing.lg)
                .cardStyle()
                .overlay(alignment: .topLeading) {
                    Text(phosphor ? "Phosphor" : "Apple")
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
}

/// A real tab bar with the Phosphor symbols: the system picks the selected tab's fill.
private struct PhosphorTabBar: View {
    @Environment(\.dismiss) private var dismiss
    @State private var phosphor = true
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
        Label { Text(title) } icon: { PhosphorIcons.plain(icon, phosphor: phosphor) }
    }

    private func page(_ title: String) -> some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.lg) {
                    Picker("Set", selection: $phosphor) {
                        Text("Phosphor").tag(true)
                        Text("Apple").tag(false)
                    }
                    .pickerStyle(.segmented)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: AppSpacing.lg) {
                        ForEach(PhosphorIcons.names, id: \.self) { name in
                            PhosphorIcons.plain(name, phosphor: phosphor)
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
                        Label { Text("Close") } icon: { Image(systemName: "xmark") }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { } label: {
                        Label { Text("Search") } icon: { PhosphorIcons.plain("magnifyingglass", phosphor: phosphor) }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { } label: {
                        Label { Text("Add") } icon: { PhosphorIcons.plain("plus", phosphor: phosphor) }
                    }
                }
            }
        }
    }
}

#Preview { NavigationStack { IconsScreen() } }
