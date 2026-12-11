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
package, no app logic. Its consumers and how each depends on it: [CLAUDE.md](../CLAUDE.md).

Now: 9.0.0, Phosphor as the default icon set and the old colour names removed
([migration-9.0.md](migration-9.0.md)); the Gallery's Patterns show thirteen whole screens.
Releases are numbered at merge by the release bot; the apps follow by their DesignKit update
workflows. Open work: [backlog/](backlog/).
