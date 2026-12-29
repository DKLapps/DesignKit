//
//  BackSwipe.swift
//  DesignKit
//
//  The ways a finger closes a screen by accident (9.29.0). Since iOS 26 a swipe to the right from
//  anywhere on a pushed screen goes back, not only from its edge, so a miss beside a slider, a
//  card carousel or a chart closes it. SwiftUI has no switch for that swipe, UIKit has
//  (`interactiveContentPopGestureRecognizer`): `ClosingGate` is the bridge, one empty view
//  controller behind the screen that holds the swipe while the screen shows and gives it back when
//  it goes. `.holdsUnsavedChanges` (Sheets/UnsavedChanges.swift) uses it for a form.
//
//  A screen opened by a zoom (`.zoomDestination`) has a dismissal of its own that neither SwiftUI
//  nor this reaches: a screen with input or something dragged sideways opens by a push.
//

import SwiftUI
import UIKit

public extension View {
    /// Going back by a swipe works from the screen's edge alone, not from its middle: for a pushed
    /// screen with something dragged sideways (a slider, a carousel, a chart). The back button
    /// stays, and the edge swipe with it.
    ///
    /// ```swift
    /// SettingsBackgroundScreen()
    ///     .backSwipeFromEdge()
    /// ```
    ///
    /// Outside a navigation stack it does nothing.
    func backSwipeFromEdge(_ isOn: Bool = true) -> some View {
        background {
            ClosingGate(edgeOnly: isOn)
                .frame(width: 0, height: 0)
                .accessibilityHidden(true)
        }
    }
}

/// Which screens hold off a navigation controller's swipe back from the middle, so two gates on one
/// screen, or a screen over another, never leave it off behind them.
@MainActor
final class BackSwipeHolds {
    private static let all = NSMapTable<UINavigationController, BackSwipeHolds>.weakToStrongObjects()

    /// The holds of `controller`, made on first use.
    static func of(_ controller: UINavigationController) -> BackSwipeHolds {
        if let holds = all.object(forKey: controller) { return holds }
        let holds = BackSwipeHolds()
        all.setObject(holds, forKey: controller)
        return holds
    }

    private var holders: Set<ObjectIdentifier> = []

    /// Holds or frees the swipe for `holder`; it works when nobody holds it.
    func set(_ holds: Bool, for holder: AnyObject, on controller: UINavigationController) {
        let wasHeld = !holders.isEmpty
        if holds { holders.insert(ObjectIdentifier(holder)) } else { holders.remove(ObjectIdentifier(holder)) }
        if !holders.isEmpty {
            controller.interactiveContentPopGestureRecognizer?.isEnabled = false
        } else if wasHeld {
            controller.interactiveContentPopGestureRecognizer?.isEnabled = true
        }
    }
}

/// Lies behind a screen and holds its swipe back from the middle while the screen shows.
struct ClosingGate: UIViewControllerRepresentable {
    /// Going back works from the edge alone.
    let edgeOnly: Bool

    func makeUIViewController(context: Context) -> ClosingGateController {
        let controller = ClosingGateController()
        controller.edgeOnly = edgeOnly
        return controller
    }

    func updateUIViewController(_ controller: ClosingGateController, context: Context) {
        controller.edgeOnly = edgeOnly
    }

    static func dismantleUIViewController(_ controller: ClosingGateController, coordinator: ()) {
        controller.letGo()
    }
}

final class ClosingGateController: UIViewController {
    var edgeOnly = false {
        didSet { apply() }
    }

    private var isShowing = false
    private weak var heldNavigation: UINavigationController?

    override func loadView() {
        view = UIView()
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
    }

    // Not from `viewWillAppear`: the screen under one that is being swiped back gets it with the
    // finger still down, and a swipe switched off in the middle of itself is cancelled. SwiftUI
    // sets the navigation controller up during the push, too.
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        isShowing = true
        apply()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        isShowing = false
        letGo()
    }

    private func apply() {
        guard isShowing, let navigation = navigationToGoBackIn else { return }
        heldNavigation = navigation
        BackSwipeHolds.of(navigation).set(edgeOnly, for: self, on: navigation)
    }

    /// Gives the swipe back to the system.
    func letGo() {
        if let navigation = heldNavigation {
            BackSwipeHolds.of(navigation).set(false, for: self, on: navigation)
        }
        heldNavigation = nil
    }

    /// The navigation stack this gate's screen was pushed on, when there is a screen to go back to.
    private var navigationToGoBackIn: UINavigationController? {
        var candidate: UIViewController? = self
        while let current = candidate {
            if let navigation = current.parent as? UINavigationController {
                return navigation.viewControllers.first === current ? nil : navigation
            }
            candidate = current.parent
        }
        return nil
    }
}
