//
//  InlineToken.swift
//  DesignKit
//
//  Rich pieces inside a line of Markdown (9.2.0): a link in the text of `ArticleBody` or
//  `MessageBubble(markdown:)` drawn as a capsule with an icon and a name in its colour, a value in
//  bold, a change with an arrow on a pale capsule, or an action link with a chevron. The app
//  decides what a link stands for (`.inlineTokens { url in … }`); a link it does not know stays
//  an ordinary link, and a line without links is drawn as before.
//
//  The pieces stay text: they wrap with the line, sit on its baseline in its size, scale with
//  Dynamic Type and can be selected. A capsule's fill is drawn behind its run by
//  `InlineTokenRenderer`, so it never moves the text; text with tokens has `AppSpacing.xs` more
//  room between its lines, so that capsules on neighbouring lines stay apart.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// What a link inside a line of Markdown is drawn as.
///
/// ```swift
/// MessageBubble(markdown: "Most went to [Groceries](app:category/12), [12%](app:trend/down) less.")
///     .inlineTokens { url in
///         switch url.host() {
///         case "category": .chip("Groceries", symbol: "cart", tint: .green)
///         case "trend": .trend("12%", direction: .down, color: AppColors.Status.positive)
///         default: nil
///         }
///     }
/// ```
public struct InlineToken {
    enum Kind {
        /// A pale capsule of `tint`, its icon in `tint`, its title readable; a tap opens the link.
        case chip(tint: Color)
        /// A value in bold, in `color` or the text's own colour.
        case value(color: Color?)
        /// A change: an arrow and the figure on a pale capsule of `color`.
        case trend(direction: TrendBadge.Direction, color: Color)
        /// An action in the text colour of links, with a chevron; a tap opens the link.
        case link
        /// The link's own words as plain text: a link that names nothing the app can show.
        case plain
    }

    /// Nil for an action that keeps the link's own words.
    let title: String?
    let symbol: String?
    let image: Image?
    let kind: Kind
    let accessibilityLabel: String?

    /// A capsule: the thing's icon (a symbol by Apple's name, or an image such as a logo) and its
    /// name, on a pale fill of its colour. A tap opens the link it stands for.
    /// - Parameter accessibilityLabel: What VoiceOver reads, such as "Groceries, category".
    public static func chip(
        _ title: String,
        symbol: String? = nil,
        image: Image? = nil,
        tint: Color,
        accessibilityLabel: String? = nil
    ) -> InlineToken {
        InlineToken(title: title, symbol: symbol, image: image, kind: .chip(tint: tint), accessibilityLabel: accessibilityLabel)
    }

    /// A value in bold, such as an amount: in `color` (a readable status colour for money in), or
    /// the text's own colour.
    public static func value(_ text: String, color: Color? = nil, accessibilityLabel: String? = nil) -> InlineToken {
        InlineToken(title: text, symbol: nil, image: nil, kind: .value(color: color), accessibilityLabel: accessibilityLabel)
    }

    /// A change, such as "12%": an arrow for `direction` and the figure on a pale capsule. The
    /// colour says whether it is good: `direction.color` by default; pass the other one where a
    /// rise is bad (spending).
    public static func trend(
        _ text: String,
        direction: TrendBadge.Direction,
        color: Color? = nil,
        accessibilityLabel: String? = nil
    ) -> InlineToken {
        InlineToken(title: text, symbol: nil, image: nil,
                    kind: .trend(direction: direction, color: color ?? direction.color),
                    accessibilityLabel: accessibilityLabel)
    }

    /// An action inside the text, such as "3 payments": the link's colour and a chevron. Without
    /// a title it keeps the link's own words.
    public static func link(_ title: String? = nil, accessibilityLabel: String? = nil) -> InlineToken {
        InlineToken(title: title, symbol: nil, image: nil, kind: .link, accessibilityLabel: accessibilityLabel)
    }
}

public extension InlineToken {
    /// The link's own words as plain text, not a link: for a link that names something the app
    /// cannot show (a deleted category, a figure that is not there).
    static let plain = InlineToken(title: nil, symbol: nil, image: nil, kind: .plain, accessibilityLabel: nil)
}

public extension EnvironmentValues {
    /// What the links inside `ArticleBody` and `MessageBubble(markdown:)` text stand for (9.2.0);
    /// nil for an ordinary link.
    @Entry var inlineTokens: ((URL) -> InlineToken?)? = nil
}

public extension View {
    /// Draws the links inside the Markdown text of `ArticleBody` and `MessageBubble(markdown:)`
    /// below as the pieces `resolve` returns (9.2.0): a capsule for a category, an account or a
    /// shop, a value, a change, an action. A link `resolve` returns nil for stays an ordinary
    /// link. A tap on a capsule or an action goes to the environment's `openURL`.
    func inlineTokens(_ resolve: @escaping (URL) -> InlineToken?) -> some View {
        environment(\.inlineTokens, resolve)
    }
}

// MARK: - Text

/// Narrow no-break space: the room inside a capsule; it keeps the capsule on one line.
private let capsuleRoom = "\u{202F}"

