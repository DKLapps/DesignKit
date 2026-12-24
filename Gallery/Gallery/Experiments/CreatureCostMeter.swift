//
//  CreatureCostMeter.swift
//  DesignKit Gallery
//
//  What a body of `ParticleCreature` costs (CreatureCostScreen). A meter the package's frames fill
//  (`CreatureGlassMeter`), a reading of it every second (frames, the GPU's and the processor's time, heat, battery), and a run of a few
//  minutes that sums the readings up in words to copy.
//

import SwiftUI
import UIKit
@_spi(Gallery) import DesignComponents

/// What the frames of the last second took. Filled from the main thread and Metal's.
final class CreatureMeter: @unchecked Sendable {
    private let lock = NSLock()
    private var gpu: [Double] = []
    private var wear: [Double] = []

    /// A frame the GPU finished, seconds.
    func add(gpu seconds: Double) {
        lock.lock()
        gpu.append(seconds)
        lock.unlock()
    }

    /// What it wears in a frame, seconds.
    func add(wear seconds: Double) {
        lock.lock()
        wear.append(seconds)
        lock.unlock()
    }

    /// Everything since the last call: the bodies' frames, and those of what they wear.
    func take() -> (gpu: [Double], wear: [Double]) {
        lock.lock()
        defer { lock.unlock() }
        let taken = (gpu, wear)
        gpu.removeAll(keepingCapacity: true)
        wear.removeAll(keepingCapacity: true)
        return taken
    }
}

struct CreatureReading {
    /// Frames drawn a second.
    var frames: Double = 0
    /// Ticks of the screen that came late, a share of all.
    var late: Double = 0
    /// The GPU's milliseconds a frame: the average, and what 95 of 100 frames stay under.
    /// `nil` for the sphere of particles, which draws through SwiftUI.
    var gpu: Double?
    var gpuPeak: Double?
    /// The same for what it wears, on top of the body's; `nil` when it wears nothing.
    var wear: Double?
    /// The app's use of the processor: 100 is one core.
    var processor: Double = 0
    var heat = ProcessInfo.ThermalState.nominal
    var battery: Double = 0
}

extension ProcessInfo.ThermalState {
    var word: String {
        switch self {
        case .nominal: return "Normal"
        case .fair: return "Warm"
        case .serious: return "Hot"
        case .critical: return "Too hot"
        @unknown default: return "?"
        }
    }
}

struct CreatureRunResult: Identifiable {
    let id = UUID()
    let subject: String
    let settings: String
    let seconds: Int
    let frames: Double
    let worstFrames: Double
    let late: Double
    let gpu: Double?
    let gpuPeak: Double?
    let wear: Double?
    let processor: Double
    let heatBefore: ProcessInfo.ThermalState
    let heatAfter: ProcessInfo.ThermalState
    let batteryBefore: Double
    let batteryAfter: Double
    let wasCharging: Bool
    let lowPower: Bool

    var time: String { "\(seconds / 60):" + String(format: "%02d", seconds % 60) }

    struct Line: Identifiable {
        let name: String
        let value: String
        var id: String { name }
    }

    var lines: [Line] {
        var all: [Line] = []
        if gpu != nil {
            all.append(Line(name: "Frames a second", value: "\(Self.one(frames)), worst second \(Self.one(worstFrames))"))
        }
        all.append(Line(name: "Late frames", value: "\(Self.one(late * 100)) %"))
        if let gpu, let gpuPeak {
            all.append(Line(name: "GPU a frame", value: "\(Self.one(gpu)) ms, 95 % under \(Self.one(gpuPeak)) ms"))
        }
        if let wear {
            all.append(Line(name: "GPU for what it wears", value: "\(Self.one(wear)) ms a frame"))
        }
        all.append(Line(name: "Processor", value: "\(Int(processor.rounded())) % of a core"))
        all.append(Line(name: "Heat", value: "\(heatBefore.word) → \(heatAfter.word)"))
        let drop = Int(((batteryBefore - batteryAfter) * 100).rounded())
        all.append(Line(name: "Battery", value: wasCharging ? "charging, not measured" : "−\(drop) %"))
        return all
    }

    var text: String {
        let device = UIDevice.current
        var name = utsname()
        uname(&name)
        let model = withUnsafeBytes(of: &name.machine) { bytes in
            String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
        }
        let head = "\(subject), \(time) on \(model), iOS \(device.systemVersion)" + (lowPower ? ", Low Power Mode" : "")
        let rows = lines.map { "\($0.name): \($0.value)" }
        return ([head, settings] + rows).filter { !$0.isEmpty }.joined(separator: "\n")
    }

    static func one(_ value: Double) -> String { String(format: "%.1f", value) }
}

/// Reads the meter every second, and does the run.
@MainActor
@Observable
final class CreatureWatch {
    private(set) var reading = CreatureReading()
    private(set) var results: [CreatureRunResult] = []
    /// Seconds of the run gone, `nil` when there is none.
    private(set) var elapsed: Int?
    private(set) var length = 0
    /// The step of the run's show: a mood every six seconds, a coin now and then.
    private(set) var act = 0

