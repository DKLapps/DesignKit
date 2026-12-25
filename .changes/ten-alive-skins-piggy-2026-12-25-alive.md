---
bump: minor
---
Each body of `ParticleCreature` moves in its own manner and has habits only it can have, the things it
wears bring theirs, and the piggy bank beside it is alive.

### Added
- `CreatureHabit`: a small movement of the creature's own. `CreatureBody.habits` are those a body has (the Drop's `.ripple`, the slime's `.melt`, the bowl's `.followFish`, the flame's `.dart` and more), `CreatureAccessory.habit` the one a thing brings (`.doff`, `.groove`, `.peer`, `.bow`, `.shiver`, `.pose`, `.glance`). They come by themselves with `.creatureAmbience(_:)`, and on request with `.creatureGesture(.habit(_:), trigger:)`.
- `CreatureAmbience(thoughts:)`: short lines the creature thinks by itself, in turn with the pictures of `daydreams:`, hidden from VoiceOver.
- `.onCreatureEvent(_:)` and `CreatureEvent`: a tap on the creature, the piggy petted, its sneeze, a coin it caught, for a line or a sound of the app's own.
- `PickerCarousel(about:)`: a few words about an open option, under its name.
- `CreatureTabLabel(title:body:)`: the tab of an app whose character can change its body while the app runs.

### Changed
- `CreatureAccessory.piggyBank` is alive on a body of glass: larger, it breathes, blinks, looks about, sniffs, trots, sneezes its coin out, takes up the creature's mood and hops after it. A tap pets it, and `.creatureGesture(.coin(_:), trigger:)` drops the coin into it. The creature stands a little aside for it. Under Reduce Motion it stands still.
- The Drop and the Spark jump for joy and hop a little lower: at the top of a jump their heads were cut off flat by the picture's edge.
- The slime, the bowl and the flame do the shared gestures in their own manner, and wave and point with all of themselves instead of a hand beside them. The Drop and the sphere of particles keep the hand.
- `CreatureGlyph` and its symbol have a shape of their own for the Aquarium (a bowl with its rim) and the Spark (a flame); both were the Drop's ball.
- What the creature says stands over its hat; the words were drawn across a tall one.
- `ChipPicker` with one pick opens with the picked chip in sight, when it stands past the row's edge.
- `CreatureGesture` has a new case, `.habit(_:)`: a `switch` over it in an app needs it.

### Gallery and tooling
- The creature's page plays every habit, thinks in words and answers a sneeze. Film snapshots of the habits of each body, of the things and of the piggy.
- A new thing it wears is one line in `CreatureAccessory.traits` with its two drawings, in place of six switches.
