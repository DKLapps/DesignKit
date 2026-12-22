---
bump: minor
---
A translucent `.fill` that stays visible at every level, and a third surface, `SurfaceStyle.frosted`: the grey made translucent over a blur of what lies behind, for cards that lie on a picture, a gradient or an aurora.

### Added
- `SurfaceStyle.frosted`: a `cardStyle()` card (and everything on it: `FormSection`, `CardList`, the cards) is `AppColors.Background.card` at 70% over `.ultraThinMaterial`, the look `.heroFoot()` gives its card. On the plain page it reads as `.fill`. Chips, tiles, icon plates, banners, containers and knockouts follow `.fill`; a card inside a frosted card is the opaque nested grey.
- `SurfaceStyle.isGrey`: whether a surface is `.fill` or `.frosted` rather than glass.
- `DSButtonMetrics.tileCircle`: the diameter of a `.top` button's circle.

### Changed
- Under `SurfaceStyle.fill` a `cardStyle()` card (`FormSection`, `CardList`, the cards) is a translucent layer, a dark grey at 10% in light and a light grey at 24% in dark, instead of the opaque `AppColors.Background.card`. On the page it looks the same (`#F1F1F2` on white, `#1C1C1F` on black); a card in a card, or a card in a sheet, is now a step further from what lies under it on its own, where the opaque grey merged. Knockouts (`.surfaceBackground`) take the page under as many layers as there are cards. Dalada and Platina see it on their next bump.
- A card inside a `.fill` card is no longer the opaque `systemGray5` of 8.31.0: the layers do it.
- `DSButton(iconPlacement: .top)` is a 64 pt Liquid Glass circle with the symbol and the title under it (`caption`, two lines), instead of a rounded tile with the title inside; `.primary` fills the circle with the role's colour. It stays glass under every surface. `DSButtonMetrics.tileCircle` is its size.
- `NoticeCard`'s actions are small capsule buttons, the first `.primary` and the second `.secondary` neutral, instead of flat text; its hide cross is 12 pt in a 44 pt tap area.
- The icon of `HeroSection` and `EditableHero` is glass whatever the app's surface (`.glassHero` under `.fill` drew a grey plate).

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
