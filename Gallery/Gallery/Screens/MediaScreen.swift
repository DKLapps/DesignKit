//
//  MediaScreen.swift
//  DesignKit Gallery
//
//  Media and identity: icons and brand logos, avatars, hero symbols, packed icons,
//  achievements, the picture placeholder, the particle creature.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct MediaScreen: View {
    static let title = "Media & Identity"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        IconPage()
        AvatarPage()
        AvatarGroupPage()
        HeroSymbolPage()
        HeroScenePage()
        ParticleCreaturePage()
        VoiceConversationPage()
        CreatureGlyphPage()
        PackedCircleIconsPage()
        UnlockMedalPage()
        TrophyCupPage()
        TrophyShelfPage()
        AchievementMedalPage()
        AchievementTilePage()
        AchievementProgressRowPage()
        ThumbnailPlaceholderPage()
        PhotoTilePage()
        SquareImageCropperPage()
        RemotePhotoPage()
        PhotoStripPage()
        PhotoGridPage()
        PhotoCarouselPage()
        PhotoViewerPage()
        ShareCardFramePage()
    }
}

private struct IconPage: View {
    @State private var source = 0
    @State private var shape = 0
    @State private var tint = 0
    @State private var glass = false
    @State private var size = Double(AppIconSize.Tile.sm)
    @State private var state: SpecimenState = .content

    private var iconSource: IconSource? {
        switch source {
        case 1: return .brandService("netflix.com")
        case 2: return nil
        default: return .sfSymbol("fork.knife")
        }
    }

    private var iconTint: IconTint {
        switch tint {
        case 1: return .monochrome(AppColors.accent)
        case 2: return .hierarchical(AppColors.Status.positive)
        default: return .original
        }
    }

    private var style: IconStyle {
        let background: Color? = source == 0 && !glass ? AppColors.pale(AppColors.accent) : nil
        switch shape {
        case 1:
            return .roundedSquare(size: size, tint: iconTint, backgroundColor: background, hasGlassEffect: glass)
        case 2:
            return .square(size: size, tint: iconTint, backgroundColor: background, hasGlassEffect: glass)
        default:
            return .circle(size: size, tint: iconTint, backgroundColor: background, hasGlassEffect: glass)
        }
    }

    var body: some View {
        ComponentPage(
            name: "Icon",
            summary: "Every icon: an SF Symbol or a brand logo (loaded by the app's DesignKitLogoLoader), in a shape, a size, a tint, on glass or not.",
            apps: [.tenra, .dalada, .platina],
            notes: [
                "A brand logo is Icon(source: .brandService(\"netflix.com\")); BrandLogoView, its view of its own, was removed in 2.0.0.",
                "Sizes: AppIconSize (glyphs, xs 12 to xxl 40) and AppIconSize.Tile (icons with a backing, sm 44 to xxxl 80).",
            ],
            code: iconCode,
            cases: iconCases
        ) {
            if state == .loading {
                IconSkeleton(style: style)
            } else {
                Icon(source: iconSource, style: style)
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Source", selection: $source, options: [("Symbol", 0), ("Brand logo", 1), ("None", 2)])
            ChoiceControl("Shape", selection: $shape, options: [("Circle", 0), ("Rounded", 1), ("Square", 2)])
            ChoiceControl("Tint", selection: $tint, options: [("Original", 0), ("Mono", 1), ("Hierarchical", 2)])
            ToggleControl("Glass", isOn: $glass)
            SliderControl("Size", value: $size, in: 24...80, step: 4) { "\(Int($0)) pt" }
        }
    }

    /// The icon (or its skeleton) as the controls set it, the defaults left out.
    private var iconCode: String {
        if state == .loading {
            return SwiftCode.call("IconSkeleton", [.labeled("style", styleCode)])
        }
        return SwiftCode.call("Icon", [
            .labeled("source", sourceCode),
            .labeled("style", styleCode),
        ])
    }

    /// The source as Swift writes it.
    private var sourceCode: String {
        switch source {
        case 1: return ".brandService(" + SwiftCode.string("netflix.com") + ")"
        case 2: return "nil"
        default: return ".sfSymbol(" + SwiftCode.string("fork.knife") + ")"
        }
    }

    /// The style's preset call: its shape, size, tint, plate and glass.
    private var styleCode: String {
        let preset: String
        switch shape {
        case 1: preset = ".roundedSquare"
        case 2: preset = ".square"
        default: preset = ".circle"
        }
        return SwiftCode.call(preset, [
            .labeled("size", sizeCode),
            .option("tint", tintCode, default: ".original"),
            source == 0 && !glass ? .labeled("backgroundColor", "AppColors.pale(AppColors.accent)") : nil,
            .flag("hasGlassEffect", glass),
        ])
    }

    /// The size as its token where it has one.
    private var sizeCode: String {
        switch Int(size.rounded()) {
        case 24: return "AppIconSize.lg"
        case 32: return "AppIconSize.xl"
        case 40: return "AppIconSize.xxl"
        case 44: return "AppIconSize.Tile.sm"
        case 48: return "AppIconSize.Tile.md"
        case 52: return "AppIconSize.Tile.lg"
        case 64: return "AppIconSize.Tile.xl"
        case 72: return "AppIconSize.Tile.xxl"
        case 80: return "AppIconSize.Tile.xxxl"
        default: return SwiftCode.number(size)
        }
    }

    /// The tint as Swift writes it.
    private var tintCode: String {
        switch tint {
        case 1: return ".monochrome(AppColors.accent)"
        case 2: return ".hierarchical(AppColors.Status.positive)"
        default: return ".original"
        }
    }

    /// Icons as the apps draw them.
    private var iconCases: [SpecimenCase] {
        [
            SpecimenCase("Category") {
                source = 0; shape = 0; tint = 1; glass = false; size = 44; state = .content
            },
            SpecimenCase("Brand logo") {
                source = 1; shape = 0; tint = 0; glass = false; size = 44; state = .content
            },
            SpecimenCase("No logo") {
                source = 2; shape = 0; tint = 0; glass = false; size = 44; state = .content
            },
            SpecimenCase("App tile") {
                source = 0; shape = 1; tint = 1; glass = false; size = 64; state = .content
            },
            SpecimenCase("Hero on glass") {
                source = 0; shape = 0; tint = 1; glass = true; size = 80; state = .content
            },
        ]
    }
}

private struct AvatarPage: View {
    @State private var name = "Aida Nurlanovna"
    @State private var size = Double(AppIconSize.xxl)
    @State private var hasPhoto = false
    /// 0 none, then online, away, busy, offline.
    @State private var status = 0
    @State private var state: SpecimenState = .content

    private static let statuses: [(name: String, code: String, value: AvatarStatus?)] = [
        ("None", "", nil),
        ("Online", ".online", .online),
        ("Away", ".away", .away),
        ("Busy", ".busy", .busy),
        ("Offline", ".offline", .offline),
    ]

    var body: some View {
        ComponentPage(
            name: "Avatar",
            summary: "A round avatar: the photo when there is one, otherwise the initials on a pale tint.",
            since: "0.4.0",
            apps: [.dalada],
            notes: [
                "status: (8.27.0) is a dot on the lower trailing edge, ringed in the surface's colour; VoiceOver reads it. An app's own round picture takes it through .avatarStatus(_:).",
            ],
            code: avatarCode,
            cases: avatarCases
        ) {
            if state == .loading {
                AvatarSkeleton(size: size)
            } else {
                Avatar(name: name, image: hasPhoto ? Image(systemName: "photo.artframe") : nil, size: size,
                       status: Self.statuses[status].value)
            }
        } controls: {
            StateControl(state: $state)
            TextControl("Name", text: $name)
            SliderControl("Size", value: $size, in: 24...96, step: 4) { "\(Int($0)) pt" }
            ToggleControl("Photo", isOn: $hasPhoto)
            ChoiceControl("Status", selection: $status,
                          options: Self.statuses.indices.map { (Self.statuses[$0].name, $0) })
        }
    }

    /// The avatar (or its skeleton) as the controls set it, the defaults left out.
    private var avatarCode: String {
        if state == .loading {
            return SwiftCode.call("AvatarSkeleton", [.option("size", sizeCode, default: "AppIconSize.xxl")])
        }
        return SwiftCode.call("Avatar", [
            .text("name", name),
            hasPhoto ? .labeled("image", "Image(uiImage: photo)") : nil,
            .option("size", sizeCode, default: "AppIconSize.xxl"),
            .option("status", Self.statuses[status].code, default: ""),
        ])
    }

    /// The size as its token where it has one.
    private var sizeCode: String {
        switch Int(size.rounded()) {
        case 24: return "AppIconSize.lg"
        case 32: return "AppIconSize.xl"
        case 40: return "AppIconSize.xxl"
        case 44: return "AppIconSize.Tile.sm"
        case 48: return "AppIconSize.Tile.md"
        case 52: return "AppIconSize.Tile.lg"
        case 64: return "AppIconSize.Tile.xl"
        case 72: return "AppIconSize.Tile.xxl"
        case 80: return "AppIconSize.Tile.xxxl"
        default: return SwiftCode.number(size)
        }
    }

    /// People as the apps show them: a full name, one name, none, a photo.
    private var avatarCases: [SpecimenCase] {
        [
            SpecimenCase("Full name") {
                name = "Aida Nurlanovna"; size = 40; hasPhoto = false; status = 0; state = .content
            },
            SpecimenCase("One name") {
                name = "Timur"; size = 32; hasPhoto = false; status = 0; state = .content
            },
            SpecimenCase("No name") {
                name = ""; size = 40; hasPhoto = false; status = 0; state = .content
            },
            SpecimenCase("With photo") {
                name = "Aida Nurlanovna"; size = 64; hasPhoto = true; status = 0; state = .content
            },
            SpecimenCase("Friend online") {
                name = "Marat Abenov"; size = 40; hasPhoto = false; status = 1; state = .content
            },
        ]
    }
}

private struct VoiceConversationPage: View {
    @State private var phase: VoiceConversation<EmptyView>.Phase = .listening
    @State private var level = 0.5
    @State private var hasWords = true
    @State private var isFull = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "VoiceConversation",
            summary: "A spoken conversation with the assistant over the whole screen: the creature listens with its whole body, the edges glow in its mood's colours, the words appear under it.",
            since: "9.7.0",
            apps: [.tenra],
            canvas: .bleed,
            notes: [
                "Listening: the creature swells and ripples with the person's voice, the glow widens with it. Thinking: it thinks, the glow breathes. Speaking: it talks, the glow follows its voice.",
                "Each new phase plays a soft tick. Under Reduce Motion nothing moves, the words still change.",
                "The microphone, recognition and speech stay in the app: it passes the phase, the level and the words.",
            ],
            dos: [
                "Show it full screen when the person taps the microphone, and close it from onStop.",
                "Pass the words as they are recognised, then the reply as it is spoken.",
            ],
            donts: [
                "Don't use it for a dictation into a field: VoiceOrbButton and VoiceWave are for that.",
            ],
            anatomy: [
                "Glow: the screen's edges in the mood's colours, over a soft aurora.",
                "Creature: in the middle, its mood by the phase.",
                "Words: the person's, then the reply; the phase's name while there are none.",
                "Accessory: the app's own buttons over the orb (optional).",
                "Stop orb: at the foot, swelling with the voice.",
            ],
            code: code,
            cases: cases
        ) {
            Group {
                if state == .loading {
                    VoiceConversationSkeleton()
                } else {
                    VoiceConversation(phase: phase, level: level, words: words) { isFull = true }
                }
            }
            .frame(height: 620)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous))
            .padding(.horizontal, AppSpacing.lg)
            .fullScreenCover(isPresented: $isFull) {
                GalleryVoiceDemo { isFull = false }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Phase", selection: $phase, options: [("Listening", .listening), ("Thinking", .thinking), ("Speaking", .speaking)])
            SliderControl("Level", value: $level, in: 0...1, step: 0.05)
            ToggleControl("Words", isOn: $hasWords)
            ActionControl("Play a conversation", systemImage: "waveform") { isFull = true }
        }
    }

    private var words: String {
        guard hasWords else { return "" }
        return phase == .speaking ? GalleryVoiceDemo.reply : GalleryVoiceDemo.question
    }

    /// The conversation as the controls set it; `voice` is the app's recogniser.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("VoiceConversationSkeleton")
        }
        let phaseName: String = switch phase {
        case .listening: ".listening"
        case .thinking: ".thinking"
        case .speaking: ".speaking"
        }
        return SwiftCode.call("VoiceConversation", [
            .labeled("phase", phaseName),
            .labeled("level", "voice.level"),
            hasWords ? .labeled("words", "voice.words") : nil,
        ], trailing: "isTalking = false")
    }

    /// A question being asked, the app working it out, the answer read aloud.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Asking") { phase = .listening; level = 0.6; hasWords = true; state = .content },
            SpecimenCase("Working it out") { phase = .thinking; hasWords = false; state = .content },
            SpecimenCase("Answering") { phase = .speaking; level = 0.4; hasWords = true; state = .content },
        ]
    }
}

/// A conversation that plays itself: the question word by word with a voice, a pause to think,
/// then the reply.
private struct GalleryVoiceDemo: View {
    static let question = "How much did I spend on coffee this month?"
    static let reply = "12 400 ₸ on coffee in December, a third less than in November."

    let onStop: () -> Void
    @State private var phase: VoiceConversation<EmptyView>.Phase = .listening
    @State private var words = ""
    @State private var level = 0.0

    var body: some View {
        VoiceConversation(phase: phase, level: level, words: words, onStop: onStop)
            .task { await play() }
    }

