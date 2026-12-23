//
//  PaymentCard.swift
//  DesignKit
//
//  A bank card drawn as the object itself (9.17.0): its art, a chip, the last digits and the
//  network, a light band that slides as the phone tilts, and its states: frozen (frost ferns grow
//  in from the edges of a paler card), locked (dimmed, a lock) and revealed (it turns over to its
//  number, expiry and code). What the card's buttons do (freeze, reveal after Face ID) stays
//  in the app; the card only shows the state it is given.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// What a `PaymentCard` allows now.
public enum PaymentCardState: Hashable, Sendable {
    /// In use.
    case active
    /// Frozen for a while: frost from the edges of a paler card and a "Frozen" badge.
    case frozen
    /// Blocked: the card dimmed under a lock.
    case locked
}

/// A `PaymentCard`'s back: what a person copies to pay online.
public struct PaymentCardDetails: Hashable, Sendable {
    public let number: String
    public let expiry: String
    public let cvv: String
    public let holder: String?

    /// - Parameters:
    ///   - number: The whole number, digits only or grouped; shown in groups of four.
    ///   - expiry: "08/29".
    public init(number: String, expiry: String, cvv: String, holder: String? = nil) {
        self.number = number
        self.expiry = expiry
        self.cvv = cvv
        self.holder = holder
    }
}

/// A bank card: "Kaspi Gold / •••• 4417 / VISA", frozen, locked or turned over to its details.
///
/// ```swift
/// PaymentCard(title: "Kaspi Gold", lastDigits: "4417", network: "VISA",
///             tint: .red, state: card.isFrozen ? .frozen : .active,
///             details: details, isRevealed: showsDetails)
/// ```
///
/// With `art:` the app draws the card's face (a picture, a pattern) over its tint.
public struct PaymentCard<Art: View>: View {
    let title: String
    let lastDigits: String
    let network: String?
    let tint: Color
    let state: PaymentCardState
    let details: PaymentCardDetails?
    let isRevealed: Bool
    let followsTilt: Bool
    let art: Art

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion

    /// - Parameters:
    ///   - title: The card's or the account's name, top left.
    ///   - lastDigits: The last four digits, shown as "•••• 4417".
    ///   - network: The network's name drawn bottom right ("VISA", "Mastercard"); `nil` hides it.
    ///   - tint: The card's colour, a gradient from it.
    ///   - state: Active, frozen or locked.
    ///   - details: The back; with `isRevealed` the card turns over to it.
    ///   - isRevealed: Turns the card over to `details` (the app asks for Face ID first).
    ///   - followsTilt: The light band slides as the phone tilts; off under Reduce Motion.
    ///   - art: The card's face over its tint: a picture, a pattern.
    public init(
        title: String,
        lastDigits: String,
        network: String? = nil,
        tint: Color = DesignKitTheme.accent,
        state: PaymentCardState = .active,
        details: PaymentCardDetails? = nil,
        isRevealed: Bool = false,
        followsTilt: Bool = true,
        @ViewBuilder art: () -> Art
    ) {
        self.title = title
        self.lastDigits = lastDigits
        self.network = network
        self.tint = tint
        self.state = state
        self.details = details
        self.isRevealed = isRevealed
        self.followsTilt = followsTilt
        self.art = art()
    }

