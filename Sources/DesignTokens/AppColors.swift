//
//  AppColors.swift
//  DesignKit
//
//  The brand accent. Every other colour lives in a group by role (AppColors+Semantic.swift:
//  Text, Background, Status, Border), the data colours in AppColors+Data.swift and the deep
//  hues in AppColors+Palette.swift. The flat names of 1.x went in 9.0.0 (docs/migration-9.0.md).
//

import SwiftUI

// MARK: - Semantic Colors

/// DesignKit's colours. The accent is flat (`accent`, `accentFill`); everything else is grouped by
/// role (`AppColors.Text`, `.Background`, `.Status`, `.Border`, `.Data`, `.Palette`). A finance
/// colour (money in, money out, a transfer) is the app's own (Tenra's `DesignKitBridge.swift`).
public enum AppColors {
    // MARK: Accent

    /// The brand accent: tints, outlines, tracks, selection. Configured per app via
    /// `DesignKitTheme.accent` (default: indigo). As text use `AppColors.Text.action`, its
    /// readable form.
    public nonisolated static var accent: Color { DesignKitTheme.accent }

    /// The accent as a fill under white text or a white symbol (8.10.0): a primary button, the
    /// person's own message, a send button, a picked day or icon. `readableFill` of the accent, so
    /// white on it is 4.5:1 in both themes: Tenra's indigo is a step deeper in dark mode only,
    /// Dalada's green a step deeper in both. Tints, outlines and tracks keep `accent`.
    public nonisolated static var accentFill: Color { readableFill(DesignKitTheme.accent) }
}
