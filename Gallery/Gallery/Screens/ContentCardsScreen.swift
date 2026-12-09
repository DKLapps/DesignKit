//
//  ContentCardsScreen.swift
//  DesignKit Gallery
//
//  Cards with content: discussions, reviews, picture cards, advice, an empty section.
//

import SwiftUI
import DesignTokens
import DesignSupport
import DesignComponents

struct ContentCardsScreen: View {
    static let title = "Cards: Content"

    var body: some View {
        ShowcasePage(title: Self.title) { Self.pages }
    }

    /// One page per component; the home screen counts them (ShowcaseCount).
    @ViewBuilder static var pages: some View {
        ThreadCardPage()
        ReviewCardPage()
        RatingSummaryPage()
        ThumbnailCardPage()
        RecommendationBoxPage()
        EmptyCardPage()
    }
}

private struct ThreadCardPage: View {
    @State private var showsPreview = true
    @State private var replies = 14
    @State private var state: SpecimenState = .content
    /// The discussion's title; the cases set it.
    @State private var title = "Ice on Big Almaty Lake"

    var body: some View {
        ComponentPage(
            name: "ThreadCard",
            summary: "A discussion in a list: title, the start of its text, replies, author, last activity.",
            since: "1.12.0",
            apps: [.dalada],
            canvas: .fill,
            anatomy: [
                "Title: the discussion's subject, up to two lines (`title:`)",
                "Preview, optional: the start of its text, up to two lines; left out when empty (`preview:`)",
                "Replies: a bubble symbol and the count, first in the footer (`repliesCount:`)",
                "Author: who started it, after the count (`author:`)",
                "Last activity: how long ago, on the footer's trailing edge (`lastActivity:`)",
            ],
            code: threadCode,
            cases: threadCases
        ) {
            if state == .loading {
                ThreadCardSkeleton()
            } else {
                ThreadCard(
                    title: title,
                    preview: showsPreview ? "Heading up on Saturday. Has anyone checked the ice thickness this week?" : nil,
                    repliesCount: replies,
                    author: "@aida",
                    lastActivity: Date().addingTimeInterval(-3_600)
                )
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Preview", isOn: $showsPreview)
            StepperControl("Replies", value: $replies, in: 0...999)
        }
    }

    /// The card (or its skeleton) as the controls set it, the defaults left out.
    private var threadCode: String {
        if state == .loading {
            return SwiftCode.call("ThreadCardSkeleton")
        }
        let preview = "Heading up on Saturday. Has anyone checked the ice thickness this week?"
        return SwiftCode.call("ThreadCard", [
            .text("title", title),
            showsPreview ? .text("preview", preview) : nil,
            .labeled("repliesCount", String(replies)),
            .text("author", "@aida"),
            .labeled("lastActivity", "thread.lastActivity"),
        ])
    }

    /// Discussions as a forum lists them.
    private var threadCases: [SpecimenCase] {
        [
            SpecimenCase("Busy") {
                title = "Ice on Big Almaty Lake"; showsPreview = true; replies = 128; state = .content
            },
            SpecimenCase("No replies") {
                title = "Ice on Big Almaty Lake"; showsPreview = true; replies = 0; state = .content
            },
            SpecimenCase("Title only") {
                title = "Ice on Big Almaty Lake"; showsPreview = false; replies = 3; state = .content
            },
            SpecimenCase("Long title") {
                title = "Road to the Kolsai Lakes after the spring floods: is the bridge at Saty open again?"
                showsPreview = true; replies = 27; state = .content
            },
        ]
    }
}

private struct ReviewCardPage: View {
    @State private var rating = 4.0
    @State private var showsVisit = true
    @State private var longText = true
    @State private var showsActions = true
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ReviewCard",
            summary: "A review: author, stars, time, a menu, when they were there, the text folded to four lines, photos, actions.",
            since: "1.12.0",
            apps: [.dalada],
            canvas: .fill,
            anatomy: [
                "Author and stars: the name on one line, then the rating out of five (`author:`, `rating:`)",
                "Time and menu: how long ago, then the app's menu, on the trailing edge (`date:`, `menu:`)",
                "Subtitle, optional: a caption under the author, such as when the place was visited (`subtitle:`)",
                "Text, optional: folded to four lines with More (`text:`)",
                "Media, optional: the photos, under the text (`media:`)",
                "Actions, optional: the last row, such as Helpful, comments and edited (`actions:`)",
            ],
            code: reviewCode,
            cases: reviewCases
        ) {
            if state == .loading {
                ReviewCardSkeleton()
            } else {
                ReviewCard(
                    author: "Timur",
                    rating: rating,
                    date: Date().addingTimeInterval(-86_400 * 3),
                    subtitle: showsVisit ? "Visited in May 2026" : nil,
                    text: longText
                        ? "Quiet spot, clean water, a good road until the last two kilometres. Bring your own firewood: there is none left near the shore. Pike in the morning, perch in the afternoon. The ranger asks for a fee at the gate."
                        : "Quiet spot, clean water."
                ) {
                    Image(systemName: "ellipsis").foregroundStyle(AppColors.Text.tertiary)
                } actions: {
                    if showsActions {
                        ReactionButton(systemImage: "lightbulb", selectedSystemImage: "lightbulb.fill",
                                       count: 3, isSelected: false, title: "Helpful · 3", accessibilityLabel: "Helpful") {}
                    }
                }
            }
        } controls: {
            StateControl(state: $state)
            SliderControl("Stars", value: $rating, in: 1...5, step: 1)
            ToggleControl("Visit line", isOn: $showsVisit)
            ToggleControl("Long text", isOn: $longText)
            ToggleControl("Actions", isOn: $showsActions)
        }
    }

    /// The card (or its skeleton) as the controls set it: the menu first, the actions after it.
    private var reviewCode: String {
        if state == .loading {
            return SwiftCode.call("ReviewCardSkeleton")
        }
        let long = "Quiet spot, clean water, a good road until the last two kilometres. Bring your own firewood: there is none left near the shore. Pike in the morning, perch in the afternoon. The ranger asks for a fee at the gate."
        let card = SwiftCode.call("ReviewCard", [
            .text("author", "Timur"),
            .labeled("rating", SwiftCode.number(rating)),
            .labeled("date", "review.date"),
            showsVisit ? .text("subtitle", "Visited in May 2026") : nil,
            .text("text", longText ? long : "Quiet spot, clean water."),
        ])
        var code = card + " {\n" + SwiftCode.indent(reviewMenuCode) + "\n}"
        if showsActions {
            code += " actions: {\n" + SwiftCode.indent(reviewReactionCode) + "\n}"
        }
        return code
    }

    /// The menu in the card's corner.
    private var reviewMenuCode: String {
        let report = SwiftCode.call("Button", [.text("Report"), .text("systemImage", "flag")], trailing: "report(review)")
        let label = SwiftCode.modifier(SwiftCode.call("Image", [.text("systemName", "ellipsis")]),
                                       "foregroundStyle", [.positional("AppColors.Text.tertiary")])
        return "Menu {\n" + SwiftCode.indent(report) + "\n} label: {\n" + SwiftCode.indent(label) + "\n}"
    }

    /// The "Helpful" reaction in the actions row.
    private var reviewReactionCode: String {
        SwiftCode.call("ReactionButton", [
            .text("systemImage", "lightbulb"),
            .text("selectedSystemImage", "lightbulb.fill"),
            .labeled("count", "3"),
            .labeled("isSelected", "false"),
            .text("title", "Helpful · 3"),
            .text("accessibilityLabel", "Helpful"),
        ], trailing: "markHelpful(review)")
    }

    /// Reviews from a place's page, glowing to curt.
    private var reviewCases: [SpecimenCase] {
        [
            SpecimenCase("Five stars") {
                rating = 5; showsVisit = true; longText = true; showsActions = true; state = .content
            },
            SpecimenCase("One star") {
                rating = 1; showsVisit = false; longText = false; showsActions = false; state = .content
            },
            SpecimenCase("Short note") {
                rating = 4; showsVisit = true; longText = false; showsActions = true; state = .content
            },
        ]
    }
}

