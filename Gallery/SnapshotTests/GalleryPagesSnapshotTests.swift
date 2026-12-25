//
//  GalleryPagesSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  Whole Gallery pages in a phone-sized window, as a person opens them: the section screen in a
//  NavigationStack, on the component's page of its paging TabView. A component that crashes or
//  draws past its canvas only in the Gallery shows here (5.0.0: the PickerCarousel page and a
//  centred SnapCardPicker crashed on a device in a build between 4.15.0 and 5.0.0).
//

import SwiftUI
import UIKit
import Testing
import SnapshotTesting
@testable import DesignKitGallery
import DesignTokens
import DesignSupport
import DesignComponents

extension ComponentSnapshots {
    @MainActor
    @Suite("Gallery pages")
    struct GalleryPages {
        /// The Selection screen on PickerCarousel's page.
        @Test func pickerCarouselPage() async {
            await assertPageSnapshot(NavigationStack { SelectionScreen() }, page: "PickerCarousel")
        }

        /// A page's canvas in its contexts (8.21.0): an AvatarGroup in a grey card (rings of the
        /// card's grey) and on the accent (the hero's white tone).
        @Test func canvasContexts() async {
            for (context, name) in [(CanvasContext.card, "card"), (.colour, "colour")] {
                await assertPageSnapshot(
                    NavigationStack {
                        ShowcasePage(title: "Media") {
                            ComponentPage(name: "AvatarGroup", summary: "Overlapping avatars and \"+N\".") {
                                AvatarGroup(names: ["Ayan", "Dana", "Marat", "Aru", "Timur"], maxVisible: 3, size: 40)
                            }
                        }
                    }
                    .environment(\.showcaseCanvasContext, context)
                    .surfaceStyle(.fill),
                    page: "AvatarGroup",
                    named: "context-\(name)"
                )
            }
        }

        /// A centred SnapCardPicker on a page of a paging section, as the SnapCardPicker page
        /// shows it with Centered chosen.
        @Test func snapCardPickerCenteredPage() async {
            await assertPageSnapshot(NavigationStack { CenteredPickerSection() }, page: "Centered")
        }

        /// Patterns → Profile: a whole screen of components (the Avatar, StatsStrip, StreakCard,
        /// medals and friends), in the readable column.
        @Test func profilePattern() async {
            await assertPageSnapshot(NavigationStack { ProfilePattern() })
        }

        /// OnboardingPageContainer as its page presents it: a list that scrolls under the title,
        /// and chips shorter than the screen (the title and button stay at the bottom, 9.16.3).
        @Test func onboardingStep() async {
            await assertPageSnapshot(OnboardingStepSample(content: .list) {}, named: "list")
            await assertPageSnapshot(OnboardingStepSample(content: .chips) {}, named: "chips")
        }
    }
}

/// Two pages, the first a centred SnapCardPicker of balance cards (the page's own sample).
private struct CenteredPickerSection: View {
    private struct Wallet: Identifiable {
        let id: String
        let name: String
        let symbol: String
        let balance: Double
    }

    private let wallets = [
        Wallet(id: "gold", name: "Kaspi Gold", symbol: "creditcard.fill", balance: 1_284_500),
        Wallet(id: "cash", name: "Cash", symbol: "banknote.fill", balance: 42_000),
        Wallet(id: "deposit", name: "Deposit", symbol: "lock.fill", balance: 2_500_000),
    ]

    @State private var selection: String? = "gold"

    var body: some View {
        ShowcasePage(title: "Selection") {
            ComponentPage(name: "Centered", summary: "A centred SnapCardPicker.", canvas: .bleed) {
                SnapCardPicker(wallets, selection: $selection, style: .centered(width: 220)) { wallet, isSelected, select in
                    SelectableBalanceCard(iconSource: .sfSymbol(wallet.symbol), title: wallet.name,
                                          amount: wallet.balance, currency: "KZT",
                                          isSelected: isSelected, action: select)
                }
            }
            ComponentPage(name: "Other", summary: "A second page, so the section pages.") {
                Text(verbatim: "Other")
            }
        }
    }
}

/// Renders `screen` opened on `page` in a 440 × 956 pt window (the iPhone 17 Pro Max the tests
/// run on) and compares it with `<test>.png` (`<test>.<named>.png`).
@MainActor
private func assertPageSnapshot<V: View>(
    _ screen: V,
    page: String? = nil,
    named: String? = nil,
    fileID: StaticString = #fileID,
    file: StaticString = #filePath,
    testName: String = #function,
    line: UInt = #line,
    column: UInt = #column
) async {
    guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
        Issue.record("No window scene: snapshot tests must run hosted in the Gallery app")
        return
    }
    // In Phosphor, as the apps draw it (assertComponentSnapshot's symbols:).
    let restoreTheme = pinTheme()
    defer { restoreTheme() }
    StillPictures.reset()
    let window = UIWindow(windowScene: scene)
    window.windowLevel = .alert + 1
    window.frame = CGRect(x: 0, y: 0, width: 440, height: 956)
    window.overrideUserInterfaceStyle = .light
    let host = UIHostingController(rootView:
        screen
            .environment(\.showcaseInitialPage, page)
            .environment(\.locale, Locale(identifier: "en_US"))
            .designKitMotion(false)
            .skeletonShimmer(false)
    )
    window.rootViewController = host
    window.isHidden = false
    // Long enough for the TabView to land on the page and the scroll views to settle.
    try? await Task.sleep(for: .seconds(3))
    if !StillPictures.areDrawn {
        await StillPictures.waitOrFail(label: testName)
        try? await Task.sleep(for: .milliseconds(400))
    }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 2
    format.opaque = true
    format.preferredRange = .standard
    let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
        _ = window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
    }
    window.isHidden = true
    window.rootViewController = nil
    assertSnapshot(
        of: image,
        as: .image(precision: 0.98, perceptualPrecision: 0.98),
        named: named,
        fileID: fileID,
        file: file,
        testName: testName,
        line: line,
        column: column
    )
}
