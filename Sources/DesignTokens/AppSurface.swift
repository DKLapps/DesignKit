//
//  AppSurface.swift
//  DesignKit
//
//  8.12.0: how the design system draws its surfaces, Liquid Glass or a grey fill. An app on the
//  white page that wants less glass (Platina) sets `DesignKitTheme.surface = .fill` once; Tenra and
//  Dalada keep the glass, the default.
//

import SwiftUI

/// How DesignKit draws a surface: the card behind `cardStyle()` and everything built on it
/// (`FormSection`, `CardList`, the cards), the filter chip, a tile's glass circle, the glass
/// plate of an `Icon`, a banner.
///
/// Set it for the whole app with `DesignKitTheme.surface`, or for a subtree with
/// `.surfaceStyle(_:)`. Controls (`DSButton`, `.buttonStyle(.glass)`), the chrome that floats
/// over content (`MessageComposer`, `GlassActionMenu`, the system's bars) and glass drawn as an
/// effect on a coloured hero (`.glassBar`, `OrbChart`) stay Liquid Glass under both.
public enum SurfaceStyle: Hashable, Sendable {
    /// Liquid Glass (the default): Tenra's look.
    case glass
    /// A light translucent grey (`FillLayer`: `#F4F4F5` on the white page, `#18181A` on black, a
    /// step further from what it lies on in a sheet or in another card), with no glass. The
    /// containers inside it (an icon's plate, a track, a skeleton) are translucent too, so they
    /// still read on the grey: `AppColors.Background.container` / `.containerStrong`. The look of
    /// Tenra, Platina and Dalada. (Named `.solid` from 9.0.0, so "fill" means one thing.)
    case fill
    /// Frosted (9.16.0): the card's grey made translucent over a blur of what lies behind the
    /// card, as `.heroFoot()`'s card and thinner (`CardFrost`). On the plain page it reads as
    /// `.fill`; over a picture, a gradient or an aurora the colours show through, softened.
    /// Everything inside the card follows `.fill` (translucent containers, grey knockouts).
    case frosted
}

public extension SurfaceStyle {
    /// Whether the surface is a grey of its own, `.fill` or `.frosted` (9.16.0), rather than glass:
    /// the containers on it turn translucent and its knockouts take the card's grey.
    var isGrey: Bool { self != .glass }
}

public extension SurfaceStyle {
    /// A container inside a card on this surface (8.21.0): a field, an icon's plate, an inactive
    /// chip. On glass the opaque grey `AppColors.Background.card`; under `.fill`, where that grey
    /// is the card itself, the translucent `tertiarySystemFill`, a step darker than whatever lies
    /// under it (the page, a grey card, a card in a sheet). The colour behind the shape style
    /// `AppColors.Background.container`, for an API that takes a `Color`.
    var container: Color {
        switch self {
        case .glass: return AppColors.Background.card
        case .fill, .frosted: return ContainerColors.onFill
        }
    }

    /// A stronger container inside a card on this surface (8.21.0): a progress track, a skeleton,
    /// a sunken control. On glass the opaque `systemGray5`; under `.fill` the translucent
    /// `secondarySystemFill`, which stays a step darker than a grey card in a dark sheet too.
    var containerStrong: Color {
        switch self {
        case .glass: return ContainerColors.strongOnGlass
        case .fill, .frosted: return ContainerColors.strongOnFill
        }
    }
}

/// One instance of each container colour, so a preset's plate compares equal to it (`Icon`).
private enum ContainerColors {
    nonisolated static let onFill = Color(.tertiarySystemFill)
    nonisolated static let strongOnGlass = Color(.systemGray5)
    nonisolated static let strongOnFill = Color(.secondarySystemFill)
}

// MARK: - Environment

private struct SurfaceStyleKey: EnvironmentKey {
    /// Read when nothing above sets it: the app's choice, `DesignKitTheme.surface`.
    static var defaultValue: SurfaceStyle { DesignKitTheme.surface }
}