private struct RatingSummaryPage: View {
    @State private var spread = 0
    @State private var state: SpecimenState = .content

    /// Reviews per star, one star first.
    private var distribution: [Int] {
        switch spread {
        case 1: [9, 6, 4, 2, 1]
        case 2: [0, 0, 0, 0, 0]
        default: [1, 0, 2, 9, 30]
        }
    }

    private var count: Int { distribution.reduce(0, +) }

    private var average: Double? {
        guard count > 0 else { return nil }
        let total = distribution.enumerated().reduce(0) { $0 + ($1.offset + 1) * $1.element }
        return Double(total) / Double(count)
    }

    var body: some View {
        ComponentPage(
            name: "RatingSummary",
            summary: "How an item is rated at a glance: the average, its stars and the review count, and a bar per star from five down.",
            since: "4.1.0",
            apps: [.dalada],
            canvas: .fill,
            notes: [
                "distribution counts the reviews per star, one star first; each bar is its count over count.",
                "countLabel is the app's own line (\"12 reviews\"), so its plurals stay in its strings.",
                "VoiceOver reads each bar as rating.bar (\"Rating 5: 30 reviews\").",
            ],
            code: summaryCode,
            cases: summaryCases
        ) {
            if state == .loading {
                RatingSummarySkeleton()
            } else {
                RatingSummary(average: average, count: count, distribution: distribution,
                              countLabel: "\(count) reviews")
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Reviews", selection: $spread, options: [("Mostly good", 0), ("Mostly bad", 1), ("None yet", 2)])
        }
    }

    /// The summary (or its skeleton) as the controls set it.
    private var summaryCode: String {
        if state == .loading {
            return SwiftCode.call("RatingSummarySkeleton")
        }
        return SwiftCode.call("RatingSummary", [
            .labeled("average", average.map { SwiftCode.number($0) } ?? "nil"),
            .labeled("count", String(count)),
            .labeled("distribution", SwiftCode.array(distribution.map { String($0) })),
            .text("countLabel", String(count) + " reviews"),
        ])
    }

    /// A place's reviews: loved, disliked, not reviewed yet.
    private var summaryCases: [SpecimenCase] {
        [
            SpecimenCase("Mostly good") { spread = 0; state = .content },
            SpecimenCase("Mostly bad") { spread = 1; state = .content },
            SpecimenCase("No reviews") { spread = 2; state = .content },
        ]
    }
}

private struct ThumbnailCardPage: View {
    @State private var isVerified = true
    @State private var isSaved = true
    @State private var hasPhoto = false
    @State private var state: SpecimenState = .content

