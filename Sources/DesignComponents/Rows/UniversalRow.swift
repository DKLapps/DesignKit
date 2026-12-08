//
//  UniversalRow.swift
//  Tenra
//
//  Universal row component with Icon integration and Design System compliance
//  Created: 2026-02-16
//
//  Architecture:
//  - Generic ViewBuilders for content and trailing elements
//  - Icon integration for leading icons
//  - Presets for common use cases (settings, selectable, info)
//  - Modifiers for interactive behavior (navigation, action, selectable)
//
//  Usage Examples:
//
//  1. Settings Action Row:
//  ```swift
//  UniversalRow(
//      config: .settings,
//      leadingIcon: .sfSymbol("trash", color: .red)
//  ) {
//      Text("Delete All")
//  } trailing: {
//      EmptyView()
//  }
//  .actionRow(role: .destructive) { deleteAll() }
//  ```
//
//  2. Navigation Row:
//  ```swift
//  UniversalRow(
//      config: .settings,
//      leadingIcon: .sfSymbol("tag")
//  ) {
//      Text("Categories")
//  } trailing: {
//      EmptyView() // NavigationLink adds chevron automatically
//  }
//  .navigationRow { CategoriesView() }
//  ```
//
//  3. Selectable Row:
//  ```swift
//  UniversalRow(
//      config: .selectable,
//      leadingIcon: .brandService("kaspi.kz")
//  ) {
//      Text("Kaspi Bank")
//  } trailing: {
//      if isSelected {
//          Image(systemName: "checkmark")
//      }
//  }
//  .selectableRow(isSelected: isSelected) { select() }
//  ```
//

import SwiftUI
import DesignTokens
import DesignSupport

// MARK: - Universal Row Component

/// Universal row component for consistent UI patterns across the app
/// Integrates with Icon for leading icons and supports flexible content
public struct UniversalRow<Content: View, Trailing: View>: View {

    // MARK: - Properties

    let config: RowConfiguration
    let leadingIcon: IconConfig?
    let hint: String?

    @ViewBuilder let content: () -> Content
    @ViewBuilder let trailing: () -> Trailing
    /// A row made of a title and an accessory (7.0.0), laid out by `RowControlView`.
    var control: RowControl? = nil

    /// The hint starts under the title: past the icon and the gap after it.
    private var hintLeadingPad: CGFloat {
        leadingIcon.map { $0.style.size + config.spacing } ?? 0
    }

    // MARK: - Initializer

    public init(
        config: RowConfiguration = .standard,
        leadingIcon: IconConfig? = nil,
        hint: String? = nil,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) {
        self.config = config
        self.leadingIcon = leadingIcon
        self.hint = hint
        self.content = content
        self.trailing = trailing
    }

    // MARK: - Body

    public var body: some View {
        Group {
            if let control {
                RowControlView(row: control)
            } else {
                layout
            }
        }
        // 8.0.0: a FormSection's divider under this row starts where its text does.
        .rowDividerInset(dividerInset)
    }

    /// The row's side padding and its icon with the space after it.
    private var dividerInset: CGFloat {
        config.horizontalPadding + (leadingIcon.map { $0.style.size + config.spacing } ?? 0)
    }

    private var layout: some View {
        let stack = VStack(alignment: .leading, spacing: hint != nil ? AppSpacing.xs : 0) {
            HStack(spacing: config.spacing) {
                // Leading icon via Icon
                if let iconConfig = leadingIcon {
                    Icon(
                        source: iconConfig.source,
                        style: iconConfig.style
                    )
                }

                // Content expands to fill available space, pushing trailing to the right edge.
                // Using frame(maxWidth:) instead of a Spacer avoids competing spacers when
                // content itself contains an inner Spacer (e.g. infoRow HStack).
                content()
                    .frame(maxWidth: .infinity, alignment: .leading)

                // Trailing element
                trailing()
            }

            if let hint {
                // Leading whatever the screen around it centres (an onboarding page did).
                Text(hint)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.secondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, hintLeadingPad)
                    .padding(.bottom, AppSpacing.xxs)
            }
        }
        .scaledPadding(.vertical, config.verticalPadding)
        .padding(.horizontal, config.horizontalPadding)
        .background(config.backgroundColor)

