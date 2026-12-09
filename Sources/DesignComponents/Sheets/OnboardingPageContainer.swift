//
//  OnboardingPageContainer.swift
//  Tenra
//
//  Shared layout for onboarding data-collection steps. Mirrors the welcome
//  screen's vertical rhythm: content lives at the top under the toolbar step
//  indicator, then title + subtitle sit just above the primary CTA at the
//  bottom. No forced page background — the accent-glow background shows through.
//

import SwiftUI
import DesignTokens
import DesignSupport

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
            // Frosted-glass backdrop that fades in from clear at the top so the
            // accent-glow stays visible and the title/button don't visually
            // collide with the scroll content above. Material alone (без opaque
            // overlay) пропускает свечение снизу.
            Rectangle()
                .fill(AppColors.Background.page)
                .mask(
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0),
                            .init(color: .black, location: 0.3),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay {
                    // Accent-glow поверх rectangle, но под title/button
                    // (background-слой рисуется ниже content).
                    Circle()
                        .fill(AppColors.accent.gradient)
                        .visualEffect { content, proxy in
                            content.offset(y: proxy.size.height * 0.5)
                        }
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .blur(radius: 120)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                .ignoresSafeArea(edges: .bottom)
                .allowsHitTesting(false)
        }
    }
}

