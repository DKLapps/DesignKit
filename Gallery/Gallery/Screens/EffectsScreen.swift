//
//  EffectsScreen.swift
//  DesignKit Gallery
//
//  Effects: celebrations, sparkles, shine, attention pulse, the aurora, touch tilt (2.2.0);
//  the completion moment and the Metal ripple (2.3.0); the voice wave, the edge glow and the
//  thinking shimmer (2.4.0); weighted aurora spots, the aurora accent glow and grain (2.5.0);
//  holographic foil and dissolve (2.6.0); the border beam; the hero background (4.5.0).
//

import SwiftUI
import DesignTokens
import DesignComponents

struct EffectsScreen: View {
    static let title = "Effects"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        CelebrationPage()
        CompletionMomentPage()
        RipplePage()
        SparkleBurstPage()
        ShinePage()
        AttentionPulsePage()
        AuroraBackgroundPage()
        InteractiveTiltPage()
        HolographicPage()
        DissolvePage()
        VoiceWavePage()
        EdgeGlowPage()
        ThinkingShimmerPage()
        GrainPage()
        AccentGlowPage()
        BorderBeamPage()
        HeroBackgroundPage()
        HeroPicturePage()
        PagePalettePage()
    }
}

/// Confetti for a moment that matters.
private struct CelebrationPage: View {
    @State private var celebrations = 0
    @State private var progress = 0.8

    var body: some View {
        ComponentPage(
            name: ".celebration",
            summary: "Confetti bursts from a view with the success haptic: a goal reached, a debt paid off, an achievement, a trip finished.",
            since: "2.2.0",
            apps: [.tenra, .dalada, .platina],
            canvas: .tall(minHeight: 260),
            notes: [
                "Rare by design: a burst on every tap stops meaning anything.",
                "1.4 s, one Canvas, paths computed from the time; nothing runs before or after. Under Reduce Motion only the haptic.",
            ],
            code: celebrationCode
        ) {
            VStack(spacing: AppSpacing.md) {
                HeroSymbol(systemImage: "flag.checkered", size: 96, tint: AppColors.Status.positive)
                LinearProgressBar(value: progress, color: AppColors.Status.positive, animatesOnAppear: false)
                    .frame(width: 200)
            }
            .frame(maxWidth: .infinity)
            .celebration(trigger: celebrations)
        } controls: {
            ActionControl("Reach the goal", systemImage: "party.popper") {
                withAnimation(AppAnimation.expressive) { progress = 1 }
                celebrations += 1
            }
            ActionControl("Reset", systemImage: "arrow.counterclockwise") { progress = 0.8 }
        }
    }

    /// The goal's hero with confetti when the goal is reached; the goal is the app's.
    private var celebrationCode: String {
        let hero = SwiftCode.call("HeroSymbol", [
            .text("systemImage", "flag.checkered"),
            .labeled("size", "96"),
            .labeled("tint", "AppColors.Status.positive"),
        ])
        let bar = SwiftCode.call("LinearProgressBar", [
            .labeled("value", "goal.progress"),
            .labeled("color", "AppColors.Status.positive"),
        ])
        let stack = "VStack(spacing: AppSpacing.md)" + SwiftCode.closure(hero + "\n" + bar)
        return SwiftCode.modifier(stack, "celebration", [.labeled("trigger", "goal.isReached")])
    }
}

/// Sparkles around a control (ReactionButton has them built in).
private struct SparkleBurstPage: View {
    @State private var isSelected = false

    var body: some View {
        ComponentPage(
            name: ".sparkleBurst",
            summary: "A small ring of sparkles around a control when something is added: a like, a reaction, a favourite. ReactionButton plays it on its own.",
            since: "2.2.0",
            apps: [.tenra],
            canvas: .tall(minHeight: 160),
            code: sparkleCode
        ) {
            ReactionButton(systemImage: "heart", selectedSystemImage: "heart.fill", count: isSelected ? 13 : 12,
                           isSelected: isSelected, accessibilityLabel: "Like") {
                isSelected.toggle()
            }
            .font(AppTypography.h3)
            .frame(maxWidth: .infinity)
        } controls: {
            ToggleControl("Liked", isOn: $isSelected)
        }
    }

    /// Sparkles around a control of the app's own; ReactionButton needs none.
    private var sparkleCode: String {
        let button = SwiftCode.call("DSButton", [
            .text("Like"),
            .text("systemImage", isSelected ? "heart.fill" : "heart"),
            .labeled("iconPlacement", ".only"),
        ], trailing: "isLiked.toggle()")
        return SwiftCode.modifier(button, "sparkleBurst", [.labeled("trigger", "isLiked")])
    }
}

/// A band of light across something new.
private struct ShinePage: View {
    @State private var shines = 0

    var body: some View {
        ComponentPage(
            name: ".shine",
            summary: "A band of light sweeps once across a shape: a card just added, a premium badge, an achievement unlocked.",
            since: "2.2.0",
            apps: [.tenra],
            canvas: .fill,
            notes: ["0.8 s; clipped to the shape you pass (the card's AppRadius.xl by default). Off under Reduce Motion."],
            code: shineCode
        ) {
            VStack(spacing: AppSpacing.lg) {
                BalanceCard(iconSource: .sfSymbol("creditcard.fill"), title: "Kaspi Gold",
                            amount: 1_250_000, currency: "KZT")
                    .shine(trigger: shines)
                Badge("Pro", systemImage: "crown.fill", style: .filled)
                    .shine(trigger: shines, in: Capsule())
            }
        } controls: {
            ActionControl("Shine", systemImage: "sparkles") { shines += 1 }
        }
    }

    /// The band on a new card in its own corner, and on a badge in a capsule.
    private var shineCode: String {
        let card = SwiftCode.modifier("card", "shine", [.labeled("trigger", "justAdded")])
        let badge = SwiftCode.call("Badge", [
            .text("Pro"),
            .text("systemImage", "crown.fill"),
            .labeled("style", ".filled"),
        ])
        return card + "\n\n" + SwiftCode.modifier(badge, "shine", [
            .labeled("trigger", "isPro"),
            .labeled("in", "Capsule()"),
        ])
    }
}

/// Rings that point at something to notice.
private struct AttentionPulsePage: View {
    @State private var pulses = 0

    var body: some View {
        ComponentPage(
            name: ".attentionPulse",
            summary: "Two rings spread from a control and fade: a new feature, a button to notice (a coach mark without words).",
            since: "2.2.0",
            canvas: .tall(minHeight: 180),
            code: pulseCode
        ) {
            DSButton("Scan a receipt", systemImage: "doc.viewfinder", iconPlacement: .only) {}
                .attentionPulse(trigger: pulses, in: Circle())
                .frame(maxWidth: .infinity)
        } controls: {
            ActionControl("Pulse", systemImage: "dot.radiowaves.left.and.right") { pulses += 1 }
        }
    }

    /// The rings round a button the person has not found yet.
    private var pulseCode: String {
        let button = SwiftCode.call("DSButton", [
            .text("Scan a receipt"),
            .text("systemImage", "doc.viewfinder"),
            .labeled("iconPlacement", ".only"),
        ], trailing: "scan()")
        return SwiftCode.modifier(button, "attentionPulse", [
            .labeled("trigger", "showsScanHint"),
            .labeled("in", "Circle()"),
        ])
    }
}

/// A slow aurora behind a premium screen.
private struct AuroraBackgroundPage: View {
    @State private var intensity = 1.0
    @State private var palette = 0
    @State private var mode = 0
    @State private var count = 3
    @State private var shuffle = 0
    @State private var grain = true

    private static let categoryColors: [Color] = [.orange, .blue, .pink, .green, .purple]