    private func play() async {
        while !Task.isCancelled {
            phase = .listening
            words = ""
            for word in Self.question.split(separator: " ") {
                words += (words.isEmpty ? "" : " ") + word
                level = Double.random(in: 0.35...0.9)
                try? await Task.sleep(for: .milliseconds(320))
            }
            level = 0.1
            try? await Task.sleep(for: .milliseconds(500))
            phase = .thinking
            words = ""
            try? await Task.sleep(for: .seconds(1.6))
            phase = .speaking
            for word in Self.reply.split(separator: " ") {
                words += (words.isEmpty ? "" : " ") + word
                level = Double.random(in: 0.25...0.7)
                try? await Task.sleep(for: .milliseconds(280))
            }
            level = 0
            try? await Task.sleep(for: .seconds(2.5))
        }
    }
}

private struct ParticleCreaturePage: View {
    @State private var mood = 0
    @State private var creature = CreatureBody.drop
    @State private var compact = false
    @State private var interactive = true
    @State private var size = 280.0
    @State private var level = 0.5
    @State private var state: SpecimenState = .content
    @State private var line = "Hi! Three payments are due this week."
    @State private var placement = 0
    @State private var emotion = 0
    @State private var speech: CreatureSpeech?
    @State private var said = 0
    @State private var gesture = 0
    @State private var played = 0
    @State private var picture = 0
    @State private var fidgets = true
    @State private var dreams = false
    @State private var thinks = false
    @State private var worn: [CreatureAccessory.Place: CreatureAccessory] = [:]
    @State private var doze = 0
    @State private var work = 0.4
    @State private var followsTilt = true
    @State private var haptic = true
    @State private var still = false

    private static let emotions: [(String, CreatureSpeech.Emotion)] = [
        ("From mood", .automatic), ("Calm", .calm), ("Joy", .joy), ("Thought", .thought), ("Whisper", .whisper),
        ("Worry", .worry), ("Dizzy", .dizzy), ("Sad", .sad),
    ]
    private static let pictures: [(String, String)] = [
        ("Coffee", "cup.and.saucer.fill"), ("Chart", "chart.bar.fill"), ("Heart", "heart.fill"),
        ("Card", "creditcard.fill"), ("Star", "star.fill"),
    ]
    private static let dozes: [(String, Double?)] = [("Never", nil), ("10 s", 10), ("30 s", 30)]
    /// A place and what it can have, for its picker.
    private struct Rack: Identifiable {
        let id: CreatureAccessory.Place
        let name: String
        let things: [(String, CreatureAccessory?)]
    }

    private static let racks: [Rack] = [
        Rack(id: .head, name: "On the head", things: [
            ("Nothing", nil), ("Party hat", .partyHat), ("Crown", .crown), ("Beanie", .beanie), ("Taqiya", .taqiya),
            ("Headphones", .headphones), ("Top hat", .topHat), ("Scholar's cap", .scholarCap),
        ]),
        Rack(id: .face, name: "On the face", things: [
            ("Nothing", nil), ("Glasses", .glasses), ("Sunglasses", .sunglasses), ("Sleep mask", .sleepMask),
            ("Star glasses", .starGlasses),
        ]),
        Rack(id: .neck, name: "Round the neck", things: [("Nothing", nil), ("Scarf", .scarf), ("Bow tie", .bowTie)]),
        Rack(id: .back, name: "Behind", things: [("Nothing", nil), ("Cape", .cape)]),
        Rack(id: .beside, name: "Beside", things: [("Nothing", nil), ("Piggy bank", .piggyBank)]),
    ]
    private static let placements: [(String, CreatureSpeech.Placement)] = [
        ("Above", .above), ("Trailing", .trailing), ("Leading", .leading),
    ]
    private static let gestures: [(String, CreatureGesture)] = [
        ("Nod", .nod), ("Shake", .shake), ("Hop", .hop), ("Shrug", .shrug), ("Flinch", .flinch),
        ("Perk", .perk), ("Wave", .wave), ("Point →", .point(.trailing)), ("Point ←", .point(.leading)),
        ("Point ↑", .point(.up)), ("Point ↓", .point(.down)), ("Coin ₸", .coin("₸")),
    ] + CreatureHabit.allCases.map { habit -> (String, CreatureGesture) in (habitName(habit), .habit(habit)) }

    /// "followFish" → "Follow fish".
    private static func habitName(_ habit: CreatureHabit) -> String {
        let words = habit.rawValue.reduce(into: "") { name, letter in
            name += letter.isUppercase ? " " + letter.lowercased() : String(letter)
        }
        return words.prefix(1).uppercased() + words.dropFirst()
    }
    private static let thoughts = ["One speck is out of place", "What was I counting?"]

    private static let moods: [(String, ParticleCreature.Mood)] = [
        ("Idle", .idle), ("Listening", .listening), ("Thinking", .thinking), ("Answering", .answering),
        ("Working", .working(progress: 0)), ("Searching", .searching), ("Calculating", .calculating),
        ("Connecting", .connecting), ("Writing", .writing), ("Glyph ₸", .glyph("₸")), ("Celebrating", .celebrating), ("Happy", .happy), ("Surprised", .surprised),
        ("Love", .love), ("Proud", .proud), ("Wink", .wink), ("Confused", .confused),
        ("Determined", .determined), ("Worried", .worried), ("Sad", .sad), ("Sleepy", .sleepy), ("Asleep", .asleep),
    ]

    private var style: ParticleCreature.Style { compact ? .compact : .hero }
    private var accessories: [CreatureAccessory] { CreatureAccessory.outfit(Array(worn.values)) }

    private func thing(_ place: CreatureAccessory.Place) -> Binding<CreatureAccessory?> {
        Binding(get: { worn[place] }, set: { worn[place] = $0 })
    }

    /// The chosen mood, Working at the slider's work done.
    private var currentMood: ParticleCreature.Mood {
        if case .working = Self.moods[mood].1 { return .working(progress: work) }
        return Self.moods[mood].1
    }

    /// Words beside the creature need the canvas's width: the creature gets smaller.
    private var side: CGFloat {
        if compact { return min(size, 96) }
        return speech != nil && Self.placements[placement].1 != .above ? min(size, 120) : size
    }

    private var wordsSide: Alignment {
        guard speech != nil else { return .center }
        switch Self.placements[placement].1 {
        case .above: return .center
        case .trailing: return .leading
        case .leading: return .trailing
        }
    }

    var body: some View {
        ComponentPage(
            name: "ParticleCreature",
            summary: "A character in a body of your choice, with one glowing robot face: a drop of glass with soft lights and a swarm of particles inside (9.18.0), jelly, an aquarium, a flame, or the sphere of particles it was before. Its moods are shapes: a gyroscope while thinking, a beam over a globe while it searches, turning bands while it calculates, a network while it connects, a ribbon while it writes, a ring and waves of light while it answers, light filling it while it works, a coin; and faces: ^ ^, > <, hearts, slanted lids, a wink, a tear.",
            since: "4.6.0",
            apps: [.tenra, .platina],
            canvas: .tall(minHeight: 340),
            notes: [
                "Bodies (9.18.0): the app picks one with DesignKitTheme.creature, a view with .creatureBody(_:): .drop (the default), .slime, .aquarium, .spark, .particles. The face, the moods, the gestures, the words and what it wears are the same in all. The four new ones are drawn in Metal, 30 times a second at rest and 60 while something happens; hold a finger on one, turn it, give it a coin (.creatureGesture(.coin(\"₸\"), trigger:)). Where the GPU cannot draw (a widget, the background) it is the sphere of particles. Their cost on your phone: the Gallery's Bodies and their cost.",
                "Hero from about 160 pt (the sphere takes 70% of the square, the rest is room for the burst, the ring, the waves and the extras); compact from 24 pt for an avatar or a tab icon.",
                "Answering (5.3.0): it talks in phrases, a third of the swarm flows in a tilted ring round the sphere and waves of light leave its rim (a bar chart until 5.2.0). The compact style only talks.",
                "Working (5.3.0): .working(progress:) fills the sphere with light from the bottom up as the work goes, the eyes on the rising light, the core brighter as it fills. For an import, a sync.",
                "What it is busy with (8.22.0), for the steps of an assistant's work, the eyes always on the work: .searching, the swarm a globe of rows with a beam sweeping round it, what it reaches swelling and lighting up; .calculating, the globe's bands turning a quarter at a time and back, a click of light and a smile when the sum comes out; .connecting, nodes linked by lines of light with pulses hopping along them; .writing, a ribbon written round the sphere behind a pen point, the line staying where it was written. Map each step to one in the app; a change of step carries the particles to the new shape.",
                "Thinking (8.22.0): a few comets of particles run round each ring of the gyroscope over a faint track, so the spin reads in ink on a white page too. Listening (8.22.0): two waves at their own pace, the particles on their crests nearer and brighter.",
                "Tilt (5.3.0): .creatureFollowsTilt() turns the hero's eyes to the side the phone dips to when no finger is on it, back to the middle when it rests in a new way. Hero only, off under Reduce Motion; nothing in the Simulator.",
                "Haptics (5.3.0): .creatureGesture(_:trigger:haptic: true) plays each gesture's haptic with it (a tap, a confirm for a hop, a warning for a shake or a flinch, a selection), under Reduce Motion too.",
                "A still picture (5.3.0): ParticleCreature.image(mood:style:accessory:side:colorScheme:) gives a UIImage of the still frame for a widget, a notification or a share image.",
                "Interactive: the eyes follow the finger, a tap scatters the swarm, three quick taps make it dizzy.",
                "30 fps, positions from the time; one still frame under Reduce Motion and while it is scrolled well out of sight (8.22.0, AmbientMotionGate). Decorative: say what it is doing in text.",
                "No glass (4.7.0): the swarm is held by a glow of its colour and a thin rim of light along its outline, brightest where the light falls; the shadow on the ground is soft all round.",
                "The core (4.9.1): a soft ball of the mood's colours that fills the sphere almost to its rim, the far particles behind it and the near ones in front. It breathes with the sphere, burns brighter while thinking, dims asleep and flares at a tap; fainter in the compact style.",
                "Speech (4.10.0): speech: CreatureSpeech(\"Hi!\") says a line in words of light, no bubble: each letter flies out of the mouth on an arc to its place while the mouth talks, in rounded bold type in the mood's colour (ink on a light page, glowing in the dark) with a soft halo of the page round it. Then the words move with the emotion (from the mood by default): calm rests, joy hops in a wave with sparkles, a thought sways in a slant (the mouth still, the eyes on the words), a whisper glimmers small and pale, worry trembles, dizzy spins, sad sinks. Above or beside it; they go after a few seconds (or stay: duration .untilChanged). Hero only; leave room on their side.",
                "Gestures (4.10.0): .creatureGesture(.nod, trigger: value) plays one each time the value changes: nod, shake, hop, shrug, flinch, perk, and a hand of particles that waves or points. The compact style hops for a wave and perks for a point.",
                "Thoughts (4.11.0): a thought comes out of the top of the head with three dots of light rising to it, and CreatureSpeech(symbol:label:) thinks a picture, an SF Symbol drawn in dots that gather from the head.",
                "Accessories (4.12.0): accessory: .partyHat, .crown, .beanie, .taqiya, .headphones (on the head, moving with the sphere), .glasses, .sunglasses, .sleepMask (on the eyes, following the gaze). On a body of glass (9.21.0) each is a thing in the round, of its own material, made for that body: it turns, leans and squashes with it, lags behind a hop, drops onto the head when put on, and the avatar wears all of them. On the sphere of particles it is drawn in its own light: a soft fill, an outline and dots of light that gather from the sphere and scatter; its avatar wears hats only.",
                "An outfit (9.22.0): accessories: [.beanie, .scarf] dresses it in several things, one in each CreatureAccessory.Place: .head, .face, .neck, .back, .beside; of two in one place the later stays (CreatureAccessory.outfit(_:) says which). New with it: .topHat, .scholarCap, .starGlasses, .scarf, .bowTie, .cape, and a .piggyBank that stands beside the hero (an avatar has no room for it). A change of one leaves the others as they are. Several at once, or a cape, are drawn as finely as the body, not finer, so an outfit costs the GPU about what one thing does.",
                "A life of its own (4.11.0): .creatureAmbience(CreatureAmbience(dozesAfter: 40)) makes an idle hero look round, stretch, rock or bounce now and then, doze off after a quiet spell (sleepy, then asleep) and daydream of the pictures it is given (daydreams:, about every 30 to 60 s); a touch, a line, a gesture or a new mood wakes it. Off by default.",
                "Manners and habits (9.24.0): each body does the gestures its own way: the slime crouches deep and sways, the flame is quick and hops high, the bowl keeps its water level, and those three wave and point with all of themselves, with no hand. Among what it does by itself are habits only that body has (CreatureBody.habits): a drop falls on the Drop, the slime melts into a puddle, the Aquarium loses count of its fish, the Spark darts aside. Play one with .creatureGesture(.habit(.melt), trigger:).",
                "What a thing brings (9.24.0): CreatureAccessory.habit. In a top hat it lifts it, in headphones it nods to a beat, it peers over glasses, bows in a bow tie, shivers in a scarf. They come by themselves among its fidgets, or on request, .habit(.doff).",
                "The piggy is alive (9.24.0) on a body of glass: it breathes, blinks, looks about and at the creature, sniffs, trots, sneezes its coin out and catches it; it listens with its ears up, sleeps when the creature sleeps and hops after it. Pet it with a tap: hearts, and the creature looks at it. A .coin falls into it. .onCreatureEvent tells the app (a tap, .petted, .sneezed, .caughtCoin), for a line of its own. The creature stands a little aside for it; under Reduce Motion it stands still.",
                "Thoughts in words (9.24.0): CreatureAmbience(thoughts:) gives it short lines to think by itself, in turn with the pictures of daydreams:; hidden from VoiceOver.",
                "Light mode (4.6.1): everything in ink, deeper colours with normal blending (light added to white is lost); the core a ball of colour that gives the swarm a body on white, the glow a faint haze, a soft shadow under it. On a dark surface in light mode, set .environment(\\.colorScheme, .dark) on it.",
                "On white (8.22.0): every colour is inked to a luminance cap, so a particle of middle depth is at least 3.2:1 on white in every mood (2.1 to 3.1 before); the outline holds all round, the sphere is a faint disc of its colour, the hero's dots are a fifth larger (the avatar's a little lighter, so its face leads), the haze closer and stronger, the shadow deeper. Under Increase Contrast stronger still (5.1:1, a firmer outline and body).",
            ],
            styles: ["hero", "compact"],
            dos: [
                "Show what the assistant is doing with the busy mood of its step (.searching, .calculating, .connecting, .writing) and say the step in words beside it.",
            ],
            donts: [
                "Leave it on .thinking for every step, or use a busy mood as the only sign of progress: it is decorative and hidden from VoiceOver.",
            ],
            code: creatureCode,
            cases: creatureCases
        ) {
            Group {
                if state == .loading {
                    ParticleCreatureSkeleton(style: style)
                } else if still {
                    StillCreature(mood: currentMood, style: style, accessories: accessories, side: side)
                } else {
                    ParticleCreature(
                        mood: currentMood,
                        style: style,
                        level: Self.moods[mood].1 == .listening ? level : nil,
                        isInteractive: interactive,
                        speech: speech,
                        accessories: accessories
                    )
                    .creatureGesture(Self.gestures[gesture].1, trigger: played, haptic: haptic)
                    .creatureAmbience(CreatureAmbience(fidgets: fidgets, dozesAfter: Self.dozes[doze].1,
                                                       daydreams: dreams ? Self.pictures.map(\.1) : [],
                                                       thoughts: thinks ? Self.thoughts : []))
                    .onCreatureEvent { event in
                        // What the app says to it is the app's; here a line for a sneeze.
                        guard case .sneezed = event else { return }
                        said += 1
                        speech = CreatureSpeech("Bless you!", id: said)
                    }
                    .creatureFollowsTilt(followsTilt)
                }
            }
            .creatureBody(creature)
            .frame(width: side, height: side)
            // Room for the words: over the creature, or beside it with the creature at the far edge.
            .padding(.top, speech != nil && Self.placements[placement].1 == .above ? 80 : 0)
            .frame(maxWidth: .infinity, alignment: wordsSide)
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Mood", selection: $mood, options: Self.moods.indices.map { (Self.moods[$0].0, $0) })
            ChoiceControl("Body", selection: $creature, options: CreatureBody.allCases.map { ($0.rawValue.capitalized, $0) })
            ToggleControl("Compact", isOn: $compact)
            ToggleControl("Interactive", isOn: $interactive)
            SliderControl("Size", value: $size, in: 24...320, step: 4) { "\(Int($0)) pt" }
            SliderControl("Voice level", value: $level, in: 0...1)
            SliderControl("Work done", value: $work, in: 0...1) { "\(Int(($0 * 100).rounded())) %" }
            ToggleControl("Follows tilt", isOn: $followsTilt)
            ToggleControl("Still image", isOn: $still)
            TextControl("Line", text: $line)
            ChoiceControl("Emotion", selection: $emotion, options: Self.emotions.indices.map { (Self.emotions[$0].0, $0) })
            ChoiceControl("Placement", selection: $placement, options: Self.placements.indices.map { (Self.placements[$0].0, $0) })
            ActionControl("Say it", systemImage: "text.bubble") {
                said += 1
                speech = CreatureSpeech(line, emotion: Self.emotions[emotion].1,
                                        placement: Self.placements[placement].1, id: said)
            }
            ChoiceControl("Gesture", selection: $gesture, options: Self.gestures.indices.map { (Self.gestures[$0].0, $0) })
            ToggleControl("Gesture haptic", isOn: $haptic)
            ActionControl("Play gesture") { played += 1 }
            ChoiceControl("Picture", selection: $picture, options: Self.pictures.indices.map { (Self.pictures[$0].0, $0) })
            ActionControl("Think it", systemImage: "cloud") {
                said += 1
                speech = CreatureSpeech(symbol: Self.pictures[picture].1, label: Self.pictures[picture].0,
                                        placement: Self.placements[placement].1, id: said)
            }
            ToggleControl("Fidgets", isOn: $fidgets)
            ToggleControl("Daydreams", isOn: $dreams)
            ToggleControl("Thoughts", isOn: $thinks)
            ForEach(Self.racks) { rack in
                ChoiceControl(rack.name, selection: thing(rack.id), options: rack.things)
            }
            ChoiceControl("Dozes after", selection: $doze, options: Self.dozes.indices.map { (Self.dozes[$0].0, $0) })
        }
    }

