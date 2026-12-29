---
bump: patch
---
The whole "+N" of an avatar group, and clear currency signs in a large Drop.

### Changed

- `AvatarGroup`: "+N" stands in the middle of the part of its circle that the avatar before it leaves free, so it moves a few points towards the end. From two digits the circle grows longer: "+14" at 32 pt takes 38 pt.
- `ParticleCreature` in the Drop from 140 pt: a currency sign is a clean line, as in a smaller Drop and in the other bodies of glass, in place of a letter filled with grains.
- `ParticleCreature`: £ and ¥ have shapes of their own at every size, as smooth as €, $, ₽ and ₸, and the bars of ₸ stand a little closer, as in type. Any other sign (₾, ₹) is an even line too.

### Fixed

- `AvatarGroup`: the "+" of "+N" hid under the avatar before it, and "+14" read as "14".
- `ParticleCreature`: the two bars of ₽ and € ran together in a large Drop.

### Gallery and tooling

- Snapshots of "+2", "+14" and "+142" in both layout directions, and of the signs in a large Drop.