    /// Weights for the spots; "Change the data" deals new ones, as a filter or a new month would.
    private var spots: [AuroraBackground.Spot] {
        let weights: [[Double]] = [[1, 0.6, 0.4, 0.25, 0.15], [1, 0.85, 0.2, 0.5, 0.3], [1, 0.3, 0.7, 0.15, 0.45]]
        let set = weights[shuffle % weights.count]
        return (0..<count).map { .init(color: Self.categoryColors[($0 + shuffle) % Self.categoryColors.count], weight: set[$0]) }
    }

    var body: some View {
        ComponentPage(
            name: "AuroraBackground",
            summary: "A slowly drifting mesh-gradient aurora behind a premium screen, a paywall, an onboarding; or, still, weighted pools of colour behind a home screen.",
            since: "2.2.0",
            apps: [.tenra, .dalada],
            canvas: .bleed,
            notes: [
                "MeshGradient in one GPU pass, no blur, 30 fps only while AmbientMotionGate allows; otherwise one still frame.",
                "Weighted spots (2.5.0): AuroraBackground([.init(color:weight:)]): each colour a soft pool sized and brightened by its weight, sampled into a 9×9 mesh (5×5 before 6.1.0); where pools meet, their hues turn into each other in OKLab and keep their chroma (6.1.0). Replaced GradientOrbsBackground (removed in 3.0.0): no blur, no screen blend, no offscreen pass.",
                "Still by default with spots: under Liquid Glass a moving background makes every glass surface redraw each frame. A change of data flows into the new shape in 0.6 s.",
                "A fine still grain (2.5.0) keeps the gradient from banding on a dark screen; grain: 0 turns it off.",
            ],
            code: auroraCode,
            cases: auroraCases
        ) {
            ZStack {
                if mode == 0 {
                    AuroraBackground(
                        colors: palette == 0 ? nil : [.teal, .indigo, .purple, .pink, .blue],
                        intensity: intensity,
                        grain: grain ? GrainMetrics.amount : 0
                    )
                } else {
                    AuroraBackground(spots, intensity: intensity, grain: grain ? GrainMetrics.amount : 0)
                }
                VStack(spacing: AppSpacing.sm) {
                    Text(mode == 0 ? "Tenra Pro" : "1 250 000 ₸")
                        .font(AppTypography.h2)
                    Text(mode == 0 ? "Every insight, every account" : "Spent this month")
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.Text.secondary)
                }
                .padding(AppSpacing.xl)
                .glassEffect(.regular, in: RoundedRectangle(cornerRadius: AppRadius.xl))
            }
            .frame(height: 280)
        } controls: {
            ChoiceControl("Mode", selection: $mode, options: [("Drifting palette", 0), ("Weighted spots", 1)])
            if mode == 0 {
                ChoiceControl("Colours", selection: $palette, options: [("Accent", 0), ("Custom", 1)])
            } else {
                StepperControl("Spots", value: $count, in: 1...5)
                ActionControl("Change the data", systemImage: "shuffle") { shuffle += 1 }
            }
            SliderControl("Intensity", value: $intensity, in: 0.2...1, step: 0.1) { "\(Int($0 * 100))%" }
            ToggleControl("Grain", isOn: $grain)
        }
    }

    /// The aurora as the controls set it: a palette that drifts, or still pools of the data's colours.
    private var auroraCode: String {
        // The slider's steps, so the default reads as the default.
        let stepped = (intensity * 10).rounded() / 10
        var arguments: [SwiftCode.Argument?] = []
        if mode == 0 {
            if palette == 1 {
                arguments.append(.labeled("colors", "[.teal, .indigo, .purple, .pink, .blue]"))
            }
        } else {
            arguments.append(.positional("categories.map { AuroraBackground.Spot(color: $0.color, weight: $0.share) }"))
        }
        arguments.append(.number("intensity", stepped, default: 1))
        if !grain {
            arguments.append(.labeled("grain", "0"))
        }
        return SwiftCode.call("AuroraBackground", arguments)
    }

    /// A paywall's drifting light and a month's spending in still pools.
    private var auroraCases: [SpecimenCase] {
        [
            SpecimenCase("Paywall") { mode = 0; palette = 0; intensity = 1; grain = true },
            SpecimenCase("Custom colours") { mode = 0; palette = 1; intensity = 0.8; grain = true },
            SpecimenCase("Month's spending") { mode = 1; count = 5; shuffle = 0; intensity = 1; grain = true },
            SpecimenCase("One category") { mode = 1; count = 1; shuffle = 0; intensity = 0.6; grain = true },
        ]
    }
}

/// An object that tilts towards the finger.
private struct InteractiveTiltPage: View {
    var body: some View {
        ComponentPage(
            name: ".interactiveTilt",
            summary: "Press and drag on the medal: it tilts towards the finger in 3D with a glare, and springs back on release.",
            since: "2.2.0",
            apps: [.dalada],
            canvas: .tall(minHeight: 240),
            notes: ["For an object shown on its own (a medal, a card's detail); in a scrolling list it would fight the scroll."],
            code: tiltCode
        ) {
            AchievementMedal(systemImage: "mountain.2.fill", color: .orange, isEarned: true, size: 140)
                .interactiveTilt(in: Circle())
                .frame(maxWidth: .infinity)
        }
    }

    /// An earned medal on its own, tilting in its circle.
    private var tiltCode: String {
        let medal = SwiftCode.call("AchievementMedal", [
            .text("systemImage", "mountain.2.fill"),
            .labeled("color", "achievement.color"),
            .labeled("isEarned", "true"),
            .labeled("size", "140"),
        ])
        return SwiftCode.modifier(medal, "interactiveTilt", [.labeled("in", "Circle()")])
    }
}

/// The voice made visible (2.4.0): ribbons or an orb, listening or thinking.
private struct VoiceWavePage: View {
    @State private var style: VoiceWave.Style = .ribbons
    @State private var phase: VoiceWave.Phase = .listening
    @State private var source: VoiceSourceKind = .simulated
    @State private var level = 0.5
    @State private var microphone = GalleryMicrophone()

    var body: some View {
        ComponentPage(
            name: "VoiceWave",
            summary: "The voice made visible by the microphone: ribbons of aurora light that rise with each syllable, or a liquid orb that swells. Choose Microphone and speak.",
            since: "2.4.0",
            canvas: .dark(minHeight: 300),
            notes: [
                "level: 0…1 from the app's microphone (RMS). It is smoothed here: fast up, slow down, so speech swells instead of flickering.",
                "phase: .listening follows the voice; .thinking settles it while the words are understood, with a light running through.",
                "One Canvas at up to 60 fps, only on screen; still under Reduce Motion. Pair it with EdgeGlow(level:).",
            ],
            styles: ["ribbons", "orb"],
            code: waveCode,
            cases: waveCases
        ) {
            VoiceLevelSource(kind: source, fixed: level, microphone: microphone) { level in
                VoiceWave(level: level, phase: phase, style: style)
                    .frame(height: style == .orb ? 240 : 140)
                    .frame(maxWidth: .infinity)
            }
        } controls: {
            ChoiceControl("Style", selection: $style, options: [("Ribbons", .ribbons), ("Orb", .orb)])
            ChoiceControl("Phase", selection: $phase, options: [("Listening", .listening), ("Thinking", .thinking)])
            ChoiceControl("Voice", selection: $source, options: [("Fixed", .fixed), ("Simulated", .simulated), ("Microphone", .microphone)])
            if source == .fixed {
                SliderControl("Level", value: $level, in: 0...1, step: 0.05)
            }
            if microphone.isDenied {
                Text("Microphone access is off for DesignKit Gallery in Settings.")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.secondary)
            }
        }
        .onChange(of: source) { _, new in
            if new == .microphone { Task { await microphone.start() } } else { microphone.stop() }
        }
        .onDisappear { microphone.stop() }
    }

    /// The wave as the controls set it: a fixed level as a number, a live one from the voice.
    private var waveCode: String {
        let levelValue = source == .fixed ? SwiftCode.number((level * 20).rounded() / 20) : "voice.level"
        let wave = SwiftCode.call("VoiceWave", [
            .labeled("level", levelValue),
            .option("phase", ".\(phase)", default: ".listening"),
            .option("style", ".\(style)", default: ".ribbons"),
        ])
        return SwiftCode.modifier(wave, "frame", [.labeled("height", style == .orb ? "240" : "140")])
    }

    /// The voice while it speaks, while it is understood, quiet and loud.
    private var waveCases: [SpecimenCase] {
        [
            SpecimenCase("Listening") { style = .ribbons; phase = .listening; source = .simulated },
            SpecimenCase("Thinking") { style = .orb; phase = .thinking; source = .simulated },
            SpecimenCase("Silence") { style = .ribbons; phase = .listening; source = .fixed; level = 0 },
            SpecimenCase("Loud voice") { style = .orb; phase = .listening; source = .fixed; level = 1 },
        ]
    }
}

