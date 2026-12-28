---
status: done
type: bug
priority: 3
size: s
created: 2026-12-25
updated: 2026-12-29
pr: 208
---
# AvatarGroup: the "+" of "+N" hides under the avatar before it

Why: the circle with the count stands a third under its neighbour, and "+N" is centred in the whole
circle, so "+2" at 32 pt loses half of its plus and "+14" at 44 pt reads as "14", at every text size.

Done when:
- the whole "+N" shows at 24, 32 and 44 pt with one and two digits (`AvatarLettersSnapshotTests`,
  `groupLetters`).

Notes: `Sources/DesignComponents/Media/AvatarGroup.swift`: fit the text into what the neighbour leaves
free, about two thirds of the circle. It moves the count in every app, so call it out as a change.
