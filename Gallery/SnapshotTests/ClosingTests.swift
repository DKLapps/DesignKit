//
//  ClosingTests.swift
//  DesignKit Gallery snapshot tests
//
//  Not a picture: what holds a screen open (9.29.0). `.backSwipeFromEdge()` and
//  `.confirmsUnsavedChanges` reach UIKit's navigation controller and a sheet's presentation behind
//  SwiftUI, so the test puts real screens in a window of the Gallery and looks at what UIKit was
//  told: which swipes are off, what the back button does, and that the question comes up.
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
    var request = false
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
                        .confirmsUnsavedChanges(model.hasChanges, request: $model.request)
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

        private func alert(over window: UIWindow) -> UIAlertController? {
            var top = window.rootViewController
            while let next = top?.presentedViewController { top = next }
            return top as? UIAlertController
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

        @Test("With changes the back button and the edge ask, and without them again they do not")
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
            #expect(navigation.interactivePopGestureRecognizer?.isEnabled == true)

            model.hasChanges = true
            try await wait("The back button does not ask") { navigation.topViewController?.navigationItem.backAction != nil }
            #expect(navigation.interactiveContentPopGestureRecognizer?.isEnabled == false)
            #expect(navigation.interactivePopGestureRecognizer?.isEnabled == false)
            #expect(navigation.view.gestureRecognizers?.contains {
                $0 is UIScreenEdgePanGestureRecognizer && $0 !== navigation.interactivePopGestureRecognizer && $0.isEnabled
            } == true)

            model.hasChanges = false
            try await wait("The back button still asks") { navigation.topViewController?.navigationItem.backAction == nil }
            #expect(navigation.interactivePopGestureRecognizer?.isEnabled == true)

            model.hasChanges = true
            try await wait("The back button does not ask again") { navigation.topViewController?.navigationItem.backAction != nil }
            navigation.topViewController?.navigationItem.backAction?.performWithSender(nil, target: nil)
            try await wait("No question") { alert(over: window) != nil }
            #expect(alert(over: window)?.title == UnsavedChangesText.title)
            #expect(navigation.viewControllers.count == 2)
        }

        @Test("A screen opened from the form and closed again leaves the question on, beside a second gate")
        func comingBack() async throws {
            let model = ClosingModel()
            let window = try window(PushedForm(model: model, edgeOnly: true))
            defer { window.isHidden = true }
            try await wait("No navigation controller") { find(UINavigationController.self, in: window.rootViewController) != nil }
            let navigation = try #require(find(UINavigationController.self, in: window.rootViewController))
            model.path.append(1)
            try await wait("The form is not pushed") { navigation.viewControllers.count == 2 }
            let form = try #require(navigation.topViewController)
            model.hasChanges = true
            try await wait("The back button does not ask") { form.navigationItem.backAction != nil }

            model.path.append("Picker")
            try await wait("The picker's swipes are held") {
                navigation.viewControllers.count == 3 && navigation.interactiveContentPopGestureRecognizer?.isEnabled == true
                    && navigation.interactivePopGestureRecognizer?.isEnabled == true
            }
            model.path.removeLast()
            try await wait("The form is let go") {
                navigation.viewControllers.count == 2 && navigation.interactivePopGestureRecognizer?.isEnabled == false
            }
            // Past the pop's own animation, when every gate has been told.
            try await Task.sleep(for: .milliseconds(800))
            #expect(form.navigationItem.backAction != nil)
            #expect(navigation.interactiveContentPopGestureRecognizer?.isEnabled == false)
        }

        @Test("The form's own button closes it, or asks with changes")
        func ownButton() async throws {
            let model = ClosingModel()
            let window = try window(PushedForm(model: model, edgeOnly: false))
            defer { window.isHidden = true }
            try await wait("No navigation controller") { find(UINavigationController.self, in: window.rootViewController) != nil }
            let navigation = try #require(find(UINavigationController.self, in: window.rootViewController))
            model.path.append(1)
            try await wait("The form is not pushed") { navigation.viewControllers.count == 2 }
            model.request = true
            try await wait("The button does not close the form") { navigation.viewControllers.count == 1 }
            #expect(!model.request)

            model.hasChanges = true
            model.path.append(2)
            try await wait("The form is not pushed again") { navigation.viewControllers.count == 2 }
            model.request = true
            try await wait("No question") { alert(over: window) != nil }
            #expect(navigation.viewControllers.count == 2)
        }

        @Test("A sheet with changes asks when its swipe down is refused")
        func sheet() async throws {
            let model = ClosingModel()
            let window = try window(FormInSheet(model: model))
            defer { window.isHidden = true }
            model.showsSheet = true
            try await wait("No sheet") { window.rootViewController?.presentedViewController != nil }
            let sheet = try #require(window.rootViewController?.presentedViewController)
            #expect(sheet.isModalInPresentation == false)

            model.hasChanges = true
            try await wait("The swipe down is not watched") { sheet.presentationController?.delegate is SheetAttempts }
            #expect(sheet.isModalInPresentation)

            // SwiftUI still hears of the sheet through the go-between: closing by code works.
            model.showsSheet = false
            try await wait("The sheet does not close") { window.rootViewController?.presentedViewController == nil }

            model.showsSheet = true
            try await wait("No sheet again") { window.rootViewController?.presentedViewController?.presentationController?.delegate is SheetAttempts }
            let presentation = try #require(window.rootViewController?.presentedViewController?.presentationController)
            presentation.delegate?.presentationControllerDidAttemptToDismiss?(presentation)
            try await wait("No question") { alert(over: window) != nil }
        }
    }
}
