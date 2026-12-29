//
//  BackSwipe.swift
//  DesignKit
//
//  The ways a finger closes a screen by accident (9.29.0). Since iOS 26 a swipe to the right from
//  anywhere on a pushed screen goes back, not only from its edge, so a miss beside a slider, a
//  card carousel or a chart closes it. SwiftUI has no switch for that swipe, UIKit has
//  (`interactiveContentPopGestureRecognizer`): `ClosingGate` is the bridge, one empty view
//  controller behind the screen that holds the swipes while the screen shows and gives them back
//  when it goes. `.backSwipeFromEdge()` is its public face here; `.confirmsUnsavedChanges`
//  (Sheets/UnsavedChanges.swift) uses the rest.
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
            ClosingGate(edgeOnly: isOn, asks: false, onAttempt: {})
                .frame(width: 0, height: 0)
                .accessibilityHidden(true)
        }
    }
}

/// Which swipes back a navigation controller's screens hold off, and what they were before, so two
/// gates on one screen, or a screen over another, never leave a swipe off behind them.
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

    private var middle: Set<ObjectIdentifier> = []
    private var edge: Set<ObjectIdentifier> = []

    /// Holds or frees each swipe for `holder`; a swipe works when nobody holds it.
    func set(middle holdsMiddle: Bool, edge holdsEdge: Bool, for holder: AnyObject, on controller: UINavigationController) {
        let id = ObjectIdentifier(holder)
        update(&middle, id, holdsMiddle, controller.interactiveContentPopGestureRecognizer)
        update(&edge, id, holdsEdge, controller.interactivePopGestureRecognizer)
    }

    private func update(_ holders: inout Set<ObjectIdentifier>, _ id: ObjectIdentifier, _ holds: Bool, _ swipe: UIGestureRecognizer?) {
        let wasHeld = !holders.isEmpty
        if holds { holders.insert(id) } else { holders.remove(id) }
        if !holders.isEmpty {
            swipe?.isEnabled = false
        } else if wasHeld {
            swipe?.isEnabled = true
        }
    }
}

/// Watches the ways out of the screen it lies behind: the swipes back, the back button and a
/// sheet's swipe down.
struct ClosingGate: UIViewControllerRepresentable {
    /// Going back works from the edge alone.
    let edgeOnly: Bool
    /// The back button, the edge swipe and the sheet's swipe call `onAttempt` instead of closing.
    let asks: Bool
    let onAttempt: () -> Void

    func makeUIViewController(context: Context) -> ClosingGateController {
        let controller = ClosingGateController()
        controller.update(edgeOnly: edgeOnly, asks: asks, onAttempt: onAttempt)
        return controller
    }

    func updateUIViewController(_ controller: ClosingGateController, context: Context) {
        controller.update(edgeOnly: edgeOnly, asks: asks, onAttempt: onAttempt)
    }

    static func dismantleUIViewController(_ controller: ClosingGateController, coordinator: ()) {
        controller.letGo()
    }
}

final class ClosingGateController: UIViewController, UIGestureRecognizerDelegate {
    private var edgeOnly = false
    private var asks = false
    private var onAttempt: () -> Void = {}
    private var isShowing = false

    private weak var heldNavigation: UINavigationController?
    private weak var heldScreen: UIViewController?
    private var edgeSwipe: UIScreenEdgePanGestureRecognizer?

    func update(edgeOnly: Bool, asks: Bool, onAttempt: @escaping () -> Void) {
        self.edgeOnly = edgeOnly
        self.asks = asks
        self.onAttempt = onAttempt
        apply()
    }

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

    // MARK: Holding

    private func apply() {
        guard isShowing else { return }
        watchSheet()
        guard let screen = pushedScreen, let navigation = screen.navigationController else { return }
        heldNavigation = navigation
        heldScreen = screen
        BackSwipeHolds.of(navigation).set(middle: edgeOnly || asks, edge: asks, for: self, on: navigation)
        watchBack(of: screen, in: navigation)
    }

    /// Gives the swipes and the back button back to the system.
    func letGo() {
        if let navigation = heldNavigation {
            BackSwipeHolds.of(navigation).set(middle: false, edge: false, for: self, on: navigation)
        }
        if let edgeSwipe {
            edgeSwipe.view?.removeGestureRecognizer(edgeSwipe)
            self.edgeSwipe = nil
        }
        if let heldScreen, asksOnBack(of: heldScreen) { heldScreen.navigationItem.backAction = nil }
        heldNavigation = nil
        heldScreen = nil
    }

