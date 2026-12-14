---
bump: minor
---
The second wave of the wow plan: a recap told as stories, a shelf of trophies and a stack of cards.

### Added
- `StoryPlayer(count:duration:closeTitle:onFinish:onClose:slide:footer:)`: full-screen stories with a segment per slide across the top. Tap right or left to step, hold to pause, swipe down to close. VoiceOver steps the slides itself. `StorySlide(eyebrow:title:message:tint:hero:)` lays a slide on its tint's aurora, `StoryNumber(value:unit:fractionDigits:)` counts up from zero, `StoryRanking` shows a top three. `StoryPlayerSkeleton(count:)`.

### Gallery and tooling
- Sheets: a `StoryPlayer` page playing a trophy year in four slides, inline or full screen; snapshot tests of a number slide, a ranking slide and the skeleton.
