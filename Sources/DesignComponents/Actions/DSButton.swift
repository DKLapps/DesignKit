//
//  DSButton.swift
//  DesignKit
//
//  The design system's button (2.0.0): a title with an icon before, after or above it (or the
//  icon alone), appearance × role × size, a loading state that keeps the button's width, full
//  width or the label's own. It replaces LoadingButtonLabel, BulkDeleteButton and
//  EntityActionButton, which were one button each. (Material: Button; HIG: Buttons.)
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A button of the design system.
///
/// ```swift
/// DSButton("Save", isLoading: saving, fullWidth: true) { save() }
/// DSButton("Delete", systemImage: "trash", role: .destructive) { delete() }
/// DSButton("Next", systemImage: "arrow.right", iconPlacement: .trailing, appearance: .secondary) { next() }
/// DSButton("Edit", systemImage: "pencil", iconPlacement: .top) { edit() }        // a tile
/// DSButton("Close", systemImage: "xmark", iconPlacement: .only, appearance: .secondary) { close() }
/// ```
///
/// - `appearance`: `.primary` (filled glass, the main action), `.secondary` (clear glass),
///   `.flat` (text, no container).
/// - `role`: `.normal` (the accent), `.destructive` (red), `.neutral` (primary text colour).
/// - `size`: `.large`, `.medium`, `.small` (the system `controlSize`).
/// - `iconPlacement: .top` draws a tile: the symbol in a Liquid Glass circle with a two-line
///   title under it, in the width it is given (actions under a detail screen's hero; 9.16.0).
/// - `isLoading` swaps the label for a spinner in the same width and blocks taps.
///
/// The label takes the font around it, like a SwiftUI `Button`. A press plays a light haptic,
/// a warning one for `.destructive`, and bounces the symbol (2.2.0).
public struct DSButton: View {
    public typealias Appearance = DSButtonAppearance
    public typealias Role = DSButtonRole
    public typealias Size = DSButtonSize

    /// Where the symbol goes.
    public enum IconPlacement: Hashable, Sendable {
        /// Before the title (a `Label`).
        case leading
        /// After the title.
        case trailing
        /// Above the title, as a tile.
        case top
        /// The symbol alone; the title is its VoiceOver label.
        case only
    }

    /// The outline of the button.
    public enum Shape: Hashable, Sendable {
        /// The system's for the appearance and size.
        case automatic
        /// A capsule (a call to action floating over content).
        case capsule
        /// A rounded rectangle, `AppRadius.lg` (a tile's own).
        case roundedRectangle
    }

    let title: String
    let systemImage: String?
    let iconPlacement: IconPlacement
    let appearance: Appearance
    let role: Role
    let size: Size
    let shape: Shape
    let fullWidth: Bool
    let isLoading: Bool
    let isDisabled: Bool
    let action: () -> Void

    @Environment(\.pagePalette) private var palette

    /// Counts presses: each one bounces the symbol (2.2.0).
    @State private var presses = 0

    public init(
        _ title: String,
        systemImage: String? = nil,
        iconPlacement: IconPlacement = .leading,
        appearance: Appearance = .primary,
        role: Role = .normal,
        size: Size = .large,
        shape: Shape = .automatic,
        fullWidth: Bool = false,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.iconPlacement = iconPlacement
        self.appearance = appearance
        self.role = role
        self.size = size
        self.shape = shape
        self.fullWidth = fullWidth
        self.isLoading = isLoading
        self.isDisabled = isDisabled
        self.action = action
    }

    public var body: some View {
        if iconPlacement == .top {
            tile
        } else {
            standard
        }
    }

    // MARK: - Standard

