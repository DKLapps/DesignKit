//
//  TrophyRenderingBenchmark.swift
//  Gallery
//
//  "Measure 3D" (2026-12-17; 3D only since 2026-12-20): the UnlockMedal and TrophyCup pages
//  measure the live 3D object (Metal) on the device it runs on. The live object runs twice, alone on
//  the stage, through its spin in (how long its scene takes to build, the first time and again,
//  once its meshes and light are kept); then a shelf of six still pictures. Each run gives the
//  frames the screen got and the ones it missed, the longest frame, the app's CPU and how much
//  memory it added.
//

import SwiftUI
import QuartzCore
import Darwin
import DesignTokens
import DesignComponents

struct TrophyRenderingBenchmark: View {
    enum Subject {
        case medal, cup
    }

    let subject: Subject
    let tier: UnlockMedal.Tier
    let systemImage: String?

    struct Run: Identifiable {
        let id = UUID()
        let title: String
        /// Milliseconds from the start of building the 3D scene to it being ready; for the
        /// shelf, the last still picture's render.
        let load: Double?
        /// Milliseconds from the object being put on the screen to the 3D scene being ready.
        let appears: Double?
        let fps: Double
        /// The longest gap between two frames, in milliseconds: a hitch you feel as a freeze.
        let longest: Double
        let hitches: Int
        /// The app's CPU over the run, in percent of one core.
        let cpu: Double
        /// What the app's memory grew by, in megabytes.
        let memory: Double
        let triangles: Int?
    }

    @Environment(\.dismiss) private var dismiss
    enum Mode: Equatable {
        case live, shelf
    }

    @State private var showing: Mode?
    @State private var round = 0
    @State private var runs: [Run] = []
    @State private var isRunning = false
    @State private var status = "The live object runs alone through its spin in twice, then a shelf of six still pictures, 2.5 seconds each."

