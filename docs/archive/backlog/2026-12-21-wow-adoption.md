---
status: done
type: feature
priority: 3
size: m
created: 2026-12-21
updated: 2026-12-30
---
# The apps take the wow components

The wow plan (9.5.0 to 9.8.0) and the 3D medal and cup (9.9.0 on) are in DesignKit and the Gallery,
but no app uses them yet. Where each one could go is in [adoption.md](../../adoption.md) ("The wow
plan's" sections): Platina's trophies as `TrophyCup`s on a `TrophyShelf(style: .cup)` first, then
Tenra's `HeroValueChart` and `CardStack`, Dalada's `ElevationProfile`. The work is done in each
app's own repository, after the owner picks the order.

Closed on 2026-12-30: four are in the apps (Tenra's `CardStack` with `WalletCard` and its
`VoiceConversation`, Platina's `StoryPlayer` and `MomentOverlay`), the 3D cups were turned down by the
owner for Platina's PSN pictures, and what is left is in adoption.md's tables.
