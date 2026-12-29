//
//  OverlaySnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  What covers a whole screen (8.18.0): `MomentOverlay` over a screen of an app, with and without
//  its primary button and reward, and `ProgressOverlay` with a hero in its spinner's place. Each
//  hero is a still `HeroSymbol` (the creature moves on a clock); the confetti draws nothing with
//  motion off, so a celebration looks like a quiet moment here.
//

import SwiftUI
import Testing
import DesignTokens
import DesignSupport
import DesignComponents

extension ComponentSnapshots {
    @MainActor
    @Suite("Overlays")
    struct Overlays {
        /// A phone-sized screen of an app with `overlay` over it.
        private func screen<Overlay: View>(height: CGFloat = 640, @ViewBuilder _ overlay: () -> Overlay) -> some View {
            ZStack {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text("Goals")
                        .font(AppTypography.h1)
                    ForEach(["New bike", "Holiday", "Laptop"], id: \.self) { name in
                        ItemRow(name, meta: [MetaLine([.text("250 000 ₸"), .text("Due in May")])],
                                leading: .symbol("target"), verticalPadding: 0)
                    }
                    Spacer(minLength: 0)
                }
                .padding(AppSpacing.lg)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                overlay()
            }
            .frame(height: height)
        }

        /// What the moment gives, without glass (one Liquid Glass group per snapshot: the buttons).
        private var reward: some View {
            HStack(spacing: AppSpacing.md) {
                Icon(source: .sfSymbol("crown.fill"), size: AppIconSize.Tile.sm)
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    Text("A crown")
                        .font(AppTypography.bodyEmphasis)
                    Text("Earned for the goal")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.Text.secondary)
                }
            }
            .padding(AppSpacing.md)
            .background(SurfaceStyle.fill.container, in: RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous))
        }

        @Test func momentOverlay() async {
            // The primary button, the reward and a celebration.
            await assertComponentSnapshot(
                screen {
                    MomentOverlay(
                        title: "Goal reached",
                        message: "A new bike: 250 000 saved, two months early.",
                        celebrates: true,
                        primary: MomentAction("See the goal") {},
                        dismissTitle: "Later"
                    ) {
                        HeroSymbol(systemImage: "trophy.fill", size: 140, drawsOnAppear: false)
                    } reward: {
                        reward
                    }
                },
                named: "full",
                appearances: [.light, .dark, .largeText]
            )
            // The dismiss button alone, filled; no reward.
            await assertComponentSnapshot(
                screen {
                    MomentOverlay(
                        title: "Debt settled",
                        message: "Everything owed to Aida is paid back.",
                        dismissTitle: "Close"
                    ) {
                        HeroSymbol(systemImage: "checkmark.seal.fill", size: 140, drawsOnAppear: false)
                    }
                },
                named: "plain"
            )
        }

        /// The wow plan's stories (9.6.0): a number slide and a ranking slide, as a screen.
        @Test func storySlides() async {
            await assertComponentSnapshot(
                screen {
                    StorySlide(eyebrow: "2026", title: "Trophies this year", message: "68 more than last year.",
                               tint: AppColors.accent) {
                        StoryNumber(value: 412)
                    }
                },
                named: "number",
                appearances: [.light, .largeText]
            )
            await assertComponentSnapshot(
                screen {
                    StorySlide(eyebrow: "Most played", title: "Your top games", tint: AppColors.Status.positive) {
                        StoryRanking([
                            .init("Astro Bot", value: "96 h"),
                            .init("Elden Ring", value: "71 h"),
                            .init("Hades II", value: "38 h"),
                        ])
                    }
                },
                named: "ranking"
            )
            await assertComponentSnapshot(screen { StoryPlayerSkeleton(count: 4) }, named: "skeleton")
        }

        /// A story's lit stage (vNext), whole, on a large and a small phone: a number over one thing,
        /// two things in their own light, a month's bars, a figure as the hero.
        @Test func storyStage() async {
            func cup(_ height: CGFloat) -> some View {
                Image(symbol: "trophy.fill").resizable().scaledToFit().foregroundStyle(.white)
                    .standsOnStage()
                    .frame(maxWidth: .infinity, maxHeight: height, alignment: .bottom)
            }
            await assertComponentSnapshot(
                StoryStage(title: "Trophies this year", headline: .number(191), tint: AppColors.Data.categorical(3)) { cup(150) } caption: {
                    StoryCaption("Games: 8", detail: "Days with trophies: 62")
                }
                .frame(height: 820),
                named: "number", width: 392, appearances: [.light, .largeText]
            )
            await assertComponentSnapshot(
                StoryStage(title: "Longest games", headline: .number(1_224, unit: "h"), tint: AppColors.Palette.blue.color, lights: [0.25, 0.75]) {
                    HStack(spacing: 0) { cup(190); cup(190) }
                } caption: {
                    HStack(alignment: .top, spacing: AppSpacing.sm) {
                        StoryCaption("Astro Bot", detail: "96 h", size: .column).frame(maxWidth: .infinity)
                        StoryCaption("The Legend of Heroes: Trails through Daybreak", detail: "128 h", size: .column).frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 620),
                named: "smallPhone", width: 343, appearances: [.light]
            )
            await assertComponentSnapshot(
                StoryStage(title: "Best month", headline: .words("September"), tint: AppColors.Palette.pink.color) {
                    StoryBars(values: [9, 4, 12, 6, 21, 14, 8, 11, 46, 28, 19, 13],
                              labels: ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"], tint: AppColors.Palette.pink.color)
                } caption: {
                    StoryCaption("Trophies: 46")
                }
                .frame(height: 820),
                named: "bars", width: 392, appearances: [.light]
            )
            await assertComponentSnapshot(
                StoryStage(title: "Best streak", tint: AppColors.Palette.orange.color) {
                    StoryFigure(9, tint: AppColors.Palette.orange.color)
                } caption: {
                    StoryCaption("days in a row")
                }
                .frame(height: 820),
                named: "figure", width: 392, appearances: [.light]
            )
        }

        @Test func progressOverlayHero() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.md) {
                    Text("Settings")
                        .font(AppTypography.h3)
                    Text("Backups")
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.Text.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 360)
                .progressOverlay(
                    isPresented: true,
                    title: "Restoring the backup",
                    message: "Your data will be back in a moment."
                ) {
                    HeroSymbol(systemImage: "arrow.clockwise.icloud", size: AppIconSize.Tile.xxxl, drawsOnAppear: false)
                }
            )
        }
    }
}
