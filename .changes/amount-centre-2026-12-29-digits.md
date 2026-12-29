---
bump: minor
---
An amount with its currency beside it keeps its digits in the middle of the line (Tenra's transfer, top-up and entries).

### Changed

- `CurrencyAmountInput(currencyPlacement: .trailing)`: the digits stand in the middle of the line whatever is typed, and the currency chip hangs after them; before, the two were centred together, so the digits stood left of the middle and moved with the chip's width. A long amount shrinks sooner, since the room of the chip is kept on both sides. At accessibility text sizes the chip goes under the amount.
