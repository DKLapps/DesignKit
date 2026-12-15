//
//  CreatureTabLabel.swift
//  DesignKit
//
//  The tab bar item of an assistant drawn as ParticleCreature (4.8.0): its still glyph
//  (CreatureGlyph) over a title. A tab item takes only an image and a text, so the live creature
//  waits inside the screen the tab opens.
//
//  vNext: the glyph is a symbol (`designkit.creature`, scripts/build_creature_symbol.py), so
//  the sidebar of an iPad or a Mac sizes it and lines it up with the other tabs, as the tab
//  bar does; the template image stood out of the line.
//

import SwiftUI
import UIKit

/// A tab bar item showing ParticleCreature's still glyph and a title.
///
/// ```swift
/// Tab(value: AppTab.assistant, role: .prominent) { … } label: {
///     CreatureTabLabel(title: String(localized: "tab.assistant"))
/// }
/// ```
public struct CreatureTabLabel: View {
    let title: String

    public init(title: String) {
        self.title = title
    }

    public var body: some View {
        Label {
            Text(title)
        } icon: {
            CreatureGlyph.symbol
        }
    }
}
