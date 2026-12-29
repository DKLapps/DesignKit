---
bump: minor
---
Stories that stop under a finger, with their title at the top, and a lit stage for their slides (Platina's year in review).

### Added

- `StoryStage(title:headline:tint:lights:hero:caption:)`: a story's slide as a lit stage. One colour on near-black, a title, one big figure (`StoryHeadline`: a number that counts up, a figure, or words), and what it is about on the floor in a pool of light. `StoryCaption(_:detail:size:)` goes under it, `.standsOnStage(height:)` gives a picture its reflection and scales it with the stage, `StoryFigure` and `StoryBars` are a number and a row of bars that stand there.
- `StoryPlayer(title:)`: a line over every slide, between the bar and the slide.
- `StoryClock` and `\.storyClock`: the shown slide's time without its pauses, for a slide's own motion.

### Changed

- `StoryPlayer`: a finger held down stops the slide at once, with its bar, its count and its aurora, and they go on from the same place. The bar stays in sight while it is held; the footer and the close button go.
- `StoryPlayer`: a slide fills the screen under the status bar and the home indicator too.

### Fixed

- `StoryPlayer`: a hold never steps to the next slide, also when the finger drifts or the system takes the touch away.

### Gallery and tooling

- Sheets: a `StoryStage` page; the `StoryPlayer` page has a title. Snapshot tests of four stages, unit tests of the clock, the touches and the layout.
