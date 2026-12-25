import SwiftUI
import UIKit
import DesignComponents
import DesignTokens

struct PressProbe: View {
    static var isOn: Bool { ProcessInfo.processInfo.arguments.contains("-PressProbe") }
    @State private var taps = 0
    private let folder = URL(fileURLWithPath: "/tmp/press-probe")
    private let clock = Timer.publish(every: 0.2, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 20) {
            Button("borderless") { taps += 1 }.buttonStyle(.borderless).controlSize(.large).accessibilityIdentifier("b0")
            Button("glass") { taps += 1 }.buttonStyle(.glass).controlSize(.large).accessibilityIdentifier("b1")
            Button("prominent") { taps += 1 }.dsButton().accessibilityIdentifier("b2")
            Button("flat style") { taps += 1 }.dsButton(.flat).accessibilityIdentifier("b3")
            DSButton("flat button", systemImage: "link", appearance: .flat) { taps += 1 }.accessibilityIdentifier("b4")
            Button("identity") { taps += 1 }.buttonStyle(.glass(.identity)).controlSize(.large).accessibilityIdentifier("b5")
            Button("identity still") { taps += 1 }.buttonStyle(.glass(.identity.interactive(false))).controlSize(.large).accessibilityIdentifier("b6")
            Button("disabled") {}.dsButton(.flat, disabled: true)
            Text("taps \(taps)")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.white)
        .onReceive(clock) { _ in
            guard let window = UIApplication.shared.connectedScenes.compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first else { return }
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let format = UIGraphicsImageRendererFormat(); format.scale = 1
            let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
                _ = window.drawHierarchy(in: window.bounds, afterScreenUpdates: false)
            }
            try? image.pngData()?.write(to: folder.appendingPathComponent("held-\(taps).png"))
        }
    }
}
