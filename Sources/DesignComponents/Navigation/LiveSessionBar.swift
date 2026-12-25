//
//  LiveSessionBar.swift
//  DesignKit
//
//  Something going on in the background, above the tabs (2.8.0): a recording dot that pulses
//  a few times when it appears or resumes (a pause sign when paused), the time since it started,
//  a detail (the distance), and a chevron that says a tap opens it. `.liveSessionAccessory` puts
//  it in the tab bar's accessory (iOS 26.1). Ported from Dalada's TripMiniPlayer; the recorder
//  stays in the app.
//
//  It stays on screen for hours over Liquid Glass (8.23.0): the dot is still between its beats,
//  and the system counts the clock, so nothing redraws the bar every frame or every second.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A session in progress: its state, its running time, a detail; a tap opens it.
///
/// ```swift
/// TabView { … }
///     .liveSessionAccessory(isEnabled: recorder.isActive) {
///         LiveSessionBar(startedAt: recorder.startedAt, isPaused: recorder.isPaused,
///                        detail: distance, accessibilityLabel: "Trip recording in progress") {
///             showsRecording = true
///         }
///     }
/// ```
public struct LiveSessionBar: View {
    let startedAt: Date?
    let isPaused: Bool
    let detail: String?
    let accessibilityLabel: String
    let onOpen: () -> Void

    @Environment(\.designKitMotion) private var designKitMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// Bumped to play the dot's beats.
    @State private var beats = 0

    /// - Parameters:
    ///   - startedAt: When it started; the clock counts from it ("12:05", "1:02:34").
    ///   - isPaused: A pause sign instead of the recording dot.
    ///   - detail: After the clock, in the secondary colour ("3.2 km"); hidden at the accessibility
    ///     text sizes, where the clock needs the room (9.23.0).
    public init(
        startedAt: Date?,
        isPaused: Bool = false,
        detail: String? = nil,
        accessibilityLabel: String,
        onOpen: @escaping () -> Void
    ) {
        self.startedAt = startedAt
        self.isPaused = isPaused
        self.detail = detail
        self.accessibilityLabel = accessibilityLabel
        self.onOpen = onOpen
    }

    public var body: some View {
        Button {
            onOpen()
        } label: {
            HStack(spacing: AppSpacing.md) {
                // A few beats when the bar appears and when the session resumes, then a still dot
                // (8.23.0): no loop recomposites the glass under it for the hours a session runs.
                // Reduce Motion, the system's request to save resources and
                // `.designKitMotion(false)` keep it still, as they keep the loops still.
                AmbientMotionGate { allowsAmbientMotion in
                    Icon(isPaused ? "pause.circle.fill" : "record.circle", size: AppIconSize.md)
                        .foregroundStyle(isPaused ? AppColors.Status.warning : AppColors.Status.negative)
                        .symbolEffect(.pulse, options: .repeat(.periodic(LiveSessionBarMetrics.beats)), value: beats)
                        .onChange(of: isPaused, initial: true) { _, paused in
                            if !paused && allowsAmbientMotion && designKitMotion { beats += 1 }
                        }
                }
                // The system counts it (8.23.0): no timeline redraws the bar every second.
                Group {
                    if let startedAt {
                        Text(timerInterval: startedAt...Date.distantFuture, countsDown: false)
                    } else {
                        Text(verbatim: Formatting.clockTime(0))
                    }
                }
                .monospacedDigit()
                // One line in a bar of a fixed height, the clock first to the room (9.23.0); at the
                // accessibility sizes the detail leaves it all of it.
                .lineLimit(1)
                .layoutPriority(1)
                if let detail, !dynamicTypeSize.isAccessibilitySize {
                    Text(verbatim: detail)
                        .foregroundStyle(AppColors.Text.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                Icon("chevron.up", size: AppIconSize.md, tint: .monochrome(AppColors.Text.tertiary))
            }
            .font(AppTypography.bodyEmphasis)
            .padding(.horizontal, AppSpacing.lg)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: accessibilityLabel))
    }
}

enum LiveSessionBarMetrics {
    /// The dot's beats when the bar appears or the session resumes.
    static let beats = 3
}

public extension View {
    /// Shows `bar` in the tab bar's bottom accessory while `isEnabled` (iOS 26.1 and later; on
    /// iOS 26.0 nothing is shown, so offer another way back to the session there).
    func liveSessionAccessory<Bar: View>(isEnabled: Bool, @ViewBuilder bar: @escaping () -> Bar) -> some View {
        modifier(LiveSessionAccessoryModifier(isEnabled: isEnabled, bar: bar))
    }
}

public enum LiveSessionAccessory {
    /// Whether the tab bar can show the bar on this system (iOS 26.1 and later).
    public static var isAvailable: Bool {
        if #available(iOS 26.1, *) { return true }
        return false
    }
}

private struct LiveSessionAccessoryModifier<Bar: View>: ViewModifier {
    let isEnabled: Bool
    let bar: () -> Bar

    func body(content: Content) -> some View {
        if #available(iOS 26.1, *) {
            content.tabViewBottomAccessory(isEnabled: isEnabled) {
                bar()
            }
        } else {
            content
        }
    }
}

// MARK: - Skeleton

/// Placeholder of a `LiveSessionBar`: the dot, the clock and the detail.
public struct LiveSessionBarSkeleton: View {
    public init() {}

    public var body: some View {
        HStack(spacing: AppSpacing.md) {
            Skeleton.circle(AppIconSize.md)
            SkeletonText(AppTypography.bodyEmphasis, width: 64)
            SkeletonText(AppTypography.bodyEmphasis, width: 48)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, AppSpacing.lg)
        .shimmer()
        .skeletonLoadingLabel()
    }
}
