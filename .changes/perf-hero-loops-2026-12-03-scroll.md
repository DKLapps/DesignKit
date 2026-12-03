---
bump: minor
---
Less work per frame where an app scrolls and waits: a picture hero moves its layers without blurring them again or updating the page, long lists build and reveal less, and what runs for hours (a session's bar, a running clock, pull to refresh at rest) stops redrawing. The look at rest is the same; the changes below are in motion and timing.

### Changed

- `.heroBackground(picture:)` and `.heroBackground(picture:subject:)` with `.heroScrollEdge()`: a scroll frame moves the picture's layers and nothing else. The scroll reaches the hero in an object of its own instead of the page's environment, so the views of the page are not updated as it scrolls; only the layers' offsets read it, and they stop once the hero has left the screen. Each blurred copy (the picture's, the figure's) is drawn once into an image of its own (`drawingGroup()`) that the scroll moves, so its 40 pt blur is not drawn again on every frame. Pass a picture SwiftUI draws itself (`RemotePhoto`, an `Image`): a UIKit view (a player, a map) does not draw in a drawing group.
- `.heroScrollEdge()`: the soft scroll edge, the bar's colour scheme and `isHeroUnderBar` change when the hero goes under the bar or comes out, not on every frame.
- `AdaptiveColumns`: only the layout that fits is built. It measures its width and makes the columns or the narrow layout, never both (`ViewThatFits` made and measured the columns on a phone on every layout pass); until the width is known, on the first pass, the narrow layout shows.
- `CardList(layout: .section)`: its rows lie in a lazy stack, as the cards do, inside the same card with the same dividers. The lazy stack puts each row on a whole pixel, so a row can sit half a point higher than in the plain stack before. Every layout lists the items' ids once per update and only while reordering, where each row listed them while browsing.
- `RemotePhoto`: a photo that loads quickly (under 150 ms, from the app's disk) or is small (640 px or less on its longer side: an icon, an avatar, a thumbnail) fades in over 0.15 s; only a slow load of a large photo comes into focus from the blur (0.45 s). A list of 40 to 150 trophy icons no longer blurs in all at once.
- `LiveSessionBar`: the recording dot beats three times when the bar appears and when the session resumes, then stays still; it pulsed for as long as the session ran, redrawing the glass under it on every frame. The clock is counted by the system (`Text(timerInterval:)`) and reads as `RelativeTime(style: .clock)` does: "12:05", "1:02:34" ("0:12:05" before), "0:00" without a start.
- `RelativeTime`: `.elapsed` redraws when its text changes, every second for its first minute and then every minute (every second before); `.clock` is counted by the system, and its spoken form changes as `.elapsed`'s does. The text reads the same.
- `Formatting.relativeTime`, `.dayTitle` and `.elapsedTime`: their formatters are made once per locale, calendar and style and kept (a new formatter and calendar for every call before), behind a lock: safe from any thread.
- `.dsRefreshable`: the mercury follows a pull a finger makes, back to the top when the finger lets go, and the refresh and its flow back; a fling that bounces past the top shows none. It redraws at 60 fps at most (the display's 120 before), and at rest `RefreshIndicator` draws nothing: no canvas and no gradient over the top of the screen.
- `ProgressRing`: the completion moment's blurred glow is laid behind a goal ring only (`celebratesCompletion: true`), not behind every budget ring in a list.
- `TypingIndicator`: the wave runs on the display's frames, 30 a second at most, as the other ambient loops do (a timer off the frames before).

### Fixed

- `RemotePhoto`: a photo shown from the app's memory cache (`DesignKitPhotoLoader.cached`) went back to its skeleton for good when the cache let it go while the view stayed on screen. The view now keeps the photo once it is shown. A new key loads again, where only a new URL did.

### Gallery and tooling

- Unit tests for when an elapsed time redraws (`ElapsedTimeScheduleTests`) and for the kept formatters, from many tasks at once (`RelativeTimeFormattingTests`).
- Re-recorded snapshots: `LiveSessionBar` shows the clock as "0:00"; `CardList`'s `.section` lists (browsing, selecting, reordering; light and dark) have their rows half a point higher.
- The pages of `LiveSessionBar`, `RemotePhoto` and `RelativeTime` describe the new timing; docs/design-system.md and docs/motion.md describe the costs, and motion.md's performance rules name the two new patterns: scroll into an observed object read only by the layer that moves, and a blurred layer a scroll moves drawn once into a drawing group.
