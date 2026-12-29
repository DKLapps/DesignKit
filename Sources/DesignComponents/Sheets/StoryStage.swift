//
//  StoryStage.swift
//  DesignKit
//
//  A story's slide as a lit stage (9.30.0, Platina's year; the light on the floor is a technique of
//  dribbble.com/reijo, the owner's pick): one colour on near-black, a title, the slide's one big
//  figure, and what it is about standing on a floor with thin seams, in a pool of the colour, over
//  its own reflection; a few words under it. The slide opens dark and the light comes on.
//
//  Every slide's floor is at the same height, so a story's slides read as one place. The heights are
//  shares of the room the bar and the footer leave, so a small phone gets the same scene, smaller.
//
//  Drawn with gradients, no blur of the whole screen; it moves only while it opens, on the slide's
//  clock (`StoryTimeline`), so a held finger stops that too.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// The big line of a `StoryStage`.
public enum StoryHeadline: Hashable, Sendable {
    /// A number that counts up as the slide opens, its unit after it, smaller.
    case number(Double, unit: String? = nil)
    /// A figure drawn as it is: "1.4%".
    case figure(String)
    /// A word or two: a month's name, the story's opening line.
    case words(String)
}

/// A story's slide as a lit stage: a title, a big figure, a hero standing on the floor in its own
/// light, and a caption under it.
///
/// ```swift
/// StoryStage(title: "Platinums of the year", headline: .number(2), tint: .blue, lights: [0.25, 0.75]) {
///     HStack(spacing: 0) {
///         ForEach(cups) { Image($0.name).resizable().scaledToFit().standsOnStage().frame(maxWidth: .infinity) }
///     }
/// } caption: {
///     StoryCaption("Ghost of Yōtei", detail: "16 October")
/// }
/// ```
///
/// The hero is offered the room between the figure and the floor and stands at its foot: let it
/// scale to fit, and give what stands there `.standsOnStage()`.
public struct StoryStage<Hero: View, Caption: View>: View {
    let title: String?
    let headline: StoryHeadline?
    let tint: Color
    let lights: [CGFloat]
    let hero: Hero
    let caption: Caption

    @Environment(\.storyInsets) private var insets
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// - Parameters:
    ///   - title: what the slide is about.
    ///   - headline: the slide's one big figure.
    ///   - tint: the light's colour; bright, since it shines on near-black.
    ///   - lights: where the pools of light are, as shares of the content's width: one in the middle
    ///     by default, one under each of two things.
    ///   - hero: what stands on the floor.
    ///   - caption: under it: a `StoryCaption`, or a row of them in the hero's columns.
    public init(
        title: String? = nil,
        headline: StoryHeadline? = nil,
        tint: Color = AppColors.accent,
        lights: [CGFloat] = [0.5],
        @ViewBuilder hero: () -> Hero,
        @ViewBuilder caption: () -> Caption
    ) {
        self.title = title
        self.headline = headline
        self.tint = tint
        self.lights = lights
        self.hero = hero()
        self.caption = caption()
    }

    public var body: some View {
        GeometryReader { proxy in
            let layout = StoryStageLayout(size: proxy.size, insets: insets, isLargeText: dynamicTypeSize.isAccessibilitySize)
            ZStack(alignment: .top) {
                StoryStageBackdrop(tint: tint, lights: lights, layout: layout)
                VStack(spacing: 0) {
                    upper(layout)
                        .frame(height: layout.floor - layout.top, alignment: .bottom)
                    caption
                        .frame(maxWidth: .infinity)
                        .padding(.top, layout.reflectionRoom)
                        .padding(.bottom, AppSpacing.md)
                        .frame(height: layout.bottom - layout.floor)
                        .storyEntrance(2)
                }
                .frame(width: layout.contentWidth)
                .padding(.top, layout.top)
            }
            .frame(maxWidth: .infinity)
            .environment(\.storyStageScale, layout.scale)
        }
        .environment(\.colorScheme, .dark)
        .accessibilityElement(children: .combine)
    }

