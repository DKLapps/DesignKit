---
bump: minor
---
The third wave of the wow plan: a route's height under the finger, an assistant that listens with its whole body, a hero scene with depth.

### Added
- `ElevationProfile(_:distanceText:elevationText:onScrub:)`: a route's height along its length, each stretch coloured by its grade (gentle, steep over 8 %, very steep over 15 %). Press and drag to read a point; `onScrub` hands the screen the point under the finger. `ElevationProfile.Sample`, `ElevationProfile.Grade`, `ElevationProfileMetrics`, `ElevationProfileSkeleton`.

### Gallery and tooling
- Charts: an `ElevationProfile` page with three routes and the point `onScrub` reports; a snapshot test in light, dark and large text with its skeleton; unit tests of its grades, stretches and plot.
