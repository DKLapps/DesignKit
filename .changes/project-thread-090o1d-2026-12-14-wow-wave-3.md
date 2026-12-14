---
bump: minor
---
The third wave of the wow plan: a route's height under the finger, an assistant that listens with its whole body, a hero scene with depth.

### Added
- `ElevationProfile(_:distanceText:elevationText:onScrub:)`: a route's height along its length, each stretch coloured by its grade (gentle, steep over 8 %, very steep over 15 %). Press and drag to read a point; `onScrub` hands the screen the point under the finger. `ElevationProfile.Sample`, `ElevationProfile.Grade`, `ElevationProfileMetrics`, `ElevationProfileSkeleton`.
- `VoiceConversation(phase:level:words:creatureAccessory:stopLabel:onStop:accessory:)`: a voice mode over the whole screen. The creature listens with its whole body and swells with the voice, the screen's edges glow in its mood's colours, the words appear under it, a stop orb at the foot; each phase (listening, thinking, speaking) plays a tick. `VoiceConversationSkeleton`. Keys `voiceConversation.listening`, `voiceConversation.thinking`, `voiceConversation.speaking` and `common.stop`.
- `HeroScene(title:message:tint:orbit:subject:footer:)`: a hero picture with depth for a first launch or a feature's welcome. An aurora far behind, symbols orbiting the subject, a big title; the layers move apart as the phone tilts or a finger drags. `HeroSceneSkeleton`.
- `ParticleCreature.glowColors(_:)`: a mood's four colours, for a glow or an aurora around the creature.

### Gallery and tooling
- Charts: an `ElevationProfile` page with three routes and the point `onScrub` reports; a snapshot test in light, dark and large text with its skeleton; unit tests of its grades, stretches and plot.
- Media: a `VoiceConversation` page with each phase, a level and a conversation that plays itself full screen; snapshot tests of asking, answering and the skeleton.
- Media: a `HeroScene` page with a medal, the creature or a symbol in the middle; snapshot tests in light, dark and large text and of the skeleton; unit tests of the orbit.
