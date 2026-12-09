//
//  MessageBannerPresenter.swift
//  DesignKit
//
//  A `MessageBanner` at the top of the screen over the whole app (8.27.0): over an open sheet,
//  the tab bar and navigation, as a toast stays over dialogs. It lives in a window of its own,
//  the size of the banner, so touches beside and under it reach the app; the window goes when
//  the banner does.
//
//  `.messageBanner(_:type:)` drives it from a screen's state, the way the apps already keep a
//  message (`@State var errorMessage: String?`); `MessageBannerPresenter.shared` shows one from
//  code.
//

import SwiftUI
import UIKit
import DesignTokens
import DesignSupport

/// Shows a `MessageBanner` over the whole app, sheets included, in a window of its own.
///
/// ```swift
/// MessageBannerPresenter.shared.show(MessageBanner.success("Saved"))
/// MessageBannerPresenter.shared.show(
///     MessageBanner(message: "Trip deleted", type: .info, actionTitle: "Undo") { restore() },
///     duration: .seconds(6)
/// )
/// ```
///
/// One banner at a time: a new one replaces the one up. It goes after `duration` (nil keeps
/// it until `dismiss()`), on a swipe up, or through `dismiss()`; then `onDismissed` runs.
@available(iOSApplicationExtension, unavailable)
@MainActor
public final class MessageBannerPresenter {
    /// The app's presenter.
    public static let shared = MessageBannerPresenter()

    private var window: UIWindow?
    private var onDismissed: (() -> Void)?
    private var timeout: Task<Void, Never>?
    /// Tells the banner up from one replaced or gone.
    private var presentation = 0

    init() {}

    /// Whether a banner is up.
    public var isPresenting: Bool { window != nil }

    /// Shows `banner` at the top of the screen, over sheets, the tab bar and navigation, and
    /// returns its number for `dismiss(_:)`; 0 when there is no foreground-active window scene
    /// (it shows nothing then).
    ///
    /// - Parameters:
    ///   - duration: How long it stays; nil keeps it until it is dismissed. Four seconds by
    ///     default, longer for a banner with an action (Undo) so it can be reached.
    ///   - onDismissed: Runs once it has gone: timed out, swiped away, dismissed or replaced.
    @discardableResult
    public func show(
        _ banner: MessageBanner,
        duration: Duration? = .seconds(4),
        onDismissed: (() -> Void)? = nil
    ) -> Int {
        guard let scene = MomentPresenter.activeScene else { return 0 }
        removeWindow(animated: false)

        presentation += 1
        let id = presentation
        let appWindow = scene.keyWindow ?? scene.windows.first { !$0.isHidden && $0.windowLevel == .normal }
        let bounds = appWindow?.bounds ?? scene.screen.bounds
        let top = appWindow?.safeAreaInsets.top ?? 0
        let width = min(bounds.width - 2 * AppSpacing.md, AppLayout.readableWidth)

        let host = UIHostingController(rootView: MessageBannerWindowRoot(banner: banner) { [weak self] in
            self?.dismiss(id)
        })
        host.view.backgroundColor = .clear
        host.safeAreaRegions = []
        let height = host.sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude)).height

        // The banner's own rect: touches beside and under it go to the app's window.
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: (bounds.width - width) / 2, y: top + AppSpacing.sm, width: width, height: height)
        window.windowLevel = MessageBannerPresenterMetrics.windowLevel
        window.backgroundColor = .clear
        window.overrideUserInterfaceStyle = MomentPresenter.interfaceStyle(of: appWindow)
        window.tintColor = UIColor(DesignKitTheme.accent)
        window.rootViewController = host
        // Visible without becoming key: the app's window keeps the keyboard and key status.
        window.isHidden = false

        self.window = window
        self.onDismissed = onDismissed
        if let duration {
            timeout = Task { @MainActor [weak self] in
                try? await Task.sleep(for: duration)
                guard !Task.isCancelled else { return }
                self?.dismiss(id)
            }
        }
        return id
    }

    /// Takes the banner away, whichever is up.
    public func dismiss() {
        dismiss(presentation)
    }

    /// Takes away the banner `show` numbered `id`, if it is still up; a later one stays.
    public func dismiss(_ id: Int) {
        guard id == presentation, window != nil else { return }
        removeWindow(animated: true)
    }

    /// The banner leaves upwards (only fades under Reduce Motion), then its window goes and
    /// `onDismissed` runs.
    private func removeWindow(animated: Bool) {
        guard let window else { return }
        let dismissed = onDismissed
        self.window = nil
        onDismissed = nil
        timeout?.cancel()
        timeout = nil

        let finish = {
            window.isHidden = true
            window.rootViewController = nil
            dismissed?()
        }
        guard animated else { return finish() }
        let reduceMotion = UIAccessibility.isReduceMotionEnabled
        UIView.animate(withDuration: MessageBannerPresenterMetrics.exitDuration, delay: 0, options: [.curveEaseIn]) {
            window.alpha = 0
            if !reduceMotion {
                window.transform = CGAffineTransform(translationX: 0, y: MessageBannerPresenterMetrics.exitOffset)
            }
        } completion: { _ in
            finish()
        }
    }
}