    var body: some View {
        ComponentPage(
            name: "ThumbnailCard",
            summary: "A picture card for a carousel: the picture (a photo or a symbol on a pale tint), a seal, a bookmark, details.",
            since: "1.12.0",
            apps: [.dalada],
            notes: ["The app loads the photo and passes it in the picture slot; ThumbnailPlaceholder when there is none."],
            anatomy: [
                "Picture: a photo or a `ThumbnailPlaceholder`, 200 by 110 pt, with no glass around it (`picture:`, `width:`)",
                "Bookmark, optional: an accent disc on the picture's top trailing corner (`isSaved:`)",
                "Title: one line under the picture (`title:`)",
                "Seal, optional: an accent seal after the title, for a curated or official item (`isVerified:`)",
                "Details, optional: the app's caption lines, in grey under the title (`details:`)",
            ],
            code: cardCode,
            cases: cardCases
        ) {
            if state == .loading {
                ThumbnailCardSkeleton()
            } else {
                ThumbnailCard(title: "Big Almaty Lake", isVerified: isVerified, isSaved: isSaved) {
                    if hasPhoto {
                        LinearGradient(colors: [.teal, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
                    } else {
                        ThumbnailPlaceholder(systemImage: "drop.fill")
                    }
                } details: {
                    Text("Lake · 28 km · ★ 4.6")
                }
            }
        } controls: {
            StateControl(state: $state)
            ToggleControl("Photo", isOn: $hasPhoto)
            ToggleControl("Verified", isOn: $isVerified)
            ToggleControl("Saved", isOn: $isSaved)
        }
    }

    /// The card (or its skeleton) as the controls set it: the app's photo, or the placeholder.
    private var cardCode: String {
        if state == .loading {
            return SwiftCode.call("ThumbnailCardSkeleton")
        }
        let picture = hasPhoto
            ? SwiftCode.call("RemotePhoto", [.labeled("key", "place.photoKey"), .labeled("url", "place.photoURL")])
            : SwiftCode.call("ThumbnailPlaceholder", [.text("systemImage", "drop.fill")])
        let details = SwiftCode.call("Text", [.text("Lake · 28 km · ★ 4.6")])
        let card = SwiftCode.call("ThumbnailCard", [
            .text("title", "Big Almaty Lake"),
            .flag("isVerified", isVerified),
            .flag("isSaved", isSaved),
        ])
        return card + " {\n" + SwiftCode.indent(picture) + "\n} details: {\n" + SwiftCode.indent(details) + "\n}"
    }

    /// Places in a carousel: kept and checked, without a photo, new.
    private var cardCases: [SpecimenCase] {
        [
            SpecimenCase("Saved place") {
                hasPhoto = true; isVerified = true; isSaved = true; state = .content
            },
            SpecimenCase("No photo") {
                hasPhoto = false; isVerified = true; isSaved = false; state = .content
            },
            SpecimenCase("Unverified") {
                hasPhoto = true; isVerified = false; isSaved = false; state = .content
            },
        ]
    }
}

private struct RecommendationBoxPage: View {
    @State private var tone = 0
    @State private var state: SpecimenState = .content
    /// The advice, which the cases change.
    @State private var text = "You spent 18% less on dining this month. Keep the same pace to reach your goal."

    var body: some View {
        ComponentPage(
            name: "RecommendationBox",
            summary: "A piece of advice in a pale box of its colour, with an icon.",
            apps: [.dalada, .platina],
            canvas: .fill,
            code: code,
            cases: cases
        ) {
            if state == .loading {
                RecommendationBoxSkeleton(lines: 2)
            } else {
                RecommendationBox(text: text,
                                  color: [AppColors.Status.positive, AppColors.Status.warning, AppColors.accent][tone],
                                  icon: ["lightbulb.fill", "exclamationmark.triangle.fill", "sparkles"][tone])
            }
        } controls: {
            StateControl(state: $state)
            ChoiceControl("Tone", selection: $tone, options: [("Good", 0), ("Warning", 1), ("Tip", 2)])
        }
    }

    /// The box as the controls set it, the default icon left out.
    private var code: String {
        let colors = ["AppColors.Status.positive", "AppColors.Status.warning", "AppColors.accent"]
        let icons = ["lightbulb.fill", "exclamationmark.triangle.fill", "sparkles"]
        return SwiftCode.call("RecommendationBox", [
            .text("text", text),
            .labeled("color", colors[tone]),
            .option("icon", SwiftCode.string(icons[tone]), default: SwiftCode.string("lightbulb.fill")),
        ])
    }

    /// Advice from the apps, from a line to a paragraph.
    private var cases: [SpecimenCase] {
        [
            SpecimenCase("Saved more") {
                tone = 0; text = "You spent 18% less on dining this month. Keep the same pace to reach your goal."
                state = .content
            },
            SpecimenCase("Over budget") {
                tone = 1; text = "Dining is 40% over its limit with 9 days left in the month."; state = .content
            },
            SpecimenCase("Long advice") {
                tone = 2
                text = "Start with the story trophies: chapters 3 and 7 hold collectibles you cannot go back for, so pick them up on the first run. Leave the online trophies for the end, but finish them before the servers shut down."
                state = .content
            },
            SpecimenCase("Short tip") {
                tone = 2; text = "Rain after 3 pm."; state = .content
            },
        ]
    }
}

private struct EmptyCardPage: View {
    @State private var hasAction = true
    /// The section's title; the cases set it.
    @State private var sectionTitle = "Loans"
    /// The line under it; the cases set it.
    @State private var emptyTitle = "No active loans"

    var body: some View {
        ComponentPage(
            name: "EmptyCard",
            summary: "A home section with nothing in it yet; a tap can add the first item.",
            apps: [.tenra],
            canvas: .fill,
            code: emptyCode,
            cases: emptyCases
        ) {
            EmptyCard(sectionTitle: sectionTitle, emptyTitle: emptyTitle, action: hasAction ? {} : nil)
        } controls: {
            ToggleControl("Action", isOn: $hasAction)
        }
    }

    /// The card as the controls set it; the tap opens the app's form.
    private var emptyCode: String {
        SwiftCode.call("EmptyCard", [
            .text("sectionTitle", sectionTitle),
            .text("emptyTitle", emptyTitle),
        ], trailing: hasAction ? "isAdding = true" : nil)
    }

    /// Home sections before their first item.
    private var emptyCases: [SpecimenCase] {
        [
            SpecimenCase("Loans") {
                sectionTitle = "Loans"; emptyTitle = "No active loans"; hasAction = true
            },
            SpecimenCase("Long title") {
                sectionTitle = "Recurring payments"
                emptyTitle = "No subscriptions or regular bills yet. Add one to see when it is due."
                hasAction = true
            },
            SpecimenCase("No action") {
                sectionTitle = "Deposits"; emptyTitle = "No deposits"; hasAction = false
            },
        ]
    }
}

#Preview { NavigationStack { ContentCardsScreen() } }
