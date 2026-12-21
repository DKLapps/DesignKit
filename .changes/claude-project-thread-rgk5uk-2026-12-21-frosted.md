---
bump: minor
---
A third surface, `SurfaceStyle.frosted`: the grey of `.fill` made translucent over a blur of what lies behind, for cards that lie on a picture, a gradient or an aurora.

### Added
- `SurfaceStyle.frosted`: a `cardStyle()` card (and everything on it: `FormSection`, `CardList`, the cards) is `AppColors.Background.card` at 70% over `.ultraThinMaterial`, the look `.heroFoot()` gives its card. On the plain page it reads as `.fill`. Chips, tiles, icon plates, banners, containers and knockouts follow `.fill`; a card inside a frosted card is the opaque nested grey.
- `SurfaceStyle.isGrey`: whether a surface is `.fill` or `.frosted` rather than glass.

### Migration
An app that switches over `SurfaceStyle` adds the new case:

```swift
switch surface {
case .glass: …
case .fill, .frosted: …
}
```

### Gallery and tooling
- The custom preset's surfaces offer Frosted; the version line names it.
- `SurfaceStyleTests`: `.frosted` takes `.fill`'s containers and its knockouts.
