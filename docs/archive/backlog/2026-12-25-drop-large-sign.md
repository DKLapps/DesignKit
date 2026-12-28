---
status: done
type: bug
priority: 3
size: s
created: 2026-12-25
updated: 2026-12-29
pr: 208
---
# Creature signs: the Drop from 140 pt still fills a grainy letter

Why: a small body draws €, $, ₽ and ₸ as one line, but a Drop with more than 400 bits (from 140 pt)
still fills the typeface's heavy letter, and the two bars of ₽ run together.

Done when:
- ₽ and € in a 170 pt Drop show both bars apart, light and dark (`CreatureSignsSnapshotTests`,
  `signsLarge`).

Notes: `spell` in `Sources/DesignComponents/Media/Glass/CreatureGlassModel.swift`. Either two or three
rows of bits along the lines of `CreatureSign`, or the same single line with larger bits.
