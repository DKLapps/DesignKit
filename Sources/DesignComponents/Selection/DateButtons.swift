//
//  DateButtons.swift
//  Tenra
//
//  Created on 2024
//

import SwiftUI
import DesignTokens
import DesignSupport

// MARK: - Style

/// How `DateButtons` save (9.33.0).
public enum DateButtonsStyle: Hashable, Sendable {
    /// Three buttons, "Yesterday", "Today" and "Date": a tap picks the day and saves at once.
    case days
    /// The day in a menu on the leading edge ("Today ⌄") and a filled "Save" in the rest of the
    /// line: picking a day changes the date only, "Save" saves with it. For someone who has not
    /// learned that the day buttons save.
    case save
}

// MARK: - Main DateButtons
public struct DateButtons: View {
    @Binding var selectedDate: Date
    var style: DateButtonsStyle = .days
    var isDisabled: Bool = false
    let onSave: (Date) -> Void
    @State private var showingDatePicker = false

    public init(
        selectedDate: Binding<Date>,
        style: DateButtonsStyle = .days,
        isDisabled: Bool = false,
        onSave: @escaping (Date) -> Void
    ) {
        self._selectedDate = selectedDate
        self.style = style
        self.isDisabled = isDisabled
        self.onSave = onSave
    }

    public var body: some View {
        DateButtonsContent(
            selectedDate: $selectedDate,
            style: style,
            isDisabled: isDisabled,
            onSave: onSave,
            showingDatePicker: $showingDatePicker
        )
    }
}

// MARK: - Shared Buttons Content
private struct DateButtonsContent: View {
    @Binding var selectedDate: Date
    var style: DateButtonsStyle = .days
    var isDisabled: Bool = false
    /// When set, the calendar picker cannot select a date after this (e.g. loan
    /// payments can't be future-dated — M-3). Quick buttons are yesterday/today only.
    var maxDate: Date? = nil
    let onSave: (Date) -> Void
    @Binding var showingDatePicker: Bool
    /// `.save`: the calendar's day until "Select", so "Cancel" leaves the date as it was.
    @State private var draftDate = Date()
    @Environment(\.pagePalette) private var palette

    // Кешируем вычисление вчерашней даты
    private var yesterday: Date? {
        Calendar.current.date(byAdding: .day, value: -1, to: Date())
    }
    
    private var today: Date {
        Date()
    }
    
    public var body: some View {
        // Group the glass buttons so they share one sampling region.
        GlassEffectContainer(spacing: AppSpacing.md) {
            HStack(spacing: AppSpacing.md) {
                switch style {
                case .days: dayButtons
                case .save: dayMenuAndSave
                }
            }
        }
        .padding(AppSpacing.md)
        .sheet(isPresented: $showingDatePicker) {
            DateButtonsDatePickerSheet(
                selectedDate: style == .save ? $draftDate : $selectedDate,
                maxDate: maxDate,
                onDateSelected: { date in
                    switch style {
                    case .days: onSave(date)
                    case .save: selectedDate = date
                    }
                    showingDatePicker = false
                }
            )
        }
    }

    // MARK: Days

