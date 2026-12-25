---
status: done
type: bug
priority: 3
size: s
created: 2026-12-23
updated: 2026-12-25
branch: claude/designkit-small-bugs-upo019
pr: PRNUM
---
# The Gallery's Tenra preset shows glass, Tenra draws a grey fill

Why: Tenra set `DesignKitTheme.surface = .fill` on 2026-12-22 (its #245, 1.13), but the Gallery's
Tenra preset still draws Liquid Glass, and the Surfaces page names Tenra as the glass app. Someone
who checks a component under the Tenra preset sees it as the app does not show it.

Done when:
- the Tenra preset's surfaces are the grey fill (`Gallery/Gallery/GallerySettings.swift`);
- the summary of the Surfaces page (`Gallery/Gallery/Screens/SurfacesScreen.swift`) names no app for glass;
- glass can still be looked at through the custom preset.

Notes: it changes `Gallery/`, so it needs a macOS build: take it along with another Gallery change.
