//
//  ZoomTransition.swift
//  DesignKit
//
//  A tile that opens into its screen (the wow plan's seventh direction,
//  docs/plans/2026-12-14-wow-ui.md; like AllTrails and the PlayStation App): the cover grows out
//  of its place in the grid into the next screen's hero, and shrinks back into it when the
//  screen goes, following the finger on the way back. iOS's zoom transition with DesignKit's
//  shapes: the source keeps its card's corners while it flies, and the destination is any
//  pushed screen, sheet or full-screen cover.
//
//  iOS replaces the zoom with a cross-fade under Reduce Motion on its own.
//

import SwiftUI
import DesignTokens

public extension View {
    /// Marks the view as where a zoom starts: a cover, a photo, a card that opens into a screen.
    /// It keeps `cornerRadius` while it grows into the destination.
    ///
    /// ```swift
    /// @Namespace private var zoom
    ///
    /// ThumbnailCard(…)
    ///     .zoomSource(id: game.id, in: zoom)
    /// ```
    ///
    /// - Parameters:
    ///   - id: what the destination names to find it (the item's id).
    ///   - namespace: shared with the destination.
    ///   - cornerRadius: the source's corners, kept in flight (a card's by default).
    func zoomSource<ID: Hashable>(
        id: ID,
        in namespace: Namespace.ID,
        cornerRadius: CGFloat = AppRadius.card
    ) -> some View {
        matchedTransitionSource(id: id, in: namespace) { source in
            source.clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
    }

    /// Opens this screen out of the source with the same id: on a pushed screen
    /// (`navigationDestination`), a sheet or a full-screen cover.
    ///
    /// ```swift
    /// .navigationDestination(for: Game.self) { game in
    ///     GameScreen(game: game)
    ///         .zoomDestination(id: game.id, in: zoom)
    /// }
    /// ```
    func zoomDestination<ID: Hashable>(id: ID, in namespace: Namespace.ID) -> some View {
        navigationTransition(.zoom(sourceID: id, in: namespace))
    }
}
