//
//  SlideToConfirm.swift
//  DesignKit
//
//  Slide to confirm (vNext): a track with its prompt and a round handle the finger pulls to
//  the end. Let go early and it springs back; reach the end and the handle becomes a check,
//  the track fills, a success haptic plays. For a step that should not happen by a stray tap:
//  paying, sending money, finishing a trip. What the step does stays in the app; it resets
//  the control by setting `isConfirmed` back to false.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// "Slide to pay" with a handle pulled to the end.
///
/// ```swift
/// SlideToConfirm("Slide to pay", isConfirmed: $paid)
///     .onChange(of: paid) { _, paid in if paid { pay() } }
/// ```
///
/// VoiceOver reads it as a button: a double tap confirms.
public struct SlideToConfirm: View {
    let title: String
    let confirmedTitle: String?
    let systemImage: String
    let tint: Color
    @Binding var isConfirmed: Bool

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @Environment(\.layoutDirection) private var layoutDirection
    /// How far the handle is pulled, 0…1.
    @State private var progress: CGFloat = 0
    @State private var isDragging = false
    @State private var width: CGFloat = 0

    /// - Parameters:
    ///   - title: The prompt in the track ("Slide to pay").
    ///   - confirmedTitle: What the full track says once confirmed ("Paid"); the prompt stays
    ///     when `nil`.
    ///   - systemImage: The handle's symbol before it becomes a check.
    ///   - tint: The handle and the filled track.
    ///   - isConfirmed: Set when the handle reaches the end; set it back to `false` to reset.
    public init(
        _ title: String,
        confirmedTitle: String? = nil,
        systemImage: String = "arrow.right",
        tint: Color = DesignKitTheme.accent,
        isConfirmed: Binding<Bool>
    ) {
        self.title = title
        self.confirmedTitle = confirmedTitle
        self.systemImage = systemImage
        self.tint = tint
        self._isConfirmed = isConfirmed
    }

    private var allowsMotion: Bool { !reduceMotion && designKitMotion }
    private var travel: CGFloat { max(0, width - SlideToConfirmMetrics.handle - SlideToConfirmMetrics.inset * 2) }
    private var shown: CGFloat { isConfirmed ? 1 : progress }

    public var body: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(AppColors.Background.fillOnLight)
                .overlay(Capsule().strokeBorder(AppColors.Border.normal, lineWidth: 1))

            // The filled part behind the handle.
            Capsule()
                .fill(tint.opacity(isConfirmed ? 1 : SlideToConfirmMetrics.fillOpacity))
                .frame(width: SlideToConfirmMetrics.handle + SlideToConfirmMetrics.inset * 2 + travel * shown)

            label
                .frame(maxWidth: .infinity)
                .padding(.leading, SlideToConfirmMetrics.handle * (isConfirmed ? 0 : 1))

            handle
                .padding(.leading, SlideToConfirmMetrics.inset)
                .offset(x: travel * shown)
                .gesture(drag)
        }
        .frame(height: SlideToConfirmMetrics.height)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { newWidth in
            width = newWidth
        }
        // The track runs left to right in every language: a slide is a direction on screen.
        .environment(\.layoutDirection, .leftToRight)
        .opacity(isEnabled ? 1 : SlideToConfirmMetrics.disabledOpacity)
        .hapticCue(.tap, trigger: isDragging) { _, dragging in dragging }
        .hapticCue(.confirm, trigger: isConfirmed) { _, confirmed in confirmed }
        .onChange(of: isConfirmed) { _, confirmed in
            if !confirmed {
                withAnimation(AppAnimation.motion(AppAnimation.smooth, reduceMotion: !allowsMotion)) { progress = 0 }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isConfirmed ? (confirmedTitle ?? title) : title)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            guard isEnabled, !isConfirmed else { return }
            confirm()
        }
    }

    private var label: some View {
        Text(isConfirmed ? (confirmedTitle ?? title) : title)
            .font(AppTypography.bodyEmphasis)
            .foregroundStyle(isConfirmed ? AppColors.Text.onAccent : AppColors.Text.secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            // The prompt fades as the handle covers it.
            .opacity(isConfirmed ? 1 : Double(max(0, 1 - progress * SlideToConfirmMetrics.fadeRate)))
            .thinkingShimmer(isActive: !isConfirmed && !isDragging && isEnabled && allowsMotion)
            .padding(.horizontal, AppSpacing.lg)
            .environment(\.layoutDirection, layoutDirection)
    }

    private var handle: some View {
        Circle()
            .fill(isConfirmed ? AppColors.Text.onAccent : tint)
            .frame(width: SlideToConfirmMetrics.handle, height: SlideToConfirmMetrics.handle)
            .overlay {
                Icon(isConfirmed ? "checkmark" : systemImage, size: AppIconSize.lg,
                     tint: .monochrome(isConfirmed ? tint : AppColors.Text.onAccent), scalesWithText: false)
                    .contentTransition(.symbolEffect(.replace))
            }
            .scaleEffect(isDragging ? SlideToConfirmMetrics.pressedScale : 1)
            .shadow(color: .black.opacity(0.15), radius: 6, y: 2)
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard isEnabled, !isConfirmed, travel > 0 else { return }
                if !isDragging {
                    withAnimation(AppAnimation.snappy) { isDragging = true }
                }
                progress = min(max(value.translation.width / travel, 0), 1)
            }
            .onEnded { value in
                guard isEnabled, !isConfirmed, travel > 0 else { return }
                withAnimation(AppAnimation.snappy) { isDragging = false }
                // A quick flick that would carry past the end counts too.
                let projected = value.predictedEndTranslation.width / travel
                if progress >= SlideToConfirmMetrics.threshold || projected >= 1.2 {
                    confirm()
                } else {
                    withAnimation(AppAnimation.motion(AppAnimation.bouncy, reduceMotion: !allowsMotion)) { progress = 0 }
                }
            }
    }

    private func confirm() {
        withAnimation(AppAnimation.motion(AppAnimation.bouncy, reduceMotion: !allowsMotion)) {
            progress = 1
            isConfirmed = true
        }
    }
}

public enum SlideToConfirmMetrics {
    public static let height: CGFloat = 64
    static let handle: CGFloat = 56
    static let inset: CGFloat = (height - handle) / 2
    /// How far the handle must be pulled to confirm on release.
    static let threshold: CGFloat = 0.9
    static let fillOpacity: Double = 0.18
    static let fadeRate: CGFloat = 1.6
    static let pressedScale: CGFloat = 0.94
    static let disabledOpacity: Double = 0.45
}
