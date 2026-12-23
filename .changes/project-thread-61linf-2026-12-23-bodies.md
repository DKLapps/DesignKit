---
bump: minor
---
`ParticleCreature` has bodies. The character, its face, moods, gestures, words and things to wear
stay; what it is made of is the app's choice, and by default it is now a drop of glass.

### Added
- `CreatureBody` and `DesignKitTheme.creature`: `.drop` (the default), `.slime`, `.aquarium`, `.spark`, or `.particles`, the sphere it was. `.creatureBody(_:)` sets it for a part of the app. All are drawn in Metal from shaders the package ships compiled; where Metal cannot draw, in a widget for one, the creature is the sphere of particles.
- On a body of glass a finger dents it, gathers its lights when held and turns it when it moves off; the body springs, leans and squashes with every mood and gesture.
- `CreatureGesture.coin(_:)`: a coin falls in, the swarm draws its sign, the creature is glad. In the bowl the coins stay on the sand.
- `CreatureGlyph(body:)`, `CreatureGlyph.symbol(of:)` and `templateImage(size:body:)`: the tab's and the menus' glyph follows the body, with symbols for the drop and the slime.
- `ParticleCreature.image(…, body:)` and `ParticleCreature.glowColors(_:body:)`.

### Changed
- `ParticleCreature` and `CreatureGlyph` look like a drop of glass in every app that does not choose a body.
- `.glyph(_:)` in the hero starts with a coin that falls in, and the sign follows.
- At rest it is drawn 30 times a second, 60 for a moment after a touch, a mood or a gesture, less in Low Power Mode or when the phone is hot. Under Increase Contrast the bodies have a wide, deep edge and darker eyes.
- Its words and `VoiceConversation`'s light take the colours of the body.
- While it works, counts or writes its eyes are wider open, in every body; `.point(.down)` holds the hand beside its lower side.
- On a body of glass hats and hands are solid, dark glasses and the mask cover the eyes whole, and the hearts, the z's and the question mark stand clear of it, larger.

### Migration
- To keep the sphere of particles: `DesignKitTheme.creature = .particles` in the app's `init`, before the first view.

### Gallery and tooling
- `ParticleCreature`'s page chooses the body and gives a coin; `CreatureGlyph`'s shows the glyph of each.
- Glass Ten became "Bodies and their cost", under Measured on the home screen: frames a second, the GPU's time, the processor, heat and battery of each body, live and over a run.
- CI records the pictures of chosen suites alone (`record_only`), in minutes in place of an hour, and compiles the branch's shaders first.
