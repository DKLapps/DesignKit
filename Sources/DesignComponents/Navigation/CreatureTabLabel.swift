//
//  CreatureTabLabel.swift
//  DesignKit
//
//  The tab bar item of an assistant drawn as ParticleCreature (4.8.0): its still glyph
//  (CreatureGlyph) over a title. A tab item takes only an image and a text, so the live creature
//  waits inside the screen the tab opens.
//
//  9.4.0: the glyph is a symbol (`designkit.creature`, scripts/build_creature_symbol.py), so
//  the sidebar of an iPad or a Mac sizes it and lines it up with the other tabs, as the tab
//  bar does; the template image stood out of the line.
//

import SwiftUI
import UIKit
import DesignTokens

/// A tab bar item showing ParticleCreature's still glyph and a title.
///
/// ```swift
/// Tab(value: AppTab.assistant, role: .prominent) { … } label: {
///     CreatureTabLabel(title: String(localized: "tab.assistant"))
/// }
/// ```
///
/// An app whose character can change its body while the app runs passes `body:` (9.24.0), so the tab
/// changes with it.
public struct CreatureTabLabel: View {
    let title: String
    let creature: CreatureBody

    /// - Parameter body: Whose glyph; the app's (`DesignKitTheme.creature`) by default (9.24.0).
    public init(title: String, body: CreatureBody = DesignKitTheme.creature) {
        self.title = title
        creature = body
    }

    public var body: some View {
        Label {
            Text(title)
        } icon: {
            CreatureGlyph.symbol(of: creature)
        }
    }
}
