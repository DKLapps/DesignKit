//
//  HeroBackground.swift
//  DesignKit
//
//  The top of a detail screen on colour (4.5.0). `.heroBackground(color)` lays a gradient of
//  `color` behind a hero: mesh light in its shades, from the screen's top edge (behind the
//  navigation bar) to below the hero (and past the top edge, so a pull down shows more colour,
//  not the page), fading into the page below the hero, where the cards that follow rise over it.
//  In dark mode it is a tone deeper and its content is told it is on colour (`\.heroTone`), so
//  DesignKit's hero pieces draw in white: `HeroSection`, `TrendBadge`, `HeroHalfGauge`,
//  `HeroBarPair`, `HeroSparkline`, `HeroMilestoneGauge`, `HeroProportionBar` and
//  `ChartSelectionBanner`. In light mode (4.5.1) it is a pale tint of the colour and the pieces
//  draw as on the page, the text in black. `ScoreGaugeCard(style: .hero)` lies on it since 4.2.0.
//
//  `.heroScrollEdge()` goes on the screen's scroll view: iOS 26 fades the content under the
//  navigation bar into the page (the soft scroll edge effect), which cut the colour off under
//  the bar. It keeps the effect off while the hero's colour is under the bar and brings it back
//  once the content after the hero scrolls under it; and it tells the gradient how far the
//  screen's top edge is above the hero (4.5.1), so the gradient starts there, not under the bar.
//
//  `.heroBackground(picture:)` (8.14.0) lays a picture there instead of a colour, as a film's
//  page in Apple's TV app does: a game's cover, a trip's photo, tall and edge to edge from the
//  screen's top, sharp where nothing is over it, then flowing into its own colours, blurred and
//  darkened, where the hero's text and buttons are, in white, in both modes. At its foot (8.24.0)
//  the blurred picture fades into the page, below the hero's content, where it ended on an edge;
//  or (8.28.0) behind the hero's last card, marked `.heroFoot()`, which then stands half on the
//  picture and half on the page, frosted.
//  The bar's buttons and the status bar are light while it is under them.
//  `.heroScrollEdge(isHeroUnderBar:)` tells the screen while the hero is under the bar: a screen
//  whose hero carries the title (a logo) keeps the bar's title empty until then.
//  On a page of a picture's colour (9.23.0, `.pagePalette(_:)`) the picture flows into that page's
//  colour instead of black, and the hero, its text white or black, stands on it.
//
//  `.heroBackground(picture:subject:)` (8.17.0) lays a cut-out figure in front of the picture, as
//  a game's page on a PlayStation stands its hero before the world: as wide as the screen, or as
//  tall as the hero where that is less, just under the bars, so a phone shows the figure whole
//  where a wide cover cropped to its width showed a shoulder. Scrolled up, the figure moves
//  faster than the picture behind it and slower than the content: depth.
//

import SwiftUI
import DesignTokens

/// What a hero piece is drawn on (4.2.0 as `HeroHalfGauge.Tone`, for every hero piece since
/// 4.5.0).
public enum HeroTone: Hashable, Sendable {
    /// The page's background: marks in their colours, grey tracks and secondary text.
    case onSurface
    /// A coloured background (`.heroBackground(_:)` in dark mode): white marks, translucent
    /// white tracks, white text.
    case onColor
}

public extension EnvironmentValues {
    /// `.onColor` inside `.heroBackground(_:)` in dark mode (4.5.0): hero pieces draw in white.
    /// In light mode the gradient is pale and the tone stays `.onSurface` (4.5.1).
    @Entry var heroTone: HeroTone = .onSurface
}

extension EnvironmentValues {
    /// How far the screen's top edge is above the top of the scroll view's content (the
    /// navigation bar and the status bar), from `.heroScrollEdge()`: the hero's gradient starts
    /// there (4.5.1).
    @Entry var heroBarInset: CGFloat = 0
    /// How far the content has scrolled from its resting place, from `.heroScrollEdge()`
    /// (8.15.0): a picture hero stretches and moves by it. An object that stays the same while
    /// its values change (8.23.0), so a scroll frame redraws only the views that read them, not
    /// every view under the scroll view.
    @Entry var heroScroll: HeroScrollState? = nil
    /// Inside `.heroBackground(_:)` in light mode (4.5.1): on its pale tint, where a hero's text
    /// that is grey on the page is black.
    @Entry var heroOnPale: Bool = false
    /// Inside `.heroBackground(picture:)` (8.28.0): `.heroFoot()` lays its view across the foot.
    @Entry var isInPictureHero: Bool = false
}

