//
//  SymbolLabels.swift
//  DesignKit
//
//  The system's `systemImage:` initialisers with `symbol:` (8.29.0): the same control, its icon
//  `Image(symbol:)`, so it follows `DesignKitTheme.symbols`. Each takes the title as a
//  localized key, a string or a localized resource, as the system's does, and is `nonisolated`
//  with the same overload ranking (a literal title is a localized key).
//
//      Label(String(localized: "settings"), symbol: "gearshape")
//      Button("Close", symbol: "xmark", role: .cancel) { dismiss() }
//      Tab("tab.home", symbol: "house", value: AppTab.home) { HomeView() }
//
//  `python3 <DesignKit>/scripts/migrate.py --rules symbols` rewrites an app's calls.
//

import SwiftUI

public extension Label where Title == Text, Icon == Image {
    /// `Label(_:systemImage:)` in the app's symbol set.
    nonisolated init(_ titleKey: LocalizedStringKey, symbol name: String) {
        self.init { Text(titleKey) } icon: { Image(symbol: name) }
    }

    /// `Label(_:systemImage:)` in the app's symbol set.
    @_disfavoredOverload
    nonisolated init(_ titleResource: LocalizedStringResource, symbol name: String) {
        self.init { Text(titleResource) } icon: { Image(symbol: name) }
    }

    /// `Label(_:systemImage:)` in the app's symbol set.
    @_disfavoredOverload
    nonisolated init<S: StringProtocol>(_ title: S, symbol name: String) {
        self.init { Text(title) } icon: { Image(symbol: name) }
    }
}

public extension Button where Label == SwiftUI.Label<Text, Image> {
    /// `Button(_:systemImage:role:action:)` in the app's symbol set.
    nonisolated init(_ titleKey: LocalizedStringKey, symbol name: String, role: ButtonRole? = nil,
         action: @escaping @MainActor () -> Void) {
        self.init(role: role, action: action) { SwiftUI.Label(titleKey, symbol: name) }
    }

    /// `Button(_:systemImage:role:action:)` in the app's symbol set.
    @_disfavoredOverload
    nonisolated init(_ titleResource: LocalizedStringResource, symbol name: String, role: ButtonRole? = nil,
         action: @escaping @MainActor () -> Void) {
        self.init(role: role, action: action) { SwiftUI.Label(titleResource, symbol: name) }
    }

    /// `Button(_:systemImage:role:action:)` in the app's symbol set.
    @_disfavoredOverload
    nonisolated init<S: StringProtocol>(_ title: S, symbol name: String, role: ButtonRole? = nil,
                            action: @escaping @MainActor () -> Void) {
        self.init(role: role, action: action) { SwiftUI.Label(title, symbol: name) }
    }
}

public extension Menu where Label == SwiftUI.Label<Text, Image> {
    /// `Menu(_:systemImage:content:)` in the app's symbol set.
    nonisolated init(_ titleKey: LocalizedStringKey, symbol name: String, @ViewBuilder content: () -> Content) {
        self.init(content: content) { SwiftUI.Label(titleKey, symbol: name) }
    }

    /// `Menu(_:systemImage:content:)` in the app's symbol set.
    @_disfavoredOverload
    nonisolated init<S: StringProtocol>(_ title: S, symbol name: String, @ViewBuilder content: () -> Content) {
        self.init(content: content) { SwiftUI.Label(title, symbol: name) }
    }
}

public extension Toggle where Label == SwiftUI.Label<Text, Image> {
    /// `Toggle(_:systemImage:isOn:)` in the app's symbol set.
    nonisolated init(_ titleKey: LocalizedStringKey, symbol name: String, isOn: Binding<Bool>) {
        self.init(isOn: isOn) { SwiftUI.Label(titleKey, symbol: name) }
    }

    /// `Toggle(_:systemImage:isOn:)` in the app's symbol set.
    @_disfavoredOverload
    nonisolated init<S: StringProtocol>(_ title: S, symbol name: String, isOn: Binding<Bool>) {
        self.init(isOn: isOn) { SwiftUI.Label(title, symbol: name) }
    }
}

public extension Tab where Value: Hashable, Content: View, Label == SwiftUI.Label<Text, Image> {
    /// `Tab(_:systemImage:value:content:)` in the app's symbol set.
    nonisolated init(_ titleKey: LocalizedStringKey, symbol name: String, value: Value,
         @ViewBuilder content: () -> Content) {
        self.init(value: value, content: content) { SwiftUI.Label(titleKey, symbol: name) }
    }

    /// `Tab(_:systemImage:value:content:)` in the app's symbol set.
    @_disfavoredOverload
    nonisolated init<S: StringProtocol>(_ title: S, symbol name: String, value: Value,
                            @ViewBuilder content: () -> Content) {
        self.init(value: value, content: content) { SwiftUI.Label(title, symbol: name) }
    }
}

public extension ContentUnavailableView
where Label == SwiftUI.Label<Text, Image>, Description == Text?, Actions == EmptyView {
    /// `ContentUnavailableView(_:systemImage:description:)` in the app's symbol set.
    nonisolated init(_ title: LocalizedStringKey, symbol name: String, description: Text? = nil) {
        self.init {
            SwiftUI.Label(title, symbol: name)
        } description: {
            description
        } actions: {
            EmptyView()
        }
    }

    /// `ContentUnavailableView(_:systemImage:description:)` in the app's symbol set.
    @_disfavoredOverload
    nonisolated init<S: StringProtocol>(_ title: S, symbol name: String, description: Text? = nil) {
        self.init {
            SwiftUI.Label(title, symbol: name)
        } description: {
            description
        } actions: {
            EmptyView()
        }
    }
}
