---
bump: minor
---
The first wave of the wow plan: a screen's hero value that lives under the finger, and a medal for the moment something is unlocked.

### Added
- `HeroValueChart(dataPoints:series:title:valueFormat:periods:period:)`: a big value over its full-width line. Press and hold, then drag: the value rolls to the point under the finger, each point ticks, the line after the finger dims. A period picker under it morphs the line to the new period. `HeroValueChartSkeleton(showsPeriods:)` is its placeholder.
- `UnlockMedal(systemImage:tier:size:animatesOnAppear:)`: the hero of an unlock for `MomentOverlay`. A metal medal spins in, lands with a beat and a sweep of light, then leans with the phone in front of its tier's light. `UnlockMedal.Tier` is `.bronze`, `.silver`, `.gold` or `.platinum` (rays from silver up, a holographic foil on gold and platinum). `UnlockMedalSkeleton(size:)`.

### Gallery and tooling
- Media: an `UnlockMedal` page with its tiers and symbols, shown on its own or as a moment; snapshot tests of the four tiers.
- Charts: a `HeroValueChart` page with periods, a series where less is better and its skeleton; snapshot tests in light, dark and large text.
- docs/plans/2026-12-14-wow-ui.md: the nine directions of the wow plan and their three waves, with a task for each wave.
