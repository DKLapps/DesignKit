//
//  SnapshotSupport.swift
//  DesignKit Gallery snapshot tests
//
//  Renders a component in a real window of the Gallery app (the test host), so Liquid
//  Glass, materials and UIKit-backed controls draw as on a device, and compares the image
//  with the reference PNG in __Snapshots__ (swift-snapshot-testing).
//
//  How to record / update references: docs/snapshots.md.
//

import SwiftUI
import UIKit
import Testing
import SnapshotTesting
import DesignTokens
@testable import DesignComponents

/// The ways a component is drawn. Every snapshot test picks a subset.
enum SnapshotAppearance: String, CaseIterable {
    /// Light, default text size.
    case light
    /// Dark, default text size.
    case dark
    /// Light, accessibility text size (AX2): catches truncation and clipping.
    case largeText

    var colorScheme: ColorScheme { self == .dark ? .dark : .light }
    var interfaceStyle: UIUserInterfaceStyle { self == .dark ? .dark : .light }
    var dynamicTypeSize: DynamicTypeSize { self == .largeText ? .accessibility2 : .large }
}

/// Light and dark: what every component snapshot covers.
let lightAndDark: [SnapshotAppearance] = [.light, .dark]

/// Money in and a transfer for the money components' snapshots, as Tenra defines them in its
/// DesignKitBridge (DesignKit has no finance colours since 8.21.0). Same values as before, so
/// the references do not change.
enum SampleColors {
    static let income = Color(red: 0.13, green: 0.70, blue: 0.37)
    static let transfer = Color(red: 0.0, green: 0.75, blue: 0.85)
}

/// Root suite: snapshots run one at a time (each one shows its own window).
@MainActor
@Suite(.serialized)
struct ComponentSnapshots {}

/// Renders `view` at `width` points and asserts it matches the reference images, one per
/// appearance (`<test>.light.png`, `<test>.dark.png`, `<test>.largeText.png`).
///
/// The view sits on `AppColors.Background.page` with `AppSpacing.lg` around it, animations off; the PNG
/// is the view's own frame.
///
/// - Parameter named: Tells several snapshots of one test apart (`<test>.<named>-<appearance>.png`).
///   Give each Liquid Glass card its own snapshot: glass reflects a card next to it, and whether
///   that reflection shows varies from run to run (docs/snapshots.md).
/// - Parameter precision: The share of pixels that must match; more for small things on a large page.
/// - Parameter symbols: The symbol set the view draws with. Phosphor by default, as every app
///   draws it since 9.0.0; `.apple` for a view that should show SF Symbols.
@MainActor
func assertComponentSnapshot<V: View>(
    _ view: V,
    named: String? = nil,
    width: CGFloat = 360,
    appearances: [SnapshotAppearance] = lightAndDark,
    symbols: SymbolSet = .phosphor,
    precision: Float = 0.995,
    fileID: StaticString = #fileID,
    file: StaticString = #filePath,
    testName: String = #function,
    line: UInt = #line,
    column: UInt = #column
) async {
    // Tolerates anti-aliasing noise; a moved edge, a new colour or other text fails.
    let strategy: Snapshotting<UIImage, UIImage> = .image(precision: precision, perceptualPrecision: 0.98)
    let restoreTheme = pinTheme(symbols: symbols)
    defer { restoreTheme() }
    for appearance in appearances {
        let name = named.map { "\($0).\(appearance.rawValue)" } ?? appearance.rawValue
        let label = "\(testName).\(name)"
        var image = await ComponentRenderer.render(view, width: width, appearance: appearance, label: label)
        // Liquid Glass now and then draws a tall card without the shading along its bottom
        // edge, for the whole render: in October 2026 about one tall-card render in 25 lost it
        // (progressRingRows, entityRowsAndFilters.row, financeCard, scoreCards at large text),
        // and a probe showed the shading either there from the first frame for 10 s, or not.
        // So when comparing, a render that differs is drawn once more in a new window; the test
        // fails only if the second render differs too. The comparison itself is as strict.
        if isComparingSnapshots,
           let failure = verifySnapshot(
               of: image, as: strategy, named: name, record: .never,
               fileID: fileID, file: file, testName: testName, line: line, column: column
           ) {
            print("SNAPSHOT-RETRY \(label)")
            let second = await ComponentRenderer.render(view, width: width, appearance: appearance, label: label)
            // A new reference is the picture two renders agree on: written from one render, it
            // was now and then the one without the shading, and every later run failed on it
            // (CardList's section at large text, 8.0.0).
            if failure.contains("No reference was found"), strategy.diffing.diff(image, second) != nil {
                print("SNAPSHOT-NEW-DIFFERS \(label)")
                let third = await ComponentRenderer.render(view, width: width, appearance: appearance, label: label)
                image = strategy.diffing.diff(image, third) == nil ? image : second
            } else {
                image = second
            }
        }
        assertSnapshot(
            of: image,
            as: strategy,
            named: name,
            fileID: fileID,
            file: file,
            testName: testName,
            line: line,
            column: column
        )
    }
}

