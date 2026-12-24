//
//  CreatureCostScreen.swift
//  DesignKit Gallery
//
//  The bodies of `ParticleCreature` side by side, and what each costs on the phone in the hand:
//  frames a second, the GPU's time a frame, the processor, heat, battery, and a run of a few
//  minutes that goes through every mood. How the component is used: Media, ParticleCreature.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct CreatureCostScreen: View {
    static let title = "Bodies and their cost"

    private enum Page: Hashable { case system, light, dark }

    @Environment(\.colorScheme) private var systemScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var creature = CreatureBody.drop
    @State private var comparesParticles = false
    @State private var page = Page.system
    @State private var mood = 0
    @State private var gesture: CreatureGesture = .coin("₸")
    @State private var played = 0
    @State private var minutes = 5
    @State private var outfit = 0
    @State private var watch = CreatureWatch()

    private static let stageHeight: CGFloat = 300

    static let moods: [(name: String, mood: ParticleCreature.Mood)] = [
        ("Idle", .idle), ("Listening", .listening), ("Thinking", .thinking), ("Answering", .answering),
        ("Working", .working(progress: 0.6)), ("Searching", .searching), ("Calculating", .calculating),
        ("Connecting", .connecting), ("Writing", .writing), ("Happy", .happy), ("Celebrating", .celebrating),
        ("Surprised", .surprised), ("Love", .love), ("Proud", .proud), ("Wink", .wink), ("Confused", .confused),
        ("Determined", .determined), ("Worried", .worried), ("Sad", .sad), ("Sleepy", .sleepy),
        ("Asleep", .asleep), ("Glyph ₸", .glyph("₸")),
    ]

    /// What it wears: nothing, the heaviest one of before 9.22.0, outfits of two to five things.
    private static let outfits: [(name: String, things: [CreatureAccessory])] = [
        ("Nothing on", []), ("Beanie", [.beanie]), ("Beanie, scarf", [.beanie, .scarf]),
        ("Top hat, stars, bow tie", [.topHat, .starGlasses, .bowTie]),
        ("Cap, glasses, bow tie, piggy bank", [.scholarCap, .glasses, .bowTie, .piggyBank]),
        ("Crown, sunglasses, cape", [.crown, .sunglasses, .cape]),
        ("All five places", [.crown, .sunglasses, .scarf, .cape, .piggyBank]),
    ]

    private static let gestures: [(name: String, gesture: CreatureGesture)] = [
        ("Coin", .coin("₸")), ("Nod", .nod), ("Shake", .shake), ("Hop", .hop), ("Shrug", .shrug), ("Flinch", .flinch),
        ("Perk", .perk), ("Wave", .wave), ("Point", .point(.trailing)),
    ]

    private var scheme: ColorScheme {
        switch page {
        case .system: return systemScheme
        case .light: return .light
        case .dark: return .dark
        }
    }

    /// The run's show: every mood in turn.
    private var shownMood: ParticleCreature.Mood {
        Self.moods[watch.isRunning ? watch.act % Self.moods.count : mood].mood
    }

    var body: some View {
        VStack(spacing: 0) {
            stage
                .environment(\.colorScheme, scheme)
            ScrollView {
                VStack(spacing: AppSpacing.xl) {
                    if watch.isRunning { running } else { controls }
                    cost
                    ForEach(watch.results) { result in
                        resultCard(result)
                    }
                    if !watch.isRunning { sizes }
                }
                .screenPadding()
                .padding(.vertical, AppSpacing.lg)
                .readableWidth()
            }
        }
        .background(AppColors.Background.page)
        .navigationTitle(Self.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { watch.start() }
        .onDisappear { watch.stop() }
        .onChange(of: creature, initial: true) { watch.countsGlass = creature != .particles }
    }

    // MARK: The stage

    private var stage: some View {
        HStack(spacing: 0) {
            figure(creature)
            if comparesParticles, !watch.isRunning { figure(.particles) }
        }
        .frame(height: Self.stageHeight)
        .frame(maxWidth: .infinity)
        .background(AppColors.Background.page)
    }

    private func figure(_ body: CreatureBody) -> some View {
        ParticleCreature(mood: shownMood, isInteractive: true, accessories: Self.outfits[outfit].things)
            .creatureGesture(gesture, trigger: played, haptic: true)
            .creatureBody(body)
            .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: .infinity)
    }

    // MARK: Controls

    private var controls: some View {
        VStack(spacing: AppSpacing.lg) {
            ChipPicker(options: CreatureBody.allCases,
                       selection: Binding(get: { creature }, set: { creature = $0 ?? .drop })) { $0.rawValue.capitalized }
            ChipPicker(options: Array(Self.moods.indices),
                       selection: Binding(get: { mood }, set: { mood = $0 ?? 0 })) { Self.moods[$0].name }
            ChipPicker(options: Array(Self.outfits.indices),
                       selection: Binding(get: { outfit }, set: { outfit = $0 ?? 0 })) { Self.outfits[$0].name }
            FormSection(footer: "Tap it, hold a finger on it, turn it. Three quick taps make it dizzy.") {
                UniversalRow("Gesture", icon: "hand.wave", accessory: .menu($gesture, options: Self.gestures.map {
                    (label: $0.name, value: $0.gesture)
                }))
                UniversalRow("Play the gesture", icon: "play.fill", accessory: .action { played += 1 })
                UniversalRow("Beside the sphere of particles", icon: "circle.dotted", accessory: .toggle($comparesParticles))
                UniversalRow("Page", icon: "circle.lefthalf.filled", accessory: .menu($page, options: [
                    (label: "System", value: Page.system),
                    (label: "Light", value: Page.light),
                    (label: "Dark", value: Page.dark),
                ]))
                if reduceMotion {
                    UniversalRow("Reduce Motion is on", icon: "figure.walk", hint: "The body stands still.")
                }
            }
        }
    }

    // MARK: What it costs

    private var cost: some View {
        FormSection(header: "Now", footer: costNote) {
            if watch.countsGlass {
                UniversalRow("Frames a second", accessory: .info(CreatureRunResult.one(watch.reading.frames)))
            }
            if let gpu = watch.reading.gpu, let peak = watch.reading.gpuPeak {
                UniversalRow("GPU a frame", accessory: .info("\(CreatureRunResult.one(gpu)) ms, 95 % under \(CreatureRunResult.one(peak))"))
            }
            if let wear = watch.reading.wear {
                UniversalRow("GPU for what it wears", accessory: .info("\(CreatureRunResult.one(wear)) ms a frame"))
            }
            UniversalRow("Processor", accessory: .info("\(Int(watch.reading.processor.rounded())) % of a core"))
            UniversalRow("Heat", accessory: .info(watch.reading.heat.word))
            UniversalRow("Battery", accessory: .info(battery))
            if !watch.isRunning {
                UniversalRow("Length of the run", accessory: .menu($minutes, options: [
                    (label: "1 min", value: 1), (label: "3 min", value: 3), (label: "5 min", value: 5),
                    (label: "10 min", value: 10),
                ]))
                UniversalRow("Start the run", icon: "timer", accessory: .action { startRun() })
            }
        }
    }

    private var battery: String {
        watch.reading.battery < 0 ? "Not known here" : "\(Int((watch.reading.battery * 100).rounded())) %"
    }

    private var costNote: String {
        "It is drawn 30 times a second at rest and 60 while something happens. The run shows every mood in turn: unplug the phone, start it for a body, then for the sphere of particles or for an outfit, and compare. The screen's own meter costs a little too."
    }

    private func startRun() {
        watch.run(minutes: minutes, subject: creature.rawValue.capitalized, settings: outfit == 0 ? "" : Self.outfits[outfit].name)
    }

    private var running: some View {
        let elapsed = watch.elapsed ?? 0
        return VStack(spacing: AppSpacing.md) {
            LinearProgressBar(value: Double(elapsed) / Double(max(watch.length, 1)))
            Text(verbatim: "\(elapsed / 60):\(String(format: "%02d", elapsed % 60)) of \(watch.length / 60) min")
                .font(AppTypography.bodySmall)
                .monospacedDigit()
                .foregroundStyle(AppColors.Text.secondary)
            DSButton("Stop", appearance: .secondary) { watch.cancelRun() }
        }
    }

    private func resultCard(_ result: CreatureRunResult) -> some View {
        FormSection(header: "\(result.subject), \(result.time)") {
            ForEach(result.lines) { line in
                UniversalRow(line.name, accessory: .info(line.value))
            }
            UniversalRow("Copy the numbers", icon: "doc.on.doc", accessory: .action {
                UIPasteboard.general.string = result.text
            })
        }
    }

    // MARK: The sizes the apps use

    private var sizes: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            SectionHeader("In the apps' sizes")
            HStack(spacing: AppSpacing.lg) {
                ForEach([64, 48, 32, 24], id: \.self) { side in
                    ParticleCreature(mood: shownMood, style: .compact)
                        .creatureBody(creature)
                        .frame(width: CGFloat(side), height: CGFloat(side))
                }
                CreatureGlyph(body: creature)
                    .fill(AppColors.accent)
                    .frame(width: 26, height: 26)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AppSpacing.lg)
            .background(AppColors.Background.page)
            .environment(\.colorScheme, scheme)
        }
    }
}