public extension EnvironmentValues {
    /// How DesignKit's surfaces draw below (8.12.0): `DesignKitTheme.surface` unless a view
    /// above sets `.surfaceStyle(_:)`.
    var surfaceStyle: SurfaceStyle {
        get { self[SurfaceStyleKey.self] }
        set { self[SurfaceStyleKey.self] = newValue }
    }
}

extension EnvironmentValues {
    /// Set by `cardStyle()` on its content (8.20.0): the views below lie on a card, so a knockout
    /// takes the card's colour (`surfaceBackground`), and a chart drops its inset from the
    /// screen's edge (8.24.0, `chartPageInset`).
    @Entry package var isOnCard = false
    /// Set by `.heroFoot()` (8.28.0): a `cardStyle()` card below is frosted, its grey translucent
    /// over a blur of what lies behind it (`CardFrost`), whatever the app's `SurfaceStyle`. The
    /// card clears it for its own content, so a card inside it is drawn as usual.
    @Entry package var isCardFrosted = false
    /// How many `cardStyle()` cards lie under the view (9.16.0): under `.fill` each is a
    /// translucent layer (`FillLayer`), and a knockout takes the page with that many layers on it.
    @Entry package var cardDepth = 0
}

/// The card of `SurfaceStyle.fill` (9.16.0): a translucent layer, darker than what it lies on in
/// light and lighter in dark, so every level reads on the one under it: a card on the page, a
/// card in a card, a card in a sheet. On the white page it reads `#F4F4F5`, on black `#18181A`
/// (9.20.0, a step lighter: 8% and 20%, where they were 10% and 24%).
package enum FillLayer {
    package static let uiColor = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 118 / 255, green: 118 / 255, blue: 128 / 255, alpha: 0.2)
            : UIColor(red: 116 / 255, green: 116 / 255, blue: 128 / 255, alpha: 0.08)
    }
    package static let color = Color(uiColor)

    /// The opaque colour of the page under `depth` layers, for a knockout.
    package static func composite(depth: Int) -> Color {
        Color(UIColor { traits in
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor.systemBackground.resolvedColor(with: traits).getRed(&r, green: &g, blue: &b, alpha: &a)
            var lr: CGFloat = 0, lg: CGFloat = 0, lb: CGFloat = 0, la: CGFloat = 0
            uiColor.resolvedColor(with: traits).getRed(&lr, green: &lg, blue: &lb, alpha: &la)
            for _ in 0..<max(depth, 0) {
                r += (lr - r) * la
                g += (lg - g) * la
                b += (lb - b) * la
            }
            return UIColor(red: r, green: g, blue: b, alpha: 1)
        })
    }
}

/// A frosted card: the card's grey (`AppColors.Background.card`), translucent over a blur of what
/// lies behind it.
package enum CardFrost {
    /// The grey of a `SurfaceStyle.frosted` card (9.20.0, 70% before): 40% in light, 50% in dark.
    /// Less in light, where the blur itself is close to white and lets less colour through; more
    /// in dark, where a thinner card turns a mid grey over a white photo. Text on it reads as on
    /// `.fill` over a gradient of the page's own brightness; over a photo against the theme (a
    /// night photo in light, snow in dark) small grey text drops to 2.1:1 and 2.8:1.
    package static let surface = Color(UIColor { traits in
        UIColor.secondarySystemBackground.resolvedColor(with: traits)
            .withAlphaComponent(traits.userInterfaceStyle == .dark ? 0.5 : 0.4)
    })
    /// The grey of `.heroFoot()`'s card (8.28.0), across the foot of a picture hero, half on the
    /// picture and half on the page. Denser than `surface`: it is a dark card in light mode too,
    /// and its lower half lies on the white page, where a thinner one turns a mid grey that
    /// white text does not read on.
    package static let heroFoot = AppColors.Background.card.opacity(0.7)
}