public extension View {
    /// Lays the hero's gradient of `color` behind this view, from the screen's top edge and
    /// fading out below it (4.5.0): deep with DesignKit's hero pieces in white in dark mode, a
    /// pale tint with the pieces as on the page in light mode (4.5.1). Put it on the hero at the
    /// top of a scroll view, edge to edge (no `.screenPadding()` on it; pad what is inside), and
    /// `.heroScrollEdge()` on the scroll view. The hero takes the full width (5.2.0), its
    /// content centred in it.
    ///
    /// ```swift
    /// ScrollView {
    ///     VStack(spacing: AppSpacing.xl) {
    ///         VStack { HeroSection(…); HeroBarPair(…) }
    ///             .padding(.bottom, AppSpacing.xxl)
    ///             .heroBackground(AppColors.Status.warning)
    ///         DetailCard(…).padding(.top, -AppSpacing.xxl)   // rises over the fade
    ///     }
    /// }
    /// .heroScrollEdge()
    /// ```
    func heroBackground(_ color: Color) -> some View {
        modifier(HeroBackgroundModifier(color: color))
    }

    /// On the scroll view of a screen with `.heroBackground(_:)` (4.5.0): keeps the navigation
    /// bar's soft scroll edge off while the hero's colour is under the bar, so the colour
    /// reaches the top of the screen, and brings it back once the content after the hero
    /// scrolls under the bar. The hero's gradient starts at the screen's top edge (4.5.1).
    func heroScrollEdge() -> some View {
        modifier(HeroScrollEdgeModifier())
    }

    /// Lays a picture behind the hero, as a film's page in Apple's TV app does (8.14.0): a game's
    /// cover, a trip's photo, edge to edge from the screen's top edge. It is sharp down to
    /// `clearHeight` below the bars, the room the hero leaves it (a logo may stand at its foot),
    /// then flows into its own colours, blurred and darkened, under the hero's text and buttons,
    /// which are drawn in white (the dark scheme) in light and dark mode alike; the hero ends on
    /// the page with an edge. Put it on the hero at the top of a scroll view, edge to edge (pad
    /// what is inside), and `.heroScrollEdge()` on the scroll view: the picture then reaches the
    /// screen's top, and the bar's buttons and the status bar are light while it is under them.
    ///
    /// ```swift
    /// ScrollView {
    ///     VStack(spacing: AppSpacing.xl) {
    ///         GameHero(game)                     // room, the logo, then text and buttons
    ///             .heroBackground(clearHeight: 280) {
    ///                 RemotePhoto(key: "art-\(game.id)", url: game.artURL)
    ///             }
    ///         …
    ///     }
    /// }
    /// .heroScrollEdge(isHeroUnderBar: $heroUnderBar)
    /// .navigationTitle(heroUnderBar ? "" : game.name)
    /// ```
    ///
    /// - Parameters:
    ///   - clearHeight: How far below the bars the picture stays sharp with nothing over it: the
    ///     hero's room for it, down to the foot of a logo standing in it (240 pt by default).
    ///   - picture: The picture, filling whatever frame it is given (`RemotePhoto`, an `Image`
    ///     that is `.resizable().scaledToFill()`); it is cropped to the hero.
    func heroBackground<Picture: View>(
        clearHeight: CGFloat = HeroPictureMetrics.clearHeight,
        @ViewBuilder picture: () -> Picture
    ) -> some View {
        modifier(HeroPictureBackgroundModifier(picture: picture(), subject: EmptyView(), clearHeight: clearHeight))
    }

