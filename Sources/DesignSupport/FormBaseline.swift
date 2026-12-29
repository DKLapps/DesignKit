//
//  FormBaseline.swift
//  DesignKit
//
//  What a form held when it opened, so it can tell whether the person changed anything (9.29.0):
//  the `hasChanges` of `EditSheetContainer` and `.confirmsUnsavedChanges`.
//

/// The fields of a form as it opened. The form sets it once it has filled itself in, then asks
/// whether what it holds now is different.
///
/// ```swift
/// struct AccountForm: View {
///     private struct Fields: Equatable { var name: String; var balance: String }
///     @State private var baseline = FormBaseline<Fields>()
///     private var fields: Fields { Fields(name: name, balance: balance) }
///
///     var body: some View {
///         EditSheetContainer(title: "Account", isSaveDisabled: name.isEmpty,
///                            hasChanges: baseline.isChanged(fields), onSave: save, onCancel: close) { … }
///             .onAppear { fill(from: account); baseline.set(fields) }
///     }
/// }
/// ```
///
/// A value the app fills in later by itself (a suggested account, a rate that arrives) is no
/// change of the person's: call `set` again after it, or leave the field out.
public struct FormBaseline<Value: Equatable> {
    private var start: Value?

    public init() {}

    /// Remembers `value` as what the form opened with.
    public mutating func set(_ value: Value) {
        start = value
    }

    /// Remembers `value` only the first time: for an `onAppear` that comes again when the person
    /// returns from a screen the form pushed.
    public mutating func setIfNeeded(_ value: Value) {
        if start == nil { start = value }
    }

    /// Whether `value` differs from what the form opened with; `false` until `set` is called.
    public func isChanged(_ value: Value) -> Bool {
        guard let start else { return false }
        return start != value
    }
}
