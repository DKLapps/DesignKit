# Design references

Where to look for references before drawing a screen, an effect or a store page. Chosen on
2026-12-25 from 25 sites, tried on real tasks of the apps. Mobbin stays the first place to look.

## Sources

| Source | Use it for | Free | How an agent reads it |
|---|---|---|---|
| [Mobbin](https://mobbin.com/) | iOS screens and flows of any kind | A limited plan | Its connector. Ask for one screen in a few plain words ("achievements screen"): a long query finds less |
| [SCRN Gallery](https://scrn.gallery/) | Apps of Russia and Kazakhstan: Zenmoney, Kaspi, Alatau City Bank; "year in review" flows | 10 screens and 5 flows per app | Its connector, part of the paid plan |
| [Refero](https://refero.design/apps/search) | A second look at iOS screens | 8 screens per search without an account | The browser; its connector needs a paid plan |
| [Recent](https://recent.design/) | [App Store screenshots](https://recent.design/app-store-screenshots) by category, app icons, interface motion | Everything, no account | The browser |
| [Dribbble: Reijo](https://dribbble.com/reijo) | 3D and motion, the owner's pick | Viewing, no account | The browser, a page at a time: the site's terms forbid scraping |
| [Codrops](https://tympanus.net/codrops/) | Particles, shaders and 3D explained, with code | Everything | Reading the page. The code is for the web: rewrite it for Metal |

For an app's own website: [One Page Love](https://onepagelove.com/mcp) has a free connector with no
sign-in (a beta, not tried yet).

## Techniques from Reijo's work

The scenes are rendered ahead in Blender. What a phone can draw live is an estimate until it is
measured on a device.

| Technique | Where it could go | Live on a phone |
|---|---|---|
| **Light on the floor.** The object floats over a dark floor with thin seams and throws a pool of colour on it | Under `TrophyCup` and `UnlockMedal`, the pool in the tier's colour. The one to try first | Cheap: a gradient and a few lines |
| **From dark to lit.** A clip opens on a dark silhouette, then the light comes on | A locked trophy as a silhouette that lights up when it is earned | Cheap: the light of the 3D scene |
| **Built from parts.** In [Active Core](https://dribbble.com/shots/27987907-Active-Core) a cube opens into blocks with light inside | The hero of `MomentOverlay`: a cup that comes together | Medium: many moving parts |
| **Glass with colour inside.** Tubes, flasks and rings that hold liquid or light | `HeroScene`'s subject, Ten's aquarium skin | Costly: true refraction has to be faked |
| **One colour on near-black.** One hue carries the whole scene | The backdrop of an award: one colour in place of several | Free |

## What may go into an app

- Screens of other apps and shots on Dribbble are for looking only. Take the technique, never the
  object or the picture: the rights stay with their authors.
- Rive Marketplace files are [CC BY](https://rive.app/docs/community/marketplace-overview): usable in
  a paid app with the author named, for example on its About screen.
- LottieFiles' free animations allow [commercial use](https://lottiefiles.com/page/license) without
  naming the author; premium ones need a paid plan.
- Codrops' demos are [MIT](https://tympanus.net/codrops/licensing/) unless a page says otherwise:
  keep the licence text with code taken from them.