/// Light along the edges while listening (2.4.0, Metal).
private struct EdgeGlowPage: View {
    @State private var source: VoiceSourceKind = .simulated
    @State private var level = 0.4
    @State private var thickness = Double(EdgeGlowMetrics.thickness)
    @State private var microphone = GalleryMicrophone()

    var body: some View {
        ComponentPage(
            name: "EdgeGlow",
            summary: "Light along the edges of the screen while the app listens: aurora colours flow round the rim and the voice makes it wider, brighter and faster.",
            since: "2.4.0",
            apps: [.tenra],
            canvas: .dark(minHeight: 340),
            notes: [
                "Replaces SiriGlow and SiriWave (removed in 3.0.0): the same full-screen overlay, now following the voice. EdgeGlow(level: voice.level).ignoresSafeArea().",
                "One Metal colour effect, no blur: cheaper than the old blurred mesh. 30 fps while motion is allowed; still otherwise.",
                "Without a level it breathes on its own. It fades in, passes touches through and is hidden from VoiceOver.",
            ],
            code: glowCode,
            cases: glowCases
        ) {
            ZStack {
                RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous)
                    .fill(Color(white: 0.08))
                VoiceLevelSource(kind: source, fixed: level, microphone: microphone) { level in
                    EdgeGlow(level: level, cornerRadius: AppRadius.xl, thickness: CGFloat(thickness))
                }
                Text("Listening…")
                    .font(AppTypography.h4)
                    .foregroundStyle(.white.opacity(0.7))
                    .thinkingShimmer()
            }
            .frame(height: 300)
            .clipShape(.rect(cornerRadius: AppRadius.xl))
            .padding(AppSpacing.lg)
        } controls: {
            ChoiceControl("Voice", selection: $source, options: [("Fixed", .fixed), ("Simulated", .simulated), ("Microphone", .microphone)])
            if source == .fixed {
                SliderControl("Level", value: $level, in: 0...1, step: 0.05)
            }
            SliderControl("Thickness", value: $thickness, in: 12...48, step: 2) { "\(Int($0)) pt" }
            if microphone.isDenied {
                Text("Microphone access is off for DesignKit Gallery in Settings.")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColors.Text.secondary)
            }
        }
        .onChange(of: source) { _, new in
            if new == .microphone { Task { await microphone.start() } } else { microphone.stop() }
        }
        .onDisappear { microphone.stop() }
    }

    /// The glow over the whole screen as an app lays it while it listens, the default depth left out.
    private var glowCode: String {
        let levelValue = source == .fixed ? SwiftCode.number((level * 20).rounded() / 20) : "voice.level"
        let glow = SwiftCode.call("EdgeGlow", [
            .labeled("level", levelValue),
            .number("thickness", thickness.rounded(), default: Double(EdgeGlowMetrics.thickness)),
        ])
        return SwiftCode.modifier(glow, "ignoresSafeArea")
    }

    /// The voice while it speaks, quiet and loud, and a thinner rim.
    private var glowCases: [SpecimenCase] {
        [
            SpecimenCase("Listening") { source = .simulated; thickness = Double(EdgeGlowMetrics.thickness) },
            SpecimenCase("Silence") { source = .fixed; level = 0; thickness = Double(EdgeGlowMetrics.thickness) },
            SpecimenCase("Loud voice") { source = .fixed; level = 1; thickness = Double(EdgeGlowMetrics.thickness) },
            SpecimenCase("Thin edge") { source = .simulated; thickness = 16 },
        ]
    }
}

/// A band of aurora colour running through text while the app works (2.4.0).
private struct ThinkingShimmerPage: View {
    @State private var isActive = true

    var body: some View {
        ComponentPage(
            name: ".thinkingShimmer",
            summary: "A band of aurora colour runs through the words while the app works on what was asked: “Listening…”, “Analysing…”, an insight on its way.",
            since: "2.4.0",
            apps: [.tenra, .platina],
            notes: [
                "A skeleton's shimmer says content is coming; this one says the app is working on your request.",
                "One gradient masked by the text, 30 fps while active. Under Reduce Motion the text is drawn in the still aurora gradient.",
            ],
            code: shimmerCode
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text("Analysing your spending…")
                    .font(AppTypography.h4)
                    .foregroundStyle(AppColors.Text.secondary)
                    .thinkingShimmer(isActive: isActive)
                Text("Listening…")
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.Text.secondary)
                    .thinkingShimmer(isActive: isActive)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } controls: {
            ToggleControl("Active", isOn: $isActive)
        }
    }

    /// The status line with its shimmer, as the toggle sets it.
    private var shimmerCode: String {
        var text = SwiftCode.call("Text", [.text("Analysing your spending…")])
        text = SwiftCode.modifier(text, "font", [.positional("AppTypography.h4")])
        text = SwiftCode.modifier(text, "foregroundStyle", [.positional("AppColors.Text.secondary")])
        return SwiftCode.modifier(text, "thinkingShimmer", [.flag("isActive", isActive, default: true)])
    }
}

/// A fine still grain (2.5.0).
private struct GrainPage: View {
    @State private var amount = GrainMetrics.amount

