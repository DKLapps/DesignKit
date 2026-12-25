//
//  StillPicturesTests.swift
//  DesignKit Gallery snapshot tests
//
//  A snapshot waits for the pictures of 3D trophies (vNext, `StillPictures`): on a slow machine two
//  cups of four were missing from one, and three medals of three from a recorded reference.
//

import SwiftUI
import Testing
import SnapshotTesting
@testable import DesignComponents

extension ComponentSnapshots {
    @MainActor
    @Suite("Still pictures")
    struct StillPicturesWait {
        /// As every snapshot is compared.
        private static let strategy: Snapshotting<UIImage, UIImage> = .image(precision: 0.995, perceptualPrecision: 0.98)

        private func cup(_ symbol: String, size: CGFloat) -> some View {
            TrophyCup(systemImage: symbol, tier: .bronze, size: size, isLive: false).frame(maxWidth: .infinity)
        }

        /// The picture comes six seconds late; the frames before it are all the same.
        @Test func waitsForALatePicture() async {
            TrophyModelScene.stillDelay = .seconds(6)
            defer { TrophyModelScene.stillDelay = .zero }
            let first = await ComponentRenderer.render(cup("leaf.fill", size: 90), width: 200, appearance: .light, label: "late")
            // From the cache now, there from the first frame.
            let again = await ComponentRenderer.render(cup("leaf.fill", size: 90), width: 200, appearance: .light, label: "cached")
            #expect(Self.strategy.diffing.diff(again, first) == nil, "the snapshot was taken without its cup")
        }

        /// The picture gets into the cache after the view was drawn without it and before its task
        /// ran, from another view of the same trophy: it shows all the same.
        @Test func showsAPictureThatCameFromAnotherView() async throws {
            let size: CGFloat = 80
            let scale = UIScreen.main.scale
            let key = TrophyModelScene.StillKey(kind: .cup, tier: .bronze, systemImage: "bolt.fill",
                                                pixels: Int((size * TrophyModelScene.canvasScale * scale).rounded(.up)))
            var other = key
            other.pixels += 1
            let picture = try #require(await TrophyModelScene.still(other))
            #expect(TrophyModelScene.cachedStill(key) == nil)
            let first = await ComponentRenderer.render(
                cup("bolt.fill", size: size).onAppear { TrophyModelScene.keep(picture, for: key) },
                width: 200, appearance: .light, label: "from another"
            )
            #expect(TrophyModelScene.cachedStill(key) === picture, "the view asked for a picture of another size")
            let again = await ComponentRenderer.render(cup("bolt.fill", size: size), width: 200, appearance: .light, label: "cached")
            #expect(Self.strategy.diffing.diff(again, first) == nil, "the cup never showed")
        }

        /// One that never comes is named.
        @Test func namesAPictureThatNeverCame() async {
            StillPictures.reset()
            #expect(await StillPictures.wait().isEmpty)
            TrophyModelScene.awaited[UUID()] = .init(kind: .orb, tier: .platinum, systemImage: nil, pixels: 100)
            TrophyModelScene.awaited[UUID()] = .init(kind: .cup, tier: .gold, systemImage: "star.fill", pixels: 100)
            defer { StillPictures.reset() }
            #expect(await StillPictures.wait(upTo: .milliseconds(200)) == ["gold cup, star.fill", "platinum orb"])
        }
    }
}
