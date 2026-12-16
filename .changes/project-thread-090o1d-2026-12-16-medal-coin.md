---
bump: minor
---
The unlock medal becomes a coin: natural light in place of the rainbow foil, a turn under the finger and a toss on quick taps.

### Added
- `UnlockMedal(isInteractive:)`: a horizontal drag turns the medal (its face, its stacked edge and its back with rings) and it settles face up; three quick taps toss it up like a coin, turning over, with a tick on the catch. True by default; a still medal (`isLive: false`) takes no gestures.

### Changed
- `UnlockMedal`: the holographic foil on gold and platinum is replaced by a soft band of light that slides across the face as the medal turns, strongest on polished gold and platinum. `TrophyShelf`'s medals show the same light.

### Gallery and tooling
- Media: the `UnlockMedal` page says how to turn and toss the medal; unit tests of the coin's geometry (foreshortening, the edge, the back, where it settles).
