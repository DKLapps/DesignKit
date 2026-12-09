//
//  ActionLog.swift
//  DesignKit
//
//  The actions an assistant took for one answer (8.27.0): what it looked at, what it changed, what
//  failed, in order. While it works the steps come in one by one, the running one shimmering;
//  once it is done they fold into one line ("Steps 4") that opens them again. Tenra's Ten shows
//  only the running step today (its `AssistantStep` under `.thinkingShimmer`); Platina's Plati
//  builds a walkthrough in steps. Also for an app's own work in steps: a statement's import, a
//  backup's restore.
//
//  Built on `ExpandableSection`'s line (the chevron, the heading, "expanded" or "collapsed" for
//  VoiceOver) and drawn like `ActivityTimeline`, smaller: a marker per step on a line.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// The steps of a piece of work, in order, each running, done, failed or skipped.
///
/// ```swift
/// ActionLog([
///     .init(id: "spending", "Looked at spending", detail: "October, 214 expenses", systemImage: "chart.pie"),
///     .init(id: "compare", "Compared with September", systemImage: "arrow.left.arrow.right"),
///     .init(id: "budget", "Changing the café budget", systemImage: "gauge.with.needle", status: .running),
/// ])
/// ```
///
/// While a step runs, every step shows and the running one shimmers; new steps rise in under the
/// last. When none runs, the steps fold under one line, the title and how many there are, with a
/// red mark when one failed; a tap opens them. A primitive: no padding and no card of its own, it
/// goes under a message or in a card as it is.
public struct ActionLog: View {
    /// One action, as a person would say it: "Looked at spending", "Created a budget".
    public struct Step: Identifiable, Hashable, Sendable {
        /// Where the action is.
        public enum Status: Hashable, Sendable {
            /// Going on now: its marker pulses and its title shimmers.
            case running
            /// Finished.
            case done
            /// Did not work: a red mark; say why in `detail`.
            case failed
            /// Not done, on purpose or because an earlier step failed: grey.
            case skipped
        }

        public let id: String
        public var title: String
        public var detail: String?
        public var systemImage: String
        public var status: Status

        /// - Parameters:
        ///   - id: Stays the same while the step changes status, so it moves in place.
        ///   - title: What the step does or did, in sentence case: "Looked at spending".
        ///   - detail: A line under it: what it found ("214 expenses") or why it failed.
        ///   - systemImage: Its symbol in the marker while it runs or after it is done.
        ///   - status: Where it is; `.done` by default.
        public init(
            id: String,
            _ title: String,
            detail: String? = nil,
            systemImage: String = "circle.dotted",
            status: Status = .done
        ) {
            self.id = id
            self.title = title
            self.detail = detail
            self.systemImage = systemImage
            self.status = status
        }
    }

    private let steps: [Step]
    private let title: String?
    private let isExpandedBinding: Binding<Bool>?
    @State private var isExpandedState = false

    /// - Parameters:
    ///   - steps: The actions in the order they happened.
    ///   - title: The folded line's words; "Steps" by default (`actionLog.title`).
    ///   - isExpanded: Whether the finished steps show; the log keeps its own state when nil
    ///     (folded).
    public init(_ steps: [Step], title: String? = nil, isExpanded: Binding<Bool>? = nil) {
        self.steps = steps
        self.title = title
        self.isExpandedBinding = isExpanded
    }

    private var isExpanded: Binding<Bool> {
        isExpandedBinding ?? $isExpandedState
    }

    private var isRunning: Bool {
        steps.contains { $0.status == .running }
    }

    private var failures: Int {
        steps.filter { $0.status == .failed }.count
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            if !isRunning, !steps.isEmpty {
                ExpandableSectionToggle(isExpanded: isExpanded) { summary }
                    .transition(.opacity)
            }
            if isRunning || isExpanded.wrappedValue {
                ActionLogSteps(steps: steps)
                    .transition(.quickExit(.riseIn))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(AppAnimation.smooth, value: isRunning)
    }

    /// The folded line: a check (a red mark when a step failed), the title, how many steps.
    private var summary: some View {
        HStack(alignment: .firstTextBaseline, spacing: AppSpacing.sm) {
            Icon(failures > 0 ? "exclamationmark.circle" : "checkmark.circle", size: AppIconSize.sm)
                .foregroundStyle(failures > 0 ? AppColors.Status.negative : AppColors.Text.secondary)
                .accessibilityHidden(true)
            Text(title ?? String(localized: "actionLog.title", defaultValue: "Steps"))
                .foregroundStyle(AppColors.Text.secondary)
            Text(steps.count, format: .number)
                .foregroundStyle(AppColors.Text.tertiary)
                .monospacedDigit()
            if failures > 0 {
                Text(String(format: String(localized: "actionLog.failedCount", defaultValue: "Failed: %lld"), failures))
                    .foregroundStyle(AppColors.Status.negativeText)
            }
        }
        .font(AppTypography.bodySmall)
        .accessibilityElement(children: .combine)
    }
}

/// The steps, top to bottom, each marker on a line to the next.
private struct ActionLogSteps: View {
    let steps: [ActionLog.Step]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                ActionLogStepRow(step: step, isLast: index == steps.count - 1)
                    .transition(.riseIn)
            }
        }
        .animation(AppAnimation.smooth, value: steps)
    }
}

