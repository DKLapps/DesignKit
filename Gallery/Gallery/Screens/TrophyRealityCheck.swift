//
//  TrophyRealityCheck.swift
//  Gallery
//
//  "Check 3D" (2026-12-21): the live medal showed as a black square on a device (builds 221 and
//  223) and nowhere else. This sheet puts bare `RealityView`s side by side, each with one thing
//  the live medal does added to the same simple ball, then the medal and the cup themselves: the
//  tile that turns black names the cause. Each tile stands on a coloured ground, so a clear
//  background shows the colour and an opaque one shows black.
//

import SwiftUI
import RealityKit
import DesignTokens
import DesignComponents

struct TrophyRealityCheck: View {
    let tier: UnlockMedal.Tier
    let systemImage: String

    @Environment(\.dismiss) private var dismiss
    /// A studio light made before any `RealityView` exists (tile 3).
    @State private var lightAhead: EnvironmentResource?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    Text("Each tile is a RealityView on a coloured ground. A clear one shows the colour around the object; tell which tiles are black.")
                        .font(AppTypography.caption)
                        .foregroundStyle(.secondary)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: AppSpacing.md)],
                              spacing: AppSpacing.md) {
                        tile(1, "Ball, camera, no light") { CheckBall(variant: .base) }
                        tile(2, "+ studio light made inside") { CheckBall(variant: .light) }
                        if let lightAhead {
                            tile(3, "+ studio light made before") { CheckBall(variant: .lightAhead(lightAhead)) }
                        } else {
                            tile(3, "+ studio light made before") { ProgressView() }
                        }
                        tile(4, "+ RealityKit frame update") { CheckBall(variant: .frameUpdate) }
                        tile(5, "+ hidden until built") { CheckBall(variant: .hiddenUntilBuilt) }
                        tile(6, "UnlockMedal") {
                            UnlockMedal(systemImage: systemImage, tier: tier, size: 90, animatesOnAppear: false,
                                        isInteractive: false)
                        }
                        tile(7, "TrophyCup") {
                            TrophyCup(systemImage: systemImage, tier: tier, size: 90, animatesOnAppear: false,
                                      isInteractive: false)
                        }
                    }
                }
                .padding(AppSpacing.lg)
            }
            .navigationTitle("Check 3D")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .task { lightAhead = await CheckBall.studio() }
    }

    private func tile<Content: View>(_ number: Int, _ title: String,
                                     @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: AppSpacing.sm) {
            ZStack {
                LinearGradient(colors: [.teal, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
                content()
            }
            .frame(height: 150)
            .clipShape(.rect(cornerRadius: AppRadius.lg))
            Text("\(number). \(title)")
                .font(AppTypography.caption)
                .multilineTextAlignment(.center)
        }
    }
}

/// A plain ball in a `RealityView` set up as the live medal's is (a virtual camera and a
/// perspective camera of 30°), with one of the medal's other parts added.
private struct CheckBall: View {
    enum Variant {
        case base, light, lightAhead(EnvironmentResource), frameUpdate, hiddenUntilBuilt
    }

    let variant: Variant

    @State private var isBuilt = false
    @State private var subscription: EventSubscription?

    var body: some View {
        let variant = variant
        RealityView { content in
            content.camera = .virtual
            let root = Entity()
            let camera = PerspectiveCamera()
            camera.camera.fieldOfViewInDegrees = 30
            root.addChild(camera)

            var material = PhysicallyBasedMaterial()
            material.baseColor = .init(tint: .systemYellow)
            material.metallic = 0.6
            material.roughness = 0.3
            let ball = ModelEntity(mesh: .generateSphere(radius: 0.3), materials: [material])
            ball.position = [0, 0, -2.4]
            root.addChild(ball)

            var light: EnvironmentResource?
            switch variant {
            case .light: light = await Self.studio()
            case .lightAhead(let made): light = made
            default: break
            }
            if let light {
                let lightEntity = Entity()
                lightEntity.components.set(ImageBasedLightComponent(source: .single(light), intensityExponent: 1.7))
                root.addChild(lightEntity)
                ball.components.set(ImageBasedLightReceiverComponent(imageBasedLight: lightEntity))
            }
            content.add(root)

            if case .frameUpdate = variant {
                subscription = content.subscribe(to: SceneEvents.Update.self) { event in
                    ball.orientation = simd_quatf(angle: Float(event.deltaTime), axis: [0, 1, 0]) * ball.orientation
                }
            }
            isBuilt = true
        }
        .opacity(isHidden ? 0 : 1)
        .allowsHitTesting(false)
    }

    private var isHidden: Bool {
        if case .hiddenUntilBuilt = variant { return !isBuilt }
        return false
    }

    /// A small light studio: a bright band over a grey floor, as an equirectangular picture.
    @MainActor
    static func studio() async -> EnvironmentResource? {
        let width = 128
        let height = 64
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
        else { return nil }
        let colors = [CGColor(gray: 1, alpha: 1), CGColor(gray: 0.7, alpha: 1), CGColor(gray: 0.25, alpha: 1)] as CFArray
        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors,
                                        locations: [0, 0.45, 1])
        else { return nil }
        context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: CGFloat(height)), end: .zero, options: [])
        guard let image = context.makeImage() else { return nil }
        return try? await EnvironmentResource(equirectangular: image)
    }
}