    @ViewBuilder
    private var dayButtons: some View {
        // Yesterday - left
        Button(action: {
            if let yesterday = yesterday {
                selectedDate = yesterday
                onSave(yesterday)
            }
        }) {
            Text(String(localized: "date.yesterday"))
                .padding(AppSpacing.sm)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .disabled(isDisabled)

        // Today - center
        Button(action: {
            selectedDate = today
            onSave(today)
        }) {
            Text(String(localized: "date.today"))
                .padding(AppSpacing.sm)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .disabled(isDisabled)

        // Calendar - right
        Button(action: {
            showingDatePicker = true
        }) {
            Text(String(localized: "date.selectDate"))
                .padding(AppSpacing.sm)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .disabled(isDisabled)
    }

    // MARK: A day and Save (9.33.0)

    @ViewBuilder
    private var dayMenuAndSave: some View {
        Menu {
            Button { selectedDate = today } label: {
                dayItem(String(localized: "date.today"), isSelected: isToday)
            }
            if let yesterday {
                Button { selectedDate = yesterday } label: {
                    dayItem(String(localized: "date.yesterday"), isSelected: isYesterday)
                }
            }
            Button {
                draftDate = selectedDate
                showingDatePicker = true
            } label: {
                dayItem(String(localized: "date.selectDate"), isSelected: !isToday && !isYesterday)
            }
        } label: {
            HStack(spacing: AppSpacing.xs) {
                Text(verbatim: dayTitle)
                Icon("chevron.down", size: AppIconSize.xs)
            }
            .lineLimit(1)
            .padding(AppSpacing.sm)
        }
        .menuOrder(.fixed)
        .menuStyle(.button)
        .buttonStyle(.glass)
        .tint(AppColors.Text.primary)
        .layoutPriority(1)
        .disabled(isDisabled)
        .accessibilityLabel(Text(String(localized: "date.choose")))
        .accessibilityValue(Text(verbatim: dayTitle))

        Button {
            onSave(selectedDate)
        } label: {
            saveLabel
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(AppSpacing.sm)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glassProminent)
        .tint(palette?.accent ?? AppColors.accentFill)
        .disabled(isDisabled)
        .accessibilityLabel(Text(String(localized: "button.save")))
    }

    /// In the colour that reads on the fill where the page has a picture's accent, as `DSButton`'s.
    @ViewBuilder
    private var saveLabel: some View {
        let label = HStack(spacing: AppSpacing.xs) {
            Icon("checkmark", size: AppIconSize.sm)
            Text(String(localized: "button.save"))
        }
        .fontWeight(.semibold)
        if let palette {
            label.foregroundStyle(palette.onAccent)
        } else {
            label
        }
    }

    @ViewBuilder
    private func dayItem(_ title: String, isSelected: Bool) -> some View {
        if isSelected {
            Label(title, symbol: "checkmark")
        } else {
            Text(verbatim: title)
        }
    }

    private var isToday: Bool { Calendar.current.isDateInToday(selectedDate) }
    private var isYesterday: Bool { Calendar.current.isDateInYesterday(selectedDate) }

    /// "Today", "Yesterday" or the day itself, with its year when it is not this one.
    private var dayTitle: String {
        if isToday { return String(localized: "date.today") }
        if isYesterday { return String(localized: "date.yesterday") }
        let sameYear = Calendar.current.isDate(selectedDate, equalTo: today, toGranularity: .year)
        let format = Date.FormatStyle.dateTime.day().month(.abbreviated)
        return selectedDate.formatted(sameYear ? format : format.year())
    }
}

// MARK: - DatePicker Sheet Component
private struct DateButtonsDatePickerSheet: View {
    @Binding var selectedDate: Date
    var maxDate: Date? = nil
    let onDateSelected: (Date) -> Void
    @Environment(\.dismiss) var dismiss

    @ViewBuilder
    private var picker: some View {
        if let maxDate {
            DatePicker(
                String(localized: "date.choose"),
                selection: $selectedDate,
                in: ...maxDate,
                displayedComponents: .date
            )
        } else {
            DatePicker(
                String(localized: "date.choose"),
                selection: $selectedDate,
                displayedComponents: .date
            )
        }
    }

    public var body: some View {
        NavigationStack {
            picker
            .datePickerStyle(.graphical)
            .padding()
            .navigationTitle(String(localized: "date.choose"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "common.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "common.select")) {
                        onDateSelected(selectedDate)
                        dismiss()
                    }
                }
            }
        }
        .softScrollEdges()
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - View Extension для использования через safeAreaInset
public extension View {
    /// Добавляет DateButtons через safeAreaInset, чтобы компонент поднимался вместе с клавиатурой
    /// Используется в формах с текстовыми полями (AccountActionView, EditTransactionView, QuickAddTransactionView)
    /// `spotlightAnchor` (8.7.0) marks the buttons for a `.spotlight` above this view, for a hint
    /// that they also save ("pick the day, and it is saved"). `style: .save` (9.33.0) shows the day
    /// in a menu and a "Save" button in place of the three days.
    func dateButtonsSafeArea(
        selectedDate: Binding<Date>,
        style: DateButtonsStyle = .days,
        isDisabled: Bool = false,
        maxDate: Date? = nil,
        spotlightAnchor: AnyHashable? = nil,
        onSave: @escaping (Date) -> Void
    ) -> some View {
        // The soft edge under the buttons, named (5.1.0): built with Xcode 27 the style as it
        // comes is hard, a plate with a line (docs/gotchas.md).
        self
            .scrollEdgeEffectStyle(.soft, for: .bottom)
            .safeAreaBar(edge: .bottom) {
                DateButtonsContentWrapper(
                    selectedDate: selectedDate,
                    style: style,
                    isDisabled: isDisabled,
                    maxDate: maxDate,
                    onSave: onSave
                )
                .modifier(OptionalSpotlightAnchor(id: spotlightAnchor))
            }
    }
}

/// `.spotlightAnchor(id)` when there is an id.
private struct OptionalSpotlightAnchor: ViewModifier {
    let id: AnyHashable?

    func body(content: Content) -> some View {
        if let id {
            content.spotlightAnchor(id)
        } else {
            content
        }
    }
}

// MARK: - Wrapper для использования в safeAreaInset
private struct DateButtonsContentWrapper: View {
    @Binding var selectedDate: Date
    var style: DateButtonsStyle = .days
    var isDisabled: Bool = false
    var maxDate: Date? = nil
    let onSave: (Date) -> Void
    @State private var showingDatePicker = false

    public var body: some View {
        DateButtonsContent(
            selectedDate: $selectedDate,
            style: style,
            isDisabled: isDisabled,
            maxDate: maxDate,
            onSave: onSave,
            showingDatePicker: $showingDatePicker
        )
    }
}
