//
//  UnsavedChanges.swift
//  DesignKit
//
//  "Close without saving?" (vNext): a form that holds what the person typed never goes by a missed
//  swipe. With changes, a sheet's swipe down, the back button and the swipe from the screen's edge
//  ask first; without, everything closes as the system does it. Apple's guidance for sheets: "If
//  people have unsaved changes in the sheet when they begin swiping to dismiss it, use an action
//  sheet to let them confirm their action."
//
//  On iOS 27 a sheet's swipe asks through SwiftUI's own `dismissalConfirmationDialog`; the rest,
//  and iOS 26, through one alert. Closing after a save is the app's `dismiss()` and never asks.
//

import SwiftUI
import DesignTokens
import DesignSupport

public extension View {
    /// Asks "Close without saving?" before the screen closes while `hasChanges` is true: on a
    /// sheet's swipe down, on the back button and on the swipe back from the edge of a pushed
    /// screen (its swipe from the middle is off meanwhile).
    ///
    /// A form in `EditSheetContainer` passes its `hasChanges:` there instead. A form with a bar of
    /// its own hands its ✕ over through `request`:
    ///
    /// ```swift
    /// @State private var isClosing = false
    ///
    /// NavigationStack {
    ///     form
    ///         .toolbar {
    ///             ToolbarItem(placement: .cancellationAction) {
    ///                 Button("Close", symbol: "xmark") { isClosing = true }
    ///             }
    ///         }
    /// }
    /// .confirmsUnsavedChanges(baseline.isChanged(fields), request: $isClosing)
    /// ```
    ///
    /// - Parameters:
    ///   - hasChanges: whether the person changed anything since the form opened (`FormBaseline`).
    ///   - request: set to true by the screen's own close button: the screen closes, or asks first.
    ///     It is set back at once.
    ///   - onClose: closes the screen; the environment's `dismiss` when `nil`.
    func confirmsUnsavedChanges(
        _ hasChanges: Bool,
        request: Binding<Bool> = .constant(false),
        onClose: (() -> Void)? = nil
    ) -> some View {
        modifier(UnsavedChangesModifier(hasChanges: hasChanges, request: request, onClose: onClose))
    }
}

private struct UnsavedChangesModifier: ViewModifier {
    let hasChanges: Bool
    @Binding var request: Bool
    let onClose: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @State private var isAsking = false

    func body(content: Content) -> some View {
        content
            .modifier(SheetSwipeQuestion(hasChanges: hasChanges))
            .background {
                ClosingGate(edgeOnly: false, asks: hasChanges) { isAsking = true }
                    .frame(width: 0, height: 0)
                    .accessibilityHidden(true)
            }
            .onChange(of: request) { _, isRequested in
                guard isRequested else { return }
                request = false
                if hasChanges { isAsking = true } else { close() }
            }
            .alert(UnsavedChangesText.title, isPresented: $isAsking) {
                Button(UnsavedChangesText.close, role: .destructive) { close() }
                Button(UnsavedChangesText.stay, role: .cancel) {}
            } message: {
                Text(UnsavedChangesText.message)
            }
    }

    private func close() {
        if let onClose { onClose() } else { dismiss() }
    }
}

/// A sheet's swipe down with changes: SwiftUI's own question from iOS 27; before, the sheet holds
/// and `ClosingGate` hears the attempt.
private struct SheetSwipeQuestion: ViewModifier {
    let hasChanges: Bool

    func body(content: Content) -> some View {
        #if compiler(>=6.4)
        if #available(iOS 27, *) {
            content.dismissalConfirmationDialog(
                LocalizedStringResource("unsavedChanges.title", defaultValue: "Close without saving?"),
                shouldPresent: hasChanges
            ) {
                Button(UnsavedChangesText.close, role: .destructive) {}
                Button(UnsavedChangesText.stay, role: .cancel) {}
            } message: {
                Text(UnsavedChangesText.message)
            }
        } else {
            content.interactiveDismissDisabled(hasChanges)
        }
        #else
        content.interactiveDismissDisabled(hasChanges)
        #endif
    }
}

/// The question's words, the same whichever way it is asked.
enum UnsavedChangesText {
    static var title: String { String(localized: "unsavedChanges.title", defaultValue: "Close without saving?") }
    static var message: String { String(localized: "unsavedChanges.message", defaultValue: "Your changes will be lost.") }
    static var close: String { String(localized: "unsavedChanges.close", defaultValue: "Close") }
    static var stay: String { String(localized: "unsavedChanges.stay", defaultValue: "Keep editing") }
}
