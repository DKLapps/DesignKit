---
bump: minor
---
A money form that fits over its keypad, and account cards that say what the balance becomes: the
pieces of Tenra's transfer and top-up.

### Added

- `SelectableBalanceCard(newAmount:)`: what the balance becomes, "48 200 ₸ → 38 200 ₸", on the balance's own line. Too long for the card, the pair is set smaller, then only the new balance stays; one that falls below zero is in the warning colour with a warning sign.
- `CurrencyAmountInput(currencyPlacement: .trailing)`: the currency chip beside the amount instead of under it, about 48 pt shorter.
- `CalculatorKeypad(size: .compact)`: 44 pt keys instead of 54, for a form that would not fit on a smaller iPhone.
- `TransferSwapButton(axis:action:)`: the round swap button of `TransferRoute` on its own, for two ends one above the other.
