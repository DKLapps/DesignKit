//
//  ExpandableSection.swift
//  DesignKit
//
//  A part of a screen that opens and closes (8.25.0): a title or a summary line with a chevron,
//  and what opens under it. For what needs no action now but must stay at hand: closed loans
//  under the active ones (Tenra), a trip's participants under their avatars (Dalada), an
//  "Advanced" group of a form (`FormSection(header:isExpanded:)`).
//
//  Both apps drew it by hand: the system's `DisclosureGroup` clips what it opens to animate it,
//  and a glass card's glow reaches past its shape, so the clip cut it. Here the content comes in
//  with `.riseIn` and nothing is clipped.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A title or a summary line with a chevron, and what opens under it when it is tapped.
///
/// ```swift
/// // A title with how many things it holds:
/// ExpandableSection("Closed", count: closedLoans.count, isExpanded: $showsClosed) {
///     ForEach(closedLoans) { LoanCard(loan: $0) }
/// }
///
/// // Any summary line: a trip's participants as avatars and names.
/// ExpandableSection(isExpanded: $showsParticipants) {
///     HStack { AvatarGroup(names: names); Text(names.formatted()) }
/// } content: {
///     ForEach(participants) { row($0) }
/// }
/// ```
///
/// The whole line is one button: a light tap, the chevron turns from down to up, and the content
/// rises in under it (a fade under Reduce Motion). VoiceOver reads the line as a heading that is
/// expanded or collapsed. The content is laid out top to bottom `spacing` apart, the line's
/// distance from it too; it is not clipped, so glass cards keep their glow.
public struct ExpandableSection<Label: View, Content: View>: View {
    @Binding private var isExpanded: Bool
    private let spacing: CGFloat
    private let label: Label
    private let content: Content

    /// A section that opens and closes under a line of your own.
    ///
    /// - Parameters:
    ///   - isExpanded: Whether the content shows; the section toggles it.
    ///   - spacing: Between the line and the content, and between the content's views.
    ///   - label: The line: a title, or a summary of what opens (avatars and names). The chevron
    ///     goes after it.
    ///   - content: What opens under the line.
    public init(
        isExpanded: Binding<Bool>,
        spacing: CGFloat = AppSpacing.md,
        @ViewBuilder label: () -> Label,
        @ViewBuilder content: () -> Content
    ) {
        self._isExpanded = isExpanded
        self.spacing = spacing
        self.label = label()
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            ExpandableSectionToggle(isExpanded: $isExpanded) { label }
            if isExpanded {
                VStack(alignment: .leading, spacing: spacing) {
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .transition(.riseIn)
            }
        }
    }
}

public extension ExpandableSection where Label == ExpandableSectionTitle {
    /// A section that opens and closes under its title, in a section header's look, with how
    /// many things it holds.
    ///
    /// - Parameters:
    ///   - title: The section's title, in sentence case.
    ///   - count: How many things it holds, after the title in grey; nil shows none.
    ///   - isExpanded: Whether the content shows; the section toggles it.
    ///   - spacing: Between the title and the content, and between the content's views.
    ///   - content: What opens under the title.
    init(
        _ title: String,
        count: Int? = nil,
        isExpanded: Binding<Bool>,
        spacing: CGFloat = AppSpacing.md,
        @ViewBuilder content: () -> Content
    ) {
        self.init(isExpanded: isExpanded, spacing: spacing) {
            ExpandableSectionTitle(title, count: count)
        } content: {
            content()
        }
    }
}

/// The title of an `ExpandableSection` and of an expandable `FormSection`: a section header's
/// title (`SectionHeader`'s default style) and, in grey after it, how many things it holds.
public struct ExpandableSectionTitle: View {
    private let title: String
    private let count: Int?

    /// - Parameters:
    ///   - title: The section's title, in sentence case.
    ///   - count: How many things the section holds; nil shows none.
    public init(_ title: String, count: Int? = nil) {
        self.title = title
        self.count = count
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: AppSpacing.sm) {
            Text(title)
                .foregroundStyle(AppColors.Text.primary)
            if let count {
                Text(count, format: .number)
                    .foregroundStyle(AppColors.Text.secondary)
                    .monospacedDigit()
            }
        }
        .font(AppTypography.bodyEmphasis)
        .textCase(nil)
    }
}

/// The line that opens and closes a section: its label, the chevron at the end, one button.
struct ExpandableSectionToggle<Label: View>: View {
    @Binding var isExpanded: Bool
    @ViewBuilder var label: Label

    var body: some View {
        Button {
            HapticManager.play(.tap)
            withAnimation(AppAnimation.contentSpring) { isExpanded.toggle() }
        } label: {
            HStack(spacing: AppSpacing.md) {
                label
                    .frame(maxWidth: .infinity, alignment: .leading)
                ExpansionChevron(isExpanded: isExpanded)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isHeader)
        .accessibilityValue(isExpanded
            ? String(localized: "section.expanded", defaultValue: "Expanded")
            : String(localized: "section.collapsed", defaultValue: "Collapsed"))
    }
}

/// A chevron that points down while the section is closed and up while it is open: it says
/// "opens here", unlike `DisclosureChevron`'s forward one, which says "goes to a screen".
struct ExpansionChevron: View {
    let isExpanded: Bool

    var body: some View {
        Icon("chevron.down", size: AppIconSize.sm)
            .foregroundStyle(AppColors.Text.tertiary)
            .rotationEffect(.degrees(isExpanded ? 180 : 0))
            .accessibilityHidden(true)
    }
}