    private var allowsMotion: Bool { !reduceMotion && designKitMotion }
    private var showsBack: Bool { isRevealed && details != nil }
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: PaymentCardMetrics.cornerRadius, style: .continuous)
    }

    public var body: some View {
        PaymentCardFlip(angle: showsBack ? 180 : 0) {
            front
        } back: {
            back
        }
        .aspectRatio(PaymentCardMetrics.aspectRatio, contentMode: .fit)
        .shadow(color: tint.opacity(PaymentCardMetrics.shadowOpacity),
                radius: PaymentCardMetrics.shadowRadius, y: PaymentCardMetrics.shadowY)
        .animation(AppAnimation.motion(AppAnimation.expressive, reduceMotion: !allowsMotion), value: showsBack)
        .animation(AppAnimation.motion(AppAnimation.smooth, reduceMotion: !allowsMotion) ?? .easeInOut(duration: AppAnimation.fast),
                   value: state)
        .hapticCue(.tick, trigger: state)
        .hapticCue(.select, trigger: showsBack)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    // MARK: Front

    private var front: some View {
        ZStack {
            face
                .saturation(state == .frozen ? PaymentCardMetrics.frozenSaturation : 1)
            PaymentCardSheen(isEnabled: followsTilt && allowsMotion)
                .clipShape(shape)
            // Under the text: a frozen card is still read.
            if state == .frozen {
                PaymentCardFrost()
                    .transition(allowsMotion ? AnyTransition(PaymentCardFrostGrowth(shape: shape)) : .opacity)
            }
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    Text(title)
                        .font(AppTypography.bodyEmphasis)
                        .lineLimit(1)
                    Spacer(minLength: AppSpacing.sm)
                    if state == .frozen {
                        frozenBadge
                            .transition(.opacity.combined(with: .scale(scale: 0.8)))
                    }
                }
                Spacer(minLength: AppSpacing.sm)
                PaymentCardChip()
                Spacer(minLength: AppSpacing.sm)
                HStack(alignment: .lastTextBaseline) {
                    Text(verbatim: "•••• \(lastDigits)")
                        .font(AppTypography.numbers(AppTypography.body))
                    Spacer(minLength: AppSpacing.sm)
                    if let network {
                        Text(verbatim: network)
                            .font(AppTypography.h4)
                            .italic()
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                }
            }
            .foregroundStyle(AppColors.Text.primaryOnDark)
            .shadow(color: .black.opacity(state == .frozen ? PaymentCardMetrics.frozenTextShadow : 0), radius: 2)
            .padding(AppSpacing.lg)

            if state == .locked {
                PaymentCardLock(shape: shape)
                    .transition(.opacity)
            }
        }
        .clipShape(shape)
        .overlay(shape.strokeBorder(AppColors.Border.onDark, lineWidth: 1))
    }

    private var face: some View {
        ZStack {
            shape.fill(LinearGradient(
                colors: [tint, tint.mix(with: .black, by: PaymentCardMetrics.gradientDarkening)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ))
            PaymentCardPattern()
                .clipShape(shape)
            art
                .clipShape(shape)
        }
    }

    private var frozenBadge: some View {
        HStack(spacing: AppSpacing.xs) {
            Icon("snowflake", size: AppIconSize.sm,
                 tint: .monochrome(AppColors.Text.primaryOnDark))
            Text(Self.frozenText)
                .font(AppTypography.caption)
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.xs)
        .background(.ultraThinMaterial, in: Capsule())
        .environment(\.colorScheme, .dark)
    }

    // MARK: Back

    private var back: some View {
        ZStack {
            face
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text(title)
                    .font(AppTypography.bodyEmphasis)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if let details {
                    Text(verbatim: PaymentCardFormat.grouped(details.number))
                        .font(AppTypography.numbers(AppTypography.h4))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .textSelection(.enabled)
                    HStack(spacing: AppSpacing.xl) {
                        field(Self.expiryText, details.expiry)
                        field(Self.cvvText, details.cvv)
                        Spacer(minLength: 0)
                    }
                    if let holder = details.holder {
                        Text(holder.uppercased())
                            .font(AppTypography.caption)
                            .lineLimit(1)
                    }
                }
            }
            .foregroundStyle(AppColors.Text.primaryOnDark)
            .padding(AppSpacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .privacySensitive()
        }
        .clipShape(shape)
        .overlay(shape.strokeBorder(AppColors.Border.onDark, lineWidth: 1))
    }

    private func field(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
            Text(label)
                .font(AppTypography.caption2)
                .foregroundStyle(AppColors.Text.secondaryOnDark)
            Text(verbatim: value)
                .font(AppTypography.numbers(AppTypography.bodyEmphasis))
                .textSelection(.enabled)
        }
    }

    // MARK: Text

    private var accessibilityText: String {
        var parts = [title, String(format: Self.endingText, lastDigits)]
        if let network { parts.append(network) }
        switch state {
        case .active: break
        case .frozen: parts.append(Self.frozenText)
        case .locked: parts.append(Self.lockedText)
        }
        if showsBack, let details {
            parts.append(PaymentCardFormat.grouped(details.number))
            parts.append("\(Self.expiryText) \(details.expiry)")
            parts.append("\(Self.cvvText) \(details.cvv)")
        }
        return parts.joined(separator: ", ")
    }

    static var frozenText: String { String(localized: "paymentCard.frozen", defaultValue: "Frozen") }
    static var lockedText: String { String(localized: "paymentCard.locked", defaultValue: "Locked") }
    static var expiryText: String { String(localized: "paymentCard.expiry", defaultValue: "Expires") }
    static var cvvText: String { String(localized: "paymentCard.cvv", defaultValue: "CVV") }
    static var endingText: String { String(localized: "paymentCard.endingIn", defaultValue: "Card ending in %@") }
}

