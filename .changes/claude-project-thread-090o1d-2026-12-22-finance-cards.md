---
bump: minor
---
The first money pieces from the finance references on Mobbin and 60fps.design: a bank card as the object itself, a budget's pace, and slide to confirm.

### Added
- `PaymentCard(title:lastDigits:network:tint:state:details:isRevealed:followsTilt:art:)`: a bank card in its proportions with a chip, the last digits and the network, a band of light that slides as the phone tilts, and its states: `.frozen` (frost ferns grow in from the edges of a paler card, with a badge), `.locked` (dimmed under a lock), and turned over to its number, expiry and code (`details:`, `isRevealed:`). `PaymentCardState`, `PaymentCardDetails`, `PaymentCardMetrics.aspectRatio`, `PaymentCardSkeleton()`.
- `SpendPaceChart(spent:limit:days:currency:title:)`: what is left of a budget, a line of what was left each day falling from the limit, the even pace dashed from the limit to zero, and what is left for each day to come. The line is the accent on track, amber too fast, red over. `SpendPace` is its arithmetic (`remaining`, `perDay`, `daysLeft`, `status`); `SpendPaceChartSkeleton()`.
- `SlideToConfirm(_:confirmedTitle:systemImage:tint:isConfirmed:)`: a handle pulled to the end of its track confirms a step a stray tap should not start; it springs back when let go early and becomes a check with a success haptic at the end. VoiceOver reads it as a button.
- Localization keys `paymentCard.*` and `spendPace.*` (docs/localization-keys.md).

### Gallery and tooling
- Pages for `PaymentCard` (Cards: Money), `SpendPaceChart` (Charts) and `SlideToConfirm` (Actions), with their cases; snapshot tests of their states and skeletons; unit tests of `SpendPace` and the card number's grouping.
- docs/adoption.md: where the three could go in the apps.
