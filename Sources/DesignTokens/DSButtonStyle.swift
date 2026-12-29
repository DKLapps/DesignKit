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
    /// A text button with no container: an action inside content. It takes the same room as the
    /// other two, so buttons in a row or a column line up (9.26.0; `.borderless` before).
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
    @Environment(\.flatButtonEdge) private var flatEdge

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
                .buttonStyle(FlatButtonStyle(edge: flatEdge))
                .tint(tint)
                .controlSize(size.controlSize)
        }
    }
}

/// `.borderless` in the room of a glass button (9.26.0).
///
/// The system's borderless style has no padding, and SwiftUI does not tell what a glass button's
/// is: it depends on the control size and, at the accessibility text sizes, on the text size. So
/// the button is laid out by a hidden glass one with the same label, and the borderless one, which
/// is seen and tapped, puts its label exactly where that one has it. The glass style alone with
/// `Glass.identity` takes the same room, but its label goes out while a finger is on it.
///
/// Its label stands in the middle of that room, or at the side `flatButtonLabels(at:)` names.
private struct FlatButtonStyle: PrimitiveButtonStyle {
    let edge: HorizontalEdge?

    func makeBody(configuration: Configuration) -> some View {
        Button(role: configuration.role) {} label: {
            configuration.label
                .anchorPreference(key: FlatLabelBounds.self, value: .bounds) { $0 }
        }
        .buttonStyle(.glass(.identity))
        .hidden()
        .overlayPreferenceValue(FlatLabelBounds.self) { bounds in
            GeometryReader { proxy in
                let label = bounds.map { proxy[$0] } ?? CGRect(origin: .zero, size: proxy.size)
                Button(role: configuration.role) {
                    configuration.trigger()
                } label: {
                    let content = configuration.label.frame(width: label.width, height: label.height)
                    Group {
                        if let edge {
                            // By alignment, not by `position`: it follows the layout direction.
                            content.frame(width: proxy.size.width, height: proxy.size.height,
                                          alignment: edge == .leading ? .leading : .trailing)
                        } else {
                            content.position(x: label.midX, y: label.midY)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
            }
        }
    }
}

extension EnvironmentValues {
    /// The side of its room a flat button's label stands at; `nil`: the middle.
    @Entry var flatButtonEdge: HorizontalEdge?
}

package extension View {
    /// Puts the labels of the flat buttons inside this view at `edge` of their room, in place of its
    /// middle (9.28.2): for a button at the edge of a card or a header, whose text should end where
    /// the rest does. The button takes the same room and the same taps.
    func flatButtonLabels(at edge: HorizontalEdge) -> some View {
        environment(\.flatButtonEdge, edge)
    }
}

/// Where the hidden glass button has its label.
private struct FlatLabelBounds: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = value ?? nextValue()
    }
}