    private static let window: Duration = .milliseconds(2500)
    /// Six symbols the shelf's pictures carry, each a picture of its own.
    private static let shelfSymbols = ["trophy.fill", "star.fill", "bolt.fill", "flag.fill", "flame.fill", "crown.fill"]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    stage
                    Text(status)
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.Text.secondary)
                }
                if !runs.isEmpty {
                    Section("Results") {
                        ForEach(runs) { run in
                            result(run)
                        }
                    }
                }
                Section("Package weight") {
                    Text("No files are added to the package. The 3D object's meshes, its metal and the studio it reflects are built in code when it first appears; it is drawn by DesignKit's own small Metal renderer, so an app grows only by this code and one shader (tens of kilobytes).")
                        .font(AppTypography.caption)
                }
            }
            .navigationTitle("Measure 3D")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(runs.isEmpty ? "Run" : "Run again") {
                        Task { await run() }
                    }
                    .disabled(isRunning)
                }
            }
        }
    }

    @ViewBuilder private var stage: some View {
        ZStack {
            switch showing {
            case .live:
                switch subject {
                case .medal:
                    UnlockMedal(systemImage: systemImage ?? "trophy.fill", tier: tier, size: 140)
                case .cup:
                    TrophyCup(systemImage: systemImage, tier: tier, size: 150)
                }
            case .shelf:
                Grid(horizontalSpacing: AppSpacing.md, verticalSpacing: AppSpacing.md) {
                    ForEach(0..<2, id: \.self) { row in
                        GridRow {
                            ForEach(0..<3, id: \.self) { column in
                                let tier = UnlockMedal.Tier.allCases[(row * 3 + column) % 4]
                                let symbol = Self.shelfSymbols[row * 3 + column]
                                switch subject {
                                case .medal:
                                    UnlockMedal(systemImage: symbol, tier: tier, size: 64, isLive: false)
                                case .cup:
                                    TrophyCup(systemImage: symbol, tier: tier, size: 72, isLive: false)
                                }
                            }
                        }
                    }
                }
            case nil:
                EmptyView()
            }
        }
        .id(round)
        .frame(maxWidth: .infinity)
        .frame(height: 260)
    }

    private func result(_ run: Run) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text(run.title)
                .font(AppTypography.bodyEmphasis)
            Grid(alignment: .leading, horizontalSpacing: AppSpacing.lg, verticalSpacing: AppSpacing.xxs) {
                GridRow {
                    figure("Build", run.load.map { String(format: "%.0f ms", $0) } ?? "none")
                    figure("Appears", run.appears.map { String(format: "%.0f ms", $0) } ?? "at once")
                    figure("Longest frame", String(format: "%.0f ms", run.longest))
                }
                GridRow {
                    figure("Frames", String(format: "%.0f fps", run.fps))
                    figure("Missed", "\(run.hitches)")
                    Color.clear.frame(height: 0)
                }
                GridRow {
                    figure("CPU", String(format: "%.0f %%", run.cpu))
                    figure("Memory", String(format: "%+.1f MB", run.memory))
                    figure("Triangles", run.triangles.map { "\($0)" } ?? "none")
                }
            }
        }
        .padding(.vertical, AppSpacing.xxs)
    }

    private func figure(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.Text.secondary)
            Text(value)
                .font(AppTypography.body.monospacedDigit())
        }
    }

    private static func milliseconds(_ duration: Duration) -> Double {
        Double(duration.components.seconds) * 1000 + Double(duration.components.attoseconds) / 1e15
    }

    @MainActor
    private func run() async {
        isRunning = true
        runs = []
        let plan: [(String, Mode)] = [("Live, first time", .live), ("Live, again", .live), ("Shelf of six pictures", .shelf)]
        for (title, mode) in plan {
            status = "Measuring: \(title)…"
            showing = nil
            try? await Task.sleep(for: .milliseconds(700))

            let memoryBefore = ProcessProbe.footprintMegabytes()
            let cpuBefore = ProcessProbe.cpuSeconds()
            let loadsBefore = TrophyModelStats.shared.loads
            let stillsBefore = TrophyModelStats.shared.stills
            let counter = FrameCounter()
            let started = ContinuousClock.now
            counter.start()
            round += 1
            showing = mode

            var load: Double?
            var appears: Double?
            var triangles: Int?
            if mode == .shelf {
                let deadline = started + .seconds(5)
                while TrophyModelStats.shared.stills < stillsBefore + 6, ContinuousClock.now < deadline {
                    try? await Task.sleep(for: .milliseconds(5))
                }
                if TrophyModelStats.shared.stills > stillsBefore, let duration = TrophyModelStats.shared.lastStill {
                    load = Self.milliseconds(duration)
                    appears = Self.milliseconds(ContinuousClock.now - started)
                }
            } else {
                let deadline = started + .seconds(5)
                while TrophyModelStats.shared.loads == loadsBefore, ContinuousClock.now < deadline {
                    try? await Task.sleep(for: .milliseconds(5))
                }
                if TrophyModelStats.shared.loads > loadsBefore, let duration = TrophyModelStats.shared.lastLoad {
                    load = Self.milliseconds(duration)
                    triangles = TrophyModelStats.shared.triangles
                    appears = Self.milliseconds(ContinuousClock.now - started)
                }
            }
            try? await Task.sleep(until: started + Self.window)
            counter.stop()

            let elapsed = ContinuousClock.now - started
            let seconds = Double(elapsed.components.seconds) + Double(elapsed.components.attoseconds) / 1e18
            runs.append(Run(
                title: title,
                load: load,
                appears: appears,
                fps: counter.fps,
                longest: counter.longestGap * 1000,
                hitches: counter.hitches,
                cpu: (ProcessProbe.cpuSeconds() - cpuBefore) / max(seconds, 0.001) * 100,
                memory: ProcessProbe.footprintMegabytes() - memoryBefore,
                triangles: triangles
            ))
        }
        showing = nil
        status = "Done. Run it again for a second reading: the first run builds what later ones keep, and pictures already rendered are kept."
        isRunning = false
    }
}

/// Counts the frames the screen draws and the ones it misses (a gap of more than one and a half
/// frames).
@MainActor
private final class FrameCounter: NSObject {
    private var link: CADisplayLink?
    private var last: CFTimeInterval?
    private var startTime: CFTimeInterval = 0
    private var endTime: CFTimeInterval = 0
    private(set) var frames = 0
    private(set) var hitches = 0
    /// The longest gap between two frames, in seconds.
    private(set) var longestGap: CFTimeInterval = 0

    var fps: Double {
        let duration = endTime - startTime
        return duration > 0 ? Double(frames) / duration : 0
    }

    func start() {
        let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        link.add(to: .main, forMode: .common)
        self.link = link
        startTime = CACurrentMediaTime()
    }

    func stop() {
        link?.invalidate()
        link = nil
        endTime = CACurrentMediaTime()
    }

    @objc private func tick(_ link: CADisplayLink) {
        if let last {
            let expected = max(link.targetTimestamp - link.timestamp, 1.0 / 120)
            longestGap = max(longestGap, link.timestamp - last)
            if link.timestamp - last > expected * 1.5 {
                hitches += 1
            }
        }
        last = link.timestamp
        frames += 1
    }
}

/// The app's own memory and CPU time.
private enum ProcessProbe {
    /// The memory the system counts against the app (`phys_footprint`), in megabytes.
    static func footprintMegabytes() -> Double {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return 0 }
        return Double(info.phys_footprint) / 1_048_576
    }

    /// CPU time the app has used on all its threads, in seconds.
    static func cpuSeconds() -> Double {
        Double(clock_gettime_nsec_np(CLOCK_PROCESS_CPUTIME_ID)) / 1e9
    }
}
