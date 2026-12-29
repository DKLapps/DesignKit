//
//  ClosingTests.swift
//  DesignKit Gallery snapshot tests
//
//  Not a picture: what holds a screen open (9.29.0). `.backSwipeFromEdge()` and
//  `.holdsUnsavedChanges` reach UIKit's navigation controller and a sheet's presentation behind
//  SwiftUI, so the test puts real screens in a window of the Gallery and looks at what UIKit was
//  told: which swipes are off, whether a sheet holds, and that nothing asks before closing.
//

import SwiftUI
import Testing
import UIKit
import DesignSupport
@testable import DesignComponents

@MainActor
@Observable
private final class ClosingModel {
    var path = NavigationPath()
    var hasChanges = false
    var showsSheet = false
}

private struct PushedForm: View {
    @Bindable var model: ClosingModel
    let edgeOnly: Bool

    var body: some View {
        NavigationStack(path: $model.path) {
            Text("Home")
                .navigationTitle("Home")
                .navigationDestination(for: Int.self) { _ in
                    Text("Form")
                        .navigationTitle("Form")
                        .holdsUnsavedChanges(model.hasChanges)
                        .backSwipeFromEdge(edgeOnly)
                }
                .navigationDestination(for: String.self) { Text($0) }
        }
    }
}

private struct FormInSheet: View {
    @Bindable var model: ClosingModel

    var body: some View {
        Text("Home")
            .sheet(isPresented: $model.showsSheet) {
                EditSheetContainer(
                    title: "Edit",
                    isSaveDisabled: false,
                    hasChanges: model.hasChanges,
                    wrapInForm: false,
                    onSave: {},
                    onCancel: { model.showsSheet = false }
                ) { Text("Form") }
            }
    }
}

extension ComponentSnapshots {
    @MainActor
    @Suite("Closing")
    struct Closing {
        private func window<V: View>(_ view: V) throws -> UIWindow {
            let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
            let window = UIWindow(windowScene: scene)
            window.windowLevel = .alert + 2
            window.rootViewController = UIHostingController(rootView: view)
            window.makeKeyAndVisible()
            return window
        }

        /// Waits until `condition` holds, two seconds at most.
        private func wait(_ what: Comment, until condition: () -> Bool) async throws {
            for _ in 0..<40 {
                if condition() { return }
                try await Task.sleep(for: .milliseconds(50))
            }
            Issue.record(what)
        }

        private func find<C: UIViewController>(_ type: C.Type, in controller: UIViewController?) -> C? {
            guard let controller else { return nil }
            if let found = controller as? C { return found }
            for child in controller.children {
                if let found = find(type, in: child) { return found }
            }
            return nil
        }

        @Test("Going back works from the edge alone while the screen shows, and from anywhere after it")
        func edgeOnly() async throws {
            let model = ClosingModel()
            let window = try window(PushedForm(model: model, edgeOnly: true))
            defer { window.isHidden = true }
            try await wait("No navigation controller") { find(UINavigationController.self, in: window.rootViewController) != nil }
            let navigation = try #require(find(UINavigationController.self, in: window.rootViewController))

            model.path.append(1)
            try await wait("The swipe from the middle stays on") {
                navigation.viewControllers.count == 2 && navigation.interactiveContentPopGestureRecognizer?.isEnabled == false
            }
            #expect(navigation.interactivePopGestureRecognizer?.isEnabled == true)
            #expect(navigation.topViewController?.navigationItem.backAction == nil)

            model.path.removeLast()
            try await wait("The swipe from the middle does not come back") {
                navigation.viewControllers.count == 1 && navigation.interactiveContentPopGestureRecognizer?.isEnabled == true
            }
        }

        @Test("With changes a pushed form goes back from its edge alone, and Back asks nothing")
        func pushedForm() async throws {
            let model = ClosingModel()
            let window = try window(PushedForm(model: model, edgeOnly: false))
            defer { window.isHidden = true }
            try await wait("No navigation controller") { find(UINavigationController.self, in: window.rootViewController) != nil }
            let navigation = try #require(find(UINavigationController.self, in: window.rootViewController))
            model.path.append(1)
            try await wait("The form is not pushed") { navigation.viewControllers.count == 2 }
            try await Task.sleep(for: .milliseconds(700))
            #expect(navigation.interactiveContentPopGestureRecognizer?.isEnabled == true)

            model.hasChanges = true
            try await wait("The swipe from the middle stays on") { navigation.interactiveContentPopGestureRecognizer?.isEnabled == false }
            #expect(navigation.interactivePopGestureRecognizer?.isEnabled == true)
            #expect(navigation.topViewController?.navigationItem.backAction == nil)

            model.hasChanges = false
            try await wait("The swipe from the middle does not come back") {
                navigation.interactiveContentPopGestureRecognizer?.isEnabled == true
            }
        }

        @Test("A screen opened from the form and closed again leaves the form held, beside a second gate")
        func comingBack() async throws {
            let model = ClosingModel()
            let window = try window(PushedForm(model: model, edgeOnly: true))
            defer { window.isHidden = true }
            try await wait("No navigation controller") { find(UINavigationController.self, in: window.rootViewController) != nil }
            let navigation = try #require(find(UINavigationController.self, in: window.rootViewController))
            model.path.append(1)
            model.hasChanges = true
            try await wait("The form is not held") {
                navigation.viewControllers.count == 2 && navigation.interactiveContentPopGestureRecognizer?.isEnabled == false
            }

            model.path.append("Picker")
            try await wait("The picker's swipe is held") {
                navigation.viewControllers.count == 3 && navigation.interactiveContentPopGestureRecognizer?.isEnabled == true
            }
            model.path.removeLast()
            try await wait("The form is let go") {
                navigation.viewControllers.count == 2 && navigation.interactiveContentPopGestureRecognizer?.isEnabled == false
            }
            // One gate letting go leaves the other's hold.
            model.hasChanges = false
            try await Task.sleep(for: .milliseconds(800))
            #expect(navigation.interactiveContentPopGestureRecognizer?.isEnabled == false)
        }

        @Test("A sheet with changes holds under a swipe down, and its own closing asks nothing")
        func sheet() async throws {
            let model = ClosingModel()
            let window = try window(FormInSheet(model: model))
            defer { window.isHidden = true }
            model.showsSheet = true
            try await wait("No sheet") { window.rootViewController?.presentedViewController != nil }
            let sheet = try #require(window.rootViewController?.presentedViewController)
            #expect(sheet.isModalInPresentation == false)

            model.hasChanges = true
            try await wait("The sheet does not hold") { sheet.isModalInPresentation }
            // UIKit ignores a dismissal in the middle of the sheet's own arrival.
            try await wait("The sheet is still coming up") { !sheet.isBeingPresented }

            model.showsSheet = false
            try await wait("The sheet does not close") { window.rootViewController?.presentedViewController == nil }
        }
    }
}
