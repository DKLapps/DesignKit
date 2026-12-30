//
//  PromptSheet.swift
//  DesignKit
//
//  A short question or request in a sheet: a symbol on a disc, a title, a message, the main
//  answer and a second one (HIG "Requesting permission", a rating pre-prompt). 2.0.0 made it
//  the one sheet of its kind: PermissionPrimerView (the permission primer of both apps since
//  0.7.0) was the same layout with an async "Allow", so the primer's layout, DSButtons and
//  loading state are PromptSheet's now, with a larger title (h2) and message (body).
//  What the answers do, the copy and the presentation stay in the app.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// Symbol, title, message and two buttons.
///
/// ```swift
/// .sheet(isPresented: $showsSurvey) {
///     PromptSheet(
///         systemImage: "sparkles",
///         title: "Enjoying the app?",
///         message: "Your answer helps us decide what to improve next.",
///         primaryTitle: "Love it!",
///         secondaryTitle: "Not really",
///         onPrimary: { requestReview() },
///         onSecondary: { openFeedbackMail() }
///     )
/// }
///
/// // A permission primer: "Allow" shows the system alert, the sheet closes after it.
/// PromptSheet(systemImage: "bell.badge", title: …, message: …,
///             primaryTitle: "Turn on", secondaryTitle: "Not now",
///             onPrimary: { await requestPermission() }, onSecondary: {})
/// ```
///
/// While `onPrimary` runs (a system alert is up, a request is on its way) the main button
/// shows a spinner and both buttons are disabled. With `dismissesOnAnswer` (the default) the
/// sheet closes after either answer; without it, the app closes it. `detent` sets the sheet's
/// height (`.medium` by default); pass `nil` when the app presents it its own way. A message too
/// long for the sheet scrolls, and the two buttons stay at the bottom (9.34.1).
public struct PromptSheet: View {
    let systemImage: String
    let title: String
    let message: String
    let primaryTitle: String
    let secondaryTitle: String
    let detent: PresentationDetent?
    let dismissesOnAnswer: Bool
    let onPrimary: () async -> Void
    let onSecondary: () -> Void

    @State private var isWorking = false
    @Environment(\.dismiss) private var dismiss

    public init(
        systemImage: String,
        title: String,
        message: String,
        primaryTitle: String,
        secondaryTitle: String,
        detent: PresentationDetent? = .medium,
        dismissesOnAnswer: Bool = true,
        onPrimary: @escaping () async -> Void,
        onSecondary: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.primaryTitle = primaryTitle
        self.secondaryTitle = secondaryTitle
        self.detent = detent
        self.dismissesOnAnswer = dismissesOnAnswer
        self.onPrimary = onPrimary
        self.onSecondary = onSecondary
    }

    public var body: some View {
        sheetBody.startsOnPage()
    }

    /// The sheet; `body` starts it again on the page (`.surfaceBackground`, 8.20.0).
    @ViewBuilder private var sheetBody: some View {
        content
            .modifier(PromptSheetDetent(detent: detent))
    }

    /// As one screen where it fits. Where it does not (a long message on a small iPhone, a large
    /// text size), the question scrolls and the answers stay in sight at the bottom (9.34.1).
    private var content: some View {
        ViewThatFits(in: .vertical) {
            VStack(spacing: AppSpacing.lg) {
                question
                Spacer(minLength: 0)
                answers
            }
            // The text ends above the buttons, not under them: under the second one's glass it
            // would show through.
            VStack(spacing: 0) {
                ScrollView {
                    question
                        .padding(.bottom, PromptSheetMetrics.fade)
                }
                .mask {
                    VStack(spacing: 0) {
                        Rectangle()
                        LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                            .frame(height: PromptSheetMetrics.fade)
                    }
                }
                answers
            }
        }
    }

    private var question: some View {
        VStack(spacing: AppSpacing.lg) {
            HeroSymbol(systemImage: systemImage, size: PromptSheetMetrics.symbolSize)
                .padding(.top, PromptSheetMetrics.topInset)

            VStack(spacing: AppSpacing.sm) {
                Text(verbatim: title)
                    .font(AppTypography.h2)
                    .foregroundStyle(AppColors.Text.primary)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text(verbatim: message)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.Text.secondary)
                    .multilineTextAlignment(.center)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .screenPadding()
    }

    private var answers: some View {
        VStack(spacing: AppSpacing.sm) {
            DSButton(primaryTitle, fullWidth: true, isLoading: isWorking) {
                isWorking = true
                Task {
                    await onPrimary()
                    isWorking = false
                    if dismissesOnAnswer { dismiss() }
                }
            }
            DSButton(secondaryTitle, appearance: .secondary, fullWidth: true, isDisabled: isWorking) {
                onSecondary()
                if dismissesOnAnswer { dismiss() }
            }
        }
        .screenPadding()
        .padding(.bottom, AppSpacing.lg)
    }
}

enum PromptSheetMetrics {
    /// The symbol's disc.
    static let symbolSize: CGFloat = 104
    /// Above the symbol: the sheet's top edge and grabber get room (5.2.0, twice `xxl`).
    static let topInset: CGFloat = AppSpacing.xxl * 2
    /// The text's fade above the buttons, where it scrolls.
    static let fade: CGFloat = AppSpacing.xl
}

private struct PromptSheetDetent: ViewModifier {
    let detent: PresentationDetent?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let detent {
            content
                .presentationDetents([detent])
                .presentationDragIndicator(.visible)
        } else {
            content
        }
    }
}