    /// The creature (its skeleton, or its still picture) as the controls set it, the defaults
    /// left out, with the modifiers it wears.
    private var creatureCode: String {
        let styleCode = compact ? ".compact" : ".hero"
        if state == .loading {
            return SwiftCode.call("ParticleCreatureSkeleton", [.option("style", styleCode, default: ".hero")])
        }
        let sideCode = SwiftCode.number(Double(side))
        var accessoryArgument: SwiftCode.Argument?
        if accessories.count > 1 {
            let names = accessories.map { ".\($0)" }.joined(separator: ", ")
            accessoryArgument = SwiftCode.Argument.labeled("accessories", "[" + names + "]")
        } else if let only = accessories.first {
            accessoryArgument = SwiftCode.Argument.labeled("accessory", ".\(only)")
        }
        if still {
            return SwiftCode.call("ParticleCreature.image", [
                .option("mood", moodCode, default: ".idle"),
                .option("style", styleCode, default: ".hero"),
                accessoryArgument,
                .labeled("side", sideCode),
                .labeled("colorScheme", "colorScheme"),
            ])
        }
        let speechArgument: SwiftCode.Argument? = speech.map {
            SwiftCode.Argument.labeled("speech", speechCode($0))
        }
        var code = SwiftCode.call("ParticleCreature", [
            .option("mood", moodCode, default: ".idle"),
            .option("style", styleCode, default: ".hero"),
            Self.moods[mood].1 == .listening ? .labeled("level", SwiftCode.number(level)) : nil,
            .flag("isInteractive", interactive),
            speechArgument,
            accessoryArgument,
        ])
        code = SwiftCode.modifier(code, "frame", [.labeled("width", sideCode), .labeled("height", sideCode)])
        if played > 0 {
            code = SwiftCode.modifier(code, "creatureGesture", [
                .positional(gestureCode),
                .labeled("trigger", "gestureCount"),
                .flag("haptic", haptic),
            ])
        }
        if let ambience = ambienceCode {
            code = SwiftCode.modifier(code, "creatureAmbience", [.positional(ambience)])
        }
        if followsTilt {
            code = SwiftCode.modifier(code, "creatureFollowsTilt")
        }
        if creature != .drop {
            code = SwiftCode.modifier(code, "creatureBody", [.positional(".\(creature)")])
        }
        return code
    }

    /// The mood as Swift writes it, Working with its work done.
    private var moodCode: String {
        switch currentMood {
        case .idle: return ".idle"
        case .listening: return ".listening"
        case .thinking: return ".thinking"
        case .answering: return ".answering"
        case .working(let progress): return ".working(progress: " + SwiftCode.number(progress) + ")"
        case .searching: return ".searching"
        case .calculating: return ".calculating"
        case .connecting: return ".connecting"
        case .writing: return ".writing"
        case .happy: return ".happy"
        case .celebrating: return ".celebrating"
        case .surprised: return ".surprised"
        case .love: return ".love"
        case .proud: return ".proud"
        case .wink: return ".wink"
        case .confused: return ".confused"
        case .determined: return ".determined"
        case .worried: return ".worried"
        case .sad: return ".sad"
        case .sleepy: return ".sleepy"
        case .asleep: return ".asleep"
        case .glyph(let glyph): return ".glyph(" + SwiftCode.string(glyph) + ")"
        }
    }

    /// The gesture picked, as Swift writes it.
    private var gestureCode: String {
        switch Self.gestures[gesture].1 {
        case .nod: return ".nod"
        case .shake: return ".shake"
        case .hop: return ".hop"
        case .shrug: return ".shrug"
        case .flinch: return ".flinch"
        case .perk: return ".perk"
        case .wave: return ".wave"
        case .point(let direction): return ".point(.\(direction))"
        case .coin(let sign): return ".coin(" + SwiftCode.string(sign) + ")"
        case .habit(let habit): return ".habit(.\(habit))"
        }
    }

    /// What it says or thinks, as Swift writes it, the defaults left out.
    private func speechCode(_ speech: CreatureSpeech) -> String {
        let placement = SwiftCode.Argument.option("placement", ".\(speech.placement)", default: ".above")
        if let symbol = speech.symbol {
            return SwiftCode.call("CreatureSpeech", [
                .text("symbol", symbol),
                .text("label", speech.text),
                .option("emotion", ".\(speech.emotion)", default: ".thought"),
                placement,
            ])
        }
        return SwiftCode.call("CreatureSpeech", [
            .text(speech.text),
            .option("emotion", ".\(speech.emotion)", default: ".automatic"),
            placement,
        ])
    }

    /// The life of its own the controls give it; nil when it stands still, the default.
    private var ambienceCode: String? {
        let dozesAfter = Self.dozes[doze].1
        let isPlain = dozesAfter == nil && !dreams && !thinks
        if !fidgets && isPlain { return nil }
        if fidgets && isPlain { return ".lively" }
        let pictures = Self.pictures.map { SwiftCode.string($0.1) }
        let dozing: SwiftCode.Argument? = dozesAfter.map {
            SwiftCode.Argument.labeled("dozesAfter", SwiftCode.number($0))
        }
        return SwiftCode.call("CreatureAmbience", [
            .flag("fidgets", fidgets, default: true),
            dozing,
            dreams ? .labeled("daydreams", SwiftCode.array(pictures)) : nil,
            thinks ? .labeled("thoughts", SwiftCode.array(Self.thoughts.map { SwiftCode.string($0) })) : nil,
        ])
    }

    /// The assistant as the apps show it: a greeting, thinking, an import, the tab icon.
    private var creatureCases: [SpecimenCase] {
        [
            SpecimenCase("Greeting") {
                state = .content; still = false; mood = 0; compact = false; size = 280; worn = [:]
                line = "Hi! Three payments are due this week."; emotion = 2; placement = 0
                said += 1
                speech = CreatureSpeech("Hi! Three payments are due this week.", emotion: .joy,
                                        placement: .above, id: said)
            },
            SpecimenCase("Thinking") {
                state = .content; still = false; mood = 2; compact = false; size = 280; worn = [:]
                speech = nil
            },
            SpecimenCase("Import") {
                state = .content; still = false; mood = 4; work = 0.65; compact = false; size = 280
                worn = [:]; speech = nil
            },
            SpecimenCase("Dressed up") {
                state = .content; still = false; mood = 11; compact = false; size = 280
                worn = [.head: .topHat, .face: .starGlasses, .neck: .bowTie, .beside: .piggyBank]; speech = nil
            },
            SpecimenCase("Tab icon") {
                state = .content; still = false; mood = 0; compact = true; size = 32; worn = [:]
                speech = nil
            },
        ]
    }
}

/// `ParticleCreature.image(…)` drawn as a picture, in the page's colour scheme.
private struct StillCreature: View {
    let mood: ParticleCreature.Mood
    let style: ParticleCreature.Style
    let accessories: [CreatureAccessory]
    let side: CGFloat

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if let image = ParticleCreature.image(mood: mood, style: style, accessories: accessories, side: side, colorScheme: colorScheme) {
            Image(uiImage: image)
                .resizable()
                .frame(width: side, height: side)
                .accessibilityHidden(true)
        }
    }
}

private struct CreatureGlyphPage: View {
    @State private var size = 44.0
    @State private var creature = CreatureBody.drop

    var body: some View {
        ComponentPage(
            name: "CreatureGlyph",
            summary: "ParticleCreature as a still, one-colour glyph with its eyes cut out: a ball with a glint, a dome for the Slime, or a core in a ring of dots for the sphere of particles.",
            since: "4.8.0",
            apps: [.tenra],
            notes: [
                "A Shape: fill it with any colour. For where the live creature cannot go: a tab bar item (CreatureTabLabel) and sizes under 24 pt.",
                "CreatureGlyph.symbol is the glyph as a symbol for a tab or a label; CreatureGlyph.templateImage(size:) a template UIImage for a UIKit button.",
                "9.18.0: it follows the app's body (DesignKitTheme.creature); CreatureGlyph(body:) and symbol(of:) draw another's.",
                "9.24.0: a bowl with its rim for the Aquarium and a flame for the Spark, in place of the Drop's ball.",
                "5.2.0: filled (the owner's variant B), so it weighs as much as the tab bar's filled symbols; the ring and the eyes alone before.",
            ],
            code: glyphCode,
            cases: glyphCases
        ) {
            HStack(spacing: AppSpacing.lg) {
                CreatureGlyph(body: creature).fill(AppColors.accent).frame(width: size, height: size)
                CreatureGlyph(body: creature).fill(AppColors.Text.primary).frame(width: size, height: size)
            }
            .frame(maxWidth: .infinity)
        } controls: {
            ChoiceControl("Body", selection: $creature, options: [("Drop", .drop), ("Slime", .slime), ("Particles", .particles)])
            SliderControl("Size", value: $size, in: 16...160, step: 4) { "\(Int($0)) pt" }
        }
    }