        // Apply `clipShape` only when the row actually needs a rounded corner.
        // A `0`-radius `clipShape(.rect)` still creates a content boundary that
        // iOS 26's `Picker`/`Menu` morph picks up as its *source view* — so the
        // entire row collapses into the menu popover on tap. Skipping the
        // clip for the no-op case (every shipped `RowConfiguration` uses
        // cornerRadius=0 today) keeps the morph anchored to the trigger
        // control itself.
        return Group {
            if config.cornerRadius > 0 {
                stack.clipShape(.rect(cornerRadius: config.cornerRadius))
            } else {
                stack
            }
        }
    }
}

// MARK: - Icon Configuration

/// Configuration for leading icon in UniversalRow
/// Wraps IconSource and IconStyle for convenient usage
public struct IconConfig {
    public let source: IconSource?
    public let style: IconStyle

    public init(
        source: IconSource?,
        style: IconStyle
    ) {
        self.source = source
        self.style = style
    }

    // MARK: - Convenience Initializers

    /// SF Symbol with color
    /// - Parameters:
    ///   - name: SF Symbol name
    ///   - color: Tint color (default: AppColors.Text.primary)
    ///   - size: Icon size (default: AppIconSize.md)
    public static func sfSymbol(
        _ name: String,
        color: Color = AppColors.Text.primary,
        size: CGFloat = AppIconSize.md
    ) -> IconConfig {
        IconConfig(
            source: .sfSymbol(name),
            style: .circle(size: size, tint: .monochrome(color))
        )
    }

    /// Brand service logo
    /// - Parameters:
    ///   - brandName: Service name (e.g., "netflix")
    ///   - size: Icon size (default: AppIconSize.xl)
    public static func brandService(
        _ brandName: String,
        size: CGFloat = AppIconSize.xl
    ) -> IconConfig {
        IconConfig(
            source: .brandService(brandName),
            style: .serviceLogo(size: size)
        )
    }

    /// Custom IconSource with IconStyle
    /// - Parameters:
    ///   - source: IconSource
    ///   - style: IconStyle
    public static func custom(source: IconSource?, style: IconStyle) -> IconConfig {
        IconConfig(source: source, style: style)
    }

    /// Auto-select style based on source type
    /// Mirrors Icon convenience init: sfSymbol→categoryIcon, brandService→serviceLogo
    /// - Parameters:
    ///   - source: IconSource
    ///   - size: Icon size (default: AppIconSize.xl)
    public static func auto(source: IconSource, size: CGFloat = AppIconSize.xl) -> IconConfig {
        switch source {
        case .sfSymbol:
            return IconConfig(source: source, style: .categoryIcon(size: size))
        case .brandService:
            return IconConfig(source: source, style: .serviceLogo(size: size))
        }
    }
}

// MARK: - Row Configuration

/// Configuration for UniversalRow layout and styling
public struct RowConfiguration: Sendable {
    public let spacing: CGFloat
    public let verticalPadding: CGFloat
    public let horizontalPadding: CGFloat
    public let backgroundColor: Color
    public let cornerRadius: CGFloat
    /// A row of a system `List` (8.5.0): the list draws a navigation row's chevron. Every
    /// other row draws its own. 8.0.0 told the two apart by `horizontalPadding == 0`, which
    /// `.standard` has too since then, so the rows of a card lost their chevron.
    public let isListRow: Bool

    public init(
        spacing: CGFloat,
        verticalPadding: CGFloat,
        horizontalPadding: CGFloat,
        backgroundColor: Color,
        cornerRadius: CGFloat,
        isListRow: Bool = false
    ) {
        self.spacing = spacing
        self.verticalPadding = verticalPadding
        self.horizontalPadding = horizontalPadding
        self.backgroundColor = backgroundColor
        self.cornerRadius = cornerRadius
        self.isListRow = isListRow
    }

    // MARK: - Presets

    /// Standard form row (default)
    /// V: 12pt / H: 0 (8.6.0: one vertical padding for every row of a card; 16 in 8.0.0, 12 / 16
    /// before): the row pads only vertically, its card pads it at the sides (`FormSection`,
    /// `CardList`, a `cardStyle()` card padded at the sides), as docs/design-system.md §10 says.
    /// A row is 48 pt with a 24 pt icon.
    /// Used for: the rows of a `FormSection` card (`UniversalRow`'s default).
    public static let standard = RowConfiguration(
        spacing: AppSpacing.md,
        verticalPadding: AppSpacing.md,
        horizontalPadding: 0,
        backgroundColor: .clear,
        cornerRadius: 0
    )

