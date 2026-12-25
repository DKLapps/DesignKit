---
bump: patch
---
Initials that never turn into "…", currency signs that read in a small creature, and trophies on a
shelf that always get their picture.

### Changed
- An avatar's initials and an `AvatarGroup`'s "+N" keep their size at every text size, as the circle does. At the large sizes a single letter was drawn up to the edge of the circle; it is now as large as at the default size.
- The slime, the aquarium and the flame at any size, a small Drop and a small sphere of particles draw €, $ and ₽ in one row of dots along their strokes, with the bars further apart. The small sphere draws ₸ so too. Any other character is drawn from the typeface's thinnest weight. A large Drop and ₸ in the glass are as they were.

### Fixed
- `Avatar`: two initials became "…" at the accessibility text sizes, and two wide letters in a small circle at any text size. "+N" of `AvatarGroup` did too.
- `ParticleCreature`: €, $ and ₽ of `.glyph(_:)` and `.coin(_:)` ran together into a cluster where the body has few dots.
- `TrophyCup`, `UnlockMedal` (`isLive: false`) and `TrophyShelf`: a trophy whose picture was finished by another view at the moment it appeared stayed an empty place with a shadow, and one that changed its tier to a picture drawn before kept the old one.

### Gallery and tooling
- The Tenra preset draws the grey fill, as Tenra does since its 1.13. Glass is in the custom preset.
- A snapshot with still 3D trophies is taken after their pictures are drawn, or fails and names the one that never came.
- The badges of `SpendPaceChart`, `VoiceConversation`, `UpcomingPayments` (Tenra) and `.pagePalette` (Platina) follow the apps' code.