    /// The glyph in the accent at the size set.
    private var glyphCode: String {
        let sideCode = SwiftCode.number(size)
        let glyph = creature == .drop ? "CreatureGlyph()" : "CreatureGlyph(body: .\(creature))"
        let filled = SwiftCode.modifier(glyph, "fill", [.positional("AppColors.accent")])
        return SwiftCode.modifier(filled, "frame", [.labeled("width", sideCode), .labeled("height", sideCode)])
    }

    /// Where the glyph goes: a line of text, the tab bar, an empty screen.
    private var glyphCases: [SpecimenCase] {
        [
            SpecimenCase("Inline") { size = 16 },
            SpecimenCase("Tab bar") { size = 28 },
            SpecimenCase("Empty screen") { size = 120 },
        ]
    }
}

private struct AvatarGroupPage: View {
    @State private var count = 6
    @State private var maxVisible = 4
    @State private var photos = true
    @State private var state: SpecimenState = .content

    private let names = ["Aida", "Timur", "Askar", "Dana", "Ernar", "Zhanna", "Marat", "Saule"]

    var body: some View {
        ComponentPage(
            name: "AvatarGroup",
            summary: "Overlapping avatars with “+N” for the rest: the people on a trip.",
            since: "0.6.0",
            apps: [.dalada, .platina],
            notes: [
                "AvatarGroup(names:) draws initials. With photos (5.5.0), AvatarGroup(people) { person in … } takes the app's own avatar view, which loads the photo its way and shows the initials until then; the group cuts it to a circle of its size and rings it.",
                "Here every other person has a photo, through the Gallery's DesignKitPhotoLoader.",
            ],
            code: groupCode,
            cases: groupCases
        ) {
            if state == .loading {
                AvatarGroupSkeleton(count: min(count, maxVisible))
            } else if photos {
                AvatarGroup(Array(0..<count), maxVisible: maxVisible) { index in
                    if index.isMultiple(of: 2) {
                        let sample = index % GalleryPhoto.samples.count
                        RemotePhoto(key: GalleryPhotos.key(sample), url: GalleryPhotos.url(sample))
                    } else {
                        Avatar(name: names[index], size: 32)
                    }
                }
            } else {
                AvatarGroup(names: Array(names.prefix(count)), maxVisible: maxVisible)
            }
        } controls: {
            StateControl(state: $state)
            StepperControl("People", value: $count, in: 1...8)
            StepperControl("Visible", value: $maxVisible, in: 1...6)
            ToggleControl("Photos", isOn: $photos)
        }
    }

    /// The group (or its skeleton) as the controls set it: initials, or the app's own avatar view
    /// with the photo when there is one.
    private var groupCode: String {
        if state == .loading {
            return SwiftCode.call("AvatarGroupSkeleton", [
                .option("count", String(min(count, maxVisible)), default: "3"),
            ])
        }
        let visible = SwiftCode.Argument.option("maxVisible", String(maxVisible), default: "4")
        if photos {
            let photo = SwiftCode.call("RemotePhoto", [.labeled("key", "member.photoKey"), .labeled("url", "url")])
            let initials = SwiftCode.call("Avatar", [.labeled("name", "member.name"), .labeled("size", "32")])
            let face = "if let url = member.photoURL {\n" + SwiftCode.indent(photo) + "\n} else {\n"
                + SwiftCode.indent(initials) + "\n}"
            return SwiftCode.call("AvatarGroup", [.positional("members"), visible])
                + " { member in\n" + SwiftCode.indent(face) + "\n}"
        }
        let nameLiterals = names.prefix(count).map { SwiftCode.string($0) }
        return SwiftCode.call("AvatarGroup", [.labeled("names", SwiftCode.array(nameLiterals)), visible])
    }

    /// The people of a trip, from one to a crowd.
    private var groupCases: [SpecimenCase] {
        [
            SpecimenCase("Trip of six") { count = 6; maxVisible = 4; photos = true; state = .content },
            SpecimenCase("Two people") { count = 2; maxVisible = 4; photos = false; state = .content },
            SpecimenCase("Big group") { count = 8; maxVisible = 3; photos = true; state = .content },
            SpecimenCase("One person") { count = 1; maxVisible = 4; photos = false; state = .content },
        ]
    }
}

private struct HeroScenePage: View {
    enum SubjectKind: String, CaseIterable, Hashable { case medal, creature, symbol }

    @State private var subjectKind: SubjectKind = .medal
    @State private var orbitCount = 5
    @State private var hasMessage = true
    @State private var hasButton = true
    @State private var state: SpecimenState = .content

    private static let symbols = ["trophy.fill", "gamecontroller.fill", "star.fill", "flame.fill", "bolt.fill", "crown.fill", "sparkles"]

    var body: some View {
        ComponentPage(
            name: "HeroScene",
            summary: "A hero picture with depth for a first launch or a feature's welcome: an aurora far behind, symbols orbiting the subject, a big title; the layers move apart as the phone tilts or a finger drags.",
            since: "9.7.0",
            canvas: .bleed,
            notes: [
                "Tilt the phone or drag across the scene: the aurora moves least and the other way, the orbit more, the subject most.",
                "The orbit's symbols pass behind the subject and in front of it, smaller and dimmer at the back.",
                "Under Reduce Motion the scene stands still, the symbols round it on their ring.",
            ],
            dos: [
                "Use it once per screen, at its top: a first launch, a feature's welcome, an empty screen that sells what it does.",
                "Pick three to seven symbols of what the app is about.",
            ],
            donts: [
                "Don't put it in a list or a card: it needs the screen's width.",
                "Don't put controls in the subject: the scene moves under the finger.",
            ],
            anatomy: [
                "Aurora: the far layer, in the tint's colours.",
                "Orbit: symbols on a tilted ring round the subject.",
                "Subject: the near layer, floating: a medal, the creature, the app's icon.",
                "Title and message: in front, rising in one after another.",
                "Footer: the screen's button (optional).",
            ],
            code: code,
            cases: cases
        ) {
            Group {
                if state == .loading {
                    HeroSceneSkeleton()
                } else {
                    HeroScene(
                        title: title,
                        message: hasMessage ? message : nil,
                        orbit: Array(Self.symbols.prefix(orbitCount))
                    ) {
                        subject
                    } footer: {
                        if hasButton {
                            DSButton("Get started", fullWidth: true) {}
                        }
                    }
                    .id("\(subjectKind)\(orbitCount)")
                }
            }
            .frame(height: 640)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous))
            .padding(.horizontal, AppSpacing.lg)
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Subject", selection: $subjectKind, options: [("Medal", .medal), ("Creature", .creature), ("Symbol", .symbol)])
            StepperControl("Symbols in orbit", value: $orbitCount, in: 0...7)
            ToggleControl("Message", isOn: $hasMessage)
            ToggleControl("Button", isOn: $hasButton)
        }
    }

    private var title: String {
        switch subjectKind {
        case .medal: "Every trophy, in one place"
        case .creature: "Meet Ten"
        case .symbol: "Plan your next trip"
        }
    }

    private var message: String {
        switch subjectKind {
        case .medal: "Follow your games and see what is next."
        case .creature: "Ask about your money in your own words."
        case .symbol: "Routes, gear and friends, ready offline."
        }
    }

    @ViewBuilder private var subject: some View {
        switch subjectKind {
        case .medal:
            UnlockMedal(systemImage: "trophy.fill", tier: .platinum, size: 150, animatesOnAppear: false)
        case .creature:
            ParticleCreature(mood: .happy).frame(width: 180, height: 180)
        case .symbol:
            HeroSymbol(systemImage: "mountain.2.fill", size: 150)
        }
    }

    /// The scene as the controls set it.
    private var code: String {
        if state == .loading {
            return SwiftCode.call("HeroSceneSkeleton")
        }
        let subjectCode: String = switch subjectKind {
        case .medal: "UnlockMedal(systemImage: \"trophy.fill\", tier: .platinum, size: 150, animatesOnAppear: false)"
        case .creature: "ParticleCreature(mood: .happy).frame(width: 180, height: 180)"
        case .symbol: "HeroSymbol(systemImage: \"mountain.2.fill\", size: 150)"
        }
        var call = SwiftCode.call("HeroScene", [
            .text("title", title),
            hasMessage ? .text("message", message) : nil,
            orbitCount > 0 ? .labeled("orbit", SwiftCode.array(Self.symbols.prefix(orbitCount).map(SwiftCode.string))) : nil,
        ], trailing: subjectCode)
        if hasButton {
            call += " footer: " + SwiftCode.closure("DSButton(\"Get started\", fullWidth: true) { start() }")
        }
        return call
    }

    /// A trophy app's welcome, an assistant's introduction, a trip planner's first screen.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Trophies") { subjectKind = .medal; orbitCount = 5; hasMessage = true; hasButton = true; state = .content },
            SpecimenCase("Assistant") { subjectKind = .creature; orbitCount = 0; hasMessage = true; hasButton = true; state = .content },
            SpecimenCase("Trips") { subjectKind = .symbol; orbitCount = 3; hasMessage = true; hasButton = false; state = .content },
        ]
    }
}

private struct HeroSymbolPage: View {
    @State private var size = 140.0
    @State private var tint = 0
    @State private var state: SpecimenState = .content
    /// The symbol on the disc; the cases set it.
    @State private var symbol = "map"

    var body: some View {
        ComponentPage(
            name: "HeroSymbol",
            summary: "A large SF Symbol on a disc of its tint: the picture of an onboarding page or a permission primer.",
            since: "0.7.0",
            apps: [.tenra, .dalada, .platina],
            notes: [
                "The symbol draws itself on as it appears (2.2.0) and is drawn in an SF Symbols 7 gradient of its tint, for depth (2.3.0).",
                "In an OnboardingPager the symbol lags behind its page as you swipe (2.3.0).",
            ],
            code: heroCode,
            cases: heroCases
        ) {
            if state == .loading {
                HeroSymbolSkeleton(size: size)
            } else {
                HeroSymbol(systemImage: symbol, size: size,
                           tint: [AppColors.accent, AppColors.Status.positive, AppColors.Status.warning][tint])
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Size", value: $size, in: 80...200, step: 10) { "\(Int($0)) pt" }
            ChoiceControl("Tint", selection: $tint, options: [("Accent", 0), ("Success", 1), ("Warning", 2)])
        }
    }

    /// The hero (or its skeleton) as the controls set it, the defaults left out.
    private var heroCode: String {
        if state == .loading {
            return SwiftCode.call("HeroSymbolSkeleton", [.number("size", size, default: 140)])
        }
        return SwiftCode.call("HeroSymbol", [
            .text("systemImage", symbol),
            .number("size", size, default: 140),
            .option("tint", tintCode, default: "AppColors.accent"),
        ])
    }

    /// The tint as Swift writes it; the accent is the default.
    private var tintCode: String {
        switch tint {
        case 1: return "AppColors.Status.positive"
        case 2: return "AppColors.Status.warning"
        default: return "AppColors.accent"
        }
    }

    /// Heroes of onboarding pages and permission primers.
    private var heroCases: [SpecimenCase] {
        [
            SpecimenCase("Notifications") {
                symbol = "bell.badge"; size = 140; tint = 0; state = .content
            },
            SpecimenCase("Location") {
                symbol = "location.fill"; size = 120; tint = 0; state = .content
            },
            SpecimenCase("Offline maps") {
                symbol = "map"; size = 140; tint = 1; state = .content
            },
            SpecimenCase("Sync paused") {
                symbol = "icloud.slash"; size = 100; tint = 2; state = .content
            },
        ]
    }
}

private struct PackedCircleIconsPage: View {
    @State private var maxVisible = 5
    @State private var width = 160.0
    @State private var style = PackedCircleIconsStyle.glossy
    @State private var showsLogos = false
    @State private var inCard = true
    @State private var state: SpecimenState = .content

    private let items = [
        PackedCircleItem(id: "1", iconSource: .sfSymbol("creditcard.fill"), amount: 1_250_000, tint: AppColors.accent),
        PackedCircleItem(id: "2", iconSource: .sfSymbol("banknote.fill"), amount: 480_000, tint: AppColors.Status.positive),
        PackedCircleItem(id: "3", iconSource: .sfSymbol("wallet.bifold.fill"), amount: 220_000, tint: AppColors.Status.warning),
        PackedCircleItem(id: "4", iconSource: .sfSymbol("bitcoinsign.circle.fill"), amount: 90_000, tint: GallerySamples.transferColor),
        PackedCircleItem(id: "5", iconSource: .sfSymbol("building.columns.fill"), amount: 40_000, tint: .purple),
        PackedCircleItem(id: "6", iconSource: .sfSymbol("chart.line.uptrend.xyaxis"), amount: 25_000, tint: .teal),
        PackedCircleItem(id: "7", iconSource: .sfSymbol("house.fill"), amount: 12_000, tint: .pink),
    ]