    /// Settings row style
    /// Used for the rows of a `List`
    /// No horizontal padding (managed by List)
    public static let settings = RowConfiguration(
        spacing: AppSpacing.md,
        verticalPadding: AppSpacing.xs,
        horizontalPadding: 0,
        backgroundColor: .clear,
        cornerRadius: 0,
        isListRow: true
    )

    /// Selectable row — for single-select lists (checkmark pattern).
    /// V: 12pt / H: 16pt — same rhythm as .standard; semantic distinction only.
    /// Use `.selectableRow(isSelected:action:)` modifier on top.
    /// Used for: TimeFilterView selectable rows
    public static let selectable = RowConfiguration(
        spacing: AppSpacing.md,
        verticalPadding: AppSpacing.md,
        horizontalPadding: AppSpacing.lg,
        backgroundColor: .clear,
        cornerRadius: 0
    )

    /// Sheet / form-list row — wider horizontal inset for modal selection sheets.
    /// V: 12pt / H: 16pt — gives breathing room in full-width sheet lists.
    /// Used for: modal selection sheets with wider horizontal inset
    public static let sheetList = RowConfiguration(
        spacing: AppSpacing.md,
        verticalPadding: AppSpacing.md,
        horizontalPadding: AppSpacing.lg,
        backgroundColor: .clear,
        cornerRadius: 0
    )

    /// Info row style — display-only component, always inside a container padded at the sides.
    /// V: 12pt (8.6.0; 8 before) / H: 0 — the container (a `FormSection`, a detail card padded
    /// `lg` at the sides) owns horizontal spacing. The same height as `.standard`.
    /// Used for a detail row (`accessory: .info`) inside a padded container (a detail card).
    public static let info = RowConfiguration(
        spacing: AppSpacing.md,
        verticalPadding: AppSpacing.md,
        horizontalPadding: 0,
        backgroundColor: .clear,
        cornerRadius: 0
    )
}

// MARK: - Row Modifiers

public extension View {
    /// Applies navigation row behavior
    /// Wraps the row in NavigationLink
    /// - Parameter destination: Destination view
    func navigationRow<Destination: View>(
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink(destination: destination()) {
            // The whole row opens it (8.5.0), not only its text and icon.
            self.contentShape(Rectangle())
        }
    }

    /// Applies action row behavior
    /// Wraps the row in Button
    /// - Parameters:
    ///   - role: Button role (e.g., .destructive)
    ///   - action: Action to perform
    func actionRow(
        role: ButtonRole? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(role: role, action: action) {
            // The whole row is the button (8.5.0), not only its text and icon.
            self.contentShape(Rectangle())
        }
    }

    /// Applies selectable row behavior
    /// Makes row tappable with contentShape
    /// - Parameters:
    ///   - isSelected: Whether the row is selected
    ///   - action: Action to perform on tap
    func selectableRow(
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        // Button (not bare onTapGesture) so the row gets a `.bounce` press-scale and
        // coordinates correctly with scrolling. `Button` already carries the `.isButton`
        // trait, so we only manage `.isSelected` here.
        Button(action: action) {
            self
                .contentShape(Rectangle())
        }
        .buttonStyle(.bounce)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        .accessibilityRemoveTraits(isSelected ? [] : .isSelected)
    }
}

// MARK: - Convenience Initializers

public extension UniversalRow where Trailing == EmptyView {
    /// Initializer without trailing element
    init(
        config: RowConfiguration = .standard,
        leadingIcon: IconConfig? = nil,
        hint: String? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.config = config
        self.leadingIcon = leadingIcon
        self.hint = hint
        self.content = content
        self.trailing = { EmptyView() }
    }
}

public extension UniversalRow where Content == Text, Trailing == EmptyView {
    /// Initializer with text content and no trailing
    /// Useful for simple labeled rows
    init(
        config: RowConfiguration = .standard,
        leadingIcon: IconConfig? = nil,
        hint: String? = nil,
        title: String,
        titleColor: Color = AppColors.Text.primary
    ) {
        self.config = config
        self.leadingIcon = leadingIcon
        self.hint = hint
        self.content = {
            Text(title)
                .font(AppTypography.body)
                .foregroundStyle(titleColor)
        }
        self.trailing = { EmptyView() }
    }
}