public extension PaymentCard where Art == EmptyView {
    /// A card drawn in its tint, with DesignKit's own soft pattern.
    init(
        title: String,
        lastDigits: String,
        network: String? = nil,
        tint: Color = DesignKitTheme.accent,
        state: PaymentCardState = .active,
        details: PaymentCardDetails? = nil,
        isRevealed: Bool = false,
        followsTilt: Bool = true
    ) {
        self.init(title: title, lastDigits: lastDigits, network: network, tint: tint, state: state,
                  details: details, isRevealed: isRevealed, followsTilt: followsTilt) { EmptyView() }
    }
}

// MARK: - Metrics and format

public enum PaymentCardMetrics {
    /// A bank card's own proportions (ISO/IEC 7810 ID-1, 85.6 × 53.98 mm).
    public static let aspectRatio: CGFloat = 85.6 / 53.98
    static let cornerRadius: CGFloat = AppRadius.xl
    static let shadowOpacity: Double = 0.3
    static let shadowRadius: CGFloat = 16
    static let shadowY: CGFloat = 8
    static let gradientDarkening: Double = 0.35
    static let frozenSaturation: Double = 0.5
    static let frozenTextShadow: Double = 0.35
    /// How long the frost takes to grow in from the edges.
    static let frostGrowth: Double = 0.8
    /// The width the frost is drawn for; it scales with the card.
    static let frostWidth: CGFloat = 360
    static let chipSize = CGSize(width: 40, height: 30)
    static let sheenOpacity: Double = 0.22
    /// How far the light band travels at full tilt, as a share of the card's width.
    static let sheenTravel: CGFloat = 0.45
    static let lockDimming: Double = 0.45
    static let badgeDiameter: CGFloat = 56
}

enum PaymentCardFormat {
    /// "4400430212345678" → "4400 4302 1234 5678"; other characters are dropped.
    static func grouped(_ number: String) -> String {
        let digits = number.filter(\.isNumber)
        guard !digits.isEmpty else { return number }
        var groups: [String] = []
        var index = digits.startIndex
        while index < digits.endIndex {
            let end = digits.index(index, offsetBy: 4, limitedBy: digits.endIndex) ?? digits.endIndex
            groups.append(String(digits[index..<end]))
            index = end
        }
        return groups.joined(separator: " ")
    }
}

// MARK: - Parts

/// Turns from the front to the back about the vertical axis; past 90° the back shows.
private struct PaymentCardFlip<Front: View, Back: View>: View, Animatable {
    var angle: Double
    let front: Front
    let back: Back