    private var standard: some View {
        Button(role: buttonRole, action: tap) {
            ZStack {
                label
                    .symbolCue(.bounce, trigger: presses)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .controlSize(.small)
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .animation(AppAnimation.contentSpring, value: isLoading)
        }
        .dsButton(appearance, role: role, size: size, disabled: isDisabled || isLoading)
        .modifier(DSButtonShapeModifier(shape: shape))
        .accessibilityLabel(Text(verbatim: title))
        .accessibilityValue(isLoading
            ? Text(String(localized: "skeleton.loading", defaultValue: "Loading"))
            : Text(verbatim: ""))
    }

    /// The symbol at the size of the label's text (7.0.0: an `Icon`).
    private var iconSize: CGFloat { size == .small ? AppIconSize.sm : AppIconSize.md }

    /// The content, in the colour that reads on the fill where the page has a picture's accent
    /// (9.23.0): a bright one takes a dark label.
    @ViewBuilder
    private var label: some View {
        if let palette, appearance == .primary, role == .normal {
            content.foregroundStyle(palette.onAccent)
        } else {
            content
        }
    }

    @ViewBuilder
    private var content: some View {
        switch iconPlacement {
        case .leading, .top:
            if let systemImage {
                Label {
                    Text(verbatim: title)
                } icon: {
                    Icon(systemImage, size: iconSize)
                }
            } else {
                Text(verbatim: title)
            }
        case .trailing:
            HStack(spacing: AppSpacing.xs) {
                Text(verbatim: title)
                if let systemImage {
                    Icon(systemImage, size: iconSize)
                }
            }
        case .only:
            Icon(systemImage ?? "circle", size: iconSize)
        }
    }

    // MARK: - Tile

    /// A Liquid Glass circle with the symbol and the title under it (9.16.0; a rounded tile with
    /// the title inside before): the actions under a detail screen's hero.
    private var tile: some View {
        VStack(spacing: AppSpacing.xs) {
            Button(role: buttonRole, action: tap) {
                ZStack {
                    if isLoading {
                        ProgressView()
                            .controlSize(.small)
                    } else if let systemImage {
                        Icon(systemImage, size: AppIconSize.lg, scalesWithText: false)
                            .fontWeight(.semibold)
                            .symbolCue(.bounce, trigger: presses)
                    }
                }
                .foregroundStyle(tileSymbolColor)
                .frame(width: DSButtonMetrics.tileCircle, height: DSButtonMetrics.tileCircle)
                .modifier(TileCircleGlass(appearance: appearance, tint: dsButtonTint(appearance, role: role, on: palette)))
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .disabled(isDisabled || isLoading)
            .opacity(isDisabled ? DSButtonMetrics.disabledOpacity : 1)
            .accessibilityLabel(Text(verbatim: title))
            Text(verbatim: title)
                .font(AppTypography.caption)
                .fontWeight(.medium)
                .foregroundStyle(AppColors.Text.primary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }

    /// The symbol's colour in the circle: white on a filled one, the role's colour otherwise.
    private var tileSymbolColor: Color {
        switch appearance {
        case .primary: return (role == .normal ? palette?.onAccent : nil) ?? AppColors.Text.onAccent
        case .secondary, .flat:
            return role == .normal
                ? palette?.accent ?? AppColors.readable(AppColors.accent)
                : (dsButtonTint(appearance, role: role) ?? AppColors.Text.primary)
        }
    }

    // MARK: - Action

    private var buttonRole: ButtonRole? {
        role == .destructive ? .destructive : nil
    }

    private func tap() {
        presses += 1
        if role == .destructive {
            HapticManager.warning()
        } else {
            HapticManager.light()
        }
        action()
    }
}

private struct DSButtonShapeModifier: ViewModifier {
    let shape: DSButton.Shape

    @ViewBuilder
    func body(content: Content) -> some View {
        switch shape {
        case .automatic:
            content
        case .capsule:
            content.buttonBorderShape(.capsule)
        case .roundedRectangle:
            content.buttonBorderShape(.roundedRectangle(radius: AppRadius.lg))
        }
    }
}

/// The tile's circle (9.16.0).
public enum DSButtonMetrics {
    /// The diameter of a `.top` button's glass circle.
    public static let tileCircle: CGFloat = AppIconSize.Tile.xl
    /// A disabled tile's opacity.
    static let disabledOpacity: Double = 0.4
}

/// The glass of a tile's circle: filled with the role's colour for `.primary`, clear for
/// `.secondary`, none for `.flat`.
private struct TileCircleGlass: ViewModifier {
    let appearance: DSButtonAppearance
    let tint: Color?

    func body(content: Content) -> some View {
        switch appearance {
        case .primary:
            content.glassEffect(.regular.tint(tint ?? AppColors.accentFill).interactive(), in: Circle())
        case .secondary:
            content.glassEffect(.regular.interactive(), in: Circle())
        case .flat:
            content
        }
    }
}