package extension View {
    /// The view starts again on a page (8.20.0): a sheet presented from a row inside a card
    /// inherits the card's environment, so DesignKit's sheets put this on their root and their
    /// knockouts take the sheet's colour, not the card's.
    func startsOnPage() -> some View {
        environment(\.isOnCard, false)
            .environment(\.cardDepth, 0)
    }
}

public extension EnvironmentValues {
    /// The opaque colour of the surface a view lies on (8.20.0): the page's
    /// (`AppColors.Background.page`), or, inside `cardStyle()` cards under `SurfaceStyle.fill`,
    /// the page under as many translucent `FillLayer`s as there are cards (9.16.0).
    /// On a glass card it stays the page's colour, which the glass lets through.
    ///
    /// Under `.pagePalette(_:)` (9.23.0) the page is the palette's.
    ///
    /// For a ring or a disc that cuts a shape out of whatever lies under it: the ring between
    /// avatars, a chart's point, a gauge's tick, a badge over an icon. Read it in a `Canvas` or a
    /// `TextRenderer`; elsewhere use the shape style `.surfaceBackground`.
    ///
    /// A sheet inherits the environment of the view it is presented from: DesignKit's sheets
    /// (`EditSheetContainer`, `PromptSheet`, `DateRangePickerSheet`, `ShareCardSheet`) start again
    /// on the page; an app's own sheet presented from inside a card draws its knockouts on the
    /// sheet's page in the card's grey.
    var surfaceBackground: Color {
        let depth = isOnCard && surfaceStyle.isGrey ? max(cardDepth, 1) : 0
        // On a page of a picture's colour (9.23.0) that page, under the same layers.
        if let pagePalette { return pagePalette.surface(depth: depth) }
        guard depth > 0 else { return AppColors.Background.page }
        return FillLayer.composite(depth: depth)
    }
}

/// The colour of the surface under a view, as a shape style (8.20.0): `EnvironmentValues
/// .surfaceBackground`, the page's colour or a grey card's. For knockouts, so a grey card shows
/// no white rings.
///
/// ```swift
/// avatar.overlay(Circle().stroke(.surfaceBackground, lineWidth: 2))
/// ```
public struct SurfaceBackground: ShapeStyle {
    public init() {}

    public func resolve(in environment: EnvironmentValues) -> Color {
        environment.surfaceBackground
    }
}

public extension ShapeStyle where Self == SurfaceBackground {
    /// The colour of the surface under the view: the page's or a grey card's (`SurfaceBackground`).
    static var surfaceBackground: SurfaceBackground { SurfaceBackground() }
}

public extension View {
    /// Draws DesignKit's surfaces below as `style` (8.12.0): a glass card over a photo in an app
    /// of grey cards, or one grey screen in an app of glass. The app's own choice is
    /// `DesignKitTheme.surface`.
    func surfaceStyle(_ style: SurfaceStyle) -> some View {
        environment(\.surfaceStyle, style)
    }
}

// MARK: - Containers that follow the surface

/// A container that keeps reading on the surface it lies on (8.21.0): opaque grey on glass,
/// translucent on a grey `.fill` card (`SurfaceStyle.container` / `.containerStrong`). Resolved
/// from the view's `surfaceStyle`, so a `.surfaceStyle(_:)` above it counts. Reached as
/// `AppColors.Background.container` / `.containerStrong`.
///
/// ```swift
/// Capsule().fill(AppColors.Background.containerStrong)                    // a track
/// Text("New").padding(8).background(AppColors.Background.container, in: Capsule())
/// ```
public struct SurfaceContainer: ShapeStyle {
    /// Which container: `standard` (fields, plates, chips) or `strong` (tracks, skeletons).
    public enum Level: Hashable, Sendable {
        case standard
        case strong
    }

    public let level: Level

    public init(_ level: Level) {
        self.level = level
    }

    public func resolve(in environment: EnvironmentValues) -> Color {
        switch level {
        case .standard: return environment.surfaceStyle.container
        case .strong: return environment.surfaceStyle.containerStrong
        }
    }
}