    @ObservationIgnored let meter = CreatureMeter()
    @ObservationIgnored private var link: CADisplayLink?
    @ObservationIgnored private var ticks = 0
    @ObservationIgnored private var lateTicks = 0
    @ObservationIgnored private var lastTick: CFTimeInterval = 0
    @ObservationIgnored private var lastRead: CFTimeInterval = 0
    @ObservationIgnored private var lastWork: Double = 0
    @ObservationIgnored private var readings: [CreatureReading] = []
    @ObservationIgnored private var subject = ""
    @ObservationIgnored private var settings = ""
    @ObservationIgnored private var wasCharging = false
    /// Whether what is on screen draws through the meter; the sphere of particles does not.
    @ObservationIgnored var countsGlass = true

    var isRunning: Bool { elapsed != nil }

    func start() {
        guard link == nil else { return }
        UIDevice.current.isBatteryMonitoringEnabled = true
        lastWork = Self.work()
        lastRead = CACurrentMediaTime()
        _ = meter.take()
        CreatureGlassMeter.onFrame = { [meter] in meter.add(gpu: $0) }
        CreatureGlassMeter.onWear = { [meter] in meter.add(wear: $0) }
        let link = CADisplayLink(target: CreatureTick(self), selector: #selector(CreatureTick.tick(_:)))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 60, preferred: 60)
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
        CreatureGlassMeter.onFrame = nil
        CreatureGlassMeter.onWear = nil
        cancelRun()
        UIDevice.current.isBatteryMonitoringEnabled = false
    }

    func run(minutes: Int, subject: String, settings: String) {
        self.subject = subject
        self.settings = settings
        length = minutes * 60
        readings = []
        act = 0
        wasCharging = Self.isCharging
        elapsed = 0
        // The screen stays on while it runs.
        UIApplication.shared.isIdleTimerDisabled = true
    }

    func cancelRun() {
        elapsed = nil
        UIApplication.shared.isIdleTimerDisabled = false
    }

    fileprivate func tick(_ now: CFTimeInterval) {
        if lastTick > 0, now - lastTick > 1.5 / 60 { lateTicks += 1 }
        lastTick = now
        ticks += 1
        if now - lastRead >= 1 { read(now) }
    }

    private func read(_ now: CFTimeInterval) {
        let span = now - lastRead
        let (taken, worn) = meter.take()
        let work = Self.work()
        var next = CreatureReading()
        next.frames = countsGlass ? Double(taken.count) / span : 0
        next.late = Double(lateTicks) / Double(max(ticks, 1))
        if countsGlass, !taken.isEmpty {
            let sorted = taken.sorted()
            next.gpu = taken.reduce(0, +) / Double(taken.count) * 1000
            next.gpuPeak = sorted[min(sorted.count - 1, sorted.count * 95 / 100)] * 1000
        }
        if countsGlass, !worn.isEmpty { next.wear = worn.reduce(0, +) / Double(worn.count) * 1000 }
        next.processor = (work - lastWork) / span * 100
        next.heat = ProcessInfo.processInfo.thermalState
        next.battery = Double(UIDevice.current.batteryLevel)
        reading = next
        ticks = 0
        lateTicks = 0
        lastRead = now
        lastWork = work

        guard let elapsed else { return }
        readings.append(next)
        if Self.isCharging { wasCharging = true }
        if elapsed + 1 >= length {
            finish()
        } else {
            self.elapsed = elapsed + 1
            act = (elapsed + 1) / 6
        }
    }

    private func finish() {
        // The first two seconds are the screen settling.
        let counted = Array(readings.dropFirst(2))
        cancelRun()
        guard let first = readings.first, let last = readings.last, !counted.isEmpty else { return }
        func average(_ value: (CreatureReading) -> Double) -> Double {
            counted.map(value).reduce(0, +) / Double(counted.count)
        }
        let hasGPU = counted.contains { $0.gpu != nil }
        results.insert(CreatureRunResult(
            subject: subject,
            settings: settings,
            seconds: readings.count,
            frames: average(\.frames),
            worstFrames: counted.map(\.frames).min() ?? 0,
            late: average(\.late),
            gpu: hasGPU ? average { $0.gpu ?? 0 } : nil,
            gpuPeak: hasGPU ? counted.compactMap(\.gpuPeak).max() : nil,
            wear: counted.contains { $0.wear != nil } ? average { $0.wear ?? 0 } : nil,
            processor: average(\.processor),
            heatBefore: first.heat,
            heatAfter: last.heat,
            batteryBefore: first.battery,
            batteryAfter: last.battery,
            wasCharging: wasCharging,
            lowPower: ProcessInfo.processInfo.isLowPowerModeEnabled
        ), at: 0)
    }

    private static var isCharging: Bool {
        let state = UIDevice.current.batteryState
        return state == .charging || state == .full
    }

    /// The processor time the app has used, seconds.
    private static func work() -> Double {
        var usage = rusage()
        getrusage(RUSAGE_SELF, &usage)
        func seconds(_ time: timeval) -> Double { Double(time.tv_sec) + Double(time.tv_usec) / 1_000_000 }
        return seconds(usage.ru_utime) + seconds(usage.ru_stime)
    }
}

/// A display link holds its target: this one holds the watch weakly.
@MainActor
private final class CreatureTick: NSObject {
    private weak var watch: CreatureWatch?

    init(_ watch: CreatureWatch) {
        self.watch = watch
    }

    @objc func tick(_ link: CADisplayLink) {
        guard let watch else {
            link.invalidate()
            return
        }
        watch.tick(link.timestamp)
    }
}
