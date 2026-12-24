//
//  VoiceConversation.swift
//  DesignKit
//
//  A spoken conversation with the app's assistant, full screen (9.7.0): the creature in the
//  middle listens with its whole body, the screen's edges glow in its mood's colours, the
//  words being said appear under it, a stop orb at the foot. The microphone, recognition and
//  speech stay in the app; it passes the phase, the level and the words.
//

import SwiftUI
import DesignTokens
import DesignSupport

/// A voice conversation with the assistant, over the whole screen.
///
/// ```swift
/// .fullScreenCover(isPresented: $talking) {
///     VoiceConversation(
///         phase: voice.phase,
///         level: voice.level,
///         words: voice.phase == .speaking ? reply : voice.transcript,
///         onStop: { talking = false }
///     )
/// }
/// ```
///
/// While the person speaks the creature swells and ripples with their voice and the glow
/// widens; while the app works it out the creature thinks and the glow breathes; while it
/// answers the creature talks and the glow follows its own voice. Each new phase plays a soft
/// tick. Under Reduce Motion it all holds still, the words still change.
public struct VoiceConversation<Accessory: View>: View {
    /// What the conversation is doing.
    public enum Phase: Hashable, Sendable {
        /// The microphone is open: the person speaks.
        case listening
        /// What they said is being worked out.
        case thinking
        /// The assistant answers aloud.
        case speaking

        var mood: ParticleCreature.Mood {
            switch self {
            case .listening: .listening
            case .thinking: .thinking
            case .speaking: .answering
            }
        }

        var title: String {
            switch self {
            case .listening: String(localized: "voiceConversation.listening", defaultValue: "Listening")
            case .thinking: String(localized: "voiceConversation.thinking", defaultValue: "Thinking")
            case .speaking: String(localized: "voiceConversation.speaking", defaultValue: "Speaking")
            }
        }
    }

    let phase: Phase
    let level: Double?
    let words: String
    let creatureAccessories: [CreatureAccessory]
    let stopLabel: String
    let onStop: () -> Void
    let accessory: Accessory

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designKitMotion) private var designKitMotion
    @Environment(\.creatureBody) private var creatureBody
    @ScaledMetric(relativeTo: .largeTitle) private var creatureSize: CGFloat = VoiceConversationMetrics.creatureSize

    /// - Parameters:
    ///   - phase: listening, thinking or speaking.
    ///   - level: the voice's level, 0…1: the person's while listening, the assistant's while
    ///     speaking. `nil` breathes on its own.
    ///   - words: what is being said: the person's words as they are recognised, then the reply.
    ///     Empty shows the phase's name.
    ///   - creatureAccessories: what the creature wears, one in each place (9.22.0).
    ///   - stopLabel: the stop orb's VoiceOver label (key `common.stop`).
    ///   - onStop: ends the conversation.
    ///   - accessory: a row over the stop orb, for the app's own buttons (a keyboard, a mute).
    public init(
        phase: Phase,
        level: Double? = nil,
        words: String = "",
        creatureAccessories: [CreatureAccessory],
        stopLabel: String = String(localized: "common.stop", defaultValue: "Stop"),
        onStop: @escaping () -> Void,
        @ViewBuilder accessory: () -> Accessory
    ) {
        self.phase = phase
        self.level = level.map { min(max($0, 0), 1) }
        self.words = words
        self.creatureAccessories = creatureAccessories
        self.stopLabel = stopLabel
        self.onStop = onStop
        self.accessory = accessory()
    }

    /// The creature wears one thing, or nothing.
    public init(
        phase: Phase,
        level: Double? = nil,
        words: String = "",
        creatureAccessory: CreatureAccessory? = nil,
        stopLabel: String = String(localized: "common.stop", defaultValue: "Stop"),
        onStop: @escaping () -> Void,
        @ViewBuilder accessory: () -> Accessory
    ) {
        self.init(phase: phase, level: level, words: words, creatureAccessories: creatureAccessory.map { [$0] } ?? [],
                  stopLabel: stopLabel, onStop: onStop, accessory: accessory)
    }

    private var moves: Bool { designKitMotion && !reduceMotion }
    private var colors: [Color] { ParticleCreature.glowColors(phase.mood, body: creatureBody) }

    /// How much the creature swells with the voice: up to 12 % at full level.
    private var swell: CGFloat {
        guard moves, phase != .thinking, let level else { return 1 }
        return 1 + CGFloat(level) * VoiceConversationMetrics.swell
    }

    public var body: some View {
        ZStack {
            AuroraBackground(colors: colors, intensity: VoiceConversationMetrics.auroraIntensity)
                .ignoresSafeArea()
            EdgeGlow(level: phase == .thinking ? nil : level, colors: colors)
                .ignoresSafeArea()
                .id(phase)
                .transition(.opacity)

            VStack(spacing: AppSpacing.xl) {
                Spacer(minLength: AppSpacing.xl)
                ParticleCreature(
                    mood: phase.mood,
                    level: phase == .listening ? level : nil,
                    accessories: creatureAccessories
                )
                .frame(width: creatureSize, height: creatureSize)
                .scaleEffect(swell)
                .animation(moves ? AppAnimation.gentleSpring : nil, value: swell)
                .accessibilityHidden(true)

                wordsView
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, AppSpacing.xl)

                Spacer(minLength: AppSpacing.xl)

                accessory
                VoiceOrbButton(level: phase == .thinking ? nil : level, accessibilityLabel: stopLabel, action: onStop)
                    .padding(.bottom, AppSpacing.lg)
            }
        }
        .animation(moves ? AppAnimation.contentSpring : nil, value: phase)
        .hapticCue(.tick, trigger: phase)
    }

    private var wordsView: some View {
        let shown = words.isEmpty ? phase.title : words
        return Text(shown)
            .font(words.isEmpty ? AppTypography.h3 : AppTypography.h2)
            .foregroundStyle(words.isEmpty || phase == .listening ? AppColors.Text.secondary : AppColors.Text.primary)
            .multilineTextAlignment(.center)
            .lineLimit(VoiceConversationMetrics.wordLines)
            .truncationMode(.head)
            .minimumScaleFactor(0.8)
            .contentTransition(moves ? .opacity : .identity)
            .animation(moves ? AppAnimation.fastAnimation : nil, value: shown)
            .accessibilityLabel(words.isEmpty ? phase.title : "\(phase.title): \(words)")
            .accessibilityAddTraits(.updatesFrequently)
    }
}

