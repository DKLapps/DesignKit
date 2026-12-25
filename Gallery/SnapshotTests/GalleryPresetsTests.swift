//
//  GalleryPresetsTests.swift
//  DesignKit Gallery snapshot tests
//
//  The Gallery's presets show the components as the apps do: grey cards in all three (Tenra since
//  its 1.13), glass through the custom preset.
//

import SwiftUI
import Testing
@testable import DesignKitGallery
import DesignTokens
import DesignComponents

extension ComponentSnapshots {
    @MainActor
    @Suite("Gallery presets")
    struct GalleryPresets {
        @Test func appsDrawGreyCards() {
            for app in GalleryTheme.apps { #expect(app.surface == .fill, "\(app.rawValue)") }
            #expect(GalleryTheme.custom.surface == nil)
        }

        /// It opens on Tenra's preset with that preset's surfaces, before anyone picks one.
        @Test func opensAsItsPreset() {
            let settings = GallerySettings()
            #expect(settings.theme == .tenra)
            #expect(settings.surface == settings.theme.surface)
        }

        /// Glass is still there to look at.
        @Test func customShowsGlass() {
            let restore = pinTheme()
            let accent = DesignKitTheme.accent
            defer {
                restore()
                DesignKitTheme.accent = accent
            }
            let settings = GallerySettings()
            settings.setCustomSurface(.glass)
            #expect(settings.theme == .custom)
            #expect(settings.surface == .glass)
        }

        /// A card as the Gallery opens on it.
        @Test func presetCard() async {
            await assertComponentSnapshot(
                FormSection(header: "Trip") {
                    UniversalRow("Reminder", icon: "clock", accessory: .toggle(.constant(true)))
                    UniversalRow("Route", icon: "map", accessory: .info("Big Almaty Lake"))
                }
                .surfaceStyle(GallerySettings().surface)
            )
        }
    }
}
