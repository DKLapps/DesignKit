---
bump: minor
---
An account as a card in its bank's colour, a stack whose cards open, and a transfer whose accounts can be picked.

### Added

- `WalletCard`: an account in the colour of its logo, with the logo, the name and the balance; `layout: .covered` for a card under another in a `CardStack`. `WalletCardSkeleton`.
- `CardStack(onOpen:)`: a tap opens the card's own screen instead of lifting the card.
- `TransferRoute(onSelectFrom:onSelectTo:)`: an end becomes a button with a chevron, to pick another account.
- `DominantColorExtractor.cachedAccentColor(forBrand:)`: a logo's colour at once when it is already known.

### Fixed

- `CardStack`: a pull that a scroll view took over could leave the cards spread.
- `SpendPaceChart`: VoiceOver no longer reads the amounts while they are hidden (`.amountsHidden`).

### Gallery and tooling

- The pages' app badges follow the apps again (Platina shows its own cups now).
- WalletCard has a page; CardStack's page shows it, with a switch for opening a screen, and TransferRoute's has one for picking accounts.
