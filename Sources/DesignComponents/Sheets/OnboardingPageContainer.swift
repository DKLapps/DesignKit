//
//  OnboardingPageContainer.swift
//  Tenra
//
//  Shared layout for onboarding data-collection steps. Mirrors the welcome
//  screen's vertical rhythm: content lives at the top under the toolbar step
//  indicator, then title + subtitle sit just above the primary CTA at the
//  bottom, on an opaque plate of the page colour that fades out the content above it.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// One step of a data-collection onboarding. Put it in a `NavigationStack`: the step indicator
/// and Skip are toolbar items. The content sits at the top and brings its own horizontal
/// padding (`.screenPadding()`); a long one brings its own `ScrollView`.
///
/// ```swift
/// NavigationStack {
///     OnboardingPageContainer(progressStep: 1, title: "Main currency",
///                             primaryButtonTitle: "Continue", onPrimaryTap: next) {
///         CurrencyList(selection: currency) { currency = $0 }
///     }
/// }
/// ```
public struct OnboardingPageContainer<Content: View>: View {
    let progressStep: Int            // 1-based, one of stepSymbols
    let title: String
    let subtitle: String?
    let primaryButtonTitle: String
    let primaryButtonEnabled: Bool
    let onPrimaryTap: () -> Void
    /// Optional trailing «Skip» action. When provided, a text button is added
    /// to `.topBarTrailing` — used on data-collection steps so the user can
    /// bail out to MainTabView with defaults applied.
    var onSkip: (() -> Void)? = nil
    /// One symbol per step for the indicator; Tenra's three by default.
    let stepSymbols: [String]
    @ViewBuilder let content: () -> Content

    public init(progressStep: Int, title: String, subtitle: String? = nil, primaryButtonTitle: String, primaryButtonEnabled: Bool = true, onPrimaryTap: @escaping () -> Void, onSkip: (() -> Void)? = nil, stepSymbols: [String] = OnboardingStepIndicator.tenraSymbols, @ViewBuilder content: @escaping () -> Content) {
        self.stepSymbols = stepSymbols
        self.progressStep = progressStep
        self.title = title
        self.subtitle = subtitle
        self.primaryButtonTitle = primaryButtonTitle
        self.primaryButtonEnabled = primaryButtonEnabled
        self.onPrimaryTap = onPrimaryTap
        self.onSkip = onSkip
        self.content = content
    }

    public var body: some View {
        content()
            // The step fills the screen whatever its content's height: a few chips sit at the
            // top and the title and button stay at the bottom, not under the chips (9.16.3).
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                bottomChrome
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    OnboardingStepIndicator(currentStep: progressStep, symbols: stepSymbols)
                }
                if let onSkip {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(action: onSkip) {
                            // A system bar's item: iOS draws its symbol (7.0.0, outside the Icon rule).
                            Image(symbol: "xmark")
                        }
                        .accessibilityLabel(String(localized: "onboarding.cta.skip"))
                        .tint(AppColors.Text.secondary)
                    }
                }
            }
            // Empty inline navigationTitle: the principal ToolbarItem (step indicator)
            // visually replaces the title, and inline display mode keeps the bar compact.
            // The transparent nav bar (no scroll-edge plate over the accent-glow) is
            // achieved by the step content wrapping CurrencyListContent in its own
            // ScrollView — see OnboardingCurrencyStep.
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
    }

    private var bottomChrome: some View {
        VStack(spacing: AppSpacing.md) {
            VStack(alignment: .center, spacing: AppSpacing.sm) {
                Text(title)
                    .font(AppTypography.h3)
                    .foregroundStyle(AppColors.Text.primary)
                    .multilineTextAlignment(.center)
                if let subtitle {
                    Text(subtitle)
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.Text.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity)
            .screenPadding()

            Button(action: onPrimaryTap) {
                Text(primaryButtonTitle)
                    .frame(maxWidth: .infinity)
            }
            .dsButton()
            .disabled(!primaryButtonEnabled)
            .screenPadding()
        }
        .padding(.top, AppSpacing.xl)
        .padding(.bottom, AppSpacing.sm)
        .background {
            // An opaque plate under the title, subtitle and button, so the content scrolling
            // behind never shows through the text; a strip above it fades the content out.
            // No glow under the text: grey text on the accent loses contrast (9.13.0).
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [AppColors.Background.page.opacity(0), AppColors.Background.page],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: AppSpacing.xxxl)
                AppColors.Background.page
            }
            .padding(.top, -AppSpacing.xxxl)
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