    /// The screen of a navigation stack this gate lies in, when there is one to go back from.
    private var pushedScreen: UIViewController? {
        var candidate: UIViewController? = self
        while let current = candidate {
            if let navigation = current.parent as? UINavigationController {
                return navigation.viewControllers.first === current ? nil : current
            }
            candidate = current.parent
        }
        return nil
    }

    // MARK: The back button and the edge

    // Each gate knows its own action: a screen may carry two gates (`.backSwipeFromEdge()` beside
    // `.confirmsUnsavedChanges`), and the one that asks nothing must not take the other's away.
    private let backActionID = UIAction.Identifier("designkit.unsavedChanges.back.\(UUID().uuidString)")

    private func asksOnBack(of screen: UIViewController) -> Bool {
        screen.navigationItem.backAction?.identifier == backActionID
    }

    private func watchBack(of screen: UIViewController, in navigation: UINavigationController) {
        let isWatched = asksOnBack(of: screen)
        if asks {
            if !isWatched {
                screen.navigationItem.backAction = UIAction(identifier: backActionID) { [weak self] _ in
                    self?.onAttempt()
                }
            }
            if edgeSwipe == nil {
                let swipe = UIScreenEdgePanGestureRecognizer(target: self, action: #selector(swipedFromEdge(_:)))
                swipe.edges = navigation.view.effectiveUserInterfaceLayoutDirection == .rightToLeft ? .right : .left
                swipe.delegate = self
                navigation.view.addGestureRecognizer(swipe)
                edgeSwipe = swipe
            }
        } else {
            if isWatched { screen.navigationItem.backAction = nil }
            if let edgeSwipe {
                edgeSwipe.view?.removeGestureRecognizer(edgeSwipe)
                self.edgeSwipe = nil
            }
        }
    }

    @objc private func swipedFromEdge(_ swipe: UIScreenEdgePanGestureRecognizer) {
        if swipe.state == .began { onAttempt() }
    }

    // A list under the finger waits for the edge swipe, as it does for the system's.
    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldBeRequiredToFailBy other: UIGestureRecognizer
    ) -> Bool {
        gestureRecognizer === edgeSwipe && other is UIPanGestureRecognizer
    }

    // MARK: The sheet's swipe down

    /// With `interactiveDismissDisabled` the sheet only holds still under the finger: UIKit tells
    /// its delegate about the attempt, so the gate stands between it and SwiftUI's delegate and
    /// passes everything else on.
    private func watchSheet() {
        guard asks, let sheet = sheetController?.presentationController else { return }
        if let attempts = sheet.delegate as? SheetAttempts {
            attempts.onAttempt = { [weak self] in self?.onAttempt() }
            return
        }
        let attempts = SheetAttempts(passingOnTo: sheet.delegate)
        attempts.onAttempt = { [weak self] in self?.onAttempt() }
        // The presentation keeps the go-between alive as long as itself: its delegate is weak.
        objc_setAssociatedObject(sheet, &SheetAttempts.key, attempts, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        sheet.delegate = attempts
    }

    /// The controller presented as the sheet this gate is in.
    private var sheetController: UIViewController? {
        var top: UIViewController = self
        while let parent = top.parent { top = parent }
        return top.presentingViewController == nil ? nil : top
    }
}

/// The delegate of a sheet that hears a swipe down the sheet refused, and hands every other call to
/// the delegate it found (SwiftUI's, which keeps `isPresented` right).
final class SheetAttempts: NSObject, UIAdaptivePresentationControllerDelegate {
    static var key: UInt8 = 0

    // Read by NSObject's message forwarding, which belongs to no actor; UIKit calls it on the main one.
    nonisolated(unsafe) private weak var next: (any UIAdaptivePresentationControllerDelegate)?
    var onAttempt: () -> Void = {}

    init(passingOnTo next: (any UIAdaptivePresentationControllerDelegate)?) {
        self.next = next
    }

    func presentationControllerDidAttemptToDismiss(_ presentationController: UIPresentationController) {
        next?.presentationControllerDidAttemptToDismiss?(presentationController)
        onAttempt()
    }

    override func responds(to selector: Selector!) -> Bool {
        super.responds(to: selector) || (next?.responds(to: selector) ?? false)
    }

    override func forwardingTarget(for selector: Selector!) -> Any? {
        next
    }
}
