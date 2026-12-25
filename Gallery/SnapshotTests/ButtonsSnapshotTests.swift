//
//  ButtonsSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  The three appearances of a button take the same room (vNext): their sizes compared in every
//  size, shape, icon placement, state and text size, and a picture of them side by side and in
//  an app's content.
//

import SwiftUI
import Testing
import DesignTokens
import DesignSupport
import DesignComponents

extension ComponentSnapshots {
    @MainActor
    @Suite("Buttons")
    struct Buttons {
        private static let sizes: [DSButtonSize] = [.large, .medium, .small]
        private static let appearances: [DSButtonAppearance] = [.primary, .secondary, .flat]
        private static let textSizes: [DynamicTypeSize] = [.xSmall, .large, .xxxLarge, .accessibility2, .accessibility5]

        /// The size `view` takes when it is offered `width` points.
        private func size<V: View>(of view: V, textSize: DynamicTypeSize, width: CGFloat = 400) -> CGSize {
            let host = UIHostingController(rootView: view.dynamicTypeSize(textSize).designKitMotion(false))
            host.safeAreaRegions = []
            return host.sizeThatFits(in: CGSize(width: width, height: 2_000))
        }

        private func isSame(_ one: CGSize, _ other: CGSize) -> Bool {
            abs(one.width - other.width) < 0.5 && abs(one.height - other.height) < 0.5
        }

        @Test func probe() {
            for textSize in Self.textSizes {
                for size in Self.sizes {
                    let c = size.controlSize
                    let label = Text(verbatim: "Button")
                    func say<V: View>(_ name: String, _ view: V) {
                        let s = self.size(of: view, textSize: textSize)
                        print("SNAPSHOT-RESIZED PROBE \(textSize) \(size) \(name) \(s.width) x \(s.height)")
                    }
                    say("borderless", Button {} label: { label }.buttonStyle(.borderless).controlSize(c))
                    say("glass", Button {} label: { label }.buttonStyle(.glass).controlSize(c))
                    say("prominent", Button {} label: { label }.buttonStyle(.glassProminent).controlSize(c))
                    say("identity", Button {} label: { label }.buttonStyle(.glass(.identity)).controlSize(c))
                    say("flat", Button {} label: { label }.dsButton(.flat, size: size))
                    let icon = Image(systemName: "xmark")
                    say("icon-borderless", Button {} label: { icon }.buttonStyle(.borderless).controlSize(c))
                    say("icon-glass", Button {} label: { icon }.buttonStyle(.glass).controlSize(c))
                    say("icon-flat", Button {} label: { icon }.dsButton(.flat, size: size))
                }
            }
        }

        /// Every case of `DSButton`: size × icon × shape × full width × loading × disabled × text
        /// size. The bare `.borderless` below shows that the comparison sees a missing padding.
        @Test func appearancesTakeTheSameRoom() {
            let placements: [DSButton.IconPlacement?] = [nil, .leading, .trailing, .only, .top]
            let shapes: [DSButton.Shape] = [.automatic, .capsule, .roundedRectangle]
            // (full width, loading, disabled)
            let states = [(false, false, false), (true, false, false), (false, true, false), (false, false, true)]
            for textSize in Self.textSizes {
                for size in Self.sizes {
                    for placement in placements {
                        for shape in shapes {
                            for (fullWidth, isLoading, isDisabled) in states {
                                let measured = Self.appearances.map { appearance in
                                    self.size(of: DSButton(
                                        "Save", systemImage: placement == nil ? nil : "checkmark",
                                        iconPlacement: placement ?? .leading, appearance: appearance, size: size,
                                        shape: shape, fullWidth: fullWidth, isLoading: isLoading, isDisabled: isDisabled
                                    ) {}, textSize: textSize)
                                }
                                let name = "\(size) \(placement.map { "\($0)" } ?? "no icon") \(shape) full \(fullWidth) loading \(isLoading) disabled \(isDisabled) at \(textSize): \(measured)"
                                #expect(isSame(measured[2], measured[0]), "flat and primary, \(name)")
                                #expect(isSame(measured[2], measured[1]), "flat and secondary, \(name)")
                            }
                        }
                    }
                }
            }
        }

        /// The same for `.dsButton` on a label of its own, two lines of it.
        @Test func styleTakesTheSameRoom() {
            let label = VStack(spacing: AppSpacing.xxs) {
                Text(verbatim: "Pay 12 500 ₸")
                Text(verbatim: "Kaspi Gold").font(AppTypography.caption)
            }
            for textSize in Self.textSizes {
                for size in Self.sizes {
                    let measured = Self.appearances.map { appearance in
                        self.size(of: Button {} label: { label }.dsButton(appearance, size: size), textSize: textSize)
                    }
                    #expect(isSame(measured[2], measured[0]), "flat and primary, \(size) at \(textSize): \(measured)")
                    #expect(isSame(measured[2], measured[1]), "flat and secondary, \(size) at \(textSize): \(measured)")
                    // The flat button before vNext: without its padding the comparison fails.
                    let bare = self.size(of: Button {} label: { label }.buttonStyle(.borderless).controlSize(size.controlSize),
                                         textSize: textSize)
                    #expect(!isSame(bare, measured[0]), "a borderless button without padding, \(size) at \(textSize)")
                }
            }
        }

        /// The appearances under one another at each size, and icons alone, on a tint of their
        /// own frame so the room a flat button takes shows.
        @Test func appearances() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    ForEach(Self.sizes, id: \.self) { size in
                        HStack(spacing: AppSpacing.sm) {
                            ForEach(Self.appearances, id: \.self) { appearance in
                                DSButton("Save", appearance: appearance, size: size) {}
                                    .background(AppColors.Background.container)
                            }
                            DSButton("Close", systemImage: "xmark", iconPlacement: .only, appearance: .flat, size: size) {}
                                .background(AppColors.Background.container)
                        }
                    }
                    DSButton("Continue", fullWidth: true) {}
                    DSButton("Not now", appearance: .flat, fullWidth: true) {}
                        .background(AppColors.Background.container)
                }
                .frame(maxWidth: .infinity, alignment: .leading),
                appearances: [.light, .dark]
            )
        }

        /// A flat button where the apps put it: a section's header, under a text in a card, at the
        /// end of a line.
        @Test func flatInContent() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    SectionHeader("Platinums", systemImage: "trophy") {
                        DSButton("All 24", appearance: .flat, size: .small) {}
                    }
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        Text(verbatim: "Climb the tower and look for the lamp behind the stairs.")
                            .font(AppTypography.body)
                        DSButton("Watch the video", systemImage: "play.fill", appearance: .flat, size: .small) {}
                        HStack {
                            InlineStatusText(message: "Saved", type: .success)
                            Spacer()
                            DSButton("Undo", appearance: .flat, size: .small) {}
                        }
                    }
                    .padding(AppSpacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
                },
                appearances: [.light, .largeText]
            )
        }
    }
}