public extension UniversalRow where Content == Text {
    /// Initializer with a string `title` (auto-styled as `AppTypography.body` +
    /// `AppColors.Text.primary`) and a custom `trailing` view. Removes the boilerplate
    /// of building the leading `Text { … }.font(…).foregroundStyle(…)` at every call
    /// site — see `LoanEditView`, `SubscriptionEditView`, etc., where the same three
    /// modifiers were duplicated on every row's content closure.
    ///
    /// Use `titleColor: AppColors.Status.negative` for destructive labels; otherwise
    /// stick to the default so all forms remain visually consistent.
    init(
        config: RowConfiguration = .standard,
        leadingIcon: IconConfig? = nil,
        hint: String? = nil,
        title: String,
        titleColor: Color = AppColors.Text.primary,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) {
        self.config = config
        self.leadingIcon = leadingIcon
        self.hint = hint
        self.content = {
            Text(title)
                .font(AppTypography.body)
                .foregroundStyle(titleColor)
        }
        self.trailing = trailing
    }
}

// MARK: - One row for every form and settings list (7.0.0)

public extension UniversalRow where Content == Text, Trailing == EmptyView {
    /// A row of a form card or a settings list: an SF Symbol in the accent (24 pt, a glyph),
    /// the title, what the row carries (`accessory`) and a hint under the title.
    ///
    /// ```swift
    /// FormSection {
    ///     UniversalRow("Quiet hours", icon: "moon.fill", hint: "No notifications at night",
    ///                  accessory: .toggle($quietHours))
    ///     UniversalRow("Repeat", icon: "repeat", accessory: .menu($period, options: periods))
    ///     UniversalRow("Delete all data", icon: "trash", role: .destructive, accessory: .action { delete() })
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - icon: An SF Symbol before the title, in the accent (red with `role: .destructive`);
    ///     none leaves the room out.
    ///   - iconColor: Another colour for the symbol.
    ///   - value: What is set, in grey on the trailing edge (before a navigation chevron, after
    ///     a checkmark row's title).
    ///   - hint: A line under the title.
    ///   - role: `.destructive` turns the title and the symbol red.
    ///   - titleColor: Another colour for the title (the accent for a link-like action).
    ///   - config: `.standard` (default) pads the row for a `FormSection` card; `.settings` for
    ///     a `List`, which pads it; `.info` for a detail inside a padded container.
    ///   - accessory: What the row carries and what a tap does (`RowAccessory`).
    ///
    /// The initialiser is `nonisolated`: a `PhotosPicker` builds its label off the main actor.
    nonisolated init(
        _ title: String,
        icon: String? = nil,
        iconColor: Color? = nil,
        value: String? = nil,
        hint: String? = nil,
        role: RowRole = .standard,
        titleColor: Color? = nil,
        config: RowConfiguration = .standard,
        accessory: RowAccessory = .none
    ) {
        let tint = iconColor ?? (role == .destructive ? AppColors.Status.negative : AppColors.accent)
        self.init(
            title,
            leadingIcon: icon.map { .sfSymbol($0, color: tint, size: AppIconSize.lg) },
            value: value,
            hint: hint,
            role: role,
            titleColor: titleColor,
            config: config,
            accessory: accessory
        )
    }

    /// A row with any leading icon: a logo, a coloured tile, an icon of another size.
    nonisolated init(
        _ title: String,
        leadingIcon: IconConfig?,
        value: String? = nil,
        hint: String? = nil,
        role: RowRole = .standard,
        titleColor: Color? = nil,
        config: RowConfiguration = .standard,
        accessory: RowAccessory = .none
    ) {
        self.config = config
        self.leadingIcon = leadingIcon
        self.hint = hint
        self.content = { Text(title) }
        self.trailing = { EmptyView() }
        self.control = RowControl(
            title: title,
            icon: leadingIcon,
            value: value,
            hint: hint,
            role: role,
            titleColor: titleColor,
            config: config,
            accessory: accessory
        )
    }
}


// MARK: - Previews








// MARK: - Skeleton

/// Placeholder of a `UniversalRow`, and so of the rows built on it: the row's padding and
/// spacing, the icon's shape, the title (and subtitle) and the trailing element.
///
/// ```swift
/// UniversalRowSkeleton(trailing: .value)
/// UniversalRowSkeleton.toggleSettings          // UniversalRow(accessory: .toggle)
/// ```
public struct UniversalRowSkeleton: View {
    /// What sits on the trailing edge.
    public enum Trailing: Hashable, Sendable {
        /// Nothing (an action row).
        case empty
        /// A short value ("KZT", "On").
        case value
        /// The disclosure chevron of a row that opens a screen.
        case chevron
        /// A switch (51 × 31, a capsule).
        case toggle
        /// A compact control in a capsule: a date, a menu's value.
        case capsule
        /// The empty circle of a choice (`SelectionIndicator`, 5.2.0).
        case selection
    }