    var body: some View {
        ComponentPage(
            name: ".grain",
            summary: "A fine, still grain over a surface: it breaks the banding a smooth gradient shows on a dark screen and gives a background a printed texture.",
            since: "2.5.0",
            canvas: .bleed,
            notes: [
                "One Metal colour effect, the same on every frame. AuroraBackground and the aurora accentGlow carry it.",
                "0.04 is felt more than seen; raise it to see what it does.",
            ],
            code: grainCode,
            cases: grainCases
        ) {
            HStack(spacing: 0) {
                LinearGradient(colors: [Color(white: 0.05), AppColors.accent.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                LinearGradient(colors: [Color(white: 0.05), AppColors.accent.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                    .grain(amount)
            }
            .frame(height: 220)
        } controls: {
            SliderControl("Amount", value: $amount, in: 0...0.2, step: 0.01) { $0.formatted(.number.precision(.fractionLength(2))) }
        }
    }

    /// The grain over a dark gradient, the default amount left out.
    private var grainCode: String {
        // The slider's steps, so the default reads as the default.
        let stepped = (amount * 100).rounded() / 100
        let gradient = SwiftCode.call("LinearGradient", [
            .labeled("colors", "[.black, AppColors.accent]"),
            .labeled("startPoint", ".top"),
            .labeled("endPoint", ".bottom"),
        ])
        return SwiftCode.modifier(gradient, "grain", [.number(nil, stepped, default: GrainMetrics.amount)])
    }

    /// The default grain, one strong enough to see, and none.
    private var grainCases: [SpecimenCase] {
        [
            SpecimenCase("Default") { amount = GrainMetrics.amount },
            SpecimenCase("Strong") { amount = 0.12 },
            SpecimenCase("Off") { amount = 0 },
        ]
    }
}

private struct AccentGlowPage: View {
    @State private var edge = 0
    @State private var style: AccentGlowStyle = .aurora
    @State private var drifts = false
    @State private var tint = 0

    var body: some View {
        ComponentPage(
            name: ".accentGlow",
            summary: "A wash of colour from one edge: onboarding backgrounds, a hero's light.",
            canvas: .bleed,
            notes: [
                "style: .aurora (2.5.0, the default): a band of mesh-gradient light in the tint and its neighbours, fading inwards, with a fine grain. No blur, so lighter than .soft, the blurred circle of before.",
                "drifts: the light moves slowly (onboardingAccentGlow does). Off for heroAccentGlow: under Liquid Glass a still background keeps the glass from redrawing.",
            ],
            styles: ["aurora", "soft"],
            code: accentGlowCode,
            cases: accentGlowCases
        ) {
            Color.clear
                .frame(height: 260)
                .accentGlow(
                    [AppColors.accent, AppColors.Status.positive, .orange][tint],
                    edge: edge == 0 ? .top : .bottom,
                    style: style,
                    drifts: drifts
                )
        } controls: {
            ChoiceControl("Style", selection: $style, options: [("Aurora", .aurora), ("Soft", .soft)])
            ChoiceControl("Edge", selection: $edge, options: [("Top", 0), ("Bottom", 1)])
            ChoiceControl("Tint", selection: $tint, options: [("Accent", 0), ("Green", 1), ("Orange", 2)])
            ToggleControl("Drifts", isOn: $drifts)
        }
    }

    /// The glow as the controls set it, the defaults left out.
    private var accentGlowCode: String {
        let tints = ["AppColors.accent", "AppColors.Status.positive", ".orange"]
        return SwiftCode.modifier("content", "accentGlow", [
            .positional(tints[tint]),
            .option("edge", edge == 0 ? ".top" : ".bottom", default: ".bottom"),
            .option("style", ".\(style)", default: ".aurora"),
            .flag("drifts", drifts),
        ])
    }

    /// An onboarding's drifting light, a hero's still one and the soft circle.
    private var accentGlowCases: [SpecimenCase] {
        [
            SpecimenCase("Onboarding") { edge = 1; style = .aurora; drifts = true; tint = 0 },
            SpecimenCase("Hero light") { edge = 0; style = .aurora; drifts = false; tint = 0 },
            SpecimenCase("Success") { edge = 0; style = .aurora; drifts = false; tint = 1 },
            SpecimenCase("Soft glow") { edge = 1; style = .soft; drifts = false; tint = 2 },
        ]
    }
}

private struct BorderBeamPage: View {
    @State private var beam = true
    @State private var glow = true
    @State private var beams = 1
    @State private var duration = 3.0

    var body: some View {
        ComponentPage(
            name: ".borderBeam · .borderGlow",
            summary: "A comet of light running around a card's border and a soft glow: “working on it”, AI and live states.",
            apps: [.tenra],
            canvas: .fill,
            notes: [
                "2.4.0: the comet runs along the border itself, so it keeps one speed and length on every side and corner. A bright head with a bloom, a fading tail, a faint spill on the edge it passes.",
                "beams: 2 runs a second comet opposite the first. Display rate while active; nothing under Reduce Motion.",
            ],
            code: beamCode,
            cases: beamCases
        ) {
            Text("Analysing your spending…")
                .font(AppTypography.body)
                .frame(maxWidth: .infinity)
                .padding(AppSpacing.xl)
                .cardStyle()
                .borderGlow(isActive: glow)
                .borderBeam(isActive: beam, duration: duration, beams: beams)
        } controls: {
            ToggleControl("Beam", isOn: $beam)
            ToggleControl("Glow", isOn: $glow)
            StepperControl("Comets", value: $beams, in: 1...2)
            SliderControl("Revolution", value: $duration, in: 1.5...6, step: 0.5) { "\($0.formatted(.number.precision(.fractionLength(1)))) s" }
        }
    }

    /// The glow and the beam on a card as the controls set them, the defaults left out.
    private var beamCode: String {
        // The slider's steps, so the default reads as the default.
        let stepped = (duration * 2).rounded() / 2
        let glowing = SwiftCode.modifier("card", "borderGlow", [.flag("isActive", glow, default: true)])
        return SwiftCode.modifier(glowing, "borderBeam", [
            .flag("isActive", beam, default: true),
            .number("duration", stepped, default: 3),
            .number("beams", Double(beams), default: 1),
        ])
    }

    /// A card at work, with two comets, with the glow alone and with a slow beam.
    private var beamCases: [SpecimenCase] {
        [
            SpecimenCase("Analysing") { beam = true; glow = true; beams = 1; duration = 3 },
            SpecimenCase("Two comets") { beam = true; glow = true; beams = 2; duration = 2 },
            SpecimenCase("Glow only") { beam = false; glow = true; beams = 1; duration = 3 },
            SpecimenCase("Slow beam") { beam = true; glow = false; beams = 1; duration = 6 },
        ]
    }
}


/// The top of a detail screen on a picture (8.14.0), as a film's page in the TV app: a trip's
/// photo, sharp at the top, flowing into its own dark colours under the hero's text and buttons.
private struct HeroPicturePage: View {
    @State private var sample = 3
    @State private var figure = false
    @State private var foot = false

    var body: some View {
        ComponentPage(
            name: ".heroBackground(picture:)",
            summary: "The top of a detail screen on a picture, as a film's page in Apple's TV app: a game's cover, a trip's photo, edge to edge from the screen's top. Sharp where nothing is over it, it flows into its own colours, blurred and darkened, under the hero's text and buttons, drawn in white in both modes, and at its foot fades into the page.",
            since: "8.14.0",
            apps: [.platina],
            canvas: .bleed,
            notes: [
                "clearHeight (240 pt) is the room the hero leaves the picture below the bars: sharp, nothing over it but a title logo at its foot. From 48 pt above its end the picture blurs (40 pt) and darkens (55% black), through 120 pt below it.",
                "Under its content the hero keeps a foot of 64 pt where the blurred picture fades into the page, eased (8.24.0): nothing lies on it, so the white text above and the page's text below each keep their ground. Give the hero no bottom padding of its own.",
                "The hero's content is drawn in the dark scheme, so DesignKit's buttons, chips and text are their light-on-dark selves in light mode too, and hero pieces are white (\\.heroTone .onColor).",
                "Any view fills it: RemotePhoto (the app's loader and cache), an Image that is .resizable().scaledToFill(). It is cropped to the hero. While a RemotePhoto loads, a still dark fill (or its placeholderKey's small version, blurred) stands in: no shimmer behind the text (8.15.0).",
                "Pulled down, the picture keeps to the screen's top and grows with the pull; scrolled up, it moves at half the content's pace, behind it (8.15.0, with .heroScrollEdge(); no parallax under Reduce Motion). “Open as a screen” shows both.",
                ".heroScrollEdge(isHeroUnderBar:) on the scroll view: the picture reaches the screen's top, the bar's buttons and the status bar are light while it is under them, and the screen knows when to show the bar's title. “Open as a screen” shows it.",
                ".heroFoot() (8.28.0) on the hero's last view lays it across the foot: the picture fades into the page behind it, from its top to its foot, so it stands half on the picture and half on the page, and a card in it is frosted, its grey translucent over the picture blurred. The hero ends with it, with no foot of its own below. Turn on “Card across the foot”.",
                "On a page in the picture's own colour (.pagePalette, 9.23.0) the picture flows into that colour instead of black, and the hero's text is white or black by contrast.",
                "subject: (8.17.0) a cut-out figure in front of the picture, as a game's hero before its world: a square as wide as the hero, or as tall as the hero below the bars where that is less, centred, its top at the bars' foot. Blurred and darkened with the picture under the text; scrolled up, it moves at three quarters of the content's pace, the picture behind it at half. Nothing stands in for it while it loads or if it fails (RemotePhotoLoading.hidden). Turn on “Figure”.",
            ],
            dos: [
                "Centre the hero's content over the picture: the logo or name, a line of facts, the buttons.",
                "Put the name in the hero (a logo picture where there is one) and keep the bar's title empty until the hero scrolls away.",
                "With subject:, pass the backdrop the figure was drawn for as the picture.",
                "Put .heroFoot() on a card that ends the hero (its numbers, its progress), so it bridges the picture and the page.",
            ],
            donts: [
                "Put text in the clear part of the picture, other than a title logo at its foot.",
                "Lay a scrim or a gradient of your own over it.",
                "Put a figure as subject: over a cover that already shows it: it stands twice.",
                "Put .heroFoot() on anything but the hero's last view, or pad the hero under it.",
            ],
            code: pictureCode,
            cases: pictureCases
        ) {
            HeroPictureSample(sample: sample, foot: foot)
                .heroPicture(sample: sample, figure: figure)
        } controls: {
            ChoiceControl("Picture", selection: $sample, options: [("Lake", 0), ("Dawn", 1), ("Night", 3), ("Camp", 5)])
            ToggleControl("Figure", isOn: $figure)
            ToggleControl("Card across the foot", isOn: $foot)
            NavigationLink {
                HeroPictureScreen(sample: sample, figure: figure, foot: foot)
            } label: {
                Label("Open as a screen", systemImage: "iphone")
                    .font(AppTypography.bodySmall.weight(.medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .tint(AppColors.accent)
        }
    }

    /// The screen with the hero on its picture (a game's backdrop and figure when the figure is
    /// on), the bar's title empty while the hero shows the name; with the card across the foot,
    /// the hero's content spelled out to show where `.heroFoot()` goes.
    private var pictureCode: String {
        let item = figure ? "game" : "trip"
        let hero: String
        let below: String
        if figure {
            let backdrop = "RemotePhoto(key: \"backdrop-\\(game.id)\", url: game.backdropURL)"
            let character = "RemotePhoto(key: \"character-\\(game.id)\", url: game.characterURL)"
            let picture = "heroBackground" + SwiftCode.closure(backdrop) + " subject:" + SwiftCode.closure(character)
            hero = heroContent(item: "Game", argument: "game") + "\n" + SwiftCode.indent("." + picture)
            below = SwiftCode.modifier("GameTrophies(game)", "screenPadding")
        } else {
            let photo = "RemotePhoto(key: \"trip-\\(trip.id)\", url: trip.photoURL)"
            hero = SwiftCode.modifier(heroContent(item: "Trip", argument: "trip"), "heroBackground", trailing: photo)
            below = SwiftCode.modifier("TripDays(trip)", "screenPadding")
        }
        let column = "VStack(spacing: AppSpacing.lg)" + SwiftCode.closure(hero + "\n" + below)
        var screen = "ScrollView" + SwiftCode.closure(column)
        screen = SwiftCode.modifier(screen, "heroScrollEdge", [.labeled("isHeroUnderBar", "$heroUnderBar")])
        return SwiftCode.modifier(screen, "navigationTitle", [.positional("heroUnderBar ? \"\" : \(item).name")])
    }

    /// The hero's own view, or with the card across the foot its content: the title, the
    /// buttons, and the card that ends it.
    private func heroContent(item: String, argument: String) -> String {
        guard foot else { return "\(item)Hero(\(argument))" }
        let card = SwiftCode.modifier("\(item)Progress(\(argument))", "heroFoot")
        let content = ["\(item)Title(\(argument))", "\(item)Actions(\(argument))", card].joined(separator: "\n")
        return SwiftCode.modifier("VStack(spacing: AppSpacing.lg)" + SwiftCode.closure(content), "screenPadding")
    }

    /// Photos light and dark, a figure before its backdrop, and a card across the foot.
    private var pictureCases: [SpecimenCase] {
        [
            SpecimenCase("Lake") { sample = 0; figure = false; foot = false },
            SpecimenCase("Night") { sample = 3; figure = false; foot = false },
            SpecimenCase("Camp") { sample = 5; figure = false; foot = false },
            SpecimenCase("With a figure") { sample = 3; figure = true; foot = false },
            SpecimenCase("Card across the foot") { sample = 3; figure = true; foot = true },
        ]
    }
}

/// A trip's hero, centred: room for the picture, the name where a logo would be, a line of facts,
/// the buttons and a short description; with `foot`, the progress on a card across the hero's
/// foot (`.heroFoot()`, 8.28.0).
private struct HeroPictureSample: View {
    let sample: Int
    var foot = false

    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            // The picture's own room, the name at its foot as a title logo would stand.
            Text(verbatim: GalleryPhoto.samples[sample].caption)
                .font(AppTypography.h1)
                .foregroundStyle(AppColors.Text.primary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: HeroPictureMetrics.clearHeight - AppSpacing.lg, alignment: .bottom)
            Text(verbatim: "Hike \u{00B7} 2 days \u{00B7} 12 km")
                .font(AppTypography.bodySmall)
                .foregroundStyle(AppColors.Text.secondary)
            VStack(spacing: AppSpacing.sm) {
                DSButton("Start trip", systemImage: "play.fill", fullWidth: true) {}
                DSButton("Share", systemImage: "square.and.arrow.up", appearance: .secondary, fullWidth: true) {}
            }
            if foot {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    progress
                }
                .cardContentPadding()
                .cardStyle()
                .heroFoot()
            } else {
                progress
            }
        }
        .screenPadding()
        .padding(.bottom, foot ? 0 : AppSpacing.xl)
    }

    @ViewBuilder
    private var progress: some View {
        LinearProgressBar(value: 0.68, animatesOnAppear: false)
        Text(verbatim: "68% of the way \u{00B7} 4 h on the trail \u{00B7} 3 stops")
            .font(AppTypography.caption)
            .foregroundStyle(AppColors.Text.secondary)
    }
}

/// The picture hero where it lives: the bar's title empty while the hero shows the name.
private struct HeroPictureScreen: View {
    let sample: Int
    let figure: Bool
    var foot = false
    @State private var heroUnderBar = true

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                HeroPictureSample(sample: sample, foot: foot)
                    .heroPicture(sample: sample, figure: figure)
                VStack(spacing: AppSpacing.lg) {
                    ForEach(["Day 1", "Day 2", "Day 3", "Day 4", "Day 5"], id: \.self) { day in
                        Text(verbatim: day)
                            .font(AppTypography.bodyEmphasis)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .cardContentPadding()
                            .cardStyle()
                    }
                }
                .screenPadding()
            }
            .padding(.bottom, AppSpacing.lg)
        }
        .heroScrollEdge(isHeroUnderBar: $heroUnderBar)
        .navigationTitle(heroUnderBar ? "" : GalleryPhoto.samples[sample].caption)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension View {
    /// The sample's photo behind the hero, or with `figure` its backdrop and a hiker in front of it
    /// (8.17.0).
    @ViewBuilder
    func heroPicture(sample: Int, figure: Bool) -> some View {
        if figure {
            heroBackground {
                RemotePhoto(key: GalleryPhotos.backdropKey(sample), url: GalleryPhotos.url(sample))
            } subject: {
                RemotePhoto(key: GalleryPhotos.figureKey, url: GalleryPhotos.figureURL)
            }
        } else {
            heroBackground {
                RemotePhoto(key: GalleryPhotos.key(sample), url: GalleryPhotos.url(sample))
            }
        }
    }
}

/// A whole screen in a picture's colours (9.23.0), as an album's page in Apple Music: a trip's photo,
/// the page in its colour, the accent its most vivid one.
private struct PagePalettePage: View {
    @State private var sample = 3
    @State private var isOn = true

    var body: some View {
        ComponentPage(
            name: ".pagePalette",
            summary: "A whole page in a picture's colour, as an album's page in Apple Music: the page takes the picture's own colour, muted, buttons and progress its most vivid one, and the text is white or black by contrast. A picture hero flows straight into it.",
            since: "9.23.0",
            apps: [.platina],
            canvas: .bleed,
            notes: [
                "PagePalette.load(key:url:colorScheme:) reads the photo RemotePhoto shows, through the app's loader and cache; .cached(key:colorScheme:) answers at once when the photo is held; .make(from:colorScheme:) takes any CGImage. Nil without a picture: the page stays the app's own.",
                "A light picture makes a light page in light mode and a dark one in dark mode, so it does not glare at night; a dark picture a dark page in both, a step darker in dark mode. Turn the canvas dark to see it.",
                "The contrast is counted, not guessed: main text at least 7:1, the accent 4.5:1 on the page, on a card and on a container, the label on a button 4.5:1. Secondary text is 4.5:1 on a dark page; on a light one it is the system's grey, about 3.1:1 (3.4:1 on white).",
                "What follows it: DSButton, filter chips and ChipPicker, LinearProgressBar, SectionHeader, an Icon in the accent, grey cards (they are translucent), knockouts and .surfaceBackground, .heroBackground(picture:), the status bar and the navigation bar's items with .heroScrollEdge(), the tab bar.",
                "\u{201C}Open as a screen\u{201D} shows it with its bars.",
            ],
            dos: [
                "Put .background(.surfaceBackground) on the scroll view, inside .pagePalette(_:).",
                "Colour your own accents on such a page with .accentOnPage: the palette's accent there, AppColors.Text.action elsewhere.",
                "Ask palette.reads(logo) before you show a cut-out title logo: a white one is lost on a light page, so show the name as text.",
                "Keep the modifier on the screen from its first frame and hand it the palette when it comes, with .animation(_:value:).",
            ],
            donts: [
                "Mix it with a page of fixed colours (Background.page, Background.card): they stay the app's.",
                "Attach a sheet inside it: a sheet is a page of its own.",
                "Colour a list of many things this way: one screen, one picture.",
            ],
            code: paletteCode,
            cases: paletteCases
        ) {
            PagePaletteSample(sample: sample, isOn: isOn)
        } controls: {
            ChoiceControl("Picture", selection: $sample, options: [("Night", 3), ("Trail", 2), ("Dawn", 1), ("Camp", 5)])
            ToggleControl("Page in its colour", isOn: $isOn)
            NavigationLink {
                PagePaletteScreen(sample: sample, isOn: isOn)
            } label: {
                Label("Open as a screen", systemImage: "iphone")
                    .font(AppTypography.bodySmall.weight(.medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .tint(AppColors.accent)
        }
    }

    /// The screen: the hero on its photo, the page under it, the palette of the same photo.
    private var paletteCode: String {
        let photo = "RemotePhoto(key: \"trip-\\(trip.id)\", url: trip.photoURL)"
        let hero = SwiftCode.modifier("TripHero(trip)", "heroBackground", trailing: photo)
        let column = "VStack(spacing: AppSpacing.lg)" + SwiftCode.closure(hero + "\n" + SwiftCode.modifier("TripDays(trip)", "screenPadding"))
        var screen = "ScrollView" + SwiftCode.closure(column)
        screen = SwiftCode.modifier(screen, "heroScrollEdge", [])
        guard isOn else { return screen }
        screen = SwiftCode.modifier(screen, "background", [.positional(".surfaceBackground")])
        screen = SwiftCode.modifier(screen, "pagePalette", [.positional("palette")])
        let load = "palette = await " + SwiftCode.call("PagePalette.load", [
            .labeled("key", "\"trip-\\(trip.id)\""),
            .labeled("url", "trip.photoURL"),
            .labeled("colorScheme", "colorScheme"),
        ])
        return SwiftCode.modifier(screen, "task", [.labeled("id", "colorScheme")], trailing: load)
    }

    private var paletteCases: [SpecimenCase] {
        [
            SpecimenCase("A dark picture") { sample = 3; isOn = true },
            SpecimenCase("A light picture") { sample = 2; isOn = true },
            SpecimenCase("A warm one") { sample = 5; isOn = true },
            SpecimenCase("The app's own page") { sample = 3; isOn = false },
        ]
    }
}

/// A trip's page in its photo's colour: the hero, then what a page has under it.
private struct PagePaletteSample: View {
    let sample: Int
    let isOn: Bool
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        PagePaletteContent(sample: sample)
            .background(.surfaceBackground)
            .pagePalette(isOn ? PagePalette.cached(key: GalleryPhotos.key(sample), colorScheme: colorScheme) : nil)
    }
}

private struct PagePaletteContent: View {
    let sample: Int
    @State private var filter = 0

    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            HeroPictureSample(sample: sample)
                .heroPicture(sample: sample, figure: false)
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                HStack(spacing: AppSpacing.sm) {
                    ForEach(Array(["All", "To do", "Done"].enumerated()), id: \.offset) { index, title in
                        Button { filter = index } label: {
                            Text(verbatim: title)
                                .filterChipStyle(isSelected: filter == index)
                        }
                        .buttonStyle(.plain)
                    }
                }
                ForEach(["Day 1", "Day 2", "Day 3"], id: \.self) { day in
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text(verbatim: day)
                            .font(AppTypography.bodyEmphasis)
                            .foregroundStyle(AppColors.Text.primary)
                        Text(verbatim: "6 km \u{00B7} 3 stops")
                            .font(AppTypography.bodySmall)
                            .foregroundStyle(AppColors.Text.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardContentPadding()
                    .cardStyle()
                }
                Text(verbatim: "See the route")
                    .font(AppTypography.bodyEmphasis)
                    .foregroundStyle(.accentOnPage)
            }
            .screenPadding()
        }
        .padding(.bottom, AppSpacing.lg)
        .surfaceStyle(.fill)
    }
}

/// The page where it lives: under the bars, the palette loaded as an app loads it.
private struct PagePaletteScreen: View {
    let sample: Int
    let isOn: Bool
    @State private var heroUnderBar = true
    @State private var palette: PagePalette?
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ScrollView {
            PagePaletteContent(sample: sample)
        }
        .heroScrollEdge(isHeroUnderBar: $heroUnderBar)
        .background(.surfaceBackground)
        .navigationTitle(heroUnderBar ? "" : GalleryPhoto.samples[sample].caption)
        .navigationBarTitleDisplayMode(.inline)
        .pagePalette(palette)
        .animation(AppAnimation.contentRevealAnimation, value: palette)
        .task(id: colorScheme) {
            guard isOn else { return }
            palette = await PagePalette.load(
                key: GalleryPhotos.key(sample), url: GalleryPhotos.url(sample), colorScheme: colorScheme
            )
        }
    }
}

#Preview { NavigationStack { EffectsScreen() } }

/// The moment something is done (2.3.0).
private struct CompletionMomentPage: View {
    @State private var progress = 0.8
    @State private var checked = 4

    var body: some View {
        ComponentPage(
            name: ".completionMoment",
            summary: "When something is done, a soft glow of its shape flares and fades behind it and the success haptic plays. Only the change plays it: a view that appears complete stays quiet.",
            since: "2.3.0",
            apps: [.dalada, .platina],
            notes: [
                "Built in: ProgressRing(celebratesCompletion: true) also draws a checkmark in; ChecklistSummaryRow's bar and TargetProgressCard's bar glow when they reach the end.",
                "On your own view: .completionMoment(isComplete: goal.progress >= 1, in: RoundedRectangle(cornerRadius: AppRadius.xl)).",
                "For a bigger moment add .celebration(trigger:). Under Reduce Motion there is no glow; the haptic stays.",
            ],
            code: completionCode,
            cases: completionCases
        ) {
            VStack(spacing: AppSpacing.xl) {
                ProgressRing(progress: progress, size: AppIconSize.Tile.xxl, lineWidth: 6,
                             showsTrack: true, celebratesCompletion: true)
                ChecklistSummaryRow(title: "Weekend at the lake", checked: checked, total: 5)
                    .padding(.horizontal, AppSpacing.lg)
                    .cardStyle()
            }
            .frame(maxWidth: .infinity)
        } controls: {
            SliderControl("Goal", value: $progress, in: 0...1, step: 0.05) { "\(Int($0 * 100))%" }
            ActionControl("Complete the goal", systemImage: "checkmark") {
                withAnimation(AppAnimation.smooth) { progress = progress >= 1 ? 0.8 : 1 }
            }
            ActionControl(checked >= 5 ? "Uncheck an item" : "Check the last item", systemImage: "checklist") {
                checked = checked >= 5 ? 4 : 5
            }
        }
    }

    /// The ring that plays it built in, and the modifier on a view of the app's own.
    private var completionCode: String {
        let ring = SwiftCode.call("ProgressRing", [
            .labeled("progress", "goal.progress"),
            .labeled("size", "AppIconSize.Tile.xxl"),
            .labeled("lineWidth", "6"),
            .labeled("showsTrack", "true"),
            .labeled("celebratesCompletion", "true"),
        ])
        let card = SwiftCode.modifier("GoalCard(goal)", "completionMoment", [
            .labeled("isComplete", "goal.progress >= 1"),
            .labeled("in", "RoundedRectangle(cornerRadius: AppRadius.xl)"),
        ])
        return ring + "\n\n" + card
    }

    /// A goal and a list on their way, and the change that plays the moment.
    private var completionCases: [SpecimenCase] {
        [
            SpecimenCase("Almost there") { progress = 0.8; checked = 4 },
            SpecimenCase("Goal reached") {
                checked = 4
                withAnimation(AppAnimation.smooth) { progress = 1 }
            },
            SpecimenCase("List done") { progress = 0.8; checked = 5 },
        ]
    }
}

/// A ripple through the view itself (2.3.0, Metal).
private struct RipplePage: View {
    @State private var ripples = 0
    @State private var origin = 0

    private var unitOrigin: UnitPoint {
        switch origin {
        case 1: .topLeading
        case 2: .bottomTrailing
        default: .center
        }
    }

    var body: some View {
        ComponentPage(
            name: ".ripple · .rippleOnTap",
            summary: "A ripple spreads through the view itself, as if its surface were water: the most striking effect here and the heaviest. Keep it for a moment that deserves it. Tap the card.",
            since: "2.3.0",
            notes: [
                ".ripple(trigger:at:) plays from a point each time the trigger changes; .rippleOnTap() from wherever the view is tapped (its buttons still work).",
                "A Metal layer effect that runs only while the ripple plays (1.6 s). The shaders ship compiled, so apps need no Metal Toolchain.",
                "Under Reduce Motion it does not play.",
            ],
            code: rippleCode
        ) {
            VStack(spacing: AppSpacing.lg) {
                BalanceCard(iconSource: .sfSymbol("creditcard.fill"), title: "Kaspi Gold",
                            amount: 1_250_000, currency: "KZT")
                    .ripple(trigger: ripples, at: unitOrigin)
                AuroraBackground(intensity: 0.8)
                    .frame(height: 140)
                    .clipShape(.rect(cornerRadius: AppRadius.xl))
                    .overlay {
                        Text("Tap anywhere")
                            .font(AppTypography.bodyEmphasis)
                            .foregroundStyle(.white)
                    }
                    .rippleOnTap()
            }
        } controls: {
            ChoiceControl("From", selection: $origin, options: [("Centre", 0), ("Top leading", 1), ("Bottom trailing", 2)])
            ActionControl("Ripple the card", systemImage: "drop") { ripples += 1 }
        }
    }

    /// The ripple from the chosen point when the goal is reached, and one on every tap.
    private var rippleCode: String {
        let origins = [".center", ".topLeading", ".bottomTrailing"]
        let card = SwiftCode.modifier("GoalCard(goal)", "ripple", [
            .labeled("trigger", "goal.isReached"),
            .option("at", origins[origin], default: ".center"),
        ])
        let banner = SwiftCode.modifier("PromoBanner()", "rippleOnTap")
        return card + "\n\n" + banner
    }
}

/// A holographic foil that follows the finger (2.6.0, Metal).
private struct HolographicPage: View {
    @State private var strength = HolographicMetrics.strength
    @State private var tilts = true

    var body: some View {
        ComponentPage(
            name: ".holographic",
            summary: "A holographic foil: rainbow bands slide across the surface as your finger moves over it, with a sheen where the light falls. Drag over the medal and the card.",
            since: "2.6.0",
            apps: [.tenra, .dalada],
            notes: [
                "Pairs with .interactiveTilt(in:), which tilts the same surface towards the finger.",
                "One Metal colour effect, redrawn only while the finger moves or the light settles back.",
            ],
            code: holographicCode,
            cases: holographicCases
        ) {
            HStack(spacing: AppSpacing.xl) {
                medal
                card
            }
            .frame(maxWidth: .infinity)
        } controls: {
            SliderControl("Strength", value: $strength, in: 0...1, step: 0.05) { "\(Int($0 * 100))%" }
            ToggleControl("With interactiveTilt", isOn: $tilts)
        }
    }

    @ViewBuilder
    private var medal: some View {
        let foil = AchievementMedal(systemImage: "mountain.2.fill", color: .orange, isEarned: true, size: 120)
            .holographic(strength: strength)
        if tilts { foil.interactiveTilt(in: Circle()) } else { foil }
    }

    @ViewBuilder
    private var card: some View {
        let foil = VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("Tenra Pro").font(AppTypography.bodyEmphasis)
            Text("Member since 2026").font(AppTypography.caption).foregroundStyle(AppColors.Text.secondary)
        }
        .frame(width: 150, height: 96, alignment: .bottomLeading)
        .padding(AppSpacing.md)
        .background(LinearGradient(colors: [Color(white: 0.85), Color(white: 0.65)], startPoint: .topLeading, endPoint: .bottomTrailing), in: .rect(cornerRadius: AppRadius.lg))
        .holographic(strength: strength)
        if tilts { foil.interactiveTilt(in: RoundedRectangle(cornerRadius: AppRadius.lg)) } else { foil }
    }

    /// The medal's foil as the controls set it, the default strength left out.
    private var holographicCode: String {
        let medalCall = SwiftCode.call("AchievementMedal", [
            .text("systemImage", "mountain.2.fill"),
            .labeled("color", "achievement.color"),
            .labeled("isEarned", "true"),
            .labeled("size", "120"),
        ])
        // The slider's steps, so the default reads as the default.
        let stepped = (strength * 20).rounded() / 20
        let foil = SwiftCode.modifier(medalCall, "holographic", [
            .number("strength", stepped, default: HolographicMetrics.strength),
        ])
        return tilts ? SwiftCode.modifier(foil, "interactiveTilt", [.labeled("in", "Circle()")]) : foil
    }

    /// Foils as the apps use them.
    private var holographicCases: [SpecimenCase] {
        [
            SpecimenCase("Earned medal") {
                strength = HolographicMetrics.strength; tilts = true
            },
            SpecimenCase("Subtle foil") {
                strength = 0.2; tilts = false
            },
            SpecimenCase("Full foil") {
                strength = 1; tilts = true
            },
        ]
    }
}

/// A view breaking into dust as it is removed (2.6.0, Metal).
private struct DissolvePage: View {
    @State private var items = ["Coffee · 1 200 ₸", "Taxi · 2 400 ₸", "Groceries · 8 900 ₸"]
    @State private var removed = 0

