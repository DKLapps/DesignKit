//
//  FormSection.swift
//  Tenra
//
//  Reusable wrapper for form sections with header/footer support
//  Reduces boilerplate in edit views
//  5.0.0: `style: .glass`, a Liquid Glass card that pads and spaces its rows: content that is
//  not a form (an assistant's reply, a short list). It was `ListCard` in 4.14.0.
//  8.0.0 (the owner's review of the app's screens): one look. Every section is a Liquid Glass
//  card, as in Tenra's Finances and Insights; it pads its rows at the sides and draws the
//  divider between them itself, under each row's text (RowDivider). `style:` is removed.
//  8.25.0: `isExpanded:`, a section that opens and closes under its title (an "Advanced" group),
//  on `ExpandableSection`'s line.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A titled group of rows on a Liquid Glass card (8.0.0: one look for forms, settings and
/// short lists).
///
/// The header stands 12 pt above the card (8.6.0). The card pads its rows at the sides
/// (`AppSpacing.lg`); the rows pad themselves only vertically, 12 pt (`UniversalRow`'s
/// `.standard`, docs/design-system.md §10). Between two rows the
/// section draws a `RowDivider` under the upper row's text, short of the card's trailing edge
/// by its padding; a custom row with something before its text says where with
/// `.rowDividerInset(_:)`. A row that scrolls under the card's edges (chips with their inset)
/// takes the card's whole width with `.fullWidthRow()`.
///
/// ```swift
/// FormSection(header: "Transaction") {
///     UniversalRow(config: .standard) { Text("Title") } trailing: {
///         FormTextField(text: $title, placeholder: "Title", style: .inline)
///     }
///     UniversalRow("Date", icon: "calendar", accessory: .date($date))
/// }
/// ```
///
/// With `isExpanded:` (8.25.0) the title opens and closes the section: an "Advanced" group of a
/// form, settings few people change. Closed, only the title shows, with a chevron.
///
/// ```swift
/// FormSection(header: "Advanced", isExpanded: $showsAdvanced) {
///     UniversalRow("Round to", icon: "number", accessory: .menu($rounding, options: roundings))
/// }
/// ```
public struct FormSection<Content: View>: View {
    let header: String?
    let footer: String?
    let isExpanded: Binding<Bool>?
    @ViewBuilder let content: Content

    public init(
        header: String? = nil,
        footer: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.header = header
        self.footer = footer
        self.isExpanded = nil
        self.content = content()
    }

    /// A section that opens and closes under its title (8.25.0).
    ///
    /// - Parameters:
    ///   - header: The title, which opens and closes the section; a chevron goes after it.
    ///   - footer: A line under the card, shown with it.
    ///   - isExpanded: Whether the card shows; the title toggles it.
    ///   - content: The section's rows.
    public init(
        header: String,
        footer: String? = nil,
        isExpanded: Binding<Bool>,
        @ViewBuilder content: () -> Content
    ) {
        self.header = header
        self.footer = footer
        self.isExpanded = isExpanded
        self.content = content()
    }

    public var body: some View {
        // 12 pt between the header and the card, and between the card and the footer (8.6.0;
        // the header stood 8 pt above the card before).
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            // Header; an empty one is left out (5.0.0). An expandable section's title opens and
            // closes it (8.25.0).
            if let header, !header.isEmpty {
                if let isExpanded {
                    ExpandableSectionToggle(isExpanded: isExpanded) {
                        ExpandableSectionTitle(header)
                    }
                } else {
                    HStack {
                        SectionHeader(header, style: .default)
                        Spacer()
                    }
                }
            }

            if isExpanded?.wrappedValue ?? true {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    DividedRows(padding: AppSpacing.lg) {
                        content
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    // 8.0.0: Liquid Glass, drawn behind the rows (`cardStyle()`), as every card
                    // of the app. Up to 7.x the form card was Material: iOS 26 took a glass card
                    // for the morph source of a menu inside it and collapsed a one-row section
                    // into the popover.
                    .cardStyle()

                    // Footer
                    if let footer = footer {
                        Text(footer)
                            .font(AppTypography.caption)
                            .foregroundStyle(AppColors.Text.secondary)
                            .padding(.horizontal, AppSpacing.lg)
                    }
                }
                // An expandable section's card rises in under its title, unclipped (8.25.0).
                .transition(.riseIn)
            }
        }
    }
}
