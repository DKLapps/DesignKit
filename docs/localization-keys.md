# Localization keys used by DesignKit

DesignKit ships no string tables. Components resolve `String(localized:)` (and the
`LocalizedStringKey`s of `EntityStatus`) in the **host app's main bundle**, so every key a
screen uses must exist in the app's `Localizable.strings` / `Localizable.xcstrings` — in every
locale the app ships. A missing key renders as the raw key (e.g. `tab.close`), except where the
component passes a `defaultValue` (shown in the last column).

`scripts/designkit_strings.py` lists the keys an app's code needs and its catalogue lacks, by
language (its tests also hold this table and `Sources/` to the same keys):

```bash
python3 <DesignKit>/scripts/designkit_strings.py --source ios/App --source ios/Kit/Sources \
  --catalog ios/App/Localizable.xcstrings --language ru --language en
```

The keys and their translations come from Tenra's string tables (12 locales) — copy them from
`Tenra/<locale>.lproj/Localizable.strings` when an app starts using a component. When you add
a component that introduces a key, add a row here in the same commit. The `rating.*` keys came
from Dalada (ru / kk / en in `ios/Dalada/Localizable.xcstrings`).

The Gallery is a host app too: `Gallery/Gallery/Localizable.xcstrings` holds the English value
of every key below, so its specimens, its TestFlight build and the snapshot references show
text, not keys. A new key goes there as well.

