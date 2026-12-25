//
//  ChipPicker.swift
//  DesignKit
//
//  A horizontal row of chips with an optional caption above: one-or-none selection
//  (Dalada's check-in conditions) or several at once (filters, 0.6.0 — Material filter
//  chips, Carbon / Atlassian tag groups). Tapping a selected chip clears it.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// Horizontally scrolling chips.
///
/// ```swift
/// // One or none
/// ChipPicker("Weather", options: Weather.allCases, selection: $weather) { $0.title }
/// // Several, with icons
/// ChipPicker(options: PlaceType.allCases, selection: $types,
///            systemImage: { $0.systemImage }) { $0.title }
/// ```
///
/// `allTitle` (2.8.0) adds an "All" chip in front, selected while nothing is picked; tapping it
/// clears the selection:
///
/// ```swift
/// ChipPicker(options: PlaceType.allCases, selection: $types, allTitle: "All") { $0.title }
/// ```
///
/// `inset` (3.1.0) keeps the caption and the first chip off the edge while the chips still scroll
/// to it: a picker inside a `FormSection` card passes the card's padding, and with an inset the
/// picker takes the section's whole width (`fullWidthRow()`, 8.0.0).
///
/// ```swift
/// FormSection { ChipPicker("Bite", options: …, selection: $bite, inset: AppSpacing.lg) { … } }
/// ```
///
/// Chips use `filterChipStyle(isSelected:)` and carry the `.isSelected` trait. A fixed
/// 2–4 way switch → `SegmentedPicker`; a filter that opens a menu → `UniversalFilterButton`.
public struct ChipPicker<Option: Hashable>: View {
    private enum Selection {
        case single(Binding<Option?>)
        case multiple(Binding<Set<Option>>)
    }

    let title: String?
    let options: [Option]
    private let selection: Selection
    let systemImage: ((Option) -> String?)?
    let label: (Option) -> String
    let allTitle: String?
    let inset: CGFloat

    /// One or none: `selection` is `nil` when nothing is picked.
    public init(
        _ title: String? = nil,
        options: [Option],
        selection: Binding<Option?>,
        allTitle: String? = nil,
        systemImage: ((Option) -> String?)? = nil,
        inset: CGFloat = 0,
        label: @escaping (Option) -> String
    ) {
        self.title = title
        self.options = options
        self.selection = .single(selection)
        self.allTitle = allTitle
        self.systemImage = systemImage
        self.inset = inset
        self.label = label
    }

    /// Several at once: each tap adds or removes the option.
    public init(
        _ title: String? = nil,
        options: [Option],
        selection: Binding<Set<Option>>,
        allTitle: String? = nil,
        systemImage: ((Option) -> String?)? = nil,
        inset: CGFloat = 0,
        label: @escaping (Option) -> String
    ) {
        self.title = title
        self.options = options
        self.selection = .multiple(selection)
        self.allTitle = allTitle
        self.systemImage = systemImage
        self.inset = inset
        self.label = label
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            if let title {
                Text(verbatim: title)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.secondary)
                    .padding(.horizontal, inset)
            }
            ScrollViewReader { row in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppSpacing.sm) {
                        if let allTitle {
                            let selected = isEmpty
                            Button {
                                clear()
                                HapticManager.selection()
                            } label: {
                                Text(verbatim: allTitle)
                            }
                            .buttonStyle(.plain)
                            .filterChipStyle(isSelected: selected)
                            .accessibilityAddTraits(selected ? .isSelected : [])
                        }
                        ForEach(options, id: \.self) { option in
                            let selected = isSelected(option)
                            Button {
                                toggle(option)
                                HapticManager.selection()
                            } label: {
                                chipLabel(option)
                            }
                            .buttonStyle(.plain)
                            .filterChipStyle(isSelected: selected)
                            .accessibilityAddTraits(selected ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, AppSpacing.xxs)
                }
                // Opened on a chip past the edge, the row shows it (9.24.0).
                .onAppear {
                    if case .single(let binding) = selection, let picked = binding.wrappedValue { row.scrollTo(picked) }
                }
            }
            // The first chip starts at the inset; the row still scrolls to the edge.
            .modifier(ChipRowInset(inset: inset))
        }
        .padding(.vertical, AppSpacing.xs)
        // 8.0.0: in a FormSection, the chips scroll under the card's edges.
        .modifier(ChipPickerSectionRow(inset: inset))
    }

    @ViewBuilder
    private func chipLabel(_ option: Option) -> some View {
        if let symbol = systemImage?(option) {
            HStack(spacing: AppSpacing.xxs) {
                Icon(symbol, size: AppIconSize.sm)
                Text(verbatim: label(option))
            }
        } else {
            Text(verbatim: label(option))
        }
    }

    private func isSelected(_ option: Option) -> Bool {
        switch selection {
        case .single(let binding): return binding.wrappedValue == option
        case .multiple(let binding): return binding.wrappedValue.contains(option)
        }
    }

    /// Nothing picked: the "All" chip is on.
    private var isEmpty: Bool {
        switch selection {
        case .single(let binding): return binding.wrappedValue == nil
        case .multiple(let binding): return binding.wrappedValue.isEmpty
        }
    }

    private func clear() {
        switch selection {
        case .single(let binding): binding.wrappedValue = nil
        case .multiple(let binding): binding.wrappedValue = []
        }
    }

    private func toggle(_ option: Option) {
        switch selection {
        case .single(let binding):
            binding.wrappedValue = binding.wrappedValue == option ? nil : option
        case .multiple(let binding):
            if binding.wrappedValue.contains(option) {
                binding.wrappedValue.remove(option)
            } else {
                binding.wrappedValue.insert(option)
            }
        }
    }
}

/// With an inset, a whole-width row of a `FormSection` (8.0.0); without one, an ordinary row.
private struct ChipPickerSectionRow: ViewModifier {
    let inset: CGFloat

    @ViewBuilder
    func body(content: Content) -> some View {
        if inset > 0 {
            content
                .fullWidthRow()
        } else {
            content
        }
    }
}

/// The chips' scroll margin when the picker sits inside a card; nothing at all without an inset,
/// so a picker in a list keeps the system's margins.
private struct ChipRowInset: ViewModifier {
    let inset: CGFloat

    func body(content: Content) -> some View {
        if inset > 0 {
            content.contentMargins(.horizontal, inset, for: .scrollContent)
        } else {
            content
        }
    }
}

// MARK: - Skeleton

/// Placeholder of a `ChipPicker`: the title and a row of chips with the chips' corner.
public struct ChipPickerSkeleton: View {
    let count: Int
    let showsTitle: Bool

    public init(count: Int = 4, showsTitle: Bool = true) {
        self.count = max(1, count)
        self.showsTitle = showsTitle
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            if showsTitle {
                SkeletonText(AppTypography.caption, width: 80)
            }
            HStack(spacing: AppSpacing.sm) {
                ForEach(0..<count, id: \.self) { index in
                    // A chip's own layout (filterChipStyle), invisible, in its corner.
                    Text(verbatim: "Ag")
                        .font(AppTypography.bodySmall.weight(.medium))
                        .hidden()
                        .frame(width: index.isMultiple(of: 2) ? 56 : 72)
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.vertical, AppSpacing.sm)
                        .background(Skeleton.fill, in: RoundedRectangle(cornerRadius: AppRadius.xl))
                }
            }
            .padding(.vertical, AppSpacing.xxs)
        }
        .padding(.vertical, AppSpacing.xs)
        .shimmer()
        .skeletonLoadingLabel()
    }
}