    let config: RowConfiguration
    let iconStyle: IconStyle?
    let titleFont: Font
    let showsSubtitle: Bool
    let trailing: Trailing

    /// - Parameters:
    ///   - iconStyle: The leading icon's style (its shape and size); `nil` for no icon.
    ///   - showsSubtitle: A second, shorter line under the title.
    public init(
        config: RowConfiguration = .standard,
        iconStyle: IconStyle? = .circle(size: AppIconSize.Tile.sm),
        titleFont: Font = AppTypography.body,
        showsSubtitle: Bool = false,
        trailing: Trailing = .empty
    ) {
        self.config = config
        self.iconStyle = iconStyle
        self.titleFont = titleFont
        self.showsSubtitle = showsSubtitle
        self.trailing = trailing
    }

    /// A slider row (`accessory: .slider`, 7.0.0; `SliderRowSkeleton` before): the title and
    /// value lines, the track, the hint line when the row has one.
    public static func slider(showsHint: Bool = false, config: RowConfiguration = .standard) -> some View {
        RowSliderSkeleton(showsHint: showsHint, config: config)
    }

    /// A detail row (`accessory: .info`, 7.0.0; `InfoRowSkeleton` before): the label and the value.
    public static func info(showsIcon: Bool = false) -> some View {
        RowInfoSkeleton(showsIcon: showsIcon)
    }

    /// A colour row (`accessory: .colors`, 7.0.0; `ColorPickerRowSkeleton` before): the title and
    /// `swatches` circles.
    public static func colors(swatches: Int = 6) -> some View {
        RowColorsSkeleton(swatches: max(1, swatches))
    }

    /// A navigation row (`accessory: .navigation`): the icon, the title and a chevron.
    public static var navigationSettings: UniversalRowSkeleton {
        UniversalRowSkeleton(config: .settings, iconStyle: .circle(size: AppIconSize.lg), trailing: .chevron)
    }

    /// A switch row (`accessory: .toggle`): the icon, the title and a switch.
    public static var toggleSettings: UniversalRowSkeleton {
        UniversalRowSkeleton(config: .settings, iconStyle: .circle(size: AppIconSize.lg), trailing: .toggle)
    }

    /// An action row (`accessory: .action`): the icon and the title.
    public static var actionSettings: UniversalRowSkeleton {
        UniversalRowSkeleton(config: .settings, iconStyle: .circle(size: AppIconSize.lg))
    }

    /// A menu row (`accessory: .menu`): the icon, the title and the chosen value.
    public static var menuPicker: UniversalRowSkeleton {
        UniversalRowSkeleton(iconStyle: .circle(size: AppIconSize.lg), trailing: .value)
    }

    /// A choice row (`accessory: .checkmark`): the row of a choice list, its title in `h4` and its empty circle (5.2.0);
    /// pass the icon's style when the rows have one.
    public static func checkmark(iconStyle: IconStyle? = nil) -> UniversalRowSkeleton {
        UniversalRowSkeleton(config: .settings, iconStyle: iconStyle, titleFont: AppTypography.h4, trailing: .selection)
    }

    /// A date row (`accessory: .date`): the icon, the title and the date in its capsule.
    public static var datePicker: UniversalRowSkeleton {
        UniversalRowSkeleton(iconStyle: .circle(size: AppIconSize.lg), trailing: .capsule)
    }

    public var body: some View {
        HStack(spacing: config.spacing) {
            if let iconStyle {
                IconSkeleton(style: iconStyle)
            }
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                SkeletonText(titleFont, width: 140)
                if showsSubtitle {
                    SkeletonText(AppTypography.bodySmall, width: 90)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailingView
        }
        .shimmer()
        .scaledPadding(.vertical, config.verticalPadding)
        .padding(.horizontal, config.horizontalPadding)
        .skeletonLoadingLabel()
    }

    @ViewBuilder
    private var trailingView: some View {
        switch trailing {
        case .empty:
            EmptyView()
        case .value:
            SkeletonText(AppTypography.body, width: 60)
        case .chevron:
            DisclosureChevron()
        case .toggle:
            Skeleton.capsule(height: 31, width: 51)
        case .capsule:
            Skeleton.capsule(height: 34, width: 110)
        case .selection:
            SelectionIndicator(isSelected: false)
        }
    }
}