| Key | Used by | Default value |
|---|---|---|
| `actionLog.failedCount` | ActionLog (the folded line when a step failed, `%lld` failed steps, 8.27.0) | `Failed: %lld` |
| `actionLog.status.done` | ActionLog (VoiceOver, a finished step, 8.27.0) | `Done` |
| `actionLog.status.failed` | ActionLog (VoiceOver, a failed step, 8.27.0) | `Failed` |
| `actionLog.status.running` | ActionLog (VoiceOver, the step going on, 8.27.0) | `In progress` |
| `actionLog.status.skipped` | ActionLog (VoiceOver, a skipped step, 8.27.0) | `Skipped` |
| `actionLog.title` | ActionLog (the folded line when no `title:` is given, 8.27.0) | `Steps` |
| `amount.hidden` | FormattedAmountText under `.amountsHidden()` (VoiceOver) | `Hidden amount` |
| `amount.hide` | AmountVisibilityToggle (VoiceOver, amounts shown) | `Hide amounts` |
| `amount.show` | AmountVisibilityToggle (VoiceOver, amounts hidden) | `Show amounts` |
| `avatar.status.away` | `AvatarStatus.away` (VoiceOver, with the avatar, 8.27.0) | `Away` |
| `avatar.status.busy` | `AvatarStatus.busy` (VoiceOver, with the avatar, 8.27.0) | `Do not disturb` |
| `avatar.status.offline` | `AvatarStatus.offline` (VoiceOver, with the avatar, 8.27.0) | `Offline` |
| `avatar.status.online` | `AvatarStatus.online` (VoiceOver, with the avatar, 8.27.0) | `Online` |
| `bulk.add` | `cardListToolbar` (the add button's VoiceOver name when no `addLabel` is given, 8.0.0) | `Add` |
| `bulk.deleteCount` | `cardListToolbar`'s "Delete N" under a list (8.0.0; the apps' bulk-delete `DSButton` title before, BulkDeleteButton's until 3.0.0) | `Delete (%d)` |
| `bulk.deselectAll` | `cardListToolbar` (selecting, everything picked, 8.0.0) | `Deselect All` |
| `bulk.done` | `cardListToolbar` (leaving selecting or reordering, 8.0.0) | `Done` |
| `bulk.moveDown` | `CardList` (VoiceOver action while reordering, 8.0.0) | `Move down` |
| `bulk.moveUp` | `CardList` (VoiceOver action while reordering, 8.0.0) | `Move up` |
| `bulk.reorder` | `cardListToolbar` (the change-order button's VoiceOver name, 8.0.0) | `Change order` |
| `bulk.select` | `cardListToolbar` (the select button's VoiceOver name, 8.0.0) | `Select` |
| `bulk.selectAll` | `cardListToolbar` (selecting, 8.0.0) | `Select All` |
| `button.apply` | DateRangePickerSheet (Apply) | `Apply` |
| `button.cancel` | EditSheetContainer (AmountEntrySheet's ✕ since 5.0.0), ImportProgressSheet | — |
| `button.copy` | AnimatedInputComponents | — |
| `button.paste` | AnimatedInputComponents | — |
| `button.save` | EditSheetContainer (and AmountEntrySheet on it, 5.0.0) | — |
| `calculator.add` | CalculatorKeypad | `Plus` |
| `calculator.backspace` | CalculatorKeypad | `Delete` |
| `calculator.clearHint` | CalculatorKeypad | `Press and hold to clear` |
| `calculator.divide` | CalculatorKeypad | `Divide` |
| `calculator.multiply` | CalculatorKeypad | `Multiply` |
| `calculator.separator` | CalculatorKeypad | `Decimal separator` |
| `calculator.subtract` | CalculatorKeypad | `Minus` |
| `calendar.showMonth` | MonthCalendar (VoiceOver action on the header) | `Show month` |
| `calendar.showWeek` | MonthCalendar (VoiceOver action on the header) | `Show week` |
| `chart.empty.message` | LineChart, BarChart, ChartSwitcher (default `emptyMessage`) | — |
| `chart.empty.title` | LineChart, BarChart, ChartSwitcher (default `emptyTitle`) | — |
| `chart.average` | LineChart, BarChart (`ChartReferenceLine.average()`'s label; a picked stretch's average in the banner, 8.3.0) | `Average` |
| `chart.forecast` | LineChart, BarChart (the banner's line for a forecast, 8.3.0) | `Forecast` |
| `chart.from` | LineChart, BarChart (where a level stood at the start of a picked stretch, 8.3.0) | `From` |
| `chart.less` | CalendarHeatmap (the legend's start, 8.3.0) | `Less` |
| `chart.more` | CalendarHeatmap (the legend's end, 8.3.0) | `More` |
| `chart.option.average` | ChartSwitcher (the options menu's average line, 8.3.0) | `Average line` |
| `chart.option.followsScroll` | ChartSwitcher (the options menu's ruler in the middle, 8.3.0) | `Scroll under a ruler` |
| `chart.option.records` | ChartSwitcher (the options menu's highs and lows, 8.3.0) | `Highs and lows` |
| `chart.options` | ChartSwitcher (the options menu's VoiceOver name, 8.3.0) | `Chart options` |
| `chart.partial` | LineChart, BarChart, HeroSparkline (after the banner's title for a period that is not over, 8.3.0) | `so far` |
| `chart.record` | ChartSelectionBanner (the record pill, 8.3.0) | `Record` |
| `chart.style` | ChartSwitcher (the style picker's VoiceOver name, 8.3.0) | `Chart style` |
| `chart.today` | LineChart, BarChart, ChartSwitcher (default `todayText`) | — |
| `chart.total` | BarChart (`layout: .stacked`, the banner's total, 8.3.0) | `Total` |
| `chart.yearAgo` | LineChart, BarChart, ChartSwitcher (default `comparisonLabel`, 8.3.0) | `A year ago` |
| `chart.zoomIn` | ChartZoomControls (VoiceOver, 8.3.0) | `Zoom in` |
| `chart.zoomOut` | ChartZoomControls (VoiceOver, 8.3.0) | `Zoom out` |
| `checklist.complete` | ChecklistSummaryRow (VoiceOver on the seal; `completeLabel` replaces it) | `Complete` |
| `checklist.empty` | ChecklistSummaryRow (no items; `emptyText` replaces it) | `No items yet` |
| `checklist.progress %lld %lld` | ChecklistSummaryRow (under the bar; `progressText` replaces it) | `%lld of %lld` |
| `common.cancel` | DateButtons, DateRangePickerSheet (Cancel) | `Cancel` (DateRangePickerSheet) |
| `common.changeIcon` | EditableHero (VoiceOver on the icon) | `Change icon` |
| `common.close` | PhotoViewer (default `closeTitle`), ShareCardSheet (the close button), StoryPlayer (default `closeTitle`, 9.6.0) | `Close` |
| `common.hide` | NoticeCard (the hide button's VoiceOver name, default `hideLabel`) | `Hide` |
| `common.locked` | PickerCarousel (a closed option, VoiceOver; default `lockedLabel`) | `Locked` |
| `common.retry` | PendingItemCard (Retry, 3.6.0), LoadMoreFooter (4.1.0), MessageBubble (a message not sent, 4.6.0) | `Retry` |
| `common.select` | DateButtons | — |
| `common.stop` | VoiceConversation (the stop orb's VoiceOver label, default `stopLabel`, 9.7.0) | `Stop` |
| `composer.cancelQuote` | MessageComposer (VoiceOver on the quote's ×) | `Remove quote` |
| `composer.send` | MessageComposer (VoiceOver on the send button) | `Send` |
| `composer.voice` | MessageComposer (VoiceOver on the microphone, 4.8.0) | `Dictate` |
| `currency.all` | CurrencyList | `All Currencies` |
| `currency.conversion.approximate` | CurrencyAmountInput | `≈` |
| `currency.customizeAction` | CurrencyPickerMenu (with `onCustomize`) | `Customize…` |
| `currency.error.conversionFailed` | AmountEntrySheet (no rate for the typed currency) | `Currency conversion failed. Please check your internet connection.` |
| `currency.noResults.description` | CurrencyList (search found nothing) | `Try a different name or code.` |
| `currency.noResults.title` | CurrencyList (search found nothing) | `No currencies found` |
| `currency.popular` | CurrencyList | `Popular` |
| `currency.searchPrompt` | CurrencyList | `Search currency` |
| `currency.title` | EditableHero (the pushed currency list's title) | `Currency` |
| `date.choose` | DateButtons | — |
| `date.selectDate` | DateButtons | — |
| `date.today` | DateButtons | — |
| `date.yesterday` | DateButtons | — |
| `download.pause` | DownloadRow (default `pauseLabel`, VoiceOver) | `Pause` |
| `download.start` | DownloadRow (default `downloadLabel`, VoiceOver) | `Download` |
| `iconPicker.brandDomainHint` | IconPicker (logo search) | `Enter brand domain (e.g. netflix.com)` |
| `iconPicker.choosePhoto` | IconPicker (the Photo tab's button, 8.5.0) | `Choose photo` |
| `iconPicker.entertainment` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Entertainment` |
| `iconPicker.foodAndDrinks` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Food & Drinks` |
| `iconPicker.frequentlyUsed` | IconPicker | `Frequently Used` |
| `iconPicker.group.beauty` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Beauty & Care` |
| `iconPicker.group.celebrations` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Gifts & Holidays` |
| `iconPicker.group.educationWork` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Education & Work` |
| `iconPicker.group.family` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Family & People` |
| `iconPicker.group.nature` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Nature & Weather` |
| `iconPicker.group.pets` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Pets` |
| `iconPicker.group.services` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Services & Tools` |
| `iconPicker.group.sports` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Sports` |
| `iconPicker.group.symbols` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Symbols` |
| `iconPicker.group.tech` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Tech & Communication` |
| `iconPicker.group.travel` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Travel` |
| `iconPicker.health` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Health` |
| `iconPicker.homeAndUtilities` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Home & Utilities` |
| `iconPicker.iconsTab` | IconPicker | `Icons` |
| `iconPicker.logosTab` | IconPicker | `Logos` |
| `iconPicker.moneyAndFinance` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Money & Finance` |
| `iconPicker.onlineSearch` | IconPicker (logo search) | `Online` |
| `iconPicker.photoFailed` | IconPicker (the Photo tab: a picture it could not use or keep, 8.5.0) | `The picture could not be used. Try another one.` |
| `iconPicker.photoHint` | IconPicker (the Photo tab, 8.5.0) | `Your own logo from a picture, cropped to a square.` |
| `iconPicker.photoTab` | IconPicker (the Photo tab, 8.5.0) | `Photo` |
| `iconPicker.searchIcons` | IconPicker | `Search icons` |
| `iconPicker.searchOnline` | IconPicker (logos tab) | `Search brand logo...` |
| `iconPicker.shopping` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Shopping` |
| `iconPicker.suggestions` | IconPicker (logo search) | `Suggestions` |
| `iconPicker.title` | IconPicker | `Select Image` |
| `iconPicker.transport` | IconCatalog group title (`IconCatalogGroup.localizedTitle`) | `Transport` |
| `iconStyle.preset.categoryIcon` | IconStyle | — |
| `iconStyle.preset.placeholder` | IconStyle | — |
| `iconStyle.preset.serviceLogo` | IconStyle | — |
| `iconStyle.shape.circle` | IconStyle | — |
| `iconStyle.shape.roundedSquare` | IconStyle | — |
| `iconStyle.shape.square` | IconStyle | — |
| `iconStyle.tint.hierarchical` | IconStyle | — |
| `iconStyle.tint.inherit` | IconStyle (7.0.0) | — |
| `iconStyle.tint.monochrome` | IconStyle | — |
| `iconStyle.tint.original` | IconStyle | — |
| `iconStyle.tint.palette` | IconStyle | — |
| `imageCropper.cancel` | SquareImageCropper (VoiceOver, ✕, 8.5.0) | `Cancel` |
| `imageCropper.choose` | SquareImageCropper (VoiceOver, ✓, 8.5.0) | `Choose` |
| `imageCropper.title` | SquareImageCropper (8.5.0) | `Move and scale` |
| `infoTip.about` | InfoTip (VoiceOver name when it has a title, arg `%@`, 8.9.0) | `About %@` |
| `infoTip.label` | InfoTip (VoiceOver name, 8.9.0) | `More information` |
| `insights.chart.bar` | ChartZoomControls | — |
| `insights.chart.line` | ChartZoomControls | — |
| `insights.other` | OrbChart | — |
| `loadMore.failed` | LoadMoreFooter (`.failed` without a message, 4.1.0) | `Couldn’t load more` |
| `menu.close` | GlassActionMenu (VoiceOver on the open menu's button) | `Close` |
| `menu.open` | GlassActionMenu (VoiceOver on the closed button) | `Actions` |
| `message.read` | MessageBubble (`status: .read`, after the time, 8.9.0) | `Read` |
| `message.sending` | MessageBubble (`status: .sending`, 8.9.0) | `Sending…` |
| `message.sent` | MessageBubble (`status: .sent`, 8.9.0) | `Sent` |
| `moneyEntry.invalidAmount` | AmountEntrySheet (Save with no amount) | `Enter an amount` |
| `moneyEntry.notePlaceholder` | AmountEntrySheet (default `notePlaceholder`) | `Note` |
| `notification.permission.allow` | NotificationPermissionPrompt | — |
| `notification.permission.description` | NotificationPermissionPrompt | — |
| `notification.permission.skip` | NotificationPermissionPrompt | — |
| `notification.permission.title` | NotificationPermissionPrompt | — |
| `onboarding.cta.skip` | OnboardingPageContainer; OnboardingPager (default `skipTitle`) | `Skip` (OnboardingPager) |
| `onboarding.stepIndicator.label` | OnboardingStepIndicator | — |
| `pager.next` | PagerArrows (default `nextLabel`, VoiceOver), DateRangePickerSheet's next month (5.2.0) | `Next` |
| `pager.previous` | PagerArrows (default `previousLabel`, VoiceOver), DateRangePickerSheet's previous month (5.2.0) | `Previous` |
| `paymentCard.cvv` | PaymentCard (the back, the security code's label, 9.17.0) | `CVV` |
| `paymentCard.endingIn` | PaymentCard (VoiceOver, `%@` the last four digits, 9.17.0) | `Card ending in %@` |
| `paymentCard.expiry` | PaymentCard (the back, the expiry's label, 9.17.0) | `Expires` |
| `paymentCard.frozen` | PaymentCard (the badge and VoiceOver of a frozen card, 9.17.0) | `Frozen` |
| `paymentCard.locked` | PaymentCard (VoiceOver of a locked card, 9.17.0) | `Locked` |
| `pending.discard` | PendingItemCard (Delete and its confirmation button) | `Delete` |
| `pending.discard.confirm` | PendingItemCard (the confirmation's title) | `Delete it? It won’t reach the server.` |
| `pending.failed` | PendingItemCard (status) | `Couldn’t upload` |
| `pending.waiting` | PendingItemCard (status) | `Waiting to upload: it goes once you’re online` |
| `photo.open` | PhotoStrip, PhotoCarousel (default `openLabel`), PhotoGrid (VoiceOver without `label`) | `Open photo` |
| `photo.remove` | PhotoStrip (default `removeLabel`, VoiceOver) | `Remove photo` |
| `picker.create` | SearchablePicker (the row that adds the typed name, arg `%@`, 8.9.0) | `Create “%@”` |
| `picker.noResults` | SearchablePicker (nothing matches, 8.9.0) | `Nothing found` |
| `picker.search` | SearchablePicker (the search field's placeholder, 8.9.0) | `Search` |
| `progress.importing` | ImportProgressSheet | — |
| `rating.bar` | RatingSummary (VoiceOver on a bar, 4.1.0; format: star, count) | `Rating %1$lld: %2$lld reviews` |
| `rating.pick %lld %lld` | RatingPicker (VoiceOver: "4 out of 5") | — |
| `rating.value %@ %lld` | Rating (VoiceOver: "Rated 4.3 out of 5") | — |
| `receipt.total` | ReceiptCard (the total's label, 9.19.0) | `Total` |
| `search.fill` | `.dsSearchSuggestions` (↖ on a line, VoiceOver action, 3.5.0) | `Edit in search field` |
| `search.recent` | `.dsSearchSuggestions` (section title) | `Recent` |
| `search.recent.clear` | `.dsSearchSuggestions` (clears the recent queries) | `Clear` |
| `search.recent.remove` | `.dsSearchSuggestions` (swipe on a recent query) | `Remove` |
| `search.suggestions` | `.dsSearchSuggestions` (section title) | `Suggestions` |
| `section.collapsed` | ExpandableSection, `FormSection(isExpanded:)` (VoiceOver value of the line, 8.25.0) | `Collapsed` |
| `section.expanded` | ExpandableSection, `FormSection(isExpanded:)` (VoiceOver value of the line, 8.25.0) | `Expanded` |
| `share.failed` | ShareCardSheet (the data did not load) | `Couldn’t prepare the picture` |
| `share.format` | ShareCardSheet (the format picker, VoiceOver) | `Format` |
| `share.format.post` | ShareCard.Format.title | `Post` |
| `share.format.story` | ShareCard.Format.title | `Stories` |
| `share.send` | ShareCardSheet (the share button) | `Share` |
| `share.title` | ShareCardSheet (default `title`) | `Picture for Stories` |
| `skeleton.loading` | `.skeleton(isLoading:)`, `.skeletonLoadingLabel()`, every component skeleton (`…Skeleton`, 1.10.0), `RedactableAmount` while loading, `DSButton` while loading, `CashFlowCard`'s default `loadingLabel` (VoiceOver) | `Loading` |
| `spendPace.daysLeft` | SpendPaceChart (the footer, `%lld` days after today; give it plural forms, 9.17.0) | `%lld days left` |
| `spendPace.left` | SpendPaceChart (after the amount left, 9.17.0) | `left` |
| `spendPace.ofLimit` | SpendPaceChart (before the limit, 9.17.0) | `of` |
| `spendPace.onTrack` | SpendPaceChart (VoiceOver, on the even pace or under, 9.17.0) | `On track` |
| `spendPace.over` | SpendPaceChart (after the amount over the limit, 9.17.0) | `over` |
| `spendPace.overLimit` | SpendPaceChart (the footer and VoiceOver, over the limit, 9.17.0) | `Over the limit` |
| `spendPace.perDay` | SpendPaceChart (after the amount left for each day, 9.17.0) | `a day` |
| `spendPace.tooFast` | SpendPaceChart (VoiceOver, faster than the even pace, 9.17.0) | `Spending too fast` |
| `split.amount` | SplitEditor (the mode of shares set by hand, 9.19.0) | `By amount` |
| `split.done` | SplitEditor (VoiceOver, the tick when the shares add up, 9.19.0) | `All shared` |
| `split.equal` | SplitEditor (the mode of equal shares, 9.19.0) | `Equally` |
| `split.left` | SplitEditor (before what is left to assign, 9.19.0) | `Left` |
| `split.less` | SplitEditor (VoiceOver, the − button, 9.19.0) | `Less` |
| `split.mode` | SplitEditor (VoiceOver, the mode switch, 9.19.0) | `Split` |
| `split.more` | SplitEditor (VoiceOver, the + button, 9.19.0) | `More` |
| `split.over` | SplitEditor (before how much the shares go over, 9.19.0) | `Over by` |
| `status.active` | StatusIndicatorBadge | — |
| `status.archived` | StatusIndicatorBadge | — |
| `status.paused` | StatusIndicatorBadge | — |
| `status.pending` | StatusIndicatorBadge | — |
| `steps.position` | StepTracker (VoiceOver: "Step 2 of 4", args `%lld %lld`) | `Step %lld of %lld` |
| `tab.add` | PlusTabLabel | — |
| `tab.close` | PlusTabLabel | — |
| `tags.remove` | TagInput (VoiceOver on a tag's ×, arg `%@`) | `Remove %@` |
| `text.less` | ExpandableText | `Less` |
| `text.more` | ExpandableText | `More` |
| `textInput.characterCount` | MessageComposer / FormTextField `limit:` (VoiceOver on the count, 4.1.0; format: count, limit) | `%1$lld of %2$lld characters` |
| `thumbnail.saved` | ThumbnailCard, ThumbnailRow (VoiceOver on the bookmark; `savedLabel` replaces it) | `Saved` |
| `thumbnail.verified` | ThumbnailCard, ThumbnailRow (VoiceOver on the seal; `verifiedLabel` replaces it) | `Verified` |
| `time.dayAndTime` | Formatting.relativeTime, RelativeTime ("Yesterday, 14:20", args `%@ %@`, 8.9.0) | `%@, %@` |
| `time.justNow` | Formatting.relativeTime, RelativeTime (under a minute, 8.9.0) | `Just now` |
| `timeFilter.customPeriod` | DateRangePickerSheet (default `title`) | `Custom period` |
| `timeFilter.from` | DateRangePickerSheet (default `fromTitle`) | `From` |
| `timeFilter.to` | DateRangePickerSheet (default `toTitle`) | `To` |
| `transfer.all` | QuickAmountChips (the chip of the whole balance, 9.19.0) | `All` |
| `transfer.swap` | TransferRoute, TransferSwapButton (VoiceOver, the swap button, 9.19.0) | `Swap accounts` |
| `trophyShelf.locked` | TrophyShelf (VoiceOver's word for a medal not earned yet, default `lockedLabel`, 9.6.0) | `Locked` |
| `trophyShelf.new` | TrophyShelf (the mark on a new medal, default `newLabel`, 9.6.0) | `New` |
| `typing.indicator` | TypingIndicator (VoiceOver; `accessibilityLabel` replaces it) | `Typing` |
| `upcoming.hasPayments` | UpcomingPayments (VoiceOver, a day of the week with payments, 9.19.0) | `Payments due` |
| `unsavedChanges.close` | EditSheetContainer(hasChanges:), `.confirmsUnsavedChanges` (closing without saving, 9.29.0) | `Close` |
| `unsavedChanges.message` | EditSheetContainer(hasChanges:), `.confirmsUnsavedChanges` (under the question, 9.29.0) | `Your changes will be lost.` |
| `unsavedChanges.stay` | EditSheetContainer(hasChanges:), `.confirmsUnsavedChanges` (back to the form, 9.29.0) | `Keep editing` |
| `unsavedChanges.title` | EditSheetContainer(hasChanges:), `.confirmsUnsavedChanges` (the question, 9.29.0) | `Close without saving?` |
| `upcoming.paid` | UpcomingPayments (VoiceOver, a paid payment, 9.19.0) | `Paid` |
| `upcoming.today` | UpcomingPayments (today's date, 9.19.0) | `Today` |
| `upcoming.tomorrow` | UpcomingPayments (tomorrow's date, 9.19.0) | `Tomorrow` |
| `voiceConversation.listening` | VoiceConversation (the phase's name while the person speaks, 9.7.0) | `Listening` |
| `voiceConversation.speaking` | VoiceConversation (the phase's name while the assistant answers, 9.7.0) | `Speaking` |
| `voiceConversation.thinking` | VoiceConversation (the phase's name while it works out what was said, 9.7.0) | `Thinking` |

Regenerate the table after changing components:

```bash
grep -rhoE 'String\(localized: "[^"]+"' Sources | sort -u
```
