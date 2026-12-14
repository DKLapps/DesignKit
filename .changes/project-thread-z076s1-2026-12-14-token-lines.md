---
bump: patch
---
Inline tokens on neighbouring lines no longer touch.

### Changed
- Text with `InlineToken`s (`ArticleBody` and `MessageBubble(markdown:)` under `.inlineTokens`) has `AppSpacing.xs` more room between its lines.

### Fixed
- `InlineToken` capsules on neighbouring lines overlapped: a capsule now keeps to its own line's height, and the added line spacing leaves a gap between them, at every text size.