    /// Invented brands (GalleryLogos); one has a white logo.
    private let logos = [
        PackedCircleItem(id: "1", iconSource: .brandService("Reelio"), amount: 4_990),
        PackedCircleItem(id: "2", iconSource: .brandService("Leafnote"), amount: 2_490),
        PackedCircleItem(id: "3", iconSource: .brandService("Tunewave"), amount: 1_990),
        PackedCircleItem(id: "4", iconSource: .brandService("Cloudy"), amount: 990),
        PackedCircleItem(id: "5", iconSource: .brandService("Reelio"), amount: 490),
        PackedCircleItem(id: "6", iconSource: .brandService("Tunewave"), amount: 390),
        PackedCircleItem(id: "7", iconSource: .brandService("Leafnote"), amount: 290),
    ]

    var body: some View {
        ComponentPage(
            name: "PackedCircleIcons",
            summary: "Icons sized by their amounts: the accounts of a home card. Glossy marbles (2.9.0), flat circles, app icons on a shelf (4.4.0) or a carousel of coins (orbit, 4.7.0).",
            apps: [.tenra],
            notes: [
                "glossy: marbles packed without overlap; they burst out of the middle and sway. 3.3.0: a softer gloss.",
                "shelf (4.4.0): app icons in a row, the largest amount on the left, each a little over the one before; every one reads. Whole 48 pt tiles, four in the default 160 pt (4.15.0; a pocket cut them off before). They come up one after another; a light runs across them every few seconds. A logo fills its tile. As tall as its row (choosing it shows it in a card at 160 pt, as on Tenra\u{2019}s home). It replaced 3.3.0\u{2019}s fan of cards (.fan, deprecated in 4.4.0, removed in 7.0.0).",
                "orbit (4.7.0): a carousel of coins of one size, the largest amount in front, on a ring that turns once in 24 s; the far coins smaller and out of focus, each turning its face to its side and showing its rim. Swipe to spin it, with inertia and a tick per coin. Reads from about 240 pt wide (choosing it sets 300 pt and six). Before 4.7.0: a marble in the middle with the rest on a tilted orbit.",
                "Every style is 160 pt wide by default (4.15.0; 120 pt before). Items past Visible fold into a \u{201C}+N\u{201D} circle or tile. Under Reduce Motion everything stands still.",
            ],
            styles: ["glossy", "flat", "shelf", "orbit"],
            code: iconsCode,
            cases: iconsCases
        ) {
            if inCard {
                // As on Tenra's home: the trailing side of a FinanceCard, on Liquid Glass.
                FinanceCard(title: showsLogos ? "Subscriptions" : "Accounts", isEmpty: false, emptyTitle: "", subtitle: "\(maxVisible) shown") {
                    Text(verbatim: showsLogos ? "18 470 ₸" : "2 040 000 ₸")
                } trailing: {
                    specimen
                }
            } else {
                specimen
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Style", selection: $style, options: [("Glossy", .glossy), ("Flat", .flat), ("Shelf", .shelf), ("Orbit", .orbit)])
            ChoiceControl("Items", selection: $showsLogos, options: [("Symbols", false), ("Logos", true)])
            ToggleControl("In a card", isOn: $inCard)
            StepperControl("Visible", value: $maxVisible, in: 1...7)
            SliderControl("Width", value: $width, in: 80...300, step: 10) { "\(Int($0)) pt" }
        }
        .onChange(of: style) { _, style in
            // The shelf as on Tenra's home (4.15.0): in a card, at its own 160 pt and five.
            if style == .shelf {
                width = 160
                maxVisible = 5
                inCard = true
            }
            // The carousel needs room: wide, six coins, on its own.
            if style == .orbit {
                width = 300
                maxVisible = 6
                inCard = false
            }
        }
    }

    @ViewBuilder
    private var specimen: some View {
        if state == .loading {
            PackedCircleIconsSkeleton(containerWidth: width, style: style)
        } else {
            PackedCircleIcons(items: showsLogos ? logos : items, maxVisible: maxVisible, containerWidth: width, style: style)
                // A new style or set plays the entrance again.
                .id("\(style)-\(showsLogos)-\(maxVisible)")
        }
    }

    /// The icons (or their skeleton) as the controls set them, the defaults left out; the items
    /// map the app's accounts or subscriptions, and the card round them is the app's.
    private var iconsCode: String {
        let widthArgument = SwiftCode.Argument.option("containerWidth", SwiftCode.number(width), default: "160")
        let styleArgument = SwiftCode.Argument.option("style", ".\(style)", default: ".glossy")
        if state == .loading {
            return SwiftCode.call("PackedCircleIconsSkeleton", [widthArgument, styleArgument])
        }
        let items = showsLogos
            ? "subscriptions.map { PackedCircleItem(id: $0.id, iconSource: .brandService($0.domain), amount: $0.amount) }"
            : "accounts.map { PackedCircleItem(id: $0.id, iconSource: $0.icon, amount: $0.balance, tint: $0.color) }"
        return SwiftCode.call("PackedCircleIcons", [
            .labeled("items", items),
            .option("maxVisible", String(maxVisible), default: "5"),
            widthArgument,
            styleArgument,
        ])
    }

    /// Home cards as Tenra draws them: accounts, subscriptions on a shelf, a carousel, most folded.
    private var iconsCases: [SpecimenCase] {
        [
            SpecimenCase("Accounts") {
                style = .glossy; showsLogos = false; inCard = true; maxVisible = 5; width = 160; state = .content
            },
            SpecimenCase("Subscriptions") {
                style = .shelf; showsLogos = true; inCard = true; maxVisible = 5; width = 160; state = .content
            },
            SpecimenCase("Carousel") {
                style = .orbit; showsLogos = false; inCard = false; maxVisible = 6; width = 300; state = .content
            },
            SpecimenCase("Most folded") {
                style = .flat; showsLogos = false; inCard = true; maxVisible = 2; width = 160; state = .content
            },
        ]
    }
}

private struct UnlockMedalPage: View {
    @State private var tier: UnlockMedal.Tier = .platinum
    @State private var symbol = "trophy.fill"
    @State private var replays = 0
    @State private var state: SpecimenState = .content
    @State private var measuring = false
    /// While a moment or the measuring sheet covers the page, its live object gives way to a
    /// still picture: two running 3D views at once is what made it stall.
    @State private var covered = false

    var body: some View {
        ComponentPage(
            name: "UnlockMedal",
            summary: "The hero of an unlock: a metal medal spins in, lands with a beat and a sweep of light, then leans with the phone in front of its tier's rays.",
            since: "9.5.0",
            canvas: .fill,
            notes: [
                "Made for MomentOverlay's hero: the overlay dims the screen and brings the title and the button.",
                "The tier sets the metal and the light: bronze has a halo only, silver and up soft rays turning slowly.",
                "It is a coin with an edge and a back: drag sideways to turn it, let go and it spins on and settles face up. Tap it three times quickly and it is tossed like a coin, landing on either side.",
                "Under Reduce Motion the medal is simply there: no spin, no turning rays, no lean, no toss; a drag still turns it; the beat stays.",
                "The coin is a real 3D object drawn by DesignKit's own Metal renderer: metal reflecting a studio, built in code, no model files. It draws a frame only when it turns and leans with the phone without SwiftUI doing any work; isLive: false is a picture rendered once from it, for a shelf. Measure 3D times it on this device.",
                "TrophyModels.prepare() builds the 3D objects' meshes, light and materials ahead: call it on a screen that may unlock something, and the first medal opens without a pause.",
            ],
            dos: [
                "Show it once, for something earned: a trophy, a summit, a goal reached.",
                "Let the tier mean something the app already counts (a trophy's grade, a goal's size).",
            ],
            donts: [
                "Don't put it in a list or a grid: AchievementMedal is the medal at rest.",
                "Don't use platinum for everything: the rarest tier should feel rare.",
            ],
            anatomy: [
                "Light: a halo in the tier's colour; from silver up, rays turning slowly.",
                "Rim: the metal turning round the edge.",
                "Face: polished metal reflecting a studio, the symbol struck into it.",
                "Edge and back: the coin's milled edge when it turns, rings on the back.",
            ],
            code: code,
            cases: cases
        ) {
            Group {
                if state == .loading {
                    UnlockMedalSkeleton()
                } else {
                    UnlockMedal(systemImage: symbol, tier: tier, isLive: !(covered || measuring))
                        .id("\(tier)\(symbol)\(replays)")
                        .frame(maxWidth: .infinity)
                }
            }
            .sheet(isPresented: $measuring) {
                TrophyRenderingBenchmark(subject: .medal, tier: tier, systemImage: symbol)
            }
            .task { await TrophyModels.prepare(systemImages: ["trophy.fill", "mountain.2.fill", "star.fill", "flag.fill"]) }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Tier", selection: $tier, options: [
                ("Bronze", .bronze), ("Silver", .silver), ("Gold", .gold), ("Platinum", .platinum),
            ])
            ChoiceControl("Symbol", selection: $symbol, options: [
                ("Trophy", "trophy.fill"), ("Mountain", "mountain.2.fill"), ("Star", "star.fill"), ("Flag", "flag.fill"),
            ])
            ActionControl("Replay", systemImage: "arrow.counterclockwise") { replays += 1 }
            ActionControl("Show as a moment", systemImage: "rectangle.stack") {
                covered = MomentPresenter.shared.present(onDismissed: { covered = false }) {
                    MomentOverlay(title: "Platinum", message: "Every trophy of the game.", celebrates: true,
                                  dismissTitle: "Close") {
                        UnlockMedal(systemImage: symbol, tier: tier)
                    }
                }
            }
            ActionControl("Measure 3D", systemImage: "gauge.with.dots.needle.67percent") { measuring = true }
        }
    }

    private var code: String {
        if state == .loading {
            return SwiftCode.call("UnlockMedalSkeleton")
        }
        let medal = SwiftCode.call("UnlockMedal", [
            .text("systemImage", symbol),
            .labeled("tier", ".\(tier.rawValue)"),
        ])
        return SwiftCode.call("MomentOverlay", [
            .text("title", "Platinum"),
            .text("message", "Every trophy of the game."),
            .flag("celebrates", true),
            .text("dismissTitle", "Close"),
        ], trailing: medal)
    }

    /// A game's platinum, a summit reached, a first goal.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Platinum trophy") { tier = .platinum; symbol = "trophy.fill"; state = .content; replays += 1 },
            SpecimenCase("Summit") { tier = .gold; symbol = "mountain.2.fill"; state = .content; replays += 1 },
            SpecimenCase("First goal") { tier = .bronze; symbol = "flag.fill"; state = .content; replays += 1 },
        ]
    }
}

private struct TrophyCupPage: View {
    @State private var tier: UnlockMedal.Tier = .platinum
    @State private var symbol: String? = "star.fill"
    @State private var replays = 0
    @State private var state: SpecimenState = .content
    @State private var measuring = false
    /// While a moment or the measuring sheet covers the page, its live object gives way to a
    /// still picture: two running 3D views at once is what made it stall.
    @State private var covered = false

    var body: some View {
        ComponentPage(
            name: "TrophyCup",
            summary: "A trophy cup as a 3D object: drag it to turn it round, tap to spin it; the light stays on the metal while the handles, the flutes and the symbol turn.",
            since: "9.8.0",
            canvas: .fill,
            notes: [
                "A real 3D object drawn by DesignKit's own Metal renderer: the outline turned on a lathe, fluted metal and a lacquered plinth reflecting a studio, built in code, no model files. It draws a frame only when it turns and leans with the phone without SwiftUI doing any work.",
                "Drag sideways to turn it; let go and it spins on with the finger and settles facing you. A tap spins it round once.",
                "Live it spins in, glows in its tier's colour and leans with the phone; isLive: false is a picture rendered once from it, for a shelf (TrophyShelf(style: .cup)).",
                "Under Reduce Motion the cup is simply there and a tap does not spin it; a drag still turns it.",
                "TrophyModels.prepare() builds the meshes, light and materials ahead, so the first cup opens without a pause. Measure 3D times it on this device.",
            ],
            dos: [
                "Use it where trophies are cups: a games tracker's trophies, a season's win.",
                "Open a cup large on a trophy's screen or in MomentOverlay, the same tier as on the shelf.",
            ],
            donts: [
                "Don't make a grid of live cups: each is a running 3D view. On a shelf they are still pictures.",
                "Don't mix cups and medals for the same kind of award.",
            ],
            anatomy: [
                "Bowl: the metal of its tier, flutes down it, the symbol struck on its front, the dark inside under the rim.",
                "Handles: two loops that pass in front of and behind the bowl as it turns.",
                "Stem and foot: a knot under the bowl, a stepped foot.",
                "Plinth: dark lacquer with a metal plaque on its front.",
            ],
            code: code,
            cases: cases
        ) {
            Group {
                if state == .loading {
                    TrophyCupSkeleton()
                } else {
                    TrophyCup(systemImage: symbol, tier: tier, isLive: !(covered || measuring))
                        .id("\(tier)\(symbol ?? "")\(replays)")
                        .frame(maxWidth: .infinity)
                }
            }
            .sheet(isPresented: $measuring) {
                TrophyRenderingBenchmark(subject: .cup, tier: tier, systemImage: symbol)
            }
            .task { await TrophyModels.prepare(systemImages: ["star.fill", "trophy.fill", "bolt.fill"]) }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Tier", selection: $tier, options: [
                ("Bronze", .bronze), ("Silver", .silver), ("Gold", .gold), ("Platinum", .platinum),
            ])
            ChoiceControl("Symbol", selection: $symbol, options: [
                ("Star", "star.fill"), ("Trophy", "trophy.fill"), ("Bolt", "bolt.fill"), ("None", nil),
            ])
            ActionControl("Replay", systemImage: "arrow.counterclockwise") { replays += 1 }
            ActionControl("Show as a moment", systemImage: "rectangle.stack") {
                covered = MomentPresenter.shared.present(onDismissed: { covered = false }) {
                    MomentOverlay(title: "Platinum", message: "Every trophy of the game.", celebrates: true,
                                  dismissTitle: "Close") {
                        TrophyCup(systemImage: symbol, tier: tier)
                    }
                }
            }
            ActionControl("Measure 3D", systemImage: "gauge.with.dots.needle.67percent") { measuring = true }
        }
    }

    private var code: String {
        if state == .loading {
            return SwiftCode.call("TrophyCupSkeleton")
        }
        return SwiftCode.call("TrophyCup", [
            symbol.map { SwiftCode.Argument.text("systemImage", $0) },
            .labeled("tier", ".\(tier.rawValue)"),
        ])
    }

    /// A game's platinum, a gold trophy, a plain bronze cup.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Platinum trophy") { tier = .platinum; symbol = "star.fill"; state = .content; replays += 1 },
            SpecimenCase("Gold trophy") { tier = .gold; symbol = "bolt.fill"; state = .content; replays += 1 },
            SpecimenCase("Plain bronze") { tier = .bronze; symbol = nil; state = .content; replays += 1 },
        ]
    }
}