/// The theme a snapshot is drawn with, whatever preset the Gallery hosting the tests opens on: glass
/// surfaces (a test of the grey ones says `.surfaceStyle(.fill)`) and `symbols`.
/// - Returns: Puts the Gallery's own back.
@MainActor
func pinTheme(symbols: SymbolSet = .phosphor) -> @MainActor () -> Void {
    let saved = (symbols: DesignKitTheme.symbols, surface: DesignKitTheme.surface)
    DesignKitTheme.symbols = symbols
    DesignKitTheme.surface = .glass
    return {
        DesignKitTheme.symbols = saved.symbols
        DesignKitTheme.surface = saved.surface
    }
}

/// The still pictures of 3D trophies (`TrophyCup`, `TrophyShelf` and `UnlockMedal` with
/// `isLive: false`) are drawn on the CPU after the view appears, seconds later on a busy machine,
/// and the view holds still without them: a snapshot waits until each one on it is there.
@MainActor
enum StillPictures {
    /// How long a snapshot waits before it fails.
    static let patience: Duration = .seconds(90)

    /// Forgets the views of the snapshot before.
    static func reset() { TrophyModelScene.awaited = [:] }

    static var areDrawn: Bool { TrophyModelScene.awaited.isEmpty }

    /// Returns when every picture is drawn.
    /// - Returns: Those that never came, "gold cup, star.fill"; empty when all did.
    static func wait(upTo patience: Duration = patience, label: String = "") async -> [String] {
        guard !areDrawn else { return [] }
        let count = TrophyModelScene.awaited.count
        let start = ContinuousClock.now
        while !areDrawn, ContinuousClock.now - start < patience {
            try? await Task.sleep(for: .milliseconds(100))
        }
        print("SNAPSHOT-WAITED \(label): \(ContinuousClock.now - start) for \(count) pictures")
        return TrophyModelScene.awaited.values.map { key in
            ["\(key.tier.rawValue) \(key.kind)", key.systemImage].compactMap { $0 }.joined(separator: ", ")
        }.sorted()
    }

    /// `wait`, and a failed test that names the pictures that never came.
    static func waitOrFail(label: String) async {
        let missing = await wait(label: label)
        guard !missing.isEmpty else { return }
        Issue.record("\(label): pictures of 3D trophies never came: \(missing.joined(separator: "; "))")
        reset()
    }
}

/// `true` when the run compares with the references: always but `SNAPSHOT_TESTING_RECORD=all`,
/// which draws each snapshot once and writes it. `failed` and `missing` compare too, and only
/// write what still differs after the second render: without that, a render that lost the
/// glass shading (above) was written over a good reference, and the next run wrote it back.
private let isComparingSnapshots =
    (ProcessInfo.processInfo.environment["SNAPSHOT_TESTING_RECORD"] ?? "never") != "all"

@MainActor
enum ComponentRenderer {
    /// Scale of the PNGs, whatever the simulator's screen: keeps references small and stable.
    static let scale: CGFloat = 2

    /// Empty background around the captured area, inside the window. Liquid Glass bends what
    /// lies just outside a card's edge; without this margin it sampled whatever was beyond the
    /// window and the edges of cards changed from run to run. Not part of the PNG.
    /// 360 + 2 × (16 + 24) = 440 pt: the width of the iPhone 17 Pro Max the tests run on.
    static let margin: CGFloat = 24

    /// Extra captures, 0.4 s apart, until `stableCaptures` in a row are identical.
    static let stabilityAttempts = 20
    /// Identical captures in a row that make a picture settled. Two was not enough: Liquid
    /// Glass shadows between stacked cards can hold still for one interval and move again.
    static let stableCaptures = 3

