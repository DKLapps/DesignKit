---
status: ready
type: bug
priority: 3
size: s
created: 2026-12-23
updated: 2026-12-23
---
# A recording of the Media suite alone writes trophyShelf without its medals

Why: with `record_only: Media …` the shelf is the first test that draws medals, their shader is not
compiled yet, and the picture is recorded with empty places. The full run draws them, so the next
full comparison fails, or an empty reference lands in the repository unseen.

Done when:
- a recording of Media alone gives the same `trophyShelf` references as a full run;
- the same holds for any first test of a suite that draws a medal.

Notes: seen in run 51360009597 (2026-12-23), the references were put back by hand. Warm the
shaders up before the first picture (`assertComponentSnapshot`), as for the creature's bodies.