/// A game's trophies for the TrophyShelf page.
enum TrophySamples {
    static let items: [TrophyShelf.Item] = [
        .init(id: "plat", title: "Astro Bot", detail: "12 Dec", systemImage: "trophy.fill", tier: .platinum, isEarned: true, isNew: true),
        .init(id: "g1", title: "Speedrunner", detail: "9 Dec", systemImage: "bolt.fill", tier: .gold, isEarned: true),
        .init(id: "s1", title: "Collector", detail: "2 Dec", systemImage: "star.fill", tier: .silver, isEarned: true),
        .init(id: "b1", title: "First steps", detail: "28 Nov", systemImage: "flag.fill", tier: .bronze, isEarned: true),
        .init(id: "s2", title: "Explorer", detail: "7 of 10 worlds", systemImage: "map.fill", tier: .silver, isEarned: false),
        .init(id: "g2", title: "No damage", detail: "Not started", systemImage: "shield.fill", tier: .gold, isEarned: false),
    ]
}

private struct TrophyShelfPage: View {
    @State private var columns = 3
    @State private var style: TrophyShelf.Style = .medal
    @State private var showsSummary = true
    @State private var showsLocked = true
    @State private var opened: TrophyShelf.Item?
    @State private var replays = 0
    @State private var state: SpecimenState = .content

    private var items: [TrophyShelf.Item] {
        showsLocked ? TrophySamples.items : TrophySamples.items.filter(\.isEarned)
    }

    var body: some View {
        ComponentPage(
            name: "TrophyShelf",
            summary: "A collection of medals: how many are earned over a bar, the earned ones in their metal, the rest as locked silhouettes, the newest marked New. Tap one to open it.",
            since: "9.6.0",
            canvas: .fill,
            notes: [
                "style: .cup puts trophy cups on plinths on the shelf (TrophyCup), as a games tracker's trophies; .medal round medals.",
                "The medals are UnlockMedals drawn still (isLive: false), so a shelf of fifty costs no more than its pictures.",
                "The earned ones swing in one after another as the shelf appears; under Reduce Motion nothing swings.",
                "VoiceOver reads each medal as its title, then Locked or New and its detail.",
            ],
            styles: TrophyShelf.Style.allCases.map(\.rawValue),
            dos: [
                "Open a medal large on a tap: an UnlockMedal in a MomentOverlay, the same tier.",
                "Show what is left: a locked medal's detail says how far along it is.",
            ],
            donts: [
                "Don't mix collections on one shelf: one game's trophies, one season's summits.",
                "Don't mark everything New: only what was earned since the person last looked.",
            ],
            anatomy: [
                "Summary: how many are earned, a bar of the share.",
                "Medal: the metal of its tier, or a grey disc with a lock.",
                "New: a filled badge on the medal's corner.",
                "Title and detail: under the medal, two lines each.",
            ],
            code: code,
            cases: cases
        ) {
            if state == .loading {
                TrophyShelfSkeleton(count: items.count, columns: columns, style: style, showsSummary: showsSummary)
            } else {
                TrophyShelf(items, columns: columns, style: style,
                            summary: showsSummary ? "\(items.filter(\.isEarned).count) of \(items.count) earned" : nil) { item in
                    if item.isEarned { opened = item }
                }
                .id(replays)
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Style", selection: $style, options: [("Medals", .medal), ("Cups", .cup)])
            StepperControl("Columns", value: $columns, in: 2...4)
            ToggleControl("Summary", isOn: $showsSummary)
            ToggleControl("Locked medals", isOn: $showsLocked)
            ActionControl("Replay", systemImage: "arrow.counterclockwise") { replays += 1 }
        }
        .onChange(of: opened) { _, item in
            guard let item else { return }
            MomentPresenter.shared.present(onDismissed: { opened = nil }) {
                MomentOverlay(title: item.title, message: item.detail, celebrates: item.isNew, dismissTitle: "Close") {
                    if style == .cup {
                        TrophyCup(systemImage: item.systemImage, tier: item.tier, animatesOnAppear: false)
                    } else {
                        UnlockMedal(systemImage: item.systemImage, tier: item.tier, animatesOnAppear: false)
                    }
                }
            }
        }
    }

    private var code: String {
        if state == .loading {
            return SwiftCode.call("TrophyShelfSkeleton", [
                .number("count", Double(items.count), default: 6),
                .number("columns", Double(columns), default: 3),
                style == .cup ? .labeled("style", ".cup") : nil,
                .flag("showsSummary", showsSummary, default: true),
            ])
        }
        return SwiftCode.call("TrophyShelf", [
            .positional("trophies"),
            .number("columns", Double(columns), default: 3),
            style == .cup ? .labeled("style", ".cup") : nil,
            showsSummary ? .text("summary", "4 of 6 earned") : nil,
        ], trailing: "trophy in open(trophy)")
    }

    /// A game's trophies, a season's summits without the locked ones, a narrow shelf.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Game trophies") { columns = 3; style = .cup; showsSummary = true; showsLocked = true; state = .content; replays += 1 },
            SpecimenCase("Earned only") { columns = 4; style = .medal; showsSummary = false; showsLocked = false; state = .content; replays += 1 },
            SpecimenCase("Two columns") { columns = 2; showsSummary = true; showsLocked = true; state = .content; replays += 1 },
        ]
    }
}

private struct AchievementMedalPage: View {
    @State private var isEarned = true
    @State private var size = 64.0
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "AchievementMedal",
            summary: "A round medal: in its colour once earned, grey until then.",
            since: "1.12.0",
            apps: [.dalada, .platina],
            code: medalCode,
            cases: medalCases
        ) {
            if state == .loading {
                AchievementMedalSkeleton(size: size)
            } else {
                AchievementMedal(systemImage: "figure.hiking", color: .green, isEarned: isEarned, size: size)
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Earned", isOn: $isEarned)
            SliderControl("Size", value: $size, in: 32...96, step: 4) { "\(Int($0)) pt" }
        }
    }

    /// The medal (or its skeleton) as the controls set it, its colour from the palette.
    private var medalCode: String {
        let sizeCode = SwiftCode.number(size)
        if state == .loading {
            return SwiftCode.call("AchievementMedalSkeleton", [.labeled("size", sizeCode)])
        }
        return SwiftCode.call("AchievementMedal", [
            .text("systemImage", "figure.hiking"),
            .labeled("color", "AppColors.Palette.green.color"),
            .labeled("isEarned", isEarned ? "true" : "false"),
            .labeled("size", sizeCode),
        ])
    }

    /// Medals on a profile, in a list and on a moment of success.
    private var medalCases: [SpecimenCase] {
        [
            SpecimenCase("Earned") { isEarned = true; size = 64; state = .content },
            SpecimenCase("Not yet") { isEarned = false; size = 64; state = .content },
            SpecimenCase("In a list") { isEarned = true; size = 40; state = .content },
            SpecimenCase("Large") { isEarned = true; size = 96; state = .content },
        ]
    }
}

private struct AchievementTilePage: View {
    @State private var isEarned = false
    @State private var showsProgress = true
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "AchievementTile",
            summary: "A medal with its title under it and, while not earned, the progress towards it.",
            since: "1.12.0",
            apps: [.dalada],
            code: achievementCode,
            cases: achievementCases
        ) {
            if state == .loading {
                AchievementTileSkeleton(medalSize: 64)
            } else {
                AchievementTile(title: "10 trips", systemImage: "map.fill", color: .blue, isEarned: isEarned,
                                medalSize: 64, progressText: showsProgress ? "7 of 10" : nil)
                    .frame(width: 120)
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Earned", isOn: $isEarned)
            ToggleControl("Progress", isOn: $showsProgress)
        }
    }

    /// The tile (or its skeleton) as the controls set it, its colour from the palette.
    private var achievementCode: String {
        if state == .loading {
            return SwiftCode.call("AchievementTileSkeleton", [.labeled("medalSize", "AppIconSize.Tile.xl")])
        }
        return SwiftCode.call("AchievementTile", [
            .text("title", "10 trips"),
            .text("systemImage", "map.fill"),
            .labeled("color", "AppColors.Palette.blue.color"),
            .labeled("isEarned", isEarned ? "true" : "false"),
            .labeled("medalSize", "AppIconSize.Tile.xl"),
            showsProgress ? .text("progressText", "7 of 10") : nil,
        ])
    }

    /// An achievement on its way, earned, and not started.
    private var achievementCases: [SpecimenCase] {
        [
            SpecimenCase("In progress") { isEarned = false; showsProgress = true; state = .content },
            SpecimenCase("Earned") { isEarned = true; showsProgress = true; state = .content },
            SpecimenCase("Locked") { isEarned = false; showsProgress = false; state = .content },
        ]
    }
}

private struct AchievementProgressRowPage: View {
    @State private var fraction = 0.7
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "AchievementProgressRow",
            summary: "The achievement closest to being earned: “Up next:”, its title, the progress and a bar.",
            since: "1.12.0",
            apps: [.dalada],
            canvas: .fill,
            code: rowCode,
            cases: rowCases
        ) {
            if state == .loading {
                AchievementProgressRowSkeleton()
            } else {
                AchievementProgressRow(label: "Up next:", title: "10 trips",
                                       progressText: "\(Int(fraction * 10)) of 10", fraction: fraction,
                                       systemImage: "map.fill", color: .blue)
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Progress", value: $fraction, in: 0...1, step: 0.1) { "\(Int($0 * 100))%" }
        }
    }

    /// The row (or its skeleton) as the controls set it, its colour from the palette.
    private var rowCode: String {
        if state == .loading {
            return SwiftCode.call("AchievementProgressRowSkeleton")
        }
        return SwiftCode.call("AchievementProgressRow", [
            .text("label", "Up next:"),
            .text("title", "10 trips"),
            .text("progressText", String(Int(fraction * 10)) + " of 10"),
            .labeled("fraction", SwiftCode.number(fraction)),
            .text("systemImage", "map.fill"),
            .labeled("color", "AppColors.Palette.blue.color"),
        ])
    }

    /// The next achievement from its start to its last step.
    private var rowCases: [SpecimenCase] {
        [
            SpecimenCase("Not started") { fraction = 0; state = .content },
            SpecimenCase("Halfway") { fraction = 0.5; state = .content },
            SpecimenCase("Almost there") { fraction = 0.9; state = .content },
        ]
    }
}

private struct ThumbnailPlaceholderPage: View {
    @State private var tint = 0
    /// The symbol on the tint; the cases set it.
    @State private var symbol = "tent.fill"

    var body: some View {
        ComponentPage(
            name: "ThumbnailPlaceholder",
            summary: "The picture of a ThumbnailCard or ThumbnailRow when there is no photo: a symbol on a pale tint.",
            since: "1.12.0",
            apps: [.dalada],
            code: placeholderCode,
            cases: placeholderCases
        ) {
            ThumbnailPlaceholder(systemImage: symbol, tint: [AppColors.accent, .orange, .teal][tint])
                .frame(width: 200, height: 110)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.md))
        } controls: {
            ChoiceControl("Tint", selection: $tint, options: [("Accent", 0), ("Orange", 1), ("Teal", 2)])
        }
    }

    /// The placeholder as the controls set it, the orange and the teal from the palette.
    private var placeholderCode: String {
        let tints = ["AppColors.accent", "AppColors.Palette.orange.color", "AppColors.Palette.teal.color"]
        return SwiftCode.call("ThumbnailPlaceholder", [
            .text("systemImage", symbol),
            .option("tint", tints[tint], default: "AppColors.accent"),
        ])
    }

    /// Places with no photo yet: a camp, a lake, a trail.
    private var placeholderCases: [SpecimenCase] {
        [
            SpecimenCase("Camp") { symbol = "tent.fill"; tint = 1 },
            SpecimenCase("Lake") { symbol = "drop.fill"; tint = 2 },
            SpecimenCase("Trail") { symbol = "figure.hiking"; tint = 0 },
        ]
    }
}

private struct SquareImageCropperPage: View {
    @State private var cropping: GalleryCropSample?
    @State private var result: UIImage?