    init(angle: Double, @ViewBuilder front: () -> Front, @ViewBuilder back: () -> Back) {
        self.angle = angle
        self.front = front()
        self.back = back()
    }

    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    var body: some View {
        let showsBack = angle > 90
        ZStack {
            front.opacity(showsBack ? 0 : 1)
            back
                .opacity(showsBack ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.5)
    }
}

/// The contact chip: a rounded plate with its contact lines.
private struct PaymentCardChip: View {
    var body: some View {
        RoundedRectangle(cornerRadius: AppRadius.xs, style: .continuous)
            .fill(LinearGradient(colors: [.white.opacity(0.55), .white.opacity(0.25)],
                                 startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay {
                Canvas { context, size in
                    var lines = Path()
                    lines.move(to: CGPoint(x: size.width / 3, y: 0))
                    lines.addLine(to: CGPoint(x: size.width / 3, y: size.height))
                    lines.move(to: CGPoint(x: size.width * 2 / 3, y: 0))
                    lines.addLine(to: CGPoint(x: size.width * 2 / 3, y: size.height))
                    lines.move(to: CGPoint(x: 0, y: size.height / 2))
                    lines.addLine(to: CGPoint(x: size.width, y: size.height / 2))
                    context.stroke(lines, with: .color(.black.opacity(0.18)), lineWidth: 1)
                }
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.xs, style: .continuous))
            }
            .frame(width: PaymentCardMetrics.chipSize.width, height: PaymentCardMetrics.chipSize.height)
            .accessibilityHidden(true)
    }
}

/// DesignKit's own face: soft arcs from the lower right corner.
private struct PaymentCardPattern: View {
    var body: some View {
        Canvas { context, size in
            let centre = CGPoint(x: size.width * 1.05, y: size.height * 1.1)
            for ring in 1...6 {
                let radius = size.width * 0.16 * CGFloat(ring)
                let circle = Path(ellipseIn: CGRect(x: centre.x - radius, y: centre.y - radius,
                                                    width: radius * 2, height: radius * 2))
                context.stroke(circle, with: .color(.white.opacity(0.07)), lineWidth: size.width * 0.04)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The light band across the card; it slides with the phone's tilt.
private struct PaymentCardSheen: View {
    let isEnabled: Bool
    @StateObject private var tilt = PaymentCardTiltModel()

    var body: some View {
        GeometryReader { proxy in
            let travel = proxy.size.width * PaymentCardMetrics.sheenTravel
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.3),
                    .init(color: .white.opacity(PaymentCardMetrics.sheenOpacity), location: 0.5),
                    .init(color: .clear, location: 0.7),
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .frame(width: proxy.size.width * 2, height: proxy.size.height * 2)
            .offset(x: -proxy.size.width * 0.5 + tilt.gaze.x * travel,
                    y: -proxy.size.height * 0.5 + tilt.gaze.y * travel * 0.5)
            .blendMode(.plusLighter)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear { if isEnabled { tilt.start() } }
        .onDisappear { tilt.stop() }
        .onChange(of: isEnabled) { _, enabled in
            if enabled { tilt.start() } else { tilt.stop() }
        }
    }
}

/// Follows the phone's tilt through the creatures' shared motion manager while a card is on
/// screen. Main thread only.
final class PaymentCardTiltModel: ObservableObject {
    @Published private(set) var gaze: CGPoint = .zero
    private var isRunning = false

    func start() {
        guard !isRunning else { return }
        isRunning = true
        CreatureTilt.shared.observe(self) { [weak self] in
            guard let self else { return }
            let gaze = CreatureTilt.shared.gaze
            self.gaze = CGPoint(x: gaze?.x ?? 0, y: gaze?.y ?? 0)
        }
        CreatureTilt.shared.start()
    }

    func stop() {
        guard isRunning else { return }
        isRunning = false
        CreatureTilt.shared.forget(self)
        CreatureTilt.shared.stop()
        gaze = .zero
    }

    deinit {
        if isRunning {
            CreatureTilt.shared.forget(self)
            CreatureTilt.shared.stop()
        }
    }
}

/// Frost on the card: a pale rim and ice ferns growing in from the edges.
private struct PaymentCardFrost: View {
    var body: some View {
        Canvas { context, size in
            let ice = Color(.sRGB, red: 0.92, green: 0.96, blue: 1)
            let scale = size.width / PaymentCardMetrics.frostWidth
            let ferns = PaymentCardFrostGeometry.ferns(in: size)
            context.drawLayer { rim in
                rim.addFilter(.blur(radius: 16 * scale))
                rim.stroke(Path(CGRect(origin: .zero, size: size)), with: .color(ice.opacity(0.4)),
                           lineWidth: 40 * scale)
            }
            context.drawLayer { glow in
                glow.addFilter(.blur(radius: 2.5 * scale))
                glow.stroke(ferns.twigs, with: .color(ice.opacity(0.4)), lineWidth: 1.2 * scale)
            }
            context.stroke(ferns.twigs, with: .color(.white.opacity(0.26)), lineWidth: 0.5 * scale)
            context.stroke(ferns.stems, with: .color(.white.opacity(0.42)), lineWidth: 0.75 * scale)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The frost grows in from the card's edges, and melts back to them.
private struct PaymentCardFrostGrowth<S: Shape>: Transition {
    let shape: S

    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .mask {
                GeometryReader { proxy in
                    // Centred on the edge: half of the width reaches inwards, past the middle.
                    shape
                        .stroke(.black, lineWidth: phase.isIdentity ? proxy.size.height * 1.3 : 0)
                        .blur(radius: 8)
                }
            }
            .opacity(phase.isIdentity ? 1 : 0)
            .animation(.easeOut(duration: PaymentCardMetrics.frostGrowth), value: phase.isIdentity)
    }
}

/// Ice ferns from a rectangle's edges: a bending stem, branches at 60° each side that shorten
/// towards its tip, twigs along the longer branches. The same each time.
enum PaymentCardFrostGeometry {
    static let count = 64

    static func ferns(in size: CGSize) -> (stems: Path, twigs: Path) {
        var stems = Path()
        var twigs = Path()
        guard size.width > 0, size.height > 0 else { return (stems, twigs) }
        var state: UInt64 = 0x9E37_79B9_7F4A_7C15
        func random(_ low: CGFloat, _ high: CGFloat) -> CGFloat {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return low + (high - low) * CGFloat((state >> 40) & 0xFFFF) / 65_535
        }
        func moved(_ point: CGPoint, _ angle: CGFloat, _ length: CGFloat) -> CGPoint {
            CGPoint(x: point.x + cos(angle) * length, y: point.y + sin(angle) * length)
        }
        let (width, height) = (size.width, size.height)
        let scale = width / PaymentCardMetrics.frostWidth
        let step = 3.4 * scale
        for index in 0..<count {
            let distance = (CGFloat(index) + random(0.1, 0.9)) / CGFloat(count) * 2 * (width + height)
            var point: CGPoint
            var angle: CGFloat
            if distance < width {
                point = CGPoint(x: distance, y: 0)
                angle = .pi / 2
            } else if distance < width + height {
                point = CGPoint(x: width, y: distance - width)
                angle = .pi
            } else if distance < 2 * width + height {
                point = CGPoint(x: 2 * width + height - distance, y: height)
                angle = -.pi / 2
            } else {
                point = CGPoint(x: 0, y: 2 * (width + height) - distance)
                angle = 0
            }
            angle += random(-0.9, 0.9)
            let length = (14 + 82 * pow(random(0, 1), 1.8)) * scale
            let bend = random(-0.012, 0.012)
            var grown: CGFloat = 0
            stems.move(to: point)
            while grown < length {
                point = moved(point, angle, step)
                stems.addLine(to: point)
                let reach = (1 - grown / length) * length * 0.3
                for side in [CGFloat(-1), 1] {
                    let branchAngle = angle + side * .pi / 3
                    let branch = reach * random(0.65, 1)
                    twigs.move(to: point)
                    twigs.addLine(to: moved(point, branchAngle, branch))
                    guard branch > 7 * scale else { continue }
                    for share in [CGFloat(0.4), 0.68] {
                        let fork = moved(point, branchAngle, branch * share)
                        twigs.move(to: fork)
                        twigs.addLine(to: moved(fork, angle, branch * (1 - share) * 0.5))
                    }
                }
                angle += bend
                grown += step
            }
        }
        return (stems, twigs)
    }
}

/// The card dimmed under a lock.
private struct PaymentCardLock<S: Shape>: View {
    let shape: S

    var body: some View {
        ZStack {
            shape.fill(Color.black.opacity(PaymentCardMetrics.lockDimming))
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: PaymentCardMetrics.badgeDiameter, height: PaymentCardMetrics.badgeDiameter)
                .overlay {
                    Icon("lock.fill", size: AppIconSize.lg, tint: .monochrome(.white), scalesWithText: false)
                }
                .environment(\.colorScheme, .dark)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Skeleton

/// Placeholder of a `PaymentCard`: the card's shape in grey, bars for its name and digits, a
/// block for the chip.
public struct PaymentCardSkeleton: View {
    public init() {}

    public var body: some View {
        RoundedRectangle(cornerRadius: PaymentCardMetrics.cornerRadius, style: .continuous)
            .fill(AppColors.Background.card)
            .overlay(alignment: .topLeading) {
                VStack(alignment: .leading, spacing: 0) {
                    SkeletonText(AppTypography.bodyEmphasis, width: 120)
                    Spacer(minLength: AppSpacing.sm)
                    Skeleton(height: PaymentCardMetrics.chipSize.height, width: PaymentCardMetrics.chipSize.width,
                             cornerRadius: AppRadius.xs)
                    Spacer(minLength: AppSpacing.sm)
                    HStack {
                        SkeletonText(AppTypography.body, width: 90)
                        Spacer()
                        SkeletonText(AppTypography.h4, width: 60)
                    }
                }
                .padding(AppSpacing.lg)
            }
            .aspectRatio(PaymentCardMetrics.aspectRatio, contentMode: .fit)
            .shimmer()
            .skeletonLoadingLabel()
    }
}
