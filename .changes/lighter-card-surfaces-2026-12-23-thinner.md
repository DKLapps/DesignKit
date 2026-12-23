---
bump: minor
---
Grey cards are a step more see-through: `.frosted` lets more of the gradient or the picture behind it show, and `.fill` is lighter in light and in dark.

### Changed

- `SurfaceStyle.frosted`: a card's grey over the blur is 40% in light and 50% in dark, instead of 70%, so the colours behind it show through. Tenra's Home over a gradient or a wallpaper sees it.
- `SurfaceStyle.fill`: a card's layer is 8% in light and 20% in dark, instead of 10% and 24%: `#F4F4F5` on white, `#18181A` on black. Knockouts (`.surfaceBackground`) follow. Every app of grey cards sees it.
- `.heroFoot()` keeps its denser card (70%): it lies half on the white page, where a thinner one would lose its white text.

### Gallery and tooling

- A snapshot of a frosted card over a gradient, light and dark.
