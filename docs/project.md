---
name: DesignKit
stage: live
kind: library
platforms: [ios]
standard: 1
links:
  site: https://github.com/DKLapps/DesignKit
  testflight: true
---
# DesignKit

The SwiftUI design system shared by Tenra, Dalada and Platina: tokens, components, a Gallery app
that shows every component, and the tooling the apps run (lint, migrations, the agent block). One
package, no app logic. Its consumers and how each depends on it:
[domains/consumers.md](domains/consumers.md).

Now: 9.x, the wow plan released (9.5.0 to 9.8.0: a hero value chart, the unlock medal, zoom
transitions, stories, a trophy shelf, a card stack, an elevation profile, a voice mode, a hero
scene, a trophy cup), the finance pass (9.17.0) and forms that hold a missed swipe (9.29.0). Next: the
apps take what is already proven in one of them ([adoption.md](adoption.md)). Phosphor is the default icon set since 9.0.0
([migration-9.0.md](migration-9.0.md)).
Releases are numbered at merge by the release bot; the apps follow by their DesignKit update
workflows. Open work: [backlog/](backlog/).