    var body: some View {
        ComponentPage(
            name: "SquareImageCropper",
            summary: "Crops a picture to a square for an icon of the person's own: a finger moves it, two fingers zoom it, the page outside the square is veiled.",
            since: "8.5.0",
            apps: [.tenra],
            notes: [
                "IconPicker's Photo tab opens it after the photo library when the app sets DesignKitIconPhotos.save, which keeps the square and returns its icon.",
                "The picture fills the square to start and never gets smaller than it; up to six times bigger.",
                "SquareImageCropper.downsampled(_:) reads a big photo at 2048 px, upright; crop(_:square:scale:offset:outputSize:) is the pure crop.",
            ],
            code: cropperCode
        ) {
            VStack(spacing: AppSpacing.lg) {
                PhotoTile(image: result, size: 120)
                Button("Crop a photo") {
                    cropping = GalleryCropSample(image: GalleryCropSample.picture())
                }
                .dsButton()
            }
            .fullScreenCover(item: $cropping) { sample in
                SquareImageCropper(image: sample.image) { cropped in
                    result = cropped
                    cropping = nil
                } onCancel: {
                    cropping = nil
                }
            }
        } controls: {
            EmptyView()
        }
    }

    /// The cropper over the picked photo: the square goes to the app, Cancel closes it.
    private var cropperCode: String {
        "SquareImageCropper(image: photo) { cropped in\n" + SwiftCode.indent("saveIcon(cropped)")
            + "\n} onCancel: {\n" + SwiftCode.indent("isCropping = false") + "\n}"
    }
}

/// A picture to crop: a 4:3 gallery photo drawn as an image.
struct GalleryCropSample: Identifiable {
    let id = UUID()
    let image: UIImage

    @MainActor
    static func picture() -> UIImage {
        let renderer = ImageRenderer(
            content: GalleryPhotoView(photo: GalleryPhoto.samples[0]).frame(width: 400, height: 300)
        )
        renderer.scale = 2
        return renderer.uiImage ?? UIImage()
    }
}

private struct PhotoTilePage: View {
    @State private var hasPhoto = true
    @State private var size = 88.0
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "PhotoTile",
            summary: "A photo cropped to a square on the muted background, with rounded corners: the tile of photo rows and grids, a picked photo's preview.",
            since: "2.8.0",
            apps: [.dalada, .platina],
            notes: [
                "The app passes the image view (its loader, its cache); PhotoTile(image:) takes a UIImage and shows the photo symbol without one.",
                "size: nil fills the width and stays square (a grid cell).",
            ],
            code: photoTileCode,
            cases: photoTileCases
        ) {
            if state == .loading {
                PhotoTileSkeleton(size: size)
            } else if hasPhoto {
                PhotoTile(size: size) { GalleryPhotoView(photo: GalleryPhoto.samples[0]) }
            } else {
                PhotoTile(image: nil, size: size)
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Photo", isOn: $hasPhoto)
            SliderControl("Size", value: $size, in: 64...160, step: 8)
        }
    }

    /// The tile (or its skeleton) as the controls set it: the app's photo view, or no photo.
    private var photoTileCode: String {
        let sizeArgument = SwiftCode.Argument.number("size", size, default: 88)
        if state == .loading {
            return SwiftCode.call("PhotoTileSkeleton", [sizeArgument])
        }
        if !hasPhoto {
            return SwiftCode.call("PhotoTile", [.labeled("image", "nil"), sizeArgument])
        }
        return SwiftCode.call("PhotoTile", [sizeArgument], trailing: "RemotePhoto(key: photo.path, url: photo.url)")
    }

    /// Tiles of a photo row, a picked photo with none yet, a large preview, a small one.
    private var photoTileCases: [SpecimenCase] {
        [
            SpecimenCase("Photo") { hasPhoto = true; size = 88; state = .content },
            SpecimenCase("No photo") { hasPhoto = false; size = 88; state = .content },
            SpecimenCase("Large") { hasPhoto = true; size = 160; state = .content },
            SpecimenCase("Small") { hasPhoto = true; size = 64; state = .content },
        ]
    }
}

private struct RemotePhotoPage: View {
    @State private var attempt = 0
    @State private var hasURL = true
    @State private var state: SpecimenState = .content
    @State private var loading: RemotePhotoLoading = .skeleton

    var body: some View {
        ComponentPage(
            name: "RemotePhoto",
            summary: "A photo the app loads by key and URL: a skeleton while it loads, then the photo, coming into focus in its place.",
            since: "3.1.0",
            apps: [.dalada, .platina],
            notes: [
                "The app loads it: DesignKitPhotoLoader.loader (its cache, its signed links) and .cached (a photo it already holds shows at once, with no skeleton). Without a loader it downloads the URL itself.",
                "Fills the frame it is given and does not clip: put it in a PhotoTile, a grid cell, a card.",
                "placeholderKey: a smaller version shown, with the shimmer over it, while this one loads (the thumbnail under the full photo).",
                "No URL, or a failed load: the photo symbol.",
                "A slow load of a large photo comes into focus; a quick one (from the app's disk) or a small photo (an icon, a thumbnail) fades in over 0.15 s, so a list of icons does not blur in at once. Once shown, the view keeps the photo, even when the app's cache lets it go (8.23.0).",
                ".remotePhotoLoading(.still) (8.15.0): a still grey, or the small version blurred, with no shimmer and no symbol, for a picture behind text and buttons. .heroBackground(picture:) sets it.",
                ".remotePhotoLoading(.hidden) (8.17.0): nothing while it loads, nor when it fails, for a cut-out figure over another picture. .heroBackground(picture:subject:) sets it on its figure.",
            ],
            code: remoteCode,
            cases: remoteCases
        ) {
            HStack(spacing: AppSpacing.md) {
                ForEach(0..<3, id: \.self) { index in
                    PhotoTile {
                        if state == .loading {
                            RemotePhotoSkeleton()
                        } else {
                            RemotePhoto(
                                key: GalleryPhotos.key(index, attempt: attempt),
                                url: hasURL ? GalleryPhotos.url(index) : nil
                            )
                        }
                    }
                }
            }
            .remotePhotoLoading(loading)
            // A new attempt is a new photo: its task loads it again.
            .id(attempt)
        } controls: {
            StateControl(state: $state)
            ChoiceControl("While loading", selection: $loading, options: [("Skeleton", RemotePhotoLoading.skeleton), ("Still", .still), ("Hidden", .hidden)])
            ToggleControl("URL", isOn: $hasURL)
            ActionControl("Load again", systemImage: "arrow.clockwise") { attempt += 1 }
        }
    }

    /// One photo of the row as the controls set it, in its tile, with how it looks while it loads.
    private var remoteCode: String {
        let photo = state == .loading
            ? SwiftCode.call("RemotePhotoSkeleton")
            : SwiftCode.call("RemotePhoto", [.labeled("key", "photo.path"), .labeled("url", hasURL ? "photo.url" : "nil")])
        let tile = SwiftCode.call("PhotoTile", [], trailing: photo)
        if loading == .skeleton {
            return tile
        }
        return SwiftCode.modifier(tile, "remotePhotoLoading", [.positional(".\(loading)")])
    }

    /// Photos as they come in: a tile, no address, behind text, a cut-out figure.
    private var remoteCases: [SpecimenCase] {
        [
            SpecimenCase("Photo") { hasURL = true; loading = .skeleton; state = .content; attempt += 1 },
            SpecimenCase("No address") { hasURL = false; loading = .skeleton; state = .content; attempt += 1 },
            SpecimenCase("Behind text") { hasURL = true; loading = .still; state = .content; attempt += 1 },
            SpecimenCase("Cut-out figure") { hasURL = true; loading = .hidden; state = .content; attempt += 1 },
        ]
    }
}

private struct PhotoStripPage: View {
    @State private var photos = GalleryPhoto.samples
    @State private var removable = false
    @State private var opened: GalleryPhoto?
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "PhotoStrip",
            summary: "A row of photo tiles that scrolls sideways: a report's photos (a tap opens one), or the photos picked for a form, each with a remove button.",
            since: "2.8.0",
            apps: [.dalada],
            canvas: .fill,
            code: stripCode,
            cases: stripCases
        ) {
            if state == .loading {
                PhotoStripSkeleton()
            } else if removable {
                PhotoStrip(photos, onRemove: { photo in
                    withAnimation(AppAnimation.gentleSpring) { photos.removeAll { $0.id == photo.id } }
                }) { GalleryPhotoView(photo: $0) }
            } else {
                PhotoStrip(photos, onOpen: { opened = $0 }) { GalleryPhotoView(photo: $0) }
                    .fullScreenCover(item: $opened) { photo in
                        PhotoViewer(photos, selection: photo.id) { GalleryPhotoView(photo: $0, fits: true) }
                    }
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Removable", isOn: $removable)
            ActionControl("Restore photos") { photos = GalleryPhoto.samples }
        }
    }

    /// The strip (or its skeleton) as the controls set it: a tap opens a photo, or ✕ removes it.
    private var stripCode: String {
        if state == .loading {
            return SwiftCode.call("PhotoStripSkeleton")
        }
        let action: SwiftCode.Argument = removable
            ? .labeled("onRemove", "{ remove($0) }")
            : .labeled("onOpen", "{ opened = $0 }")
        return SwiftCode.call("PhotoStrip", [.positional("photos"), action],
                              trailing: "RemotePhoto(key: $0.path, url: $0.url)")
    }

    /// A report's photos, the photos picked for a form, a single one.
    private var stripCases: [SpecimenCase] {
        [
            SpecimenCase("Report") {
                photos = GalleryPhoto.samples; removable = false; state = .content
            },
            SpecimenCase("Picked for a form") {
                photos = Array(GalleryPhoto.samples.prefix(3)); removable = true; state = .content
            },
            SpecimenCase("One photo") {
                photos = Array(GalleryPhoto.samples.prefix(1)); removable = false; state = .content
            },
        ]
    }
}

private struct PhotoGridPage: View {
    @State private var style: PhotoGridStyle = .rounded
    @State private var opened: GalleryPhoto?
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "PhotoGrid",
            summary: "Square photo cells in columns: a person's photos (rounded, small gaps) or a gallery (square cells, hairline gaps, the next page loaded as the last cell appears).",
            since: "2.8.0",
            apps: [.dalada],
            canvas: .fill,
            notes: ["Lazy: put it in a ScrollView. onReachEnd loads the next page."],
            styles: ["rounded", "edgeToEdge"],
            code: gridCode,
            cases: gridCases
        ) {
            if state == .loading {
                PhotoGridSkeleton(style: style)
            } else {
                PhotoGrid(GalleryPhoto.samples, style: style, onOpen: { opened = $0 },
                          label: { $0.caption }) { GalleryPhotoView(photo: $0) }
                    .fullScreenCover(item: $opened) { photo in
                        PhotoViewer(GalleryPhoto.samples, selection: photo.id) { GalleryPhotoView(photo: $0, fits: true) }
                    }
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Style", selection: $style, options: [("Rounded", .rounded), ("Edge to edge", .edgeToEdge)])
        }
    }

    /// The grid (or its skeleton) as the controls set it, the default style left out.
    private var gridCode: String {
        let styleArgument = SwiftCode.Argument.option("style", ".\(style)", default: ".rounded")
        if state == .loading {
            return SwiftCode.call("PhotoGridSkeleton", [styleArgument])
        }
        return SwiftCode.call("PhotoGrid", [
            .positional("photos"),
            styleArgument,
            .labeled("onOpen", "{ opened = $0 }"),
            .labeled("label", "{ $0.caption }"),
        ], trailing: "RemotePhoto(key: $0.path, url: $0.url)")
    }

    /// A person's photos on a profile, a gallery that fills the screen.
    private var gridCases: [SpecimenCase] {
        [
            SpecimenCase("Profile") { style = .rounded; state = .content },
            SpecimenCase("Gallery") { style = .edgeToEdge; state = .content },
        ]
    }
}

private struct PhotoCarouselPage: View {
    @State private var count = 3.0
    @State private var opened: GalleryPhoto?
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "PhotoCarousel",
            summary: "The photos of a post, one at a time in a rounded 4:3 frame, swiped sideways with page dots; a tap opens the photo.",
            since: "2.8.0",
            apps: [.dalada],
            canvas: .fill,
            code: carouselCode,
            cases: carouselCases
        ) {
            let photos = Array(GalleryPhoto.samples.prefix(Int(count)))
            if state == .loading {
                PhotoCarouselSkeleton()
            } else {
                PhotoCarousel(photos, onOpen: { opened = $0 }) { GalleryPhotoView(photo: $0) }
                    .fullScreenCover(item: $opened) { photo in
                        PhotoViewer(photos, selection: photo.id) { GalleryPhotoView(photo: $0, fits: true) }
                    }
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Photos", value: $count, in: 1...6, step: 1)
        }
    }

    /// The carousel (or its skeleton); a tap opens the photo.
    private var carouselCode: String {
        if state == .loading {
            return SwiftCode.call("PhotoCarouselSkeleton")
        }
        return SwiftCode.call("PhotoCarousel", [.positional("photos"), .labeled("onOpen", "{ opened = $0 }")],
                              trailing: "RemotePhoto(key: $0.path, url: $0.url)")
    }

    /// Posts with one photo, a few, the most a post holds here.
    private var carouselCases: [SpecimenCase] {
        [
            SpecimenCase("One photo") { count = 1; state = .content },
            SpecimenCase("Post") { count = 3; state = .content },
            SpecimenCase("Full post") { count = 6; state = .content },
        ]
    }
}

private struct PhotoViewerPage: View {
    @State private var opened: GalleryPhoto?
    @State private var showsCaption = true
    @State private var showsMenu = true

