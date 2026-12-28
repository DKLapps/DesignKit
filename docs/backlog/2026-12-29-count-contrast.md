---
status: idea
type: bug
created: 2026-12-29
updated: 2026-12-29
---
# "+N" on a grey circle is under 4.5:1 in light mode

`AppColors.Text.secondary` on `AppColors.Background.containerStrong` measures 3.5:1 in light mode
(5.9:1 in dark): the "+N" of `AvatarGroup`, and `MonthCalendar`'s takes the same pair. A darker text
token would change both in every app, so look at them side by side first.