    var body: some View {
        ComponentPage(
            name: ".dissolve",
            summary: "A view breaks into dust as it is removed: the edge of what remains glows and loose grains drift up. Inserted, the dust gathers. Keep it for deleting something the person owned.",
            since: "2.6.0",
            notes: [
                "Remove with .transition(.dissolve) and an animation of about 0.6 s: withAnimation(.easeIn(duration: 0.6)) { … }.",
                "One Metal layer effect, only while the transition plays; a fade under Reduce Motion.",
            ],
            code: dissolveCode
        ) {
            VStack(spacing: AppSpacing.sm) {
                ForEach(items, id: \.self) { item in
                    Text(item)
                        .font(AppTypography.body)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(AppSpacing.lg)
                        .cardStyle()
                        .transition(.dissolve)
                }
            }
            .frame(minHeight: 200, alignment: .top)
        } controls: {
            ActionControl("Delete the first", systemImage: "trash") {
                guard !items.isEmpty else { return }
                withAnimation(.easeIn(duration: 0.6)) { _ = items.removeFirst() }
            }
            ActionControl("Add one back", systemImage: "plus") {
                removed += 1
                withAnimation(.easeOut(duration: 0.6)) { items.append("Lunch \(removed) · 3 500 ₸") }
            }
        }
    }