    /// `.heroBackground(clearHeight:picture:)` with a cut-out figure standing in front of the
    /// picture (8.17.0), as a game's page on a PlayStation stands its hero before the world: a
    /// game's character over its backdrop, each a layer of its own.
    ///
    /// The figure gets a square as wide as the hero, or as tall as the hero below the bars where
    /// that is less (an iPad, a Mac window), centred, its top at the bars' foot: on a phone it
    /// shows whole, where the same art drawn into one wide cover and cropped to the phone's width
    /// showed a shoulder. It is part of the picture: sharp in the clear part, blurred and
    /// darkened with it under the hero's text. Scrolled up, the picture lags behind the content
    /// and the figure lags less, so it rises in front of the picture (still under Reduce Motion);
    /// pulled down, both grow with the pull. While the figure loads, and if it fails, nothing
    /// stands in for it (`RemotePhotoLoading.hidden`): the picture shows alone.
    ///
    /// ```swift
    /// GameHero(game)
    ///     .heroBackground(clearHeight: 256) {
    ///         RemotePhoto(key: "backdrop-\(game.id)", url: game.backdropURL)
    ///     } subject: {
    ///         RemotePhoto(key: "character-\(game.id)", url: game.characterURL)
    ///     }
    /// ```
    ///
    /// - Parameters:
    ///   - clearHeight: How far below the bars the picture stays sharp with nothing over it but
    ///     the figure and a title logo at its foot (240 pt by default).
    ///   - picture: The picture behind, filling whatever frame it is given; it is cropped to the
    ///     hero.
    ///   - subject: The figure in front: a picture with a transparent background (a PNG), filling
    ///     the square it is given (`RemotePhoto`, an `Image` that is `.resizable().scaledToFill()`).
    ///     Pass the backdrop it was drawn for as `picture`, not a cover that already shows it.
    func heroBackground<Picture: View, Subject: View>(
        clearHeight: CGFloat = HeroPictureMetrics.clearHeight,
        @ViewBuilder picture: () -> Picture,
        @ViewBuilder subject: () -> Subject
    ) -> some View {
        modifier(HeroPictureBackgroundModifier(picture: picture(), subject: subject(), clearHeight: clearHeight))
    }

    /// The last view of a picture hero, across its foot (8.28.0): the picture fades into the page
    /// behind it, from its top to its foot, so it stands half on the picture and half on the
    /// page, and a card in it (`cardStyle()`, a `StatsStrip`) is frosted: its grey, translucent,
    /// over the picture blurred. The hero ends with it: it keeps no foot of its own below.
    ///
    /// ```swift
    /// VStack(spacing: AppSpacing.lg) {
    ///     GameTitleLogo(game)
    ///     GameActions(game)
    ///     StatsStrip(items: stats) { progress }
    ///         .heroFoot()
    /// }
    /// .screenPadding()
    /// .heroBackground(clearHeight: 352) { RemotePhoto(…) }
    /// ```
    ///
    /// Only on the hero's last view, inside `.heroBackground(clearHeight:picture:)` (or with a
    /// `subject:`); anywhere else it does nothing.
    func heroFoot() -> some View {
        modifier(HeroFootModifier())
    }

    /// `.heroScrollEdge()` that also tells the screen whether the hero is under the navigation
    /// bar (8.14.0): true at rest, false once the content after the hero scrolls under the bar. A
    /// screen whose hero shows its title keeps the bar's title empty while it is true; start the
    /// binding at true.
    func heroScrollEdge(isHeroUnderBar: Binding<Bool>) -> some View {
        modifier(HeroScrollEdgeModifier(isHeroUnderBar: isHeroUnderBar))
    }
}

enum HeroBackgroundMetrics {
    /// Shades of one colour, as the hero glow (`.accentGlow`, 3.4.0).
    static let hueSpread: Double = 12
    /// How far below the hero its gradient fades out (under the cards that rise over it).
    static let fade: CGFloat = 96
    /// Dark mode: the colour is deepened to this share of its brightness behind white text:
    /// white on the deepened success, warning and destructive colours is at least 3:1, the
    /// minimum for large text (the plain colours give about 2:1).
    static let depth: CGFloat = 0.78
    /// Light mode: the shades of the colour at this opacity over the page, a pale tint behind
    /// black text (4.5.1; the deep gradient read as brown there).
    static let paleOpacity: Double = 0.3
    /// Colour above the screen's top edge, for a pull down past the top.
    static let overscroll: CGFloat = 600
}

/// `.heroBackground(picture:)` (8.14.0): how the picture gives way to its own colours under the
/// hero's text.
public enum HeroPictureMetrics {
    /// How far below the bars the picture stays sharp with nothing over it, by default.
    public static let clearHeight: CGFloat = 240
    /// The blur it flows into: its own colours, no detail that competes with text.
    static let blur: CGFloat = 40
    /// Black over the blurred picture: white text on it reads on a bright picture too.
    static let shade: Double = 0.55
    /// On a page of a picture's colour (9.23.0) that colour takes over instead, nearly whole, so the
    /// text's contrast is the page's.
    static let wash: Double = 0.92
    /// It comes in from this far above the end of the clear part, where a title logo stands on it…
    static let washAbove: CGFloat = 176
    /// …and is whole this far below it, under the first line of the hero's text.
    static let washBelow: CGFloat = 40

