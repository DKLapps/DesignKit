---
bump: minor
---
The creature wears an outfit: seven new things, a place for each, and one in every place at once.

### Added

- `CreatureAccessory.topHat`, `.scholarCap`, `.starGlasses`, `.scarf`, `.bowTie`, `.cape` and `.piggyBank` (it stands beside the hero). In the round on a body of glass, made for each body; in light on the sphere of particles.
- `CreatureAccessory.Place` and `place`: `.head`, `.face`, `.neck`, `.back`, `.beside`. `CreatureAccessory.outfit(_:)` keeps one thing in each place, the later of two.
- `ParticleCreature(accessories:)`, `ParticleCreature.image(accessories:)` and `VoiceConversation(creatureAccessories:)`: several things at once. A change puts on and takes off only what changed. `accessory:` stays for one thing.

### Changed

- What stands beside the creature is left out of the compact style: an avatar has no room for it.
- Several things at once, or a cape, are drawn as finely as the glass (2 pixels a point), not finer, so an outfit costs the GPU about what one thing did. One thing alone looks as before, and is a little cheaper.

### Migration

- A `switch` over every `CreatureAccessory` needs the seven new cases or a `default`; `CreatureAccessory.allCases` has fifteen things now.

### Gallery and tooling

- ParticleCreature's page has a picker for each place; Bodies and their cost dresses the body in an outfit and shows the GPU's time for what it wears apart from the body's.
- Pictures of all fifteen on every body, four outfits, and film of an outfit put on, changed and hopping. A test prints what each thing and outfit costs the GPU.
