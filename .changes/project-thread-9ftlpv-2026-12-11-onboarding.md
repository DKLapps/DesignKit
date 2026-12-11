---
bump: minor
---
Onboarding pages fit a large screen: centred, in a readable column, larger on an iPad or a Mac, and with the app's own picture where it has one.

### Added

- `OnboardingPage(title:message:hero:)` and `OnboardingPage(title:message:hero:accessory:)`: the app's own picture (a mascot, an illustration) in place of the hero symbol, built for the side the page passes (140 pt, 200 pt on a wide page).

### Changed

- `OnboardingPage` puts its content in the middle of the page's height (it sat at the top) and keeps it to a readable column (`.readableWidth()`).
- On a page at least `AppLayout.readableWidth` wide and three quarters of it tall (an iPad, a Mac window) the hero is 200 pt, the title `h1` and the message `h4`; a phone keeps 140 pt, `h3` and `body`.
- `OnboardingPager` keeps the page's buttons to the same readable column, so a full-width button no longer spans a wide window.

### Gallery and tooling

- The OnboardingPage page: an "Own hero" control and case with `ParticleCreature`.
