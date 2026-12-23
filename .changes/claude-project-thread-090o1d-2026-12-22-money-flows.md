---
bump: minor
---
More money pieces from the finance references: the two ends of a transfer with ready amounts, splitting a bill, the payments ahead by day, and a receipt.

### Added
- `TransferRoute(from:to:onSwap:)` with `TransferRoute.Endpoint`: a transfer's two ends side by side (icon, name, balance or caption) and a round button between them that swaps them with half a turn; an arrow when they cannot swap. `TransferRouteSkeleton()`.
- `QuickAmountChips(_:currency:maximum:selection:onPick:)`: ready amounts in a row and "All" for the whole balance; amounts above the balance are dimmed.
- `SplitEditor(total:currency:participants:mode:step:fractionDigits:)` with `SplitParticipant` and `SplitMode`: a bill shared equally among those ticked, to the cent, or by hand with − and +, and a line of what is left or over. `SplitMath` does the same sums for the app. `SplitEditorSkeleton(rows:)`.
- `UpcomingPayments(_:showsWeek:today:calendar:onSelect:)` with `UpcomingPayment`: the next seven days with a dot on each day that has a payment, then the payments by day down a dashed line, a paid one ticked. `UpcomingPaymentsSkeleton(showsWeek:)`.
- `ReceiptCard(title:subtitle:iconSource:items:total:currency:footer:)` with `ReceiptCard.Item`: a receipt on a slip with a torn edge (`ReceiptShape`). `ReceiptCardSkeleton(lines:)`.
- Localization keys `transfer.*`, `split.*`, `upcoming.*` and `receipt.total` (docs/localization-keys.md).

### Gallery and tooling
- Pages for `TransferRoute`, `QuickAmountChips` and `SplitEditor` (Amounts), `UpcomingPayments` and `ReceiptCard` (Cards: Money), with their cases; snapshot tests and skeletons; unit tests of `SplitMath` and the grouping of payments by day.
- docs/adoption.md: where they could go in the apps.