    /// - Parameters:
    ///   - label: Names the snapshot in the log line printed when it never settles.
    ///   - waitsForPictures: `false` only for the test that shows what the wait is for.
    static func render<V: View>(
        _ view: V,
        width: CGFloat,
        appearance: SnapshotAppearance,
        label: String = "",
        waitsForPictures: Bool = true
    ) async -> UIImage {
        DesignKitFonts.registerIfNeeded()
        UIView.setAnimationsEnabled(false)
        defer { UIView.setAnimationsEnabled(true) }

        let content = view
            .frame(width: width)
            .fixedSize(horizontal: false, vertical: true)
            .padding(AppSpacing.lg)
            .padding(margin)
            .background(AppColors.Background.page)
            .environment(\.colorScheme, appearance.colorScheme)
            .environment(\.locale, Locale(identifier: "en_US"))
            // Skeletons stand still: the shimmer moves on a clock, so no two frames match.
            .skeletonShimmer(false)
            // DesignKit's motion (symbol draw-ons, cues, loops, bursts) stands still too: each
            // component is drawn in its final state (2.2.0).
            .designKitMotion(false)
            .dynamicTypeSize(appearance.dynamicTypeSize)
            .transaction { transaction in
                transaction.disablesAnimations = true
                transaction.animation = nil
            }

        let host = UIHostingController(rootView: content)
        host.safeAreaRegions = []
        host.overrideUserInterfaceStyle = appearance.interfaceStyle
        host.traitOverrides.preferredContentSizeCategory = appearance.dynamicTypeSize == .large
            ? .large
            : .accessibilityLarge

        let fitting = CGSize(width: width + (AppSpacing.lg + margin) * 2, height: .greatestFiniteMagnitude)
        var size = host.sizeThatFits(in: fitting)
        size.width = fitting.width
        size.height = max(1, size.height.rounded(.up))

        StillPictures.reset()
        let window = makeWindow()
        // Glass and its shadow render unpredictably where the window is off the screen.
        let screen = window.windowScene?.screen.bounds.size ?? .zero
        func checkFitsScreen() {
            guard size.width > screen.width || size.height > screen.height else { return }
            Issue.record("""
                Snapshot window \(Int(size.width))×\(Int(size.height)) pt does not fit the \
                \(Int(screen.width))×\(Int(screen.height)) pt screen: narrow the component or \
                split the test (docs/snapshots.md).
                """)
        }
        checkFitsScreen()
        window.overrideUserInterfaceStyle = appearance.interfaceStyle
        // Opaque, so Liquid Glass samples only the component's own background.
        window.backgroundColor = .systemBackground
        host.view.backgroundColor = .systemBackground
        window.frame = CGRect(origin: .zero, size: size)
        window.rootViewController = host
        window.isHidden = false

        // Let SwiftUI lay out, run onAppear / onGeometryChange, and glass settle.
        try? await Task.sleep(for: .seconds(1.5))
        // Content that measures itself after the first layout can grow (ExpandableText adds its
        // More button once it knows the text is truncated). Size the window again, or the grown
        // content sits centred in the old height and is cut off at the top and bottom.
        let settledHeight = max(1, host.sizeThatFits(in: fitting).height.rounded(.up))
        if settledHeight != size.height {
            print("SNAPSHOT-RESIZED \(label): \(Int(size.height)) → \(Int(settledHeight)) pt")
            size.height = settledHeight
            checkFitsScreen()
            window.frame = CGRect(origin: .zero, size: size)
            try? await Task.sleep(for: .seconds(1))
        }
        host.view.frame = window.bounds
        host.view.layoutIfNeeded()

        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        // 8-bit sRGB: the simulator's default is extended range (16 bits per channel), which
        // makes every PNG several times larger for no visible difference.
        format.preferredRange = .standard
        // The renderer's bounds start at the component's frame, so the drawn window is cropped
        // to the component itself. The `AppSpacing.lg` around it stays in the layout but out
        // of the PNG: that is where Liquid Glass casts its shadow, which the simulator renders
        // slightly differently from run to run (the component's own pixels do not change).
        let inset = margin + AppSpacing.lg
        let captured = window.bounds.insetBy(dx: inset, dy: inset)
        func capture() -> UIImage {
            UIGraphicsImageRenderer(bounds: captured, format: format).image { _ in
                _ = window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
            }
        }

        // Liquid Glass keeps animating its shadow for a moment after layout (a card that is
        // still changing, like a paging TabView, restarts it). Capture until several frames in
        // a row are identical, so the reference is the settled picture, not a phase of it.
        var image: UIImage
        var identical: Int
        var attempts: Int
        repeat {
            // A view without its picture holds still too: first the pictures, then the frames.
            if waitsForPictures { await StillPictures.waitOrFail(label: label) }
            image = capture()
            identical = 1
            attempts = 0
            while identical < stableCaptures, attempts < stabilityAttempts {
                try? await Task.sleep(for: .milliseconds(400))
                let next = capture()
                identical = next.pngData() == image.pngData() ? identical + 1 : 1
                image = next
                attempts += 1
            }
            // A slow machine may have shown the view only now.
        } while waitsForPictures && !StillPictures.areDrawn
        if identical < stableCaptures {
            // Not an error by itself (the comparison decides), but the first suspect when a
            // snapshot fails in one run and passes in another: scripts/snapshot-tests.sh prints it.
            print("SNAPSHOT-UNSETTLED \(label): \(attempts) captures, last \(identical) identical")
        }

        window.isHidden = true
        window.rootViewController = nil
        return image
    }

    private static func makeWindow() -> UIWindow {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first
        guard let scene else {
            Issue.record("No window scene: snapshot tests must run hosted in the Gallery app")
            return UIWindow(frame: .zero)
        }
        // Glass samples whatever is on screen below it, other windows included: hide the
        // Gallery's own UI for the whole run so it never shows through a component.
        for other in scene.windows where !other.isHidden {
            other.isHidden = true
        }
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert + 1
        return window
    }
}
