//
//  LinearProgressBar.swift
//  Tenra
//
//  Reusable horizontal budget progress bar with over-budget state.
//  Extracted from InsightsCardView and InsightDetailView (Phase 26).
//

import SwiftUI
import DesignTokens
import DesignSupport

/// Horizontal progress bar for budget utilisation.
///
/// Visual model:
/// - `percentage ≤ 100` → single segment in `color`, width = `percentage / 100` of bar.
/// - `percentage > 100` → bar fills full width split into two segments:
///   the leading `100 / percentage` portion in `color` (the original budget),
///   the trailing `(percentage - 100) / percentage` portion in `AppColors.Status.negative`
///   (the overshoot). Higher overshoot ⇒ larger red zone, so magnitude is visible
///   instead of a flat 100 % red bar at any percentage above 100.
/// - `projectedPercentage` set (forecast mode, 2026-07 visual refresh) → the scale
///   becomes `max(projected, 110)` so the 100% LIMIT TICK sits inside the track:
///   solid `color` up to `percentage` (the fact), translucent `color` from there to
///   the projection (forecast grammar: translucent = not yet real), destructive
///   tick at the limit. The projection visibly crossing the tick IS the message.
///
/// - Parameter percentage: 0–100+ (raw, not clamped)
/// - Parameter isOverBudget: true → renders the destructive overshoot segment
/// - Parameter color: brand color for the category (the in-budget portion)
/// - Parameter height: bar height in points (default 8; InsightsCardView uses 6)
/// - Parameter projectedPercentage: end-of-period projection (enables forecast mode)
public struct LinearProgressBar: View {
    let percentage: Double
    let isOverBudget: Bool
    let color: Color
    var height: CGFloat = 8
    /// Sweep-from-zero entrance. Disable in lazy lists/feeds — `onAppear`
    /// re-fires on every row re-materialisation during scroll.
    var animatesOnAppear: Bool = true
    /// End-of-period projected consumption (0–100+); enables forecast mode.
    var projectedPercentage: Double? = nil

    @Environment(\.pagePalette) private var palette
    /// The palette's accent in place of the app's on a page of a picture's colour (9.23.0).
    private var fill: Color { PagePalette.accent(color, on: palette) }

    @State private var displayPercentage: Double = 0
    /// Reduce-Motion-aware (nil under Reduce Motion → instant jump, no sweep).
    private var fillAnimation: Animation? { AppAnimation.progressFillAnimation }

    private var baseRatio: Double {
        if let projected = projectedPercentage {
            let scale = max(projected, 110)
            return min(max(displayPercentage, 0), scale) / scale
        }
        if isOverBudget {
            return displayPercentage > 0 ? min(100.0 / displayPercentage, 1.0) : 0.0
        } else {
            return min(max(displayPercentage, 0), 100) / 100.0
        }
    }

    private var overshootRatio: Double {
        guard projectedPercentage == nil else { return 0 }
        guard isOverBudget, displayPercentage > 100 else { return 0 }
        return 1.0 - min(100.0 / displayPercentage, 1.0)
    }

    /// Forecast-mode translucent segment: fact → projection, as a track fraction.
    private var projectionRatio: Double {
        guard let projected = projectedPercentage, projected > displayPercentage else { return 0 }
        let scale = max(projected, 110)
        return (min(projected, scale) - max(displayPercentage, 0)) / scale
    }

    /// Forecast-mode limit tick position (the 100% mark), as a track fraction.
    private var limitRatio: Double? {
        guard let projected = projectedPercentage else { return nil }
        return 100 / max(projected, 110)
    }

    public init(
        percentage: Double,
        isOverBudget: Bool,
        color: Color,
        height: CGFloat = 8,
        animatesOnAppear: Bool = true,
        projectedPercentage: Double? = nil
    ) {
        self.percentage = percentage
        self.isOverBudget = isOverBudget
        self.color = color
        self.height = height
        self.animatesOnAppear = animatesOnAppear
        self.projectedPercentage = projectedPercentage
    }

    /// Plain progress (downloads, checklists, route): `value` is a fraction 0…1.
    /// No overshoot, no forecast; same look as the budget bar.
    public init(
        value: Double,
        color: Color = AppColors.accent,
        height: CGFloat = 8,
        animatesOnAppear: Bool = true
    ) {
        self.init(
            percentage: value * 100,
            isOverBudget: false,
            color: color,
            height: height,
            animatesOnAppear: animatesOnAppear
        )
    }

    public var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: AppRadius.xs)
                .fill(AppColors.Background.containerStrong)
                .frame(maxWidth: .infinity)
                .frame(height: height)

            GeometryReader { geo in
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(fill)
                        .frame(width: geo.size.width * baseRatio)
                    if overshootRatio > 0 {
                        Rectangle()
                            .fill(AppColors.Status.negative)
                            .frame(width: geo.size.width * overshootRatio)
                    }
                    if projectionRatio > 0 {
                        Rectangle()
                            .fill(fill.opacity(0.3))
                            .frame(width: geo.size.width * projectionRatio)
                    }
                }
            }
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.xs))

            // Limit tick — drawn OVER the segments, overshooting the track
            // vertically so it reads as a marker, not a divider.
            if let limitRatio {
                GeometryReader { geo in
                    RoundedRectangle(cornerRadius: 1.25)
                        .fill(AppColors.Status.negative)
                        .frame(width: 2.5, height: height + 8)
                        .position(x: geo.size.width * limitRatio, y: height / 2)
                }
                .frame(height: height)
            }
        }
        .animation(AppAnimation.progressFillAnimation, value: isOverBudget)
        // One element with a percent value, like the system ProgressView.
        .accessibilityElement()
        .accessibilityValue(Text(verbatim: (max(percentage, 0) / 100).formatted(.percent.precision(.fractionLength(0)))))
        .onAppear {
            if animatesOnAppear {
                withAnimation(fillAnimation) { displayPercentage = percentage }
            } else {
                displayPercentage = percentage
            }
        }
        .onChange(of: percentage) { _, newValue in
            withAnimation(fillAnimation) { displayPercentage = newValue }
        }
    }
}

// MARK: - Previews

// MARK: - Skeleton

/// Placeholder of a `LinearProgressBar`: its track, with the same height and corner.
public struct LinearProgressBarSkeleton: View {
    let height: CGFloat

    public init(height: CGFloat = 8) {
        self.height = height
    }

    public var body: some View {
        Skeleton(height: height, cornerRadius: AppRadius.xs)
            .skeletonLoadingLabel()
    }
}
