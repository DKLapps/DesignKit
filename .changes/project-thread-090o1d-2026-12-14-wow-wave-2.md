---
bump: minor
---
The second wave of the wow plan: a recap told as stories, a shelf of trophies and a stack of cards.

### Added
- `StoryPlayer(count:duration:closeTitle:onFinish:onClose:slide:footer:)`: full-screen stories with a segment per slide across the top. Tap right or left to step, hold to pause, swipe down to close. VoiceOver steps the slides itself. `StorySlide(eyebrow:title:message:tint:hero:)` lays a slide on its tint's aurora, `StoryNumber(value:unit:fractionDigits:)` counts up from zero, `StoryRanking` shows a top three. `StoryPlayerSkeleton(count:)`.
- `TrophyShelf(_:columns:summary:newLabel:lockedLabel:onOpen:)`: a collection of medals. The earned ones in their tier's metal swing in one after another, the rest are locked silhouettes, the newest are marked New. A summary with a bar of the earned share sits over the grid. `TrophyShelf.Item`, `TrophyShelfSkeleton(count:columns:showsSummary:)`. Keys `trophyShelf.new` and `trophyShelf.locked`.
- `UnlockMedal(isLive:)`: `false` draws the medal alone and still, without its light or the lean, for a shelf of many.

### Gallery and tooling
- Media: a `TrophyShelf` page whose earned medals open as a moment; snapshot tests in light, dark and large text.
- Sheets: a `StoryPlayer` page playing a trophy year in four slides, inline or full screen; snapshot tests of a number slide, a ranking slide and the skeleton.