private struct ActionLogStepRow: View {
    let step: ActionLog.Step
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.sm) {
            marker
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(step.title)
                    .font(AppTypography.bodySmall)
                    .foregroundStyle(titleColor)
                    .thinkingShimmer(isActive: step.status == .running)
                    .fixedSize(horizontal: false, vertical: true)
                if let detail = step.detail {
                    Text(detail)
                        .font(AppTypography.caption)
                        .foregroundStyle(step.status == .failed ? AppColors.Status.negativeText : AppColors.Text.tertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, ActionLogMetrics.textInset)
            .padding(.bottom, isLast ? 0 : AppSpacing.md)
        }
        // The line runs from under this marker to the next one, whatever the text's height.
        .background(alignment: .topLeading) {
            if !isLast {
                Rectangle()
                    .fill(AppColors.Background.containerStrong)
                    .frame(width: TimelineMetrics.lineWidth)
                    .frame(maxHeight: .infinity)
                    .padding(.top, ActionLogMetrics.marker)
                    .padding(.leading, (ActionLogMetrics.marker - TimelineMetrics.lineWidth) / 2)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(statusLabel)
    }

    private var marker: some View {
        ZStack {
            Circle()
                .fill(AppColors.pale(tint))
            Icon(symbol, size: AppIconSize.xs, scalesWithText: false)
                .fontWeight(.semibold)
                .foregroundStyle(tint)
                .symbolPulse(.working, isActive: step.status == .running)
                .contentTransition(.symbolEffect(.replace))
        }
        .frame(width: ActionLogMetrics.marker, height: ActionLogMetrics.marker)
        .accessibilityHidden(true)
    }

    private var symbol: String {
        switch step.status {
        case .running, .done: step.systemImage
        case .failed: "exclamationmark"
        case .skipped: "minus"
        }
    }

    private var tint: Color {
        switch step.status {
        case .running: AppColors.accent
        case .done: AppColors.Text.secondary
        case .failed: AppColors.Status.negative
        case .skipped: AppColors.Text.tertiary
        }
    }

    private var titleColor: Color {
        switch step.status {
        case .running, .failed: AppColors.Text.primary
        case .done: AppColors.Text.secondary
        case .skipped: AppColors.Text.tertiary
        }
    }

    private var statusLabel: String {
        switch step.status {
        case .running: String(localized: "actionLog.status.running", defaultValue: "In progress")
        case .done: String(localized: "actionLog.status.done", defaultValue: "Done")
        case .failed: String(localized: "actionLog.status.failed", defaultValue: "Failed")
        case .skipped: String(localized: "actionLog.status.skipped", defaultValue: "Skipped")
        }
    }
}

enum ActionLogMetrics {
    /// A step's marker: a 20 pt disc, under the 44 pt of a plate, so its symbol is a glyph.
    static let marker: CGFloat = AppIconSize.md
    /// The title's first line centred on the marker.
    static let textInset: CGFloat = AppSpacing.xxs / 2
}

// MARK: - Skeleton

/// Placeholder of an `ActionLog` that is loading with its conversation: `count` markers on the
/// line, each with a title.
public struct ActionLogSkeleton: View {
    let count: Int

    public init(count: Int = 3) {
        self.count = max(1, count)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(0..<count, id: \.self) { index in
                let isLast = index == count - 1
                HStack(alignment: .top, spacing: AppSpacing.sm) {
                    Skeleton.circle(ActionLogMetrics.marker)
                    SkeletonText(AppTypography.bodySmall, width: index.isMultiple(of: 2) ? 160 : 120)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, ActionLogMetrics.textInset)
                        .padding(.bottom, isLast ? 0 : AppSpacing.md)
                }
                .background(alignment: .topLeading) {
                    if !isLast {
                        Rectangle()
                            .fill(Skeleton.fill)
                            .frame(width: TimelineMetrics.lineWidth)
                            .frame(maxHeight: .infinity)
                            .padding(.top, ActionLogMetrics.marker)
                            .padding(.leading, (ActionLogMetrics.marker - TimelineMetrics.lineWidth) / 2)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .shimmer()
        .skeletonLoadingLabel()
    }
}
