---
bump: minor
---
Three small pieces from the benchmark: a banner that stays over an open sheet, chips that stop at a number of rows with "+N", and a status dot on an avatar.

### Added

- `.messageBanner(_:type:duration:)` and `.messageBanner(_:type:actionTitle:duration:action:)`: show a screen's message as a `MessageBanner` at the top of the screen over the whole app, an open sheet, the tab bar and navigation included, and set it back to nil once it goes (after four seconds, six with an action, or on a swipe up). The banner lives in a window of its own the size of the banner, so touches beside and under it reach the app.
- `MessageBannerPresenter.shared.show(_:duration:onDismissed:)` and `dismiss()`: the same from code. One banner at a time; a new one replaces the one up.
- `ChipFlow(_:id:maxRows:spacing:lineSpacing:onMore:chip:more:)`: chips in rows like `FlowLayout`, up to `maxRows`; the ones that do not fit become a last chip, "+N" (a grey `Badge` by default). With `onMore` the "+N" chip is a button that can show the rest, which is also how VoiceOver reaches them.
- `Avatar(status:)` and `.avatarStatus(_:)`: a dot on the avatar's lower trailing edge, ringed in the surface's colour, for `.online`, `.away`, `.busy` (do not disturb), `.offline` or an `AvatarStatus(color:label:)` of the app's own. VoiceOver reads the status with the avatar (`avatar.status.away`, `avatar.status.busy`, `avatar.status.offline`, `avatar.status.online`).

### Migration

- A screen that shows its banner in an overlay can move to the modifier, and the banner then shows over an open sheet too:

```swift
// Before
.overlay(alignment: .top) {
    if let msg = errorMessage {
        MessageBanner.error(msg).padding(.horizontal, AppSpacing.md).transition(.popIn)
    }
}
.animation(AppAnimation.gentleSpring, value: errorMessage)

// After
.messageBanner($errorMessage, type: .error)
```

- An app that uses `Avatar(status:)` adds the four `avatar.status.*` keys to its string catalog (docs/localization-keys.md).

### Gallery and tooling

- A `ChipFlow` page; `Avatar` gets a status control and a "Friend online" case; `MessageBanner` shows its banner over a sheet ("Show over a sheet").
- Snapshot tests of the status dot at four sizes and on an app's own picture, and of `ChipFlow` in one row, two rows and with no limit.