    /// The wash of `color` down a picture `height` tall from the screen's top edge, eased, so no line
    /// shows where it begins; `clearEnd` is the end of the clear part from the same edge.
    static func washStops(_ color: Color, height: CGFloat, clearEnd: CGFloat) -> [Gradient.Stop] {
        guard height > 0 else { return [.init(color: color.opacity(wash), location: 0)] }
        let start = clearEnd - washAbove
        let length = washAbove + washBelow
        return (0...8).map { step in
            let share = Double(step) / 8
            let eased = share * share * (3 - 2 * share)
            let location = min(max((start + length * share) / height, 0), 1)
            return .init(color: color.opacity(wash * eased), location: location)
        }
    }
    /// It starts giving way this far above the end of the clear part…
    static let blendAbove: CGFloat = 48
    /// …and is blurred and shaded through this far below it.
    static let blendBelow: CGFloat = 120
    /// The hero's foot (8.24.0): this much room under its content, where the blurred picture fades
    /// into the page. It ended on the page with an edge. Under a `.heroFoot()` view (8.28.0) the
    /// picture fades behind that view instead, over its height.
    public static let fade: CGFloat = 64
    /// How opaque the picture is down its foot: eased at both ends, so the fade has no edge of
    /// its own where it starts or ends.
    static var fadeStops: [Gradient.Stop] {
        [
            .init(color: .black, location: 0),
            .init(color: .black.opacity(0.84), location: 0.25),
            .init(color: .black.opacity(0.5), location: 0.5),
            .init(color: .black.opacity(0.16), location: 0.75),
            .init(color: .clear, location: 1),
        ]
    }
    /// Scrolled up, the picture moves at this share of the content's pace (8.15.0): behind the
    /// content, as a film's page in the TV app. Still under Reduce Motion.
    static let parallax: CGFloat = 0.5
    /// Scrolled up, the figure in front of the picture lags behind the content by this share
    /// (8.17.0): it moves at three quarters of the content's pace, the picture behind it at half,
    /// so it rises in front of the picture. Still under Reduce Motion.
    static let subjectParallax: CGFloat = 0.25

    /// The side of the figure's square (8.17.0): as wide as the hero, or as tall as the hero
    /// below the bars (`room`) where that is less.
    static func subjectSide(width: CGFloat, room: CGFloat) -> CGFloat {
        max(0, min(width, room))
    }

    /// Where, as shares of the picture's height from the screen's top edge, it starts and
    /// finishes giving way; `clearEnd` is the end of the clear part from the same edge.
    static func blend(height: CGFloat, clearEnd: CGFloat) -> (start: CGFloat, end: CGFloat) {
        guard height > 0 else { return (0, 1) }
        let start = min(max((clearEnd - blendAbove) / height, 0), 1)
        let end = min(max((clearEnd + blendBelow) / height, start), 1)
        return (start, end)
    }
}

private struct HeroBackgroundModifier: ViewModifier {
    let color: Color
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            // Edge to edge however narrow the hero is (5.2.0): the colour is the screen's top,
            // not a block behind the hero's widest piece.
            .frame(maxWidth: .infinity)
            // White on the deep gradient; as on the page, in black, on the pale one.
            .environment(\.heroTone, colorScheme == .dark ? .onColor : .onSurface)
            .environment(\.heroOnPale, colorScheme != .dark)
            .background {
                HeroBackgroundFill(color: color)
            }
            // How tall the opaque colour is, for `.heroScrollEdge()`.
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                heroHeight = height
            }
            .preference(key: HeroBackgroundHeightKey.self, value: heroHeight)
    }

    @State private var heroHeight: CGFloat = 0
}

/// The gradient: mesh light in shades of the colour (a tone deeper in dark mode, a pale tint in
/// light mode) from the screen's top edge; above it, the mesh's top edge carried on up past the
/// screen; below it, a fade into the page. A fine grain against banding.
struct HeroBackgroundFill: View {
    let color: Color
    @Environment(\.colorScheme) private var colorScheme
    /// From the hero's top up to the screen's top edge (`.heroScrollEdge()`).
    @Environment(\.heroBarInset) private var barInset

