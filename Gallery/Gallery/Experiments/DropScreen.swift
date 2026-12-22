//
//  DropScreen.swift
//  DesignKit Gallery
//
//  An experiment, not a component: Ten as a drop of glass with today's eyes, drawn in Metal, and
//  its skins: an aquarium, a slime, a flame. Here
//  to be looked at and touched on a phone beside today's `ParticleCreature`, and to measure what
//  it costs before anything of it goes into DesignKit. Nothing here is in the package.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct DropScreen: View {
    static let title = "Glass Ten"

    private enum Subject: Hashable { case drop, both, today }
    private enum Page: Hashable { case system, light, dark }

    @Environment(\.colorScheme) private var systemScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var skin = DropSkin.drop
    @State private var subject = Subject.drop
    @State private var page = Page.system
    @State private var mood = DropMood.idle
    @State private var coins = 0
    @State private var quality = DropQuality()
    @State private var minutes = 5
    @State private var watch = DropWatch()

    private static let stageHeight: CGFloat = 300

    private var scheme: ColorScheme {
        switch page {
        case .system: return systemScheme
        case .light: return .light
        case .dark: return .dark
        }
    }

    /// The run's show: every mood in turn, the coin as the last act.
    private var shownMood: DropMood {
        guard watch.isRunning else { return mood }
        let all = DropMood.offered
        let act = watch.act % (all.count + 1)
        return act < all.count ? all[act] : .idle
    }

    private var shownCoins: Int {
        guard watch.isRunning else { return coins }
        return coins + (watch.act + 1) / (DropMood.offered.count + 1)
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
                    if !watch.isRunning {
                        sizes
                        savings
                    }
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
        .onChange(of: subject, initial: true) { watch.countsGlass = subject != .today }
    }

    // MARK: The stage

    private var stage: some View {
        HStack(spacing: 0) {
            if subject != .today {
                DropView(skin: skin, mood: shownMood, coins: shownCoins, quality: quality, meter: watch.meter)
                    .id(skin)
                    .frame(height: figureHeight)
                    .accessibilityLabel("\(skin.title), \(shownMood.title)")
            }
            if subject != .drop {
                // The same sphere: it takes 0.336 of today's square, 0.29 of the glass's height.
                let side = figureHeight * DropModel.radius(in: 1) / 0.336
                ParticleCreature(mood: shownMood.today, isInteractive: true)
                    .frame(width: side, height: side)
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(height: Self.stageHeight)
        .frame(maxWidth: .infinity)
        .background(AppColors.Background.page)
    }

    private var figureHeight: CGFloat { subject == .both ? 230 : Self.stageHeight }

    // MARK: Controls

    private var controls: some View {
        VStack(spacing: AppSpacing.lg) {
            SegmentedPicker(title: "Body", selection: $skin, options: DropSkin.allCases.map { (label: $0.title, value: $0) })
            SegmentedPicker(title: "What to show", selection: $subject, options: [
                (label: "New", value: Subject.drop),
                (label: "Both", value: Subject.both),
                (label: "Today", value: Subject.today),
            ])
            ChipPicker(options: DropMood.offered,
                       selection: Binding(get: { mood }, set: { mood = $0 ?? .idle })) { $0.title }
            FormSection(footer: "Tap it, hold a finger on it, turn it. Three quick taps make it dizzy.") {
                UniversalRow("Give it a coin", icon: "tengesign.circle", accessory: .action { coins += 1 })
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
            UniversalRow("Frames a second", accessory: .info(DropRunResult.one(watch.reading.frames)))
            if let gpu = watch.reading.gpu, let peak = watch.reading.gpuPeak {
                UniversalRow("GPU a frame", accessory: .info("\(DropRunResult.one(gpu)) ms, 95 % under \(DropRunResult.one(peak))"))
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
        "A frame has 16.7 ms at 60 a second. The run shows every mood in turn: unplug the phone, start it for a body, then for today's Ten, and compare. iOS tells the battery in coarse steps, so only a long run shows it."
    }

    private func startRun() {
        if subject == .both { subject = .drop }
        let isGlass = subject == .drop
        watch.run(minutes: minutes, subject: isGlass ? skin.title : "Today's Ten",
                  settings: isGlass ? quality.summary(for: skin) : "")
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

    private func resultCard(_ result: DropRunResult) -> some View {
        FormSection(header: "\(result.subject), \(result.time)", footer: result.settings) {
            ForEach(result.lines) { line in
                UniversalRow(line.name, accessory: .info(line.value))
            }
            UniversalRow("Copy the numbers", icon: "doc.on.doc", accessory: .action {
                UIPasteboard.general.string = result.text
            })
        }
    }

    // MARK: The sizes the app uses

    private var sizes: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            SectionHeader("In the app's sizes")
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                HStack(spacing: AppSpacing.lg) {
                    ForEach([64, 48, 24], id: \.self) { DropAvatar(skin: skin, mood: mood, side: CGFloat($0)) }
                    Text(skin.title).font(AppTypography.bodySmall)
                }
                HStack(spacing: AppSpacing.lg) {
                    ForEach([64, 48, 24], id: \.self) {
                        ParticleCreature(mood: mood.today, style: .compact)
                            .frame(width: CGFloat($0), height: CGFloat($0))
                    }
                    Text("Today").font(AppTypography.bodySmall)
                }
            }
            .foregroundStyle(AppColors.Text.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(AppSpacing.lg)
            .background(AppColors.Background.page)
            .environment(\.colorScheme, scheme)
            Text("Small, the body is a still picture: it costs nothing while it stands there.")
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.Text.secondary)
        }
    }

    // MARK: Cheaper

    private var savings: some View {
        FormSection(header: "Make it cheaper", footer: "Look whether you see the difference. The eyes stay sharp at any resolution.") {
            UniversalRow("Resolution of the body", accessory: .menu($quality.resolution, options: [
                (label: "3x, the screen's", value: 3.0), (label: "2x", value: 2.0), (label: "1.5x", value: 1.5),
                (label: "1x", value: 1.0),
            ]))
            if skin == .drop {
                UniversalRow("Rainbow edge", accessory: .toggle($quality.splitsLight))
            }
            UniversalRow("Swarm", accessory: .menu($quality.swarm, options: [
                (label: "Whole", value: 1.0), (label: "Half", value: 0.5), (label: "A quarter", value: 0.25),
            ]))
            UniversalRow("30 frames at rest", accessory: .toggle($quality.restsAt30))
        }
    }
}

extension DropMood {
    /// The same mood of today's creature.
    var today: ParticleCreature.Mood {
        switch self {
        case .idle: return .idle
        case .listening: return .listening
        case .thinking: return .thinking
        case .answering: return .answering
        case .happy: return .happy
        case .celebrating: return .celebrating
        case .surprised, .dizzy: return .surprised
        case .love: return .love
        case .proud: return .proud
        case .worried: return .worried
        case .sad: return .sad
        case .asleep: return .asleep
        case .glyph: return .glyph("₸")
        }
    }
}
