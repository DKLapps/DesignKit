//
//  MediaSnapshotTests.swift
//  DesignKit Gallery snapshot tests
//
//  Photos, share cards, offline downloads, articles, the live session bar and the profile card
//  (2.8.0, from Dalada). The photos are gradients with a symbol, the same on every run.
//  The particle creature (4.6.0) in its still frames: the harness turns motion off, so each mood
//  is drawn settled, with the eyes open and looking ahead.
//

import SwiftUI
import Testing
import DesignTokens
import DesignSupport
import DesignComponents

/// A stand-in photo: a gradient with a symbol.
/// A stand-in app icon for the share card's brand line: a symbol on a gradient, square.
@MainActor
private enum SampleAppIcon {
    static let image: UIImage? = {
        let renderer = ImageRenderer(content:
            LinearGradient(colors: [.indigo, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                .overlay {
                    Image(systemName: "paintpalette.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(width: 60, height: 60)
        )
        renderer.scale = 3
        return renderer.uiImage
    }()
}

/// Stand-in art for a card led by a picture: a dark scene, a white one, wide and square, and a cup.
@MainActor
private enum SampleArt {
    static let night = draw(CGSize(width: 480, height: 270), [.black, .indigo, .purple], light: .orange, land: .black)
    static let square = draw(CGSize(width: 300, height: 300), [.black, .indigo, .purple], light: .orange, land: .black)
    static let snow = draw(CGSize(width: 480, height: 270), [Color(white: 0.9), .white, .white], light: .yellow, land: Color(white: 0.84))
    static let snowSquare = draw(CGSize(width: 300, height: 300), [Color(white: 0.9), .white, .white], light: .yellow, land: Color(white: 0.84))
    static let cup: UIImage? = {
        let renderer = ImageRenderer(content:
            Image(systemName: "trophy.fill").font(.system(size: 90)).foregroundStyle(.cyan)
        )
        renderer.scale = 3
        return renderer.uiImage
    }()

    private static func draw(_ size: CGSize, _ sky: [Color], light: Color, land: Color) -> UIImage? {
        let renderer = ImageRenderer(content:
            ZStack(alignment: .bottom) {
                LinearGradient(colors: sky, startPoint: .top, endPoint: .bottom)
                Circle().fill(light).frame(width: 90, height: 90).offset(x: 60, y: -size.height * 0.35)
                Ellipse().fill(land).frame(width: size.width * 1.3, height: size.height * 0.6).offset(y: size.height * 0.2)
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        )
        renderer.scale = 3
        return renderer.uiImage
    }
}

private struct SamplePhoto: Identifiable {
    let id: Int
    let colors: [Color]
    let symbol: String

    static let all: [SamplePhoto] = [
        SamplePhoto(id: 0, colors: [.teal, .blue], symbol: "mountain.2.fill"),
        SamplePhoto(id: 1, colors: [.orange, .pink], symbol: "sun.horizon.fill"),
        SamplePhoto(id: 2, colors: [.green, .mint], symbol: "tree.fill"),
        SamplePhoto(id: 3, colors: [.indigo, .purple], symbol: "moon.stars.fill"),
        SamplePhoto(id: 4, colors: [.cyan, .teal], symbol: "fish.fill"),
        SamplePhoto(id: 5, colors: [.yellow, .orange], symbol: "tent.fill"),
    ]

    /// The first photo drawn as a 4:3 picture, for `SquareImageCropper`.
    @MainActor
    static func cropSample() -> UIImage {
        let renderer = ImageRenderer(content: all[0].view.frame(width: 400, height: 300))
        renderer.scale = 2
        return renderer.uiImage ?? UIImage()
    }

    var view: some View {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            .overlay {
                Image(systemName: symbol)
                    .font(.system(size: 28))
                    .foregroundStyle(.white.opacity(0.85))
            }
    }
}

extension ComponentSnapshots {
    @MainActor
    @Suite("Media")
    struct Media {
        /// The wow plan's shelf (9.6.0): earned medals, a new one, locked silhouettes.
        @Test func trophyShelf() async {
            await assertComponentSnapshot(
                TrophyShelf([
                    .init(id: "p", title: "Astro Bot", detail: "12 Dec", systemImage: "trophy.fill", tier: .platinum, isEarned: true, isNew: true),
                    .init(id: "g", title: "Speedrunner", detail: "9 Dec", systemImage: "bolt.fill", tier: .gold, isEarned: true),
                    .init(id: "b", title: "First steps", detail: "28 Nov", systemImage: "flag.fill", tier: .bronze, isEarned: true),
                    .init(id: "s", title: "Explorer", detail: "7 of 10 worlds", systemImage: "map.fill", tier: .silver, isEarned: false),
                ], summary: "3 of 4 earned"),
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(TrophyShelfSkeleton(count: 3), named: "skeleton")
        }

        /// Trophy cups on the shelf (9.8.0): earned cups on plinths, a locked silhouette.
        @Test func trophyShelfCups() async {
            await assertComponentSnapshot(
                TrophyShelf([
                    .init(id: "p", title: "Astro Bot", detail: "12 Dec", systemImage: "trophy.fill", tier: .platinum, isEarned: true, isNew: true),
                    .init(id: "g", title: "Speedrunner", detail: "9 Dec", systemImage: "bolt.fill", tier: .gold, isEarned: true),
                    .init(id: "b", title: "First steps", detail: "28 Nov", systemImage: "flag.fill", tier: .bronze, isEarned: true),
                    .init(id: "s", title: "Explorer", detail: "7 of 10 worlds", systemImage: "map.fill", tier: .silver, isEarned: false),
                ], style: .cup, summary: "3 of 4 earned"),
                appearances: [.light, .dark]
            )
        }

        /// A trophy cup in its four tiers (9.8.0), still: the pictures rendered from the 3D cup
        /// (a live one is a running RealityKit view, which a snapshot does not capture).
        @Test func trophyCup() async {
            await assertComponentSnapshot(
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        TrophyCup(systemImage: "star.fill", tier: .bronze, size: 110, isLive: false)
                        TrophyCup(systemImage: "star.fill", tier: .silver, size: 110, isLive: false)
                    }
                    HStack(spacing: 0) {
                        TrophyCup(systemImage: "star.fill", tier: .gold, size: 110, isLive: false)
                        TrophyCup(tier: .platinum, size: 110, isLive: false)
                    }
                }
                .frame(maxWidth: .infinity),
                appearances: [.light, .dark]
            )
        }

        /// The wow plan's hero scene (9.7.0): a medal in an orbit of five symbols, the skeleton.
        @Test func heroScene() async {
            await assertComponentSnapshot(
                HeroScene(
                    title: "Every trophy, in one place",
                    message: "Follow your games and see what is next.",
                    orbit: ["trophy.fill", "gamecontroller.fill", "star.fill", "flame.fill", "bolt.fill"]
                ) {
                    UnlockMedal(systemImage: "trophy.fill", tier: .platinum, size: 150, isLive: false)
                } footer: {
                    DSButton("Get started", fullWidth: true) {}
                }
                .frame(height: 640),
                appearances: [.light, .dark, .largeText]
            )
            await assertComponentSnapshot(HeroSceneSkeleton(), named: "skeleton")
        }

        /// The wow plan's voice mode (9.7.0): asking, answering, the skeleton.
        @Test func voiceConversation() async {
            await assertComponentSnapshot(
                VoiceConversation(phase: .listening, level: 0.6, words: "How much did I spend on coffee this month?") {}
                    .frame(height: 640),
                named: "listening"
            )
            await assertComponentSnapshot(
                VoiceConversation(phase: .speaking, level: 0.3, words: "A third less than in November.") {}
                    .frame(height: 640),
                named: "speaking"
            )
            await assertComponentSnapshot(VoiceConversationSkeleton().frame(height: 640), named: "skeleton")
        }

        /// The wow plan's unlock (9.5.0): the four tiers, still pictures of the 3D medal.
        @Test func unlockMedal() async {
            await assertComponentSnapshot(
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        UnlockMedal(systemImage: "trophy.fill", tier: .bronze, size: 90, isLive: false)
                        UnlockMedal(systemImage: "trophy.fill", tier: .silver, size: 90, isLive: false)
                    }
                    HStack(spacing: 0) {
                        UnlockMedal(systemImage: "trophy.fill", tier: .gold, size: 90, isLive: false)
                        UnlockMedal(systemImage: "trophy.fill", tier: .platinum, size: 90, isLive: false)
                    }
                }
                .frame(maxWidth: .infinity),
                appearances: [.light, .dark]
            )
        }

        @Test func photoTiles() async {
            await assertComponentSnapshot(
                HStack(spacing: AppSpacing.md) {
                    PhotoTile { SamplePhoto.all[0].view }
                    PhotoTile(image: nil)
                    PhotoTile(size: 120) { SamplePhoto.all[1].view }
                }
            )
        }

        /// The square crop (8.5.0): a 4:3 picture filling the square, the rest veiled.
        @Test func squareImageCropper() async {
            await assertComponentSnapshot(
                SquareImageCropper(image: SamplePhoto.cropSample()) { _ in } onCancel: {}
                    .frame(height: 420)
            )
        }

        /// Photos by address (3.1.0), through the Gallery's DesignKitPhotoLoader (GalleryPhotos):
        /// one the app holds (shown at once), one still loading (its skeleton), one without a URL.
        @Test func remotePhotos() async {
            await assertComponentSnapshot(
                HStack(spacing: AppSpacing.md) {
                    PhotoTile {
                        RemotePhoto(key: "gallery-photo-0", url: URL(string: "https://gallery.invalid/photo/0.jpg"))
                    }
                    PhotoTile {
                        RemotePhoto(key: "gallery-photo-1-pending", url: URL(string: "https://gallery.invalid/photo/1.jpg"))
                    }
                    PhotoTile {
                        RemotePhoto(key: "gallery-photo-2-missing", url: nil)
                    }
                },
                appearances: [.light, .dark]
            )
        }

        @Test func photoStrip() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    PhotoStrip(SamplePhoto.all, onOpen: { _ in }) { $0.view }
                    PhotoStrip(Array(SamplePhoto.all.prefix(2)), onRemove: { _ in }) { $0.view }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            )
        }

        @Test func photoGrid() async {
            await assertComponentSnapshot(
                PhotoGrid(SamplePhoto.all, onOpen: { _ in }) { $0.view },
                named: "rounded",
                appearances: [.light]
            )
            await assertComponentSnapshot(
                PhotoGrid(SamplePhoto.all, style: .edgeToEdge, onOpen: { _ in }) { $0.view },
                named: "edgeToEdge",
                appearances: [.light]
            )
        }

        @Test func photoCarousel() async {
            await assertComponentSnapshot(
                PhotoCarousel(Array(SamplePhoto.all.prefix(3)), onOpen: { _ in }) { $0.view },
                appearances: [.light]
            )
        }

        // An image, not a screen: the same in light and dark, so one appearance.
        @Test func shareCardFrame() async {
            for format in ShareCard.Format.allCases {
                await assertComponentSnapshot(
                    ShareCardFrame(format: format, brand: "Dalada", site: "dalada.kz") {
                        VStack(alignment: .leading, spacing: 6) {
                            Label("Fishing", systemImage: "fish")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(ShareCard.Style.standard.accent)
                            Text("Kapchagay weekend")
                                .font(.system(size: 30, weight: .bold))
                        }
                        Spacer(minLength: 0)
                        HStack(alignment: .top, spacing: 12) {
                            ShareCardStat(value: "12.4 km", title: "Distance")
                            ShareCardStat(value: "5 h 12 min", title: "Time")
                        }
                    },
                    named: format.rawValue,
                    width: format.width,
                    appearances: [.light]
                )
            }
        }

        // 8.16.0: the app's icon before its name, set in Inter.
        @Test func shareCardFrameBrandIcon() async {
            await assertComponentSnapshot(
                ShareCardFrame(
                    format: .post,
                    brand: "Tenra",
                    brandIcon: SampleAppIcon.image,
                    style: ShareCard.Style(
                        top: ShareCard.Style.standard.top,
                        bottom: ShareCard.Style.standard.bottom,
                        accent: ShareCard.Style.standard.accent,
                        brandTypeface: .inter
                    )
                ) {
                    Text("My 2026 in Tenra")
                        .font(.system(size: 30, weight: .bold))
                    Spacer(minLength: 0)
                    HStack(alignment: .top, spacing: 12) {
                        ShareCardStat(value: "21%", title: "Of income kept")
                        ShareCardStat(value: "1,284", title: "Records")
                    }
                },
                named: "brandIcon",
                width: ShareCard.Format.post.width,
                appearances: [.light]
            )
        }

        /// A card led by a picture (9.27.0): wide art, dark and light, a square cover on its blur, and
        /// no picture at all, with a long name.
        @Test func shareCardFrameCover() async {
            let cards: [(name: String, title: String, cover: ShareCard.Cover)] = [
                ("night", "Neon Rally Zero", await .make(art: SampleArt.night, picture: nil)),
                ("snow", "The Lord of the Rings: The Return of the King, Extended Edition", await .make(art: SampleArt.snow, picture: nil)),
                ("square", "Neon Rally Zero", await .make(art: nil, picture: SampleArt.square)),
                ("snowSquare", "First Snow", await .make(art: nil, picture: SampleArt.snowSquare)),
                ("none", "Warhammer 40,000: Space Marine 2", await .make(art: nil, picture: nil, standIn: SampleArt.cup)),
            ]
            for card in cards {
                for format in ShareCard.Format.allCases {
                    await assertComponentSnapshot(
                        ShareCardFrame(
                            format: format, brand: "Platina", brandIcon: SampleAppIcon.image,
                            caption: "1,204 h played", cover: card.cover,
                            style: ShareCard.Style(
                                top: ShareCard.Style.standard.top, bottom: ShareCard.Style.standard.bottom,
                                accent: .cyan, brandTypeface: .inter
                            )
                        ) {
                            Text("Platinum!")
                                .font(ShareCard.font(format == .story ? 40 : 36, weight: .bold))
                            Text(card.title)
                                .font(ShareCard.font(format == .story ? 28 : 24, weight: .semibold))
                                .lineLimit(2)
                                .minimumScaleFactor(0.6)
                                .padding(.top, 6)
                            HStack(alignment: .top, spacing: 12) {
                                ShareCardStat(value: "12/12", title: "Gold", alignment: .center, typeface: .inter)
                                ShareCardStat(value: "34/34", title: "Silver", alignment: .center, typeface: .inter)
                                ShareCardStat(value: "127/127", title: "Bronze", alignment: .center, typeface: .inter)
                            }
                            .padding(.top, 20)
                        },
                        named: "\(card.name)-\(format.rawValue)",
                        width: format.width,
                        appearances: [.light]
                    )
                }
            }
        }

        @Test func downloadRows() async {
            await assertComponentSnapshot(
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    DownloadRow("Almaty region", status: .available, caption: "About 80 MB", onDownload: {})
                    DownloadRow("Kapchagay", status: .downloading(0.4), caption: "40% · 32 MB", onDownload: {})
                    DownloadRow("Ile-Alatau", status: .paused, caption: "Paused at 60%", onDownload: {})
                    DownloadRow("Charyn", status: .downloaded, caption: "Downloaded · 120 MB", onDownload: {})
                    DownloadRow("Kolsai", status: .failed, caption: "No connection. Try again.", onDownload: {})
                }
                .cardContentPadding()
                .cardStyle(),
                appearances: [.light, .dark, .largeText]
            )
        }