extension VoiceConversation where Accessory == EmptyView {
    /// A conversation with only the stop orb at the foot.
    public init(
        phase: Phase,
        level: Double? = nil,
        words: String = "",
        creatureAccessory: CreatureAccessory? = nil,
        stopLabel: String = String(localized: "common.stop", defaultValue: "Stop"),
        onStop: @escaping () -> Void
    ) {
        self.init(phase: phase, level: level, words: words, creatureAccessory: creatureAccessory,
                  stopLabel: stopLabel, onStop: onStop) { EmptyView() }
    }

    /// With only the stop orb at the foot, the creature in several things (9.22.0).
    public init(
        phase: Phase,
        level: Double? = nil,
        words: String = "",
        creatureAccessories: [CreatureAccessory],
        stopLabel: String = String(localized: "common.stop", defaultValue: "Stop"),
        onStop: @escaping () -> Void
    ) {
        self.init(phase: phase, level: level, words: words, creatureAccessories: creatureAccessories,
                  stopLabel: stopLabel, onStop: onStop) { EmptyView() }
    }
}

public enum VoiceConversationMetrics {
    /// The creature's side at the default text size; it grows with Dynamic Type.
    public static let creatureSize: CGFloat = 220
    static let swell: CGFloat = 0.12
    static let auroraIntensity: Double = 0.45
    /// The words keep their last lines; older ones scroll off the top.
    static let wordLines = 4
}

// MARK: - Skeleton

/// A voice conversation while it opens: a grey disc for the creature, two lines of words, the
/// stop orb's circle.
public struct VoiceConversationSkeleton: View {
    @ScaledMetric(relativeTo: .largeTitle) private var creatureSize: CGFloat = VoiceConversationMetrics.creatureSize

    public init() {}

    public var body: some View {
        VStack(spacing: AppSpacing.xl) {
            Spacer(minLength: AppSpacing.xl)
            Skeleton.circle(creatureSize * 0.7)
                .frame(width: creatureSize, height: creatureSize)
            VStack(spacing: AppSpacing.sm) {
                SkeletonText(AppTypography.h2, width: 220)
                SkeletonText(AppTypography.h2, width: 160)
            }
            Spacer(minLength: AppSpacing.xl)
            Skeleton.circle(VoiceOrbButton.restingDiameter)
                .frame(width: VoiceOrbButton.size, height: VoiceOrbButton.size)
                .padding(.bottom, AppSpacing.lg)
        }
        .frame(maxWidth: .infinity)
        .shimmer()
        .skeletonLoadingLabel()
    }
}