    private func upper(_ layout: StoryStageLayout) -> some View {
        VStack(spacing: 0) {
            if let title {
                Text(title)
                    .font(StoryStageType.font(StoryStageType.title, scale: layout.scale, relativeTo: .largeTitle))
                    .multilineTextAlignment(.center)
                    .lineLimit(headline == nil ? 2 : 1)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: true)
                    .storyEntrance(0)
            }
            if let headline {
                StoryHeadlineView(headline: headline, tint: tint, width: layout.contentWidth, scale: layout.scale)
                    .padding(.top, title == nil ? 0 : layout.gap)
                    .storyEntrance(1)
            }
            hero
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.top, layout.gap)
                .storyLitUp()
        }
        .foregroundStyle(AppColors.Text.primaryOnDark)
    }
}

// MARK: - The words

/// The words under what stands on a `StoryStage`: a line, and a quieter one.
public struct StoryCaption: View {
    /// How large: alone under the stage, or one of a row of columns.
    public enum Size: Hashable, Sendable {
        case regular
        case column
    }

    let message: String
    let detail: String?
    let size: Size

    @Environment(\.storyStageScale) private var scale

    public init(_ message: String, detail: String? = nil, size: Size = .regular) {
        self.message = message
        self.detail = detail
        self.size = size
    }

    public var body: some View {
        VStack(spacing: AppSpacing.xs) {
            Text(message)
                .font(StoryStageType.font(size == .regular ? StoryStageType.message : StoryStageType.columnMessage,
                                          scale: scale, relativeTo: .title2))
                .foregroundStyle(AppColors.Text.primaryOnDark)
                // A column is narrow: a long name gets a third line before it shrinks.
                .lineLimit(size == .regular ? 2 : 3)
                .minimumScaleFactor(0.65)
            if let detail {
                Text(detail)
                    .font(StoryStageType.font(size == .regular ? StoryStageType.detail : StoryStageType.columnDetail,
                                              scale: scale, relativeTo: .title3, weight: .semibold))
                    .foregroundStyle(AppColors.Text.primaryOnDark.opacity(StoryStageMetrics.detailOpacity))
                    .lineLimit(size == .regular ? 2 : 1)
                    .minimumScaleFactor(0.65)
            }
        }
        .multilineTextAlignment(.center)
        .accessibilityElement(children: .combine)
    }
}

private struct StoryHeadlineView: View {
    let headline: StoryHeadline
    let tint: Color
    let width: CGFloat
    let scale: CGFloat

    var body: some View {
        switch headline {
        case .number(let value, let unit):
            let full = value.formatted(.number.precision(.fractionLength(0)))
            let size = StoryStageType.fitted(StoryStageType.number * scale, text: full, unit: unit, width: width)
            HStack(alignment: .firstTextBaseline, spacing: size * StoryStageType.unitGap) {
                StoryTimeline(end: StoryPlayerMetrics.countDelay + StoryPlayerMetrics.countDuration) { time in
                    line(StoryNumber.count(to: value, at: time).formatted(.number.precision(.fractionLength(0))), size: size)
                }
                if let unit {
                    Text(unit)
                        .font(StoryStageType.fixed(size * StoryStageType.unitShare))
                        .foregroundStyle(tint.mix(with: .white, by: 0.25))
                }
            }
            .fixedSize()
            // The figures' own height: a line of type has a third more over and under them.
            .frame(height: size * StoryStageType.capHeight)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text([full, unit].compactMap { $0 }.joined(separator: " ")))
        case .figure(let text):
            let size = StoryStageType.fitted(StoryStageType.figure * scale, text: text, unit: nil, width: width)
            line(text, size: size)
                .fixedSize()
                .frame(height: size * StoryStageType.capHeight)
        case .words(let text):
            Text(text)
                .font(StoryStageType.fixed(StoryStageType.words * scale))
                .tracking(-StoryStageType.words * scale * 0.028)
                .foregroundStyle(StoryStageType.gradient(tint))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func line(_ text: String, size: CGFloat) -> some View {
        Text(text)
            .font(StoryStageType.fixed(size))
            .tracking(-size * StoryStageType.tightness)
            .foregroundStyle(StoryStageType.gradient(tint))
    }
}

// MARK: - What stands on the floor

public extension View {
    /// Stands on a `StoryStage`'s floor: a dark touch under it and its reflection below. The view's
    /// foot is the floor, so cut a picture's empty margin first.
    ///
    /// - Parameter height: as tall as this on a 440 pt wide phone, smaller or larger with the stage,
    ///   and never over the room it has; `nil`: as tall as the room lets it.
    func standsOnStage(height: CGFloat? = nil) -> some View {
        modifier(StandsOnStage(height: height))
    }
}

private struct StandsOnStage: ViewModifier {
    let height: CGFloat?
    @Environment(\.storyStageScale) private var scale

