//
//  DSButtonStyle.swift
//  DesignKit
//
//  The look of the design system's button — Liquid Glass (iOS 26+): appearance × role × size.
//  `DSButton` (DesignComponents) is the button itself, with its icon and loading state; the
//  `.dsButton(...)` modifier gives the same look to a SwiftUI `Button` with a label of its own.
//

import SwiftUI

/// What kind of button.
public enum DSButtonAppearance: Hashable, Sendable {
    /// The main action of a screen or sheet: a filled Liquid Glass button (`.glassProminent`).
    case primary
    /// A secondary action next to the main one: clear Liquid Glass (`.glass`).
    case secondary
    /// A text button with no container (`.borderless`): an action inside content. It takes the
    /// same room as the other two, so buttons in a row or a column line up (vNext).
    case flat
}

/// What the action does, which sets the tint.
public enum DSButtonRole: Hashable, Sendable {
    /// The accent (none on a secondary button).
    case normal
    /// Deletes or discards: `AppColors.Status.negative`.
    case destructive
    /// Neither accent nor alarm: `AppColors.Text.primary`.
    case neutral
}

/// How big the button is (the system `controlSize`).
public enum DSButtonSize: Hashable, Sendable {
    case large, medium, small

    public var controlSize: ControlSize {
        switch self {
        case .large: return .large
        case .medium: return .regular
        case .small: return .small
        }
    }
}

public extension View {
    /// The design system's button look on a SwiftUI `Button` with a label of its own:
    ///
    /// ```swift
    /// Button { save() } label: { Text("Save").frame(maxWidth: .infinity) }
    ///     .dsButton()
    /// Button("Not now") { dismiss() }.dsButton(.flat, role: .neutral, size: .medium)
    /// ```
    ///
    /// A button with a title, an icon or a loading state is `DSButton`. `disabled: true` blocks
    /// taps and the glass dims itself.
    ///
    /// Under `.pagePalette(_:)` (9.23.0) a primary button is filled with the palette's accent, which
    /// may be a light colour: `DSButton` draws its label to match, a label of your own takes
    /// `PagePalette.onAccent`.
    func dsButton(
        _ appearance: DSButtonAppearance = .primary,
        role: DSButtonRole = .normal,
        size: DSButtonSize = .large,
        disabled: Bool = false
    ) -> some View {
        modifier(DSButtonStyleModifier(appearance: appearance, role: role, size: size))
            .disabled(disabled)
    }
}

/// The tint of a button of `appearance` and `role`; `nil` keeps the inherited one.
///
/// 8.10.0: a primary button's fill is the colour made readable under its white label
/// (`AppColors.accentFill`, `readableFill` of the red); the text of a secondary or flat one is the
/// colour made readable on the page (`AppColors.readable`).
public func dsButtonTint(_ appearance: DSButtonAppearance, role: DSButtonRole) -> Color? {
    switch role {
    case .normal:
        switch appearance {
        case .primary: return AppColors.accentFill
        case .secondary: return nil
        case .flat: return AppColors.readable(AppColors.accent)
        }
    case .destructive:
        return appearance == .primary
            ? AppColors.readableFill(AppColors.Status.negative)
            : AppColors.Status.negativeText
    case .neutral: return AppColors.Text.primary
    }
}

/// `dsButtonTint` on the page the button is on (9.23.0): the palette's accent in place of the app's.
package func dsButtonTint(_ appearance: DSButtonAppearance, role: DSButtonRole, on palette: PagePalette?) -> Color? {
    if let palette, role == .normal, appearance != .secondary { return palette.accent }
    return dsButtonTint(appearance, role: role)
}

private struct DSButtonStyleModifier: ViewModifier {
    let appearance: DSButtonAppearance
    let role: DSButtonRole
    let size: DSButtonSize
    @Environment(\.pagePalette) private var palette

    @ViewBuilder
    func body(content: Content) -> some View {
        let tint = dsButtonTint(appearance, role: role, on: palette)
        switch appearance {
        case .primary:
            content
                .buttonStyle(.glassProminent)
                .tint(tint)
                .controlSize(size.controlSize)
        case .secondary:
            content
                .buttonStyle(.glass)
                .tint(tint)
                .controlSize(size.controlSize)
        case .flat:
            content
                .buttonStyle(FlatButtonStyle(size: size))
                .tint(tint)
                .controlSize(size.controlSize)
        }
    }
}

/// `.borderless` with the room a glass button keeps round its label (vNext): the system's
/// borderless style has none, so a flat button was smaller than the ones beside it.
private struct FlatButtonStyle: PrimitiveButtonStyle {
    let size: DSButtonSize

    func makeBody(configuration: Configuration) -> some View {
        Button(role: configuration.role) {
            configuration.trigger()
        } label: {
            configuration.label
                .padding(size.labelInsets)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
    }
}

extension DSButtonSize {
    /// What `.glass` and `.glassProminent` keep round their label at this control size, the same
    /// at every text size. SwiftUI does not tell it: `ButtonsSnapshotTests` compares the three
    /// appearances and fails when the system's numbers move.
    var labelInsets: EdgeInsets {
        switch self {
        case .large: return EdgeInsets(top: 15, leading: 20, bottom: 15, trailing: 20)
        case .medium: return EdgeInsets(top: 7, leading: 12, bottom: 7, trailing: 12)
        case .small: return EdgeInsets(top: 5, leading: 10, bottom: 5, trailing: 10)
        }
    }
}