    var body: some View {
        let mesh = HeroBackgroundMesh(color: color, isPale: colorScheme != .dark)
        VStack(spacing: 0) {
            // The mesh's top row, carried up for a pull down past the top.
            LinearGradient(colors: mesh.topRow, startPoint: .leading, endPoint: .trailing)
                .frame(height: HeroBackgroundMetrics.overscroll)
            mesh.gradient
        }
        .grain()
        .mask {
            VStack(spacing: 0) {
                Rectangle()
                LinearGradient(colors: [.black, .black.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: HeroBackgroundMetrics.fade)
            }
        }
        // The mesh from the screen's top edge, its top row carried on above it.
        .padding(.top, -(HeroBackgroundMetrics.overscroll + barInset))
        .padding(.bottom, -HeroBackgroundMetrics.fade)
        .ignoresSafeArea(edges: .top)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Three columns of shades in three rows (as `.accentGlow`'s aurora): opaque and a tone deeper,
/// or a pale tint over the page (`isPale`, light mode).
struct HeroBackgroundMesh {
    let color: Color
    var isPale = false

    /// The colour a tone deeper (`HeroBackgroundMetrics.depth`), or as it is for the pale tint.
    var base: Color {
        guard !isPale else { return color }
        var hue: CGFloat = 0, saturation: CGFloat = 0, brightness: CGFloat = 0, alpha: CGFloat = 0
        UIColor(color).getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        return Color(hue: Double(hue), saturation: Double(min(1, saturation * 1.05)),
                     brightness: Double(brightness * HeroBackgroundMetrics.depth))
    }

    private var columns: [Color] {
        let palette = AuroraBackground.palette(around: base, spread: HeroBackgroundMetrics.hueSpread)
        let shades = [palette[0], palette[1], palette[5]]
        return isPale ? shades.map { $0.opacity(HeroBackgroundMetrics.paleOpacity) } : shades
    }

    /// The colours along the mesh's top edge, left to right.
    var topRow: [Color] { columns }

    var gradient: MeshGradient {
        let columns = self.columns
        var points = [SIMD2<Float>]()
        var colors = [Color]()
        for row in 0..<3 {
            for column in 0..<3 {
                points.append(SIMD2(Float(column) / 2, Float(row) / 2))
                colors.append(columns[(column + row) % columns.count])
            }
        }
        return MeshGradient(width: 3, height: 3, points: points, colors: colors)
    }
}

private struct HeroPictureBackgroundModifier<Picture: View, Subject: View>: ViewModifier {
    let picture: Picture
    let subject: Subject
    let clearHeight: CGFloat
    @State private var heroHeight: CGFloat = 0
    @Environment(\.pagePalette) private var palette

    func body(content: Content) -> some View {
        // On a light page (9.23.0) the hero is on a pale ground, its text black.
        let isDark = palette?.isDark ?? true
        content
            .frame(maxWidth: .infinity)
            // The foot, where the picture fades into the page: nothing of the hero's lies on it,
            // nor anything of the page's, so white and black text each keep their ground (8.24.0).
            .padding(.bottom, HeroPictureMetrics.fade)
            // White on the picture's own dark colours, in both modes: DesignKit's pieces in their
            // dark look, hero pieces in white.
            .environment(\.colorScheme, isDark ? .dark : .light)
            .environment(\.heroTone, isDark ? .onColor : .onSurface)
            .environment(\.heroOnPale, !isDark)
            .environment(\.isInPictureHero, true)
            // The view across the foot, if the hero marks one (8.28.0): the picture fades behind it.
            .backgroundPreferenceValue(HeroFootKey.self) { foot in
                HeroPictureFill(picture: picture, subject: subject, clearHeight: clearHeight, foot: foot)
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                heroHeight = height
            }
            .preference(key: HeroBackgroundHeightKey.self, value: heroHeight)
            // `.heroScrollEdge()` makes the bar's items and the status bar light over it.
            .preference(key: HeroIsDarkKey.self, value: true)
    }
}

/// The picture from the screen's top edge to the hero's foot: sharp down to the end of the clear
/// part, then a blurred copy and black over it take over, through `HeroPictureMetrics.blendBelow`;
/// over the foot's last `HeroPictureMetrics.fade` it fades into the page (8.24.0), or behind the
/// `.heroFoot()` view, from its top to its foot (8.28.0).
/// Pulled down, the picture keeps to the screen's top and grows with the pull; scrolled up, it
/// moves at half the content's pace (8.15.0). While it loads, a still dark fill, or its small
/// version blurred, stands in: no shimmer behind the hero's text (`RemotePhotoLoading.still`).
/// A figure in front of it (8.17.0) is a layer of the picture, with a parallax of its own.
///
/// A scroll frame (8.23.0) moves the layers and nothing else: only `HeroParallax` reads how far the
/// content has scrolled, and each blurred copy is drawn once into an image of its own
/// (`drawingGroup()`) that the scroll moves, so its blur is not drawn again on every frame. The
/// fill itself is drawn again only while the content is pulled down, when the picture grows.
struct HeroPictureFill<Picture: View, Subject: View>: View {
    let picture: Picture
    let subject: Subject
    let clearHeight: CGFloat
    /// The view across the foot (`.heroFoot()`, 8.28.0), the picture fading behind it; nil: the
    /// picture fades over the hero's last `HeroPictureMetrics.fade`.
    var foot: Anchor<CGRect>? = nil
    /// From the hero's top up to the screen's top edge (`.heroScrollEdge()`).
    @Environment(\.heroBarInset) private var barInset
    /// How far the content has scrolled (`.heroScrollEdge()`).
    @Environment(\.heroScroll) private var scroll
    /// The page's colour the picture flows into (9.23.0); nil: black.
    @Environment(\.pagePalette) private var palette

    var body: some View {
        // Pulled down: how far the picture reaches above the hero's top, to the screen's top edge.
        let stretch = scroll?.stretch ?? 0
        GeometryReader { proxy in
            let blend = HeroPictureMetrics.blend(height: proxy.size.height, clearEnd: barInset + stretch + clearHeight)
            let backdrop = picture
                .frame(width: proxy.size.width, height: proxy.size.height)
            let figure = HeroPictureSubject(
                subject: subject,
                size: proxy.size,
                barInset: barInset,
                stretch: stretch
            )
            // Where the picture gives way: clear above `blend.start`, whole below `blend.end`.
            let blurred = LinearGradient(
                stops: [.init(color: .clear, location: blend.start), .init(color: .black, location: blend.end)],
                startPoint: .top, endPoint: .bottom
            )
            let sharp = LinearGradient(
                stops: [.init(color: .black, location: blend.start), .init(color: .clear, location: blend.end)],
                startPoint: .top, endPoint: .bottom
            )
            // Black over it under the hero's text, or the page's colour (9.23.0).
            let shade: [Gradient.Stop] = if let page = palette?.page {
                HeroPictureMetrics.washStops(page, height: proxy.size.height, clearEnd: barInset + stretch + clearHeight)
            } else {
                [
                    .init(color: .black.opacity(0), location: blend.start),
                    .init(color: .black.opacity(HeroPictureMetrics.shade), location: blend.end),
                ]
            }
            // Black under the picture: while it loads its still grey reads dark, as the picture
            // under the hero's white text will be. Each layer moves by its parallax inside its
            // mask, which stays with the hero; a blurred copy is blurred once, then moved whole.
            (palette?.page ?? .black)
                .overlay { backdrop.modifier(HeroParallax(share: HeroPictureMetrics.parallax)) }
                .overlay {
                    backdrop
                        .blur(radius: HeroPictureMetrics.blur, opaque: true)
                        .drawingGroup()
                        .modifier(HeroParallax(share: HeroPictureMetrics.parallax))
                        .mask { blurred }
                }
                // The figure in front (8.17.0), sharp and then blurred as the picture is; its own
                // blur keeps the transparency around it (an opaque blur of the two together drew
                // the figure's square).
                .overlay {
                    figure
                        .modifier(HeroParallax(share: HeroPictureMetrics.subjectParallax))
                        .mask { sharp }
                }
                .overlay {
                    figure
                        .blur(radius: HeroPictureMetrics.blur, opaque: false)
                        .drawingGroup()
                        .modifier(HeroParallax(share: HeroPictureMetrics.subjectParallax))
                        .mask { blurred }
                }
                .overlay {
                    LinearGradient(
                        stops: shade,
                        startPoint: .top, endPoint: .bottom
                    )
                }
                .clipped()
                // The foot: the blurred picture fades into the page, eased, where it ended on an
                // edge; behind the view across the foot, over its height (8.28.0).
                .mask {
                    if let foot = foot.map({ proxy[$0] }) {
                        VStack(spacing: 0) {
                            Rectangle()
                                .frame(height: min(max(foot.minY, 0), proxy.size.height))
                            LinearGradient(stops: HeroPictureMetrics.fadeStops, startPoint: .top, endPoint: .bottom)
                                .frame(height: max(min(foot.height, proxy.size.height - foot.minY), 0))
                            Color.clear
                        }
                    } else {
                        VStack(spacing: 0) {
                            Rectangle()
                            LinearGradient(stops: HeroPictureMetrics.fadeStops, startPoint: .top, endPoint: .bottom)
                                .frame(height: min(HeroPictureMetrics.fade, proxy.size.height))
                        }
                    }
                }
        }
        // The picture from the screen's top edge, behind the status and navigation bars, and
        // pulled down, still from that edge.
        .padding(.top, -barInset - stretch)
        .ignoresSafeArea(edges: .top)
        // Dark while it loads, as the picture under white text will be; no shimmer.
        .environment(\.colorScheme, palette?.colorScheme ?? .dark)
        .remotePhotoLoading(.still)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The figure in front of the picture (8.17.0), in the fill's frame (from the screen's top edge to
/// the hero's foot, `stretch` taller while pulled down): a square as wide as the hero, or as tall
/// as the hero below the bars, centred, its top at the bars' foot. Its parallax is laid on it by
/// the fill (`HeroParallax`), after its blur.
private struct HeroPictureSubject<Subject: View>: View {
    let subject: Subject
    let size: CGSize
    let barInset: CGFloat
    let stretch: CGFloat

    var body: some View {
        // At rest the fill is the bars and the hero; pulled down, the figure grows with it.
        let rest = size.height - stretch
        let side = HeroPictureMetrics.subjectSide(width: size.width, room: rest - barInset)
        let grow = rest > 0 ? size.height / rest : 1
        subject
            .frame(width: side, height: side)
            // Its top at the bars' foot: the figure stands under them, not behind them.
            .padding(.top, barInset)
            .scaleEffect(grow, anchor: .top)
            .frame(width: size.width, height: size.height, alignment: .top)
            // Nothing while it loads or if it fails: the picture shows alone.
            .remotePhotoLoading(.hidden)
    }
}

/// Scrolled up, a layer of a picture hero lags behind the content at `share` of the scroll
/// (8.15.0); still under Reduce Motion and `.designKitMotion(false)`. It alone reads the scroll
/// (8.23.0): a frame of it moves the layer without drawing the layer again.
private struct HeroParallax: ViewModifier {
    let share: CGFloat
    @Environment(\.heroScroll) private var scroll
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var motionEnabled

    func body(content: Content) -> some View {
        // Read only when it moves: under Reduce Motion a scroll redraws nothing here.
        let lift = reduceMotion || !motionEnabled ? 0 : (scroll?.lift ?? 0)
        content.offset(y: lift * share)
    }
}

/// How far the content of a scroll view with `.heroScrollEdge()` has scrolled, for a picture hero
/// (8.23.0). `.heroScrollEdge()` writes it on every scroll frame; a value that has not changed is
/// not written again, so a view reading `stretch` is drawn again only while the content is pulled
/// down, and one reading `lift` only while the hero is on the screen.
@Observable
@MainActor
final class HeroScrollState {
    /// Pulled down: how far past its resting place; 0 otherwise.
    private(set) var stretch: CGFloat = 0
    /// Scrolled up: how far, held once the hero and the bars over it have left the screen (no
    /// layer of it shows then); 0 otherwise.
    private(set) var lift: CGFloat = 0
    /// How far the content has scrolled, as it came: negative while pulled down. Not observed.
    @ObservationIgnored private(set) var scrolled: CGFloat = 0

    /// The content has scrolled `scrolled` from its resting place, under a hero `heroHeight` tall
    /// (0 when there is none) with the bars `barInset` over it.
    func update(scrolled: CGFloat, heroHeight: CGFloat, barInset: CGFloat) {
        self.scrolled = scrolled
        let stretch = max(0, -scrolled)
        let limit = heroHeight > 0 ? heroHeight + barInset : .infinity
        let lift = min(max(0, scrolled), limit)
        if stretch != self.stretch { self.stretch = stretch }
        if lift != self.lift { self.lift = lift }
    }
}

/// `.heroFoot()` (8.28.0): inside a picture hero, the view's bounds for the picture to fade behind,
/// its cards frosted, and the hero's own foot taken back (the view ends the hero). Elsewhere,
/// nothing.
private struct HeroFootModifier: ViewModifier {
    @Environment(\.isInPictureHero) private var isInPictureHero

    func body(content: Content) -> some View {
        if isInPictureHero {
            content
                .environment(\.isCardFrosted, true)
                .anchorPreference(key: HeroFootKey.self, value: .bounds) { $0 }
                // The hero keeps a foot of `HeroPictureMetrics.fade` under its content; this view
                // is the foot now, so it takes that room back.
                .padding(.bottom, -HeroPictureMetrics.fade)
        } else {
            content
        }
    }
}

/// The bounds of the view across a picture hero's foot (`.heroFoot()`, 8.28.0); the first one.
struct HeroFootKey: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = value ?? nextValue()
    }
}

/// A picture hero is at the top (`.heroBackground(picture:)`): the bar's items and the status bar go
/// light over it, or, on a page of a picture's colour, as the picture's top asks.
struct HeroIsDarkKey: PreferenceKey {
    static let defaultValue = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

/// The opaque height of the hero background inside a scroll view (0 without one).
struct HeroBackgroundHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// Where the scroll view's content is: its offset and the inset above it, in whole points.
private struct ScrollTop: Equatable {
    let offset: CGFloat
    let inset: CGFloat
}

private struct HeroScrollEdgeModifier: ViewModifier {
    /// Told whether the hero is under the bar (8.14.0, `.heroScrollEdge(isHeroUnderBar:)`).
    var isHeroUnderBar: Binding<Bool>? = nil
    /// The hero's height, from its background.
    @State private var heroHeight: CGFloat = 0
    /// How far the content has scrolled from its resting place, in whole points: written on every
    /// scroll frame, read only by a picture hero's layers (8.23.0). This modifier and the scroll
    /// view's content are not drawn again by a scroll frame.
    @State private var scroll = HeroScrollState()
    /// The scroll view's top inset: the bars above its content.
    @State private var barInset: CGFloat = 0
    /// The hero is a picture (`.heroBackground(picture:)`, 8.14.0), drawn dark without a palette.
    @State private var heroIsDark = false
    @Environment(\.pagePalette) private var palette
    /// While the content under the bar is still the hero's colour (the cards after the hero
    /// rise `AppSpacing.xxl` over its end). Written when it flips, not on every frame (8.23.0).
    @State private var colourIsUnderBar = false

    /// The bar's items and the status bar: light over a picture hero, the system's own after it. On a
    /// page of a picture's colour (9.23.0) they read on what is under them: the top of the picture,
    /// which may be light on a dark page, then the page.
    private var barScheme: ColorScheme? {
        let isOverPicture = heroIsDark && colourIsUnderBar
        guard let palette else { return isOverPicture ? .dark : nil }
        if isOverPicture { return palette.isPictureTopLight ? .light : .dark }
        return palette.colorScheme
    }

    private static func isColourUnderBar(scrolled: CGFloat, heroHeight: CGFloat) -> Bool {
        heroHeight > 0 && scrolled < heroHeight - AppSpacing.xxl
    }

    func body(content: Content) -> some View {
        content
            .onPreferenceChange(HeroBackgroundHeightKey.self) { height in
                heroHeight = height
            }
            .onPreferenceChange(HeroIsDarkKey.self) { isDark in
                heroIsDark = isDark
            }
            .onChange(of: heroHeight) { _, height in
                scroll.update(scrolled: scroll.scrolled, heroHeight: height, barInset: barInset)
                let isUnder = Self.isColourUnderBar(scrolled: scroll.scrolled, heroHeight: height)
                if colourIsUnderBar != isUnder { colourIsUnderBar = isUnder }
            }
            .onScrollGeometryChange(for: ScrollTop.self) { geometry in
                ScrollTop(offset: geometry.contentOffset.y.rounded(), inset: geometry.contentInsets.top.rounded())
            } action: { _, top in
                // The bars' inset. Pulled far enough, a `.refreshable` screen's spinner adds its
                // height to the inset while the content stays under the finger: that is not the
                // bars, and taking it dropped a picture hero's figure by the spinner's height
                // mid-pull (8.17.3). So the inset grows only while the content is not pulled
                // down, and shrinks at once (the spinner gone, a smaller bar).
                var inset = barInset
                let pulledDown = inset > 0 && top.offset + inset < 0
                if inset == 0 || top.inset < inset || !pulledDown {
                    inset = top.inset
                }
                if inset != barInset { barInset = inset }
                let scrolled = top.offset + inset
                scroll.update(scrolled: scrolled, heroHeight: heroHeight, barInset: inset)
                let isUnder = Self.isColourUnderBar(scrolled: scrolled, heroHeight: heroHeight)
                if colourIsUnderBar != isUnder { colourIsUnderBar = isUnder }
            }
            .scrollEdgeEffectHidden(colourIsUnderBar, for: .top)
            .toolbarColorScheme(barScheme, for: .navigationBar)
            // Once the hero is measured: before that it reads as not under the bar, and a
            // title kept empty at rest would flash in.
            .onChange(of: colourIsUnderBar, initial: true) { _, isUnder in
                if heroHeight > 0, let isHeroUnderBar, isHeroUnderBar.wrappedValue != isUnder {
                    isHeroUnderBar.wrappedValue = isUnder
                }
            }
            // Once the cards are under the bar, its edge is the soft one, named (5.1.0): built
            // with Xcode 27 the style as it comes is hard (docs/gotchas.md).
            .scrollEdgeEffectStyle(.soft, for: .top)
            // The hero's gradient starts at the screen's top edge.
            .environment(\.heroBarInset, barInset)
            // A picture hero stretches when pulled down and lags behind when scrolled (8.15.0):
            // the same object all along, so the page's environment does not change as it scrolls.
            .environment(\.heroScroll, scroll)
    }
}