    func body(content: Content) -> some View {
        content
            .background(alignment: .bottom) {
                content
                    .scaleEffect(x: 1, y: -1)
                    .blur(radius: StoryStageMetrics.reflectionBlur)
                    .mask(alignment: .top) {
                        LinearGradient(
                            stops: [
                                .init(color: .black.opacity(StoryStageMetrics.reflection), location: 0),
                                .init(color: .black.opacity(StoryStageMetrics.reflection * 0.3), location: 0.5),
                                .init(color: .black.opacity(0), location: 1),
                            ],
                            startPoint: .top, endPoint: .bottom
                        )
                        .frame(height: StoryStageMetrics.reflectionHeight * scale)
                    }
                    .alignmentGuide(.bottom) { $0[.top] }
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)
            }
            .background(alignment: .bottom) {
                EllipticalGradient(colors: [.black.opacity(0.75), .black.opacity(0)])
                    .frame(height: StoryStageMetrics.touchHeight)
                    .alignmentGuide(.bottom) { $0[VerticalAlignment.center] }
            }
            .frame(maxHeight: height.map { $0 * scale }, alignment: .bottom)
    }
}

/// A figure so large that it is what stands on the stage: a streak's days. It counts up.
public struct StoryFigure: View {
    let value: Int
    let tint: Color

    public init(_ value: Int, tint: Color) {
        self.value = value
        self.tint = tint
    }

    public var body: some View {
        GeometryReader { proxy in
            let full = value.formatted()
            let size = StoryStageType.fitted(proxy.size.height / StoryStageType.capHeight, text: full, unit: nil, width: proxy.size.width)
            StoryTimeline(end: StoryPlayerMetrics.countDelay + StoryPlayerMetrics.countDuration) { time in
                Text(Int(StoryNumber.count(to: Double(value), at: time).rounded()).formatted())
                    .font(StoryStageType.fixed(size))
                    .tracking(-size * StoryStageType.tightness)
                    .foregroundStyle(StoryStageType.gradient(tint))
                    .fixedSize()
                    .frame(height: size * StoryStageType.capHeight)
                    .standsOnStage()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(value.formatted()))
    }
}

/// Bars that stand on the stage, one lit: a year's months. Their labels lie on the floor.
public struct StoryBars: View {
    let values: [Double]
    let highlighted: Int?
    let labels: [String]
    let tint: Color

    /// - Parameters:
    ///   - highlighted: the lit bar; `nil`: the tallest.
    ///   - labels: one under each bar, a letter or two; empty: none.
    public init(values: [Double], highlighted: Int? = nil, labels: [String] = [], tint: Color) {
        self.values = values
        self.highlighted = highlighted
        self.labels = labels
        self.tint = tint
    }