enum MessageBannerPresenterMetrics {
    /// Above the app's windows and its sheets, below a moment (`MomentPresenter`) and system
    /// alerts.
    static let windowLevel = UIWindow.Level.alert - 2
    /// The exit: quick, the way it came (`MotionBudget.exit`; UIKit's ease-in is the
    /// accelerating curve of `AppAnimation.exit`).
    static let exitDuration: TimeInterval = MotionBudget.exit
    static let exitOffset: CGFloat = -12
    /// How far up a swipe takes the banner away.
    static let swipeDistance: CGFloat = 20
}

/// The banner in its window: the app's accent, and a swipe up takes it away.
private struct MessageBannerWindowRoot: View {
    let banner: MessageBanner
    let dismiss: () -> Void

    @State private var drag: CGFloat = 0

    init(banner: MessageBanner, dismiss: @escaping () -> Void) {
        self.banner = banner
        self.dismiss = dismiss
    }

    var body: some View {
        banner
            .offset(y: min(drag, 0))
            .gesture(
                DragGesture(minimumDistance: 8)
                    .onChanged { drag = $0.translation.height }
                    .onEnded { value in
                        if value.translation.height < -MessageBannerPresenterMetrics.swipeDistance {
                            dismiss()
                        } else {
                            withAnimation(AppAnimation.snappy) { drag = 0 }
                        }
                    }
            )
            .tint(DesignKitTheme.accent)
    }
}

// MARK: - From a screen's state

public extension View {
    /// Shows `message` as a `MessageBanner` over the whole app while it is set, over an open
    /// sheet too, and sets it back to nil once the banner has gone (after `duration`, or on a
    /// swipe up). Put it on the screen that keeps the message, wherever the banner should show.
    ///
    /// ```swift
    /// .messageBanner($errorMessage, type: .error)
    /// .messageBanner($deletedTrip, type: .info, actionTitle: "Undo") { restore() }
    /// ```
    ///
    /// One banner at a time across the app: a new message replaces the one up.
    @available(iOSApplicationExtension, unavailable)
    func messageBanner(
        _ message: Binding<String?>,
        type: MessageBanner.MessageType,
        duration: Duration? = .seconds(4)
    ) -> some View {
        modifier(MessageBannerModifier(message: message, type: type, actionTitle: nil, action: nil, duration: duration))
    }

    /// A banner with an action ("Undo", "Retry"); it stays six seconds by default so the action
    /// can be reached. The action does not take the banner away: set the message to nil in it.
    @available(iOSApplicationExtension, unavailable)
    func messageBanner(
        _ message: Binding<String?>,
        type: MessageBanner.MessageType,
        actionTitle: String,
        duration: Duration? = .seconds(6),
        action: @escaping () -> Void
    ) -> some View {
        modifier(MessageBannerModifier(message: message, type: type, actionTitle: actionTitle, action: action, duration: duration))
    }
}

@available(iOSApplicationExtension, unavailable)
private struct MessageBannerModifier: ViewModifier {
    @Binding var message: String?
    let type: MessageBanner.MessageType
    let actionTitle: String?
    let action: (() -> Void)?
    let duration: Duration?

    /// The number of the banner this modifier put up.
    @State private var shown = 0

    init(
        message: Binding<String?>,
        type: MessageBanner.MessageType,
        actionTitle: String?,
        action: (() -> Void)?,
        duration: Duration?
    ) {
        _message = message
        self.type = type
        self.actionTitle = actionTitle
        self.action = action
        self.duration = duration
    }

    func body(content: Content) -> some View {
        content
            .onChange(of: message, initial: true) { _, text in
                guard let text else {
                    MessageBannerPresenter.shared.dismiss(shown)
                    return
                }
                let binding = $message
                shown = MessageBannerPresenter.shared.show(banner(text), duration: duration) {
                    // Gone on its own: the message goes too, unless it changed meanwhile.
                    if binding.wrappedValue == text { binding.wrappedValue = nil }
                }
            }
    }

    private func banner(_ text: String) -> MessageBanner {
        if let actionTitle, let action {
            return MessageBanner(message: text, type: type, actionTitle: actionTitle, action: action)
        }
        return MessageBanner(message: text, type: type)
    }
}
