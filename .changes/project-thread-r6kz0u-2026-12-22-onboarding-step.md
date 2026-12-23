---
bump: patch
---
An onboarding step with little content keeps its title and button at the bottom of the screen.

### Fixed

- `OnboardingPageContainer`: the step fills the screen whatever its content's height. With content shorter than the screen (a few chips) the content, the title and the button sat together in the middle, and the fade above the title covered the content.

### Gallery and tooling

- The `OnboardingPageContainer` page presents its step in a `NavigationStack`, so the step indicator and Skip show, with a choice of content: a currency list that scrolls under the title, or a few chips. Both have a snapshot.
