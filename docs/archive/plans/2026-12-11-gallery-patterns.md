---
status: done
kind: design
created: 2026-12-11
updated: 2026-12-11
approved: 2026-12-11
tasks: [2026-12-11-gallery-patterns]
---
# Six more screens in the Gallery's Patterns

The owner asked on 2026-12-11 to add patterns where they are missing. Patterns (8.17.4) has
settings, a detail screen, the things a person keeps, a dashboard, a conversation, an edit sheet
and onboarding. The screens the three apps build most often and Patterns does not show yet:

| Screen | Made of | Whose |
|---|---|---|
| Search | `.searchable` with `.dsSearchSuggestions` (recent, suggestions), `SearchSuggestionRow`, results as `ItemRow`s in a `FormSection`, `EmptyState` for no results | Tenra's history, Dalada's places, Platina's games |
| Profile | `Avatar`, `StatsStrip`, `StreakCard`, `AchievementMedal`s, `PersonRow(style: .card)` for friends | Platina, Dalada |
| Activity | `ActivityTimeline` or `CommentRow`s with `RelativeTime`, `ReviewCard`, `LoadMoreFooter`, `MessageComposer` for a reply | Dalada's trips, Platina's friends |
| Article | `PhotoCarousel`, `ArticleBody`, `ExpandableText`, `AvatarGroup`, a share button | Dalada's guides, Platina's guides |
| Offline and error | `StatusBanner`, a list's skeleton and its reveal, `EmptyState` with Try again, `.dsRefreshable` | all three |
| Progress | `ProgressRing`, `CalendarHeatmap`, `StreakCard`, `LinearProgressBar`s, `AchievementMedal` with `.holographic` | Platina's trophies, Dalada's checklists |

Rules: public components only, sample data from `GallerySamples`, `.readableWidth()`, a row in
`PatternsScreen`'s list with its components in the hint; no component pages, so the reference
and the badges do not read them (docs/gallery-structure.md). A missing component found on the
way is a task, not a private view in the pattern.