    public var body: some View {
        let lit = highlighted ?? values.indices.max { values[$0] < values[$1] }
        let tallest = max(values.max() ?? 0, 1)
        StoryTimeline(end: StoryStageMetrics.barsEnd(count: values.count)) { time in
            GeometryReader { proxy in
                HStack(alignment: .bottom, spacing: AppSpacing.xs) {
                    ForEach(values.indices, id: \.self) { index in
                        let share = max(0, values[index]) / tallest
                        let grown = StoryEase.out(time, start: StoryStageMetrics.barStart(index), duration: StoryStageMetrics.barDuration)
                        bar(isLit: index == lit)
                            .frame(maxWidth: .infinity)
                            .frame(height: max(StoryStageMetrics.barFoot, proxy.size.height * share * grown))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .standsOnStage()
            }
        }
        .overlay(alignment: .bottom) {
            HStack(spacing: AppSpacing.xs) {
                ForEach(labels.indices, id: \.self) { index in
                    Text(labels[index])
                        .font(StoryStageType.fixed(StoryStageType.barLabel))
                        .foregroundStyle(AppColors.Text.primaryOnDark.opacity(index == lit ? 1 : StoryStageMetrics.detailOpacity))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                }
            }
            .alignmentGuide(.bottom) { $0[.top] - AppSpacing.sm }
        }
        .accessibilityHidden(true)
    }

    private func bar(isLit: Bool) -> some View {
        UnevenRoundedRectangle(topLeadingRadius: AppRadius.xs, topTrailingRadius: AppRadius.xs, style: .continuous)
            .fill(LinearGradient(
                colors: isLit
                    ? [tint.mix(with: .white, by: 0.65), tint]
                    : [tint.mix(with: .gray, by: 0.6), tint.mix(with: .black, by: 0.55)],
                startPoint: .top, endPoint: .bottom
            ))
            .shadow(color: isLit ? tint.opacity(0.9) : .clear, radius: isLit ? 14 : 0)
    }
}

// MARK: - The stage

/// Where a stage's parts go, from the screen's size and what the bar and the footer cover.
struct StoryStageLayout: Equatable {
    /// The room's top (the title), the floor, the room's foot (the caption's), from the top edge.
    let top: CGFloat
    let floor: CGFloat
    let bottom: CGFloat
    let contentWidth: CGFloat
    /// The type's and the light's scale: 1 on a 440 × 956 pt phone.
    let scale: CGFloat

    init(size: CGSize, insets: EdgeInsets, isLargeText: Bool) {
        let room = max(1, size.height - insets.top - insets.bottom)
        contentWidth = max(1, min(size.width - AppSpacing.xl * 2, StoryStageMetrics.widest))
        scale = min(max(min(room / StoryStageMetrics.room, contentWidth / StoryStageMetrics.contentWidth),
                        StoryStageMetrics.scales.lowerBound), StoryStageMetrics.scales.upperBound)
        top = insets.top + StoryStageMetrics.headroom * scale
        floor = insets.top + room * (isLargeText ? StoryStageMetrics.floorLargeText : StoryStageMetrics.floor)
        bottom = insets.top + room
    }

    var gap: CGFloat { StoryStageMetrics.gap * scale }
    /// Under the floor's line, left to the reflection.
    var reflectionRoom: CGFloat { (bottom - floor) * StoryStageMetrics.reflectionShare }
}

private struct StoryStageBackdrop: View {
    let tint: Color
    let lights: [CGFloat]
    let layout: StoryStageLayout

    var body: some View {
        ZStack {
            Canvas { context, size in drawRoom(&context, size: size) }
            StoryTimeline(end: StoryStageMetrics.lightEnd) { time in
                Canvas { context, size in drawLight(&context, size: size) }
                    .opacity(StoryEase.out(time, start: StoryStageMetrics.lightStart, duration: StoryStageMetrics.lightDuration))
            }
        }
        .background(StoryStageMetrics.dark)
        .grain()
        .accessibilityHidden(true)
    }

    /// The dark room: the floor a shade lighter than the air.
    private func drawRoom(_ context: inout GraphicsContext, size: CGSize) {
        let horizon = layout.floor - StoryStageMetrics.horizon * layout.scale
        let ground = CGRect(x: 0, y: horizon, width: size.width, height: size.height - horizon)
        context.fill(Path(ground), with: .linearGradient(
            Gradient(stops: [
                .init(color: StoryStageMetrics.ground.opacity(0), location: 0),
                .init(color: StoryStageMetrics.ground, location: 0.16),
                .init(color: StoryStageMetrics.dark, location: 1),
            ]),
            startPoint: CGPoint(x: 0, y: ground.minY), endPoint: CGPoint(x: 0, y: ground.maxY)
        ))
    }

    /// The light: a wash from above, the floor's seams round the middle, a pool under each hero.
    private func drawLight(_ context: inout GraphicsContext, size: CGSize) {
        let scale = layout.scale, middle = size.width / 2, floor = layout.floor
        glow(&context, center: CGPoint(x: middle, y: 0), radii: CGSize(width: max(360 * scale, size.width * 0.8), height: 520 * scale),
             stops: [(0, 0.22), (0.5, 0.08), (1, 0)])

        let seams = GraphicsContext.Shading.radialGradient(
            Gradient(colors: [.white.opacity(0.24), .white.opacity(0)]),
            center: CGPoint(x: middle, y: floor), startRadius: 0, endRadius: 230 * scale
        )
        let back = floor - 50 * scale, front = floor + 190 * scale
        for seam in -7...7 {
            var line = Path()
            line.move(to: CGPoint(x: middle + CGFloat(seam) * 34 * scale, y: back))
            line.addLine(to: CGPoint(x: middle + CGFloat(seam) * 106 * scale, y: front))
            context.stroke(line, with: seams, lineWidth: 1.2)
        }
        for depth in [-34, -9, 27, 81] as [CGFloat] {
            var line = Path()
            line.move(to: CGPoint(x: 0, y: floor + depth * scale))
            line.addLine(to: CGPoint(x: size.width, y: floor + depth * scale))
            context.stroke(line, with: seams, lineWidth: 1.2)
        }

        context.blendMode = .plusLighter
        let left = middle - layout.contentWidth / 2
        let reach = (lights.count > 1 ? 230 : 330) * scale
        for light in lights {
            let x = left + layout.contentWidth * light
            glow(&context, center: CGPoint(x: x, y: floor + 8 * scale), radii: CGSize(width: reach, height: reach * 0.34),
                 stops: [(0, 0.8), (0.35, 0.42), (1, 0)])
            glow(&context, center: CGPoint(x: x, y: floor - 98 * scale), radii: CGSize(width: reach * 0.6, height: reach * 0.6),
                 stops: [(0, 0.3), (1, 0)])
        }
    }

    private func glow(
        _ context: inout GraphicsContext, center: CGPoint, radii: CGSize, stops: [(CGFloat, Double)]
    ) {
        var context = context
        context.translateBy(x: center.x, y: center.y)
        context.scaleBy(x: 1, y: radii.height / radii.width)
        context.fill(
            Path(ellipseIn: CGRect(x: -radii.width, y: -radii.width, width: radii.width * 2, height: radii.width * 2)),
            with: .radialGradient(
                Gradient(stops: stops.map { .init(color: tint.opacity($0.1), location: $0.0) }),
                center: .zero, startRadius: 0, endRadius: radii.width
            )
        )
    }
}

// MARK: - Opening

private extension View {
    /// Rises in, the parts one after another.
    func storyEntrance(_ place: Int) -> some View {
        modifier(StoryEntrance(place: place))
    }

    /// Stands dark until the light comes on.
    func storyLitUp() -> some View {
        modifier(StoryLitUp())
    }
}

private struct StoryEntrance: ViewModifier {
    let place: Int

    func body(content: Content) -> some View {
        let start = Double(place) * StoryStageMetrics.entranceStep
        StoryTimeline(end: start + StoryStageMetrics.entranceDuration) { time in
            let shown = StoryEase.out(time, start: start, duration: StoryStageMetrics.entranceDuration)
            content
                .opacity(shown)
                .offset(y: (1 - shown) * AppSpacing.lg)
        }
    }
}

private struct StoryLitUp: ViewModifier {
    func body(content: Content) -> some View {
        StoryTimeline(end: StoryStageMetrics.lightEnd) { time in
            let lit = StoryEase.out(time, start: StoryStageMetrics.lightStart, duration: StoryStageMetrics.lightDuration)
            content
                .colorMultiply(Color(white: 0.12 + 0.88 * lit))
                .opacity(StoryEase.out(time, start: 0, duration: StoryStageMetrics.lightStart))
        }
    }
}

extension EnvironmentValues {
    @Entry var storyStageScale: CGFloat = 1
}

// MARK: - Metrics

/// A stage's type: Inter, larger than a screen's, on the stage's scale.
enum StoryStageType {
    static let title: CGFloat = 38
    static let message: CGFloat = 34
    static let detail: CGFloat = 26
    static let columnMessage: CGFloat = 25
    static let columnDetail: CGFloat = 22
    static let barLabel: CGFloat = 16
    static let number: CGFloat = 196
    static let figure: CGFloat = 140
    static let words: CGFloat = 72
    static let unitShare: CGFloat = 0.34
    static let unitGap: CGFloat = 0.05
    static let tightness: CGFloat = 0.035
    /// The height of Inter's figures and capitals, of the size.
    static let capHeight: CGFloat = 0.727

    /// A line that follows Dynamic Type.
    static func font(_ size: CGFloat, scale: CGFloat, relativeTo style: Font.TextStyle, weight: Font.Weight = .bold) -> Font {
        .custom(AppInterFont.family, size: AppTypography.scaled(size * scale), relativeTo: style).weight(weight)
    }

    /// A figure sized by the stage's room: it is as large as it can be at any text size.
    static func fixed(_ size: CGFloat) -> Font {
        .custom(AppInterFont.family, fixedSize: size).weight(.bold)
    }

    /// The size at which `text` and its unit fit `width`, `size` at most.
    static func fitted(_ size: CGFloat, text: String, unit: String?, width: CGFloat) -> CGFloat {
        let line = text.reduce(0) { $0 + advance($1) }
        let after = unit.map { $0.reduce(0) { $0 + advance($1) } * unitShare + unitGap } ?? 0
        guard line + after > 0 else { return size }
        return min(size, width / (line + after))
    }

    /// A character's width in bold Inter, of the size: never under the font's own.
    private static func advance(_ character: Character) -> CGFloat {
        if character.isNumber { return 0.66 }
        if character.isWhitespace { return 0.28 }
        if character == "%" { return 0.98 }
        return character.isPunctuation ? 0.32 : 0.72
    }

    static func gradient(_ tint: Color) -> LinearGradient {
        LinearGradient(
            stops: [
                .init(color: tint.mix(with: .white, by: 0.85), location: 0.18),
                .init(color: tint.mix(with: .white, by: 0.22), location: 0.82),
            ],
            startPoint: .top, endPoint: .bottom
        )
    }
}

enum StoryStageMetrics {
    static let dark = Color(.sRGB, red: 0.027, green: 0.031, blue: 0.047)
    static let ground = Color(.sRGB, red: 0.067, green: 0.075, blue: 0.106)

    /// The room and the content's width the type is drawn for, and how far it scales from them.
    static let room: CGFloat = 706
    static let contentWidth: CGFloat = 392
    static let scales: ClosedRange<CGFloat> = 0.6...1.4
    static let widest: CGFloat = 560
    /// The floor's height, of the room; higher at the largest text sizes, for a longer caption.
    static let floor: CGFloat = 0.666
    static let floorLargeText: CGFloat = 0.6
    static let headroom: CGFloat = 28
    static let gap: CGFloat = 28
    static let horizon: CGFloat = 60
    static let reflectionShare: CGFloat = 0.36

    static let reflection: Double = 0.36
    static let reflectionHeight: CGFloat = 104
    static let reflectionBlur: CGFloat = 1.5
    static let touchHeight: CGFloat = 14
    static let detailOpacity: Double = 0.88

    static let entranceStep: Double = 0.12
    static let entranceDuration: Double = 0.6
    static let lightStart: Double = 0.3
    static let lightDuration: Double = 0.8
    static let lightEnd: Double = lightStart + lightDuration

    static let barFoot: CGFloat = 6
    static let barDuration: Double = 0.6
    static func barStart(_ index: Int) -> Double { lightStart + Double(index) * 0.04 }
    static func barsEnd(count: Int) -> Double { barStart(max(0, count - 1)) + barDuration }
}