    /// Rows that dissolve as they go, and the deletion that plays it.
    private var dissolveCode: String {
        let row = SwiftCode.modifier("ExpenseRow(expense)", "transition", [.positional(".dissolve")])
        let list = "ForEach(expenses) { expense in\n" + SwiftCode.indent(row) + "\n}"
        let delete = "withAnimation(.easeIn(duration: 0.6))" + SwiftCode.closure("expenses.remove(at: index)")
        return list + "\n\n" + delete
    }
}

// MARK: - Hero background (4.5.0)

/// The top of a detail screen on colour: a hero, its chart and its trend on a gradient of the
/// insight's colour (white on a deep one in dark mode, black on a pale one in light mode), the
/// cards below rising over its fade.
private struct HeroBackgroundPage: View {
    @State private var tone = 2
    @State private var chart = 0

    private static let tones: [(String, Color)] = [
        ("Positive", AppColors.Status.positive), ("Neutral", AppColors.accent),
        ("Warning", AppColors.Status.warning), ("Critical", AppColors.Status.negative),
    ]

    private var color: Color { Self.tones[tone].1 }

    var body: some View {
        ComponentPage(
            name: ".heroBackground",
            summary: "The top of a detail screen on colour: a gradient of the colour from the screen's top edge, behind the navigation bar and the hero, fading into the page. In dark mode a tone deeper with the hero pieces in white; in light mode a pale tint with them in black.",
            since: "4.5.0",
            apps: [.tenra, .platina],
            canvas: .bleed,
            notes: [
                "Dark mode: sets \\.heroTone to .onColor, so HeroSection, TrendBadge, HeroHalfGauge, HeroBarPair, HeroSparkline, HeroMilestoneGauge and HeroProportionBar draw in white. Light mode (4.5.1): a pale tint, the tone stays .onSurface and the pieces draw as on the page, the text in black. ScoreGaugeCard(style: .hero) lies on it.",
                "Edge to edge at the top of a scroll view; the cards that follow rise over its 96 pt fade (.padding(.top, -AppSpacing.xxl)).",
                ".heroScrollEdge() on the scroll view keeps the bar's soft scroll edge off while the colour is under the bar, and starts the gradient at the screen's top edge, not under the bar (4.5.1). “Open as a screen” shows both.",
            ],
            code: heroCode,
            cases: heroCases
        ) {
            VStack(spacing: AppSpacing.xl) {
                HeroBackgroundSample(chart: chart)
                    .heroBackground(color)
                Text(verbatim: "A card rises over the fade")
                    .font(AppTypography.bodyEmphasis)
                    .frame(maxWidth: .infinity)
                    .cardContentPadding()
                    .cardStyle()
                    .screenPadding()
                    .padding(.top, -AppSpacing.xxl)
            }
        } controls: {
            ChoiceControl("Tone", selection: $tone, options: Self.tones.indices.map { (Self.tones[$0].0, $0) })
            ChoiceControl("Hero chart", selection: $chart, options: [("Bars", 0), ("Line", 1), ("Shares", 2)])
            NavigationLink {
                HeroBackgroundScreen(color: color, chart: chart)
            } label: {
                Label("Open as a screen", systemImage: "iphone")
                    .font(AppTypography.bodySmall.weight(.medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .tint(AppColors.accent)
        }
    }

    /// The insight's hero with the chosen chart, on the chosen tone.
    private var heroCode: String {
        let colors = ["AppColors.Status.positive", "AppColors.accent", "AppColors.Status.warning", "AppColors.Status.negative"]
        let hero = SwiftCode.call("HeroSection", [
            .labeled("icon", "nil"),
            .text("title", "Spending"),
            .labeled("showsIcon", "false"),
            .labeled("primaryAmount", "spending.total"),
            .text("primaryCurrency", "KZT"),
            .text("subtitle", "September against August"),
        ], trailing: "TrendBadge(direction: .up, changePercent: spending.change)")
        let heroChart: String
        switch chart {
        case 0:
            heroChart = SwiftCode.call("HeroBarPair", [
                .labeled("previous", "august.total"),
                .labeled("current", "september.total"),
                .labeled("color", "AppColors.Status.warning"),
                .text("currency", "KZT"),
            ])
        case 1:
            heroChart = SwiftCode.call("HeroSparkline", [
                .labeled("dataPoints", "months"),
                .labeled("series", "spendingSeries"),
                .labeled("markExtremes", "true"),
            ])
        default:
            let bar = SwiftCode.call("HeroProportionBar", [
                .labeled("segments", "categorySlices"),
                .text("currency", "KZT"),
            ])
            heroChart = SwiftCode.modifier(bar, "screenPadding")
        }
        var stack = "VStack(spacing: AppSpacing.xl)" + SwiftCode.closure(hero + "\n" + heroChart)
        stack = SwiftCode.modifier(stack, "padding", [.positional(".vertical"), .positional("AppSpacing.lg")])
        stack = SwiftCode.modifier(stack, "padding", [.positional(".bottom"), .positional("AppSpacing.xxl")])
        return SwiftCode.modifier(stack, "heroBackground", [.positional(colors[tone])])
    }

    /// Insights in each tone, each with the chart that suits it.
    private var heroCases: [SpecimenCase] {
        [
            SpecimenCase("Overspent") { tone = 2; chart = 0 },
            SpecimenCase("On track") { tone = 0; chart = 1 },
            SpecimenCase("Shares") { tone = 1; chart = 2 },
            SpecimenCase("Over the limit") { tone = 3; chart = 0 },
        ]
    }
}

/// An insight's hero: the header, its trend and a chart.
private struct HeroBackgroundSample: View {
    let chart: Int

    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            HeroSection(icon: nil, title: "Spending", showsIcon: false, primaryAmount: 284_000,
                        primaryCurrency: "KZT", subtitle: "September against August") {
                TrendBadge(direction: .up, changePercent: 12.4)
            }
            switch chart {
            case 0:
                HeroBarPair(previous: 252_000, current: 284_000, color: AppColors.Status.warning, currency: "KZT")
            case 1:
                HeroSparkline(dataPoints: Array(GallerySamples.months.suffix(8)), series: GallerySamples.distance,
                              markExtremes: true)
            default:
                HeroProportionBar(segments: GallerySamples.slices, currency: "KZT")
                    .screenPadding()
            }
        }
        .padding(.vertical, AppSpacing.lg)
        .padding(.bottom, AppSpacing.xxl)
    }
}

/// The hero where it lives: the top of a screen under an inline navigation bar.
private struct HeroBackgroundScreen: View {
    let color: Color
    let chart: Int

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                HeroBackgroundSample(chart: chart)
                    .heroBackground(color)
                VStack(spacing: AppSpacing.lg) {
                    ForEach(["August", "July", "June", "May"], id: \.self) { month in
                        Text(verbatim: month)
                            .font(AppTypography.bodyEmphasis)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .cardContentPadding()
                            .cardStyle()
                    }
                }
                .screenPadding()
                // The cards rise over the fading end of the gradient.
                .padding(.top, -AppSpacing.xxl)
            }
            .padding(.bottom, AppSpacing.lg)
        }
        .heroScrollEdge()
        .navigationTitle("Spending")
        .navigationBarTitleDisplayMode(.inline)
    }
}