        @Test func articleBody() async {
            await assertComponentSnapshot(
                ArticleBody([
                    .heading("Before you go", level: 2),
                    .paragraph("Check the ice at the shore first: **10 cm** holds a person."),
                    .bullets(["Spare gloves", "Ice picks"]),
                    .heading("On the ice", level: 3),
                    .steps(["Walk in single file", "Turn back at dark patches"]),
                    .note("Fishing is closed from 1 April to 31 May."),
                ]),
                appearances: [.light, .dark, .largeText]
            )
        }

        // No start: the clock reads 0:00 on every run.
        @Test func liveSessionBar() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.lg) {
                    LiveSessionBar(startedAt: nil, detail: "3.2 km", accessibilityLabel: "Recording") {}
                    LiveSessionBar(startedAt: nil, isPaused: true, detail: "3.2 km", accessibilityLabel: "Recording") {}
                }
            )
        }

        @Test func personRowCard() async {
            await assertComponentSnapshot(
                PersonRow(name: "Aida Nurlanovna", subtitle: "@aida", detail: "Almaty", style: .card) {
                    DisclosureChevron()
                },
                appearances: [.light, .dark, .largeText]
            )
        }

        /// 4.6.0: the creature's still frames, every mood (working since 5.3.0), on the page; the
        /// Drop since 9.18.0.
        @Test func particleCreature() async {
            await assertComponentSnapshot(Self.creatureMoods, appearances: [.light, .dark])
        }

        /// 9.18.0: the sphere of particles, what the creature was until then and still is where
        /// Metal cannot draw: all light in dark mode, all ink in light mode (4.6.1), a glow and a
        /// rim of light round the swarm (4.7.0).
        @Test func particleCreatureParticles() async {
            await assertComponentSnapshot(Self.creatureMoods.creatureBody(.particles), appearances: [.light, .dark])
        }

        private static var creatureMoods: some View {
            let moods: [ParticleCreature.Mood] = [
                .idle, .listening, .thinking,
                .answering, .glyph("₸"), .happy,
                .celebrating, .surprised, .love,
                .proud, .wink, .confused,
                .determined, .worried, .sad,
                .sleepy, .asleep, .working(progress: 0.6),
            ]
            return VStack(spacing: AppSpacing.md) {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(100), spacing: AppSpacing.md), count: 3), spacing: AppSpacing.md) {
                    ForEach(moods.indices, id: \.self) { index in
                        ParticleCreature(mood: moods[index]).frame(width: 100, height: 100)
                    }
                }
                HStack(spacing: AppSpacing.lg) {
                    ParticleCreature(mood: .idle, style: .compact).frame(width: 40, height: 40)
                    ParticleCreature(mood: .happy, style: .compact).frame(width: 40, height: 40)
                    ParticleCreature(mood: .love, style: .compact).frame(width: 40, height: 40)
                    ParticleCreature(mood: .thinking, style: .compact).frame(width: 28, height: 28)
                }
            }
            .padding(AppSpacing.lg)
        }

        /// 8.22.0: what it is busy with, in its still frames: searching (the beam on the globe's
        /// front), calculating (the bands mixed), connecting (the network with a pulse on its way),
        /// writing (the pen on the front, its line behind it); then the four in the avatar.
        @Test func particleCreatureBusy() async {
            let moods: [ParticleCreature.Mood] = [.searching, .calculating, .connecting, .writing]
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.md) {
                    // Four 80 pt squares fit the 360 pt snapshot.
                    HStack(spacing: AppSpacing.md) {
                        ForEach(moods.indices, id: \.self) { index in
                            ParticleCreature(mood: moods[index]).frame(width: 80, height: 80)
                        }
                    }
                    HStack(spacing: AppSpacing.lg) {
                        ForEach(moods.indices, id: \.self) { index in
                            ParticleCreature(mood: moods[index], style: .compact).frame(width: 40, height: 40)
                        }
                    }
                },
                appearances: [.light, .dark]
            )
        }

        /// 5.3.0: working at a fifth, three fifths and all of the work done (the sphere filling
        /// with light), and the still picture `ParticleCreature.image(…)` gives, answering.
        @Test func particleCreatureWorkAndImage() async {
            await assertComponentSnapshot(
                // Four 80 pt squares fit the 360 pt snapshot (a wider window leaves the screen).
                HStack(spacing: AppSpacing.md) {
                    ForEach([0.2, 0.6, 1.0], id: \.self) { progress in
                        ParticleCreature(mood: .working(progress: progress)).frame(width: 80, height: 80)
                    }
                    if let image = ParticleCreature.image(mood: .answering, side: 80, colorScheme: .light) {
                        Image(uiImage: image).resizable().frame(width: 80, height: 80)
                    }
                },
                appearances: [.light, .dark]
            )
        }

        /// 4.10.0: words of light, every letter in place (motion is off): joy over a happy
        /// creature (the emotion from its mood) and a calm line beside an idle one.
        /// `.untilChanged`, so the words cannot leave while they are captured.
        @Test func particleCreatureSpeech() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.lg) {
                    ParticleCreature(
                        mood: .happy,
                        speech: CreatureSpeech("Hi! Three payments this week.", duration: .untilChanged)
                    )
                    .frame(width: 140, height: 140)
                    .padding(.top, 110)
                    .frame(maxWidth: .infinity)
                    ParticleCreature(
                        mood: .idle,
                        speech: CreatureSpeech("Ask me anything", placement: .trailing, duration: .untilChanged)
                    )
                    .frame(width: 110, height: 110)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(AppSpacing.lg),
                appearances: [.light, .dark, .largeText]
            )
        }

        /// 4.10.0: a thought over the creature, slanted (out of its head with three dots rising to
        /// it since 4.11.0), and a whisper beside a sleepy one.
        @Test func particleCreatureThought() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.lg) {
                    ParticleCreature(
                        mood: .idle,
                        speech: CreatureSpeech("Coffee again?", emotion: .thought, duration: .untilChanged)
                    )
                    .frame(width: 140, height: 140)
                    .padding(.top, 90)
                    .frame(maxWidth: .infinity)
                    ParticleCreature(
                        mood: .sleepy,
                        speech: CreatureSpeech("Psst… it's late", placement: .trailing, duration: .untilChanged)
                    )
                    .frame(width: 110, height: 110)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(AppSpacing.lg),
                appearances: [.light, .dark, .largeText]
            )
        }

        /// 4.10.0: the other emotions beside the creature: worried letters out of line, dizzy
        /// ones tilted, sad ones sunk and paler.
        @Test func particleCreatureFeelings() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.lg) {
                    ParticleCreature(
                        mood: .worried,
                        speech: CreatureSpeech("No connection…", placement: .trailing, duration: .untilChanged)
                    )
                    .frame(width: 100, height: 100)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    ParticleCreature(
                        mood: .idle,
                        speech: CreatureSpeech("Whoa, I'm dizzy!", emotion: .dizzy, placement: .trailing, duration: .untilChanged)
                    )
                    .frame(width: 100, height: 100)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    ParticleCreature(
                        mood: .sad,
                        speech: CreatureSpeech("Not this time", placement: .trailing, duration: .untilChanged)
                    )
                    .frame(width: 100, height: 100)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(AppSpacing.lg),
                appearances: [.light, .dark]
            )
        }

        /// 4.11.0: a picture thought, a cup drawn in dots of light over the creature with the
        /// three dots rising to it from its head, and a picture beside it.
        @Test func particleCreaturePicture() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.lg) {
                    ParticleCreature(
                        mood: .idle,
                        speech: CreatureSpeech(symbol: "cup.and.saucer.fill", label: "Coffee", duration: .untilChanged)
                    )
                    .frame(width: 140, height: 140)
                    .padding(.top, 60)
                    .frame(maxWidth: .infinity)
                    ParticleCreature(
                        mood: .happy,
                        speech: CreatureSpeech(symbol: "chart.bar.fill", label: "A chart", emotion: .joy,
                                               placement: .trailing, duration: .untilChanged)
                    )
                    .frame(width: 110, height: 110)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(AppSpacing.lg),
                appearances: [.light, .dark]
            )
        }

        /// 4.12.0: the accessories, worn by a happy hero (hats and headphones on the head, glasses
        /// and masks on the eyes; fifteen since 9.22.0), and hats on the avatar.
        @Test func particleCreatureAccessories() async {
            await assertComponentSnapshot(
                VStack(spacing: AppSpacing.md) {
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(76), spacing: AppSpacing.sm), count: 4), spacing: AppSpacing.sm) {
                        ForEach(CreatureAccessory.allCases, id: \.self) { accessory in
                            ParticleCreature(mood: accessory == .sleepMask ? .asleep : .happy, accessory: accessory)
                                .frame(width: 76, height: 76)
                        }
                    }
                    HStack(spacing: AppSpacing.lg) {
                        ForEach([CreatureAccessory.partyHat, .crown, .beanie, .taqiya, .topHat, .scholarCap], id: \.self) { accessory in
                            ParticleCreature(mood: .happy, style: .compact, accessory: accessory)
                                .frame(width: 40, height: 40)
                        }
                    }
                }
                .padding(AppSpacing.lg),
                appearances: [.light, .dark]
            )
        }

        /// 4.10.0: gestures held halfway in a still frame: the hand of particles waving and
        /// pointing each way, a nod, a hop in the air, a shrug, a perk.
        @Test func particleCreatureGestures() async {
            let frames: [(CreatureGesture, Double)] = [
                (.wave, 0.5), (.point(.trailing), 0.5), (.point(.up), 0.5),
                (.nod, 0.25), (.hop, 0.45), (.shrug, 0.5),
            ]
            await assertComponentSnapshot(
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(100), spacing: AppSpacing.md), count: 3), spacing: AppSpacing.md) {
                    ForEach(frames.indices, id: \.self) { index in
                        ParticleCreature(mood: .happy)
                            .creatureGestureFrame(frames[index].0, progress: frames[index].1)
                            .frame(width: 100, height: 100)
                    }
                }
                .padding(AppSpacing.lg),
                appearances: [.light, .dark]
            )
        }

        /// 4.8.0: the still glyph at a tab icon's size and larger, and the tab label it makes.
        @Test func creatureGlyph() async {
            await assertComponentSnapshot(
                HStack(spacing: AppSpacing.lg) {
                    CreatureGlyph().fill(AppColors.accent).frame(width: 22, height: 22)
                    CreatureGlyph().fill(AppColors.Text.primary).frame(width: 44, height: 44)
                    CreatureGlyph().fill(AppColors.accent).frame(width: 88, height: 88)
                    CreatureTabLabel(title: "Assistant")
                        .foregroundStyle(AppColors.accent)
                    CreatureGlyph(body: .slime).fill(AppColors.accent).frame(width: 44, height: 44)
                    CreatureGlyph(body: .aquarium).fill(AppColors.accent).frame(width: 44, height: 44)
                    CreatureGlyph(body: .spark).fill(AppColors.accent).frame(width: 44, height: 44)
                    CreatureGlyph(body: .particles).fill(AppColors.accent).frame(width: 44, height: 44)
                }
                .padding(AppSpacing.lg),
                appearances: [.light, .dark]
            )
        }

        @Test func chipPickerAll() async {
            await assertComponentSnapshot(
                ChipPicker(
                    "Place",
                    options: ["Lake", "River", "Camp"],
                    selection: .constant(Set<String>()),
                    allTitle: "All"
                ) { $0 }
            )
        }
    }
}