    var body: some View {
        ComponentPage(
            name: "PhotoViewer",
            summary: "Photos full screen: swiped sideways, pinch or double-tap to zoom, drag the zoomed photo. An optional caption with \"2 / 5\" and a menu in the top bar.",
            since: "2.8.0",
            apps: [.dalada, .platina],
            notes: [
                "Present it with .fullScreenCover; it closes itself. Pass the photo fitted (.scaledToFit()): the viewer zooms it.",
                "At 1× a drag turns the page; zoomed in, it moves the photo. VoiceOver zooms with its own gesture.",
            ],
            code: viewerCode,
            cases: viewerCases
        ) {
            Button("Open the viewer") { opened = GalleryPhoto.samples[0] }
                .dsButton(.secondary)
                .fullScreenCover(item: $opened) { photo in
                    viewer(selection: photo.id)
                }
        } controls: {
            ToggleControl("Caption", isOn: $showsCaption)
            ToggleControl("Menu", isOn: $showsMenu)
        }
    }

    /// The viewer as the controls set it, full screen over the grid it opens from; the photo
    /// fitted, the caption and the menu for the photo on screen.
    private var viewerCode: String {
        var viewer = SwiftCode.call("PhotoViewer", [.positional("photos"), .labeled("selection", "start.id")],
                                    trailing: "RemotePhoto(key: $0.path, url: $0.url, contentMode: .fit)")
        if showsCaption {
            var caption = SwiftCode.modifier(SwiftCode.call("Text", [.positional("photo.caption")]),
                                             "font", [.positional("AppTypography.bodyEmphasis")])
            if showsMenu {
                let credit = SwiftCode.modifier(SwiftCode.call("Text", [.positional("photo.credit")]),
                                                "font", [.positional("AppTypography.caption")])
                caption += "\n" + SwiftCode.modifier(credit, "foregroundStyle", [.positional(".white.opacity(0.8)")])
                viewer += " caption: { photo in\n" + SwiftCode.indent(caption) + "\n} actions: { photo in\n"
                    + SwiftCode.indent("photo.isMine ? nil : ReportMenu(photo: photo)") + "\n}"
            } else {
                viewer += " caption: { photo in\n" + SwiftCode.indent(caption) + "\n}"
            }
        }
        let grid = SwiftCode.call("PhotoGrid", [.positional("photos"), .labeled("onOpen", "{ opened = $0 }")],
                                  trailing: "RemotePhoto(key: $0.path, url: $0.url)")
        let cover = ".fullScreenCover(item: $opened) { start in\n" + SwiftCode.indent(viewer) + "\n}"
        return grid + "\n" + SwiftCode.indent(cover)
    }

    /// Someone else's photos with a caption and a menu, a caption alone, the photos alone.
    private var viewerCases: [SpecimenCase] {
        [
            SpecimenCase("With menu") { showsCaption = true; showsMenu = true },
            SpecimenCase("Caption only") { showsCaption = true; showsMenu = false },
            SpecimenCase("Photos only") { showsCaption = false; showsMenu = false },
        ]
    }

    @ViewBuilder
    private func viewer(selection: Int) -> some View {
        let photos = GalleryPhoto.samples
        if showsCaption && showsMenu {
            PhotoViewer(photos, selection: selection) { GalleryPhotoView(photo: $0, fits: true) } caption: { photo in
                Text(photo.caption).font(AppTypography.bodyEmphasis)
                Text("Aida · 12 May 2026").font(AppTypography.caption).foregroundStyle(.white.opacity(0.8))
            } actions: { (photo: GalleryPhoto) -> GalleryReportMenu? in
                // The first photo is "yours": no menu for it.
                photo.id == 0 ? nil : GalleryReportMenu()
            }
        } else if showsCaption {
            PhotoViewer(photos, selection: selection) { GalleryPhotoView(photo: $0, fits: true) } caption: { photo in
                Text(photo.caption).font(AppTypography.bodyEmphasis)
            }
        } else {
            PhotoViewer(photos, selection: selection) { GalleryPhotoView(photo: $0, fits: true) }
        }
    }
}

/// The viewer's menu for someone else's photo.
private struct GalleryReportMenu: View {
    var body: some View {
        Menu {
            Button("Report", systemImage: "flag") {}
        } label: {
            Image(systemName: "ellipsis")
        }
    }
}

private struct ShareCardFramePage: View {
    @State private var format: ShareCard.Format = .story
    @State private var hasPhoto = false
    @State private var hasIcon = false
    @State private var typeface: ShareCard.BrandTypeface = .rounded
    /// 0: a photo or a gradient under the content; 1: led by wide art; 2: by a square cover; 3: no picture.
    @State private var lead = 0
    @State private var covers: [Int: ShareCard.Cover] = [:]

    var body: some View {
        ComponentPage(
            name: "ShareCardFrame",
            summary: "A picture to share in Stories or a chat: led by a picture in its own colour, or a photo under a dark gradient (or a gradient alone); the content, and the brand at the foot.",
            since: "2.8.0",
            apps: [.tenra, .dalada, .platina],
            notes: [
                "An image, not a screen: fixed point sizes (360 wide, rendered at 3× to 1080 px), the same colours in light and dark.",
                "ShareCardSheet renders it, lets the person pick Stories or post, and shares it.",
                "8.16.0: brandIcon puts the app's icon before its name, in the home screen's rounded square, and ShareCard.Style(brandTypeface: .inter) sets the name in Inter, so a shared picture says which app it is from.",
                "9.27.0: cover: leads the card with a picture, from ShareCard.Cover.make: wide art melts into the page of its colour (PagePalette), a square cover lies on its own blur, and a stand-in is drawn when there is neither. Text is black or white by the picture, at least 4.5:1; Stories keep clear of what Instagram draws over them.",
                "ShareCard.font(_:weight:) sets a card's text in Inter at a fixed size.",
            ],
            dos: [
                "Make the cover in ShareCardSheet's load: its colours and blur are worked out once, off the main thread.",
            ],
            donts: [
                "Put a Spacer in the content of a card with a cover: the picture takes the room the content leaves.",
            ],
            code: frameCode,
            cases: frameCases
        ) {
            specimen
            .scaleEffect(0.6)
            .frame(width: format.width * 0.6, height: format.height * 0.6)
            .task {
                covers = [
                    1: await .make(art: GallerySharePhoto.wide, picture: nil),
                    2: await .make(art: nil, picture: GallerySharePhoto.square),
                    3: await .make(art: nil, picture: nil, standIn: GalleryAppIcon.symbol),
                ]
            }
        } controls: {
            ChoiceControl("Format", selection: $format, options: ShareCard.Format.allCases.map { ($0.title, $0) })
            ChoiceControl("Led by", selection: $lead, options: [("Nothing", 0), ("Art", 1), ("Cover", 2), ("Stand-in", 3)])
            if lead == 0 {
                ToggleControl("Photo", isOn: $hasPhoto)
            }
            ToggleControl("App icon", isOn: $hasIcon)
            ChoiceControl("Name", selection: $typeface, options: [("Rounded", .rounded), ("Inter", .inter)])
        }
    }

    private var style: ShareCard.Style {
        ShareCard.Style(
            top: ShareCard.Style.standard.top,
            bottom: ShareCard.Style.standard.bottom,
            accent: ShareCard.Style.standard.accent,
            brandTypeface: typeface
        )
    }

    @ViewBuilder
    private var specimen: some View {
        if let cover = covers[lead] {
            ShareCardFrame(
                format: format,
                brand: "Dalada",
                brandIcon: hasIcon ? GalleryAppIcon.image : nil,
                caption: "12 May 2026",
                cover: cover,
                style: style
            ) {
                GalleryCoverCardContent(format: format)
            }
        } else {
            ShareCardFrame(
                format: format,
                brand: "Dalada",
                brandIcon: hasIcon ? GalleryAppIcon.image : nil,
                site: "dalada.kz",
                photo: hasPhoto ? GallerySharePhoto.image : nil,
                style: style
            ) {
                GalleryShareCardContent(format: format)
            }
        }
    }

    /// The frame as the controls set it, the defaults left out; the content is the app's.
    private var frameCode: String {
        let formatCode = "." + format.rawValue
        let iconCode = "UIImage(named: " + SwiftCode.string("AppIconImage") + ")"
        let arguments: [SwiftCode.Argument?] = [
            .labeled("format", formatCode),
            .text("brand", "Dalada"),
            hasIcon ? .labeled("brandIcon", iconCode) : nil,
            lead == 0 ? .text("site", "dalada.kz") : .text("caption", "12 May 2026"),
            lead > 0 ? .labeled("cover", "cover") : nil,
            lead == 0 && hasPhoto ? .labeled("photo", "photo") : nil,
            typeface == .inter ? .labeled("style", interStyleCode) : nil,
        ]
        return SwiftCode.call("ShareCardFrame", arguments, trailing: frameContentCode)
    }

    /// The standard colours with the name in Inter, as the preview sets them.
    private var interStyleCode: String {
        SwiftCode.call("ShareCard.Style", [
            .labeled("top", "ShareCard.Style.standard.top"),
            .labeled("bottom", "ShareCard.Style.standard.bottom"),
            .labeled("accent", "ShareCard.Style.standard.accent"),
            .labeled("brandTypeface", ".inter"),
        ])
    }

    /// A short version of the sample content: the title and a stat, in fixed point sizes.
    private var frameContentCode: String {
        let titleSize = format == .story ? 32 : 28
        let titleText = "Text(" + SwiftCode.string("Kapchagay weekend") + ")"
        let titleFont = ".system(size: " + String(titleSize) + ", weight: .bold)"
        let titleLine = SwiftCode.modifier(titleText, "font", [.positional(titleFont)])
        if lead > 0 {
            let coverFont = "ShareCard.font(" + String(format == .story ? 32 : 28) + ", weight: .bold)"
            return SwiftCode.modifier(titleText, "font", [.positional(coverFont)])
        }
        let stat = SwiftCode.call("ShareCardStat", [.text("value", "12.4 km"), .text("title", "Distance")])
        return [titleLine, "Spacer(minLength: 0)", stat].joined(separator: "\n")
    }

    /// Share pictures as the apps make them.
    private var frameCases: [SpecimenCase] {
        [
            SpecimenCase("Led by art") {
                format = .story; lead = 1; hasIcon = true; typeface = .inter
            },
            SpecimenCase("Led by a cover") {
                format = .post; lead = 2; hasIcon = true; typeface = .inter
            },
            SpecimenCase("With photo") {
                format = .story; lead = 0; hasPhoto = true; hasIcon = true; typeface = .rounded
            },
            SpecimenCase("No photo") {
                format = .story; lead = 0; hasPhoto = false; hasIcon = false; typeface = .rounded
            },
            SpecimenCase("Post") {
                format = .post; lead = 0; hasPhoto = true; hasIcon = false; typeface = .rounded
            },
            SpecimenCase("Inter name") {
                format = .post; lead = 0; hasPhoto = false; hasIcon = true; typeface = .inter
            },
        ]
    }
}

/// A sample card's content: kicker, title, date, stats.
struct GalleryShareCardContent: View {
    let format: ShareCard.Format

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Fishing", systemImage: "fish")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(ShareCard.Style.standard.accent)
            Text("Kapchagay weekend")
                .font(.system(size: format == .story ? 32 : 28, weight: .bold))
                .lineLimit(2)
            Text("12 May 2026")
                .font(.system(size: 14))
                .opacity(0.7)
        }
        Spacer(minLength: 0)
        HStack(alignment: .top, spacing: 12) {
            ShareCardStat(value: "12.4 km", title: "Distance")
            ShareCardStat(value: "5 h 12 min", title: "Time")
            ShareCardStat(value: "320 m", title: "Elevation")
        }
    }
}

/// A sample card's content under a picture: centred, in the card's own type.
struct GalleryCoverCardContent: View {
    let format: ShareCard.Format

    var body: some View {
        Text("Kapchagay weekend")
            .font(ShareCard.font(format == .story ? 32 : 28, weight: .bold))
            .lineLimit(2)
        HStack(alignment: .top, spacing: 12) {
            ShareCardStat(value: "12.4 km", title: "Distance", alignment: .center, typeface: .inter)
            ShareCardStat(value: "5 h 12 min", title: "Time", alignment: .center, typeface: .inter)
            ShareCardStat(value: "320 m", title: "Elevation", alignment: .center, typeface: .inter)
        }
        .padding(.top, 20)
    }
}

/// A stand-in app icon for the brand line: a symbol on the accent's gradient, square (the frame
/// rounds it).
@MainActor
enum GalleryAppIcon {
    static let image: UIImage? = {
        let renderer = ImageRenderer(content:
            LinearGradient(
                colors: [AppColors.accent, AppColors.Palette.violet.color],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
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

    /// A cut-out symbol, for a share card with no picture.
    static let symbol: UIImage? = {
        let renderer = ImageRenderer(content:
            Image(systemName: "paintpalette.fill").font(.system(size: 90)).foregroundStyle(.white)
        )
        renderer.scale = 3
        return renderer.uiImage
    }()
}

/// A photo for the share card specimens, drawn once from a `GalleryPhoto`.
@MainActor
enum GallerySharePhoto {
    static let image: UIImage? = {
        draw(width: 360, height: 640)
    }()
    static let wide: UIImage? = { draw(width: 480, height: 270) }()
    static let square: UIImage? = { draw(width: 300, height: 300) }()

    private static func draw(width: CGFloat, height: CGFloat) -> UIImage? {
        let renderer = ImageRenderer(content: GalleryPhotoView(photo: GalleryPhoto.samples[1]).frame(width: width, height: height))
        renderer.scale = 2
        return renderer.uiImage
    }
}

#Preview { NavigationStack { MediaScreen() } }
