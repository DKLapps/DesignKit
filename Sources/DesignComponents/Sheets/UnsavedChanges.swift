//
//  UnsavedChanges.swift
//  DesignKit
//
//  A form that holds what the person typed never goes by a missed swipe (9.29.0). With changes a
//  sheet does not follow a swipe down, and a pushed screen goes back from its edge alone; the cross
//  and the back button close at once, with no question (9.32.0: the owner found "Close without
//  saving?" one step too many). Without changes everything closes as the system does it.
//

import SwiftUI

public extension View {
    /// Holds the screen against a missed swipe while `hasChanges` is true: a sheet stays where it is
    /// under a swipe down, a pushed screen goes back by a swipe from its edge, not from its middle.
    /// Its own close button, the back button and `dismiss()` close it at once.
    ///
    /// A form in `EditSheetContainer` passes its `hasChanges:` there instead.
    ///
    /// ```swift
    /// NavigationStack {
    ///     form
    ///         .toolbar {
    ///             ToolbarItem(placement: .cancellationAction) {
    ///                 Button("Close", symbol: "xmark") { dismiss() }
    ///             }
    ///         }
    /// }
    /// .holdsUnsavedChanges(baseline.isChanged(fields))
    /// ```
    ///
    /// - Parameter hasChanges: whether the person changed anything since the form opened
    ///   (`FormBaseline`).
    func holdsUnsavedChanges(_ hasChanges: Bool) -> some View {
        interactiveDismissDisabled(hasChanges)
            .backSwipeFromEdge(hasChanges)
    }

    /// The name of 9.29.0, when the screen asked "Close without saving?". It asks nothing now:
    /// `request` closes the screen at once.
    @available(*, deprecated, message: "Use holdsUnsavedChanges(_:) and close the screen from its own button.")
    func confirmsUnsavedChanges(
        _ hasChanges: Bool,
        request: Binding<Bool> = .constant(false),
        onClose: (() -> Void)? = nil
    ) -> some View {
        modifier(ClosingRequest(request: request, onClose: onClose))
            .holdsUnsavedChanges(hasChanges)
    }
}

private struct ClosingRequest: ViewModifier {
    @Binding var request: Bool
    let onClose: (() -> Void)?

    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content.onChange(of: request) { _, isRequested in
            guard isRequested else { return }
            request = false
            if let onClose { onClose() } else { dismiss() }
        }
    }
}
