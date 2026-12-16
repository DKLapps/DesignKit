---
bump: minor
---
A trophy cup as a 3D object, for a games tracker's trophies: turn it with a finger, see it on the shelf.

### Added
- `TrophyCup(systemImage:tier:size:animatesOnAppear:isLive:isInteractive:)`: a metal cup with handles, flutes and a struck symbol on a dark plinth with a plaque. The light stays on the metal while the cup turns; a sideways drag turns it and it settles facing you, a tap spins it round once. Live it spins in, glows in its tier's colour and leans with the phone. The tiers are `UnlockMedal.Tier`'s. `TrophyCupSilhouette` (its outline), `TrophyCupMetrics`, `TrophyCupSkeleton`.
- `TrophyShelf(style:)` and `TrophyShelfSkeleton(style:)`: `.cup` puts trophy cups on the shelf, the locked ones as grey cup outlines; `.medal` (the default) keeps the medals.

### Gallery and tooling
- Media: a `TrophyCup` page with its tiers and symbols and a moment to show it in; the `TrophyShelf` page switches between medals and cups. Snapshot tests of the four cups, a shelf of cups and their skeletons; unit tests of the cup's shape and turn.