extension InlineToken {
    /// The token as text; `id` tells its capsule from the next one on the same line, `words` are
    /// the link's own (the title of an action that has none).
    func text(url: URL, id: Int, words: String) -> Text {
        let title = (self.title ?? words).replacingOccurrences(of: " ", with: "\u{00A0}")
        var label = AttributedString(title)
        switch kind {
        case .chip(let tint):
            label.link = url
            let fill = InlineTokenAttribute(id: id, fill: AppColors.pale(tint), ink: nil)
            let name = accessible(Text(label).fontWeight(.semibold))
                .customAttribute(InlineTokenAttribute(id: id, fill: AppColors.pale(tint), ink: AppColors.readable(tint)))
            var pieces = [Text(verbatim: capsuleRoom).customAttribute(fill)]
            if let icon = image ?? symbol.map({ Image(symbol: $0) }) {
                pieces.append(Text(icon).foregroundStyle(tint).customAttribute(fill))
                pieces.append(Text(verbatim: capsuleRoom).customAttribute(fill))
            }
            pieces.append(name)
            pieces.append(Text(verbatim: capsuleRoom).customAttribute(fill))
            return Text.joined(pieces)
        case .value(let color):
            let text = accessible(Text(label).fontWeight(.semibold).monospacedDigit())
            return color.map { text.foregroundStyle($0) } ?? text
        case .trend(let direction, let color):
            let fill = InlineTokenAttribute(id: id, fill: AppColors.pale(color), ink: nil)
            let ink = AppColors.readable(color)
            return Text.joined([
                Text(verbatim: capsuleRoom),
                Text(Image(symbol: direction.systemImage)).fontWeight(.bold).foregroundStyle(ink),
                // A word joiner: the arrow never stays on a line without its figure.
                Text(verbatim: "\u{2060}"),
                accessible(Text(label).fontWeight(.semibold).monospacedDigit()).foregroundStyle(ink),
                Text(verbatim: capsuleRoom),
            ].map { $0.customAttribute(fill) })
        case .link:
            label.link = url
            return Text.joined([
                accessible(Text(label).fontWeight(.semibold)),
                Text(verbatim: capsuleRoom),
                Text(Image(symbol: "chevron.forward")).fontWeight(.semibold).foregroundStyle(AppColors.Text.action),
            ])
        case .plain:
            return Text(verbatim: self.title ?? words)
        }
    }

    private func accessible(_ text: Text) -> Text {
        accessibilityLabel.map { text.accessibilityLabel($0) } ?? text
    }
}

extension Text {
    /// The pieces as one text, in order.
    static func joined(_ pieces: [Text]) -> Text {
        guard let first = pieces.first else { return Text(verbatim: "") }
        return pieces.dropFirst().reduce(first) { Text("\($0)\($1)") }
    }
}

/// Markdown inside a line with its links resolved by `tokens`; nil when no link became a token
/// (the caller draws the line as before).
func inlineTokenText(_ attributed: AttributedString, tokens: (URL) -> InlineToken?) -> Text? {
    var pieces: [Text] = []
    var found = false
    var id = 0
    for (link, range) in attributed.runs[\.link] {
        if let link, let token = tokens(link) {
            id += 1
            pieces.append(token.text(url: link, id: id, words: String(attributed[range].characters)))
            found = true
        } else {
            pieces.append(Text(AttributedString(attributed[range])))
        }
    }
    return found ? Text.joined(pieces) : nil
}

// MARK: - Renderer

/// The room added between lines of text with tokens: the gap between capsules on neighbouring lines.
let inlineTokenLineSpacing = AppSpacing.xs

/// Marks a run of a token: the capsule it belongs to (`id`, `fill`) and, for a link, the colour
/// its glyphs are drawn in (a link otherwise takes the tint).
struct InlineTokenAttribute: TextAttribute {
    let id: Int
    let fill: Color?
    let ink: Color?
}

/// Draws the capsules of a line's tokens behind their runs, then the text, a token's link in its
/// own colour. The text keeps its place: a capsule grows around the run, never moves it.
struct InlineTokenRenderer: TextRenderer {
    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        for line in layout {
            var capsules: [(id: Int, rect: CGRect, fill: Color)] = []
            for run in line {
                guard let token = run[InlineTokenAttribute.self], let fill = token.fill else { continue }
                let rect = run.typographicBounds.rect
                if let index = capsules.firstIndex(where: { $0.id == token.id }) {
                    capsules[index].rect = capsules[index].rect.union(rect)
                } else {
                    capsules.append((token.id, rect, fill))
                }
            }
            // A capsule keeps to its own line's height: with the room `inlineTokenRendering`
            // adds between lines, capsules on neighbouring lines never touch.
            let slot = line.typographicBounds.rect
            for capsule in capsules {
                var rect = capsule.rect.insetBy(dx: -1, dy: 0)
                rect.origin.y = max(rect.minY, slot.minY)
                rect.size.height = min(rect.maxY, slot.maxY) - rect.minY
                context.fill(Capsule().path(in: rect), with: .color(capsule.fill))
            }
            for run in line {
                if let ink = run[InlineTokenAttribute.self]?.ink {
                    context.drawLayer { layer in
                        layer.draw(run)
                        layer.blendMode = .sourceAtop
                        layer.fill(Path(run.typographicBounds.rect.insetBy(dx: -2, dy: -4)), with: .color(ink))
                    }
                } else {
                    context.draw(run)
                }
            }
        }
    }
}

extension View {
    /// Draws token capsules when the environment resolves tokens, with room between lines so
    /// that the capsules of neighbouring lines stay apart; otherwise nothing changes.
    @ViewBuilder
    func inlineTokenRendering(_ active: Bool) -> some View {
        if active {
            textRenderer(InlineTokenRenderer())
                .lineSpacing(inlineTokenLineSpacing)
        } else {
            self
        }
    }
}
