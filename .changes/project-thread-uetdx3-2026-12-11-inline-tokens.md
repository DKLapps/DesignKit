---
bump: minor
---
Rich pieces inside a line of Markdown: links in `ArticleBody` and `MessageBubble(markdown:)` text can be drawn as capsules, values, changes and actions, on the line's baseline.

### Added
- `InlineToken` and `.inlineTokens { url in … }`: a link inside the Markdown text of `ArticleBody` or `MessageBubble(markdown:)` drawn as `.chip(_:symbol:image:tint:)` (a capsule with an icon and a name in its colour), `.value(_:color:)`, `.trend(_:direction:color:)`, `.link(_:)` (an action, its own words by default) or `.plain` (the words without the link). The pieces stay text: they wrap with the line, sit on its baseline in its size and never change the line's height. A link the closure does not resolve stays an ordinary link. A bubble whose text has tokens is not selectable (selectable text is drawn past a `TextRenderer`).

### Gallery and tooling
- Content: an `InlineToken` page (in a bubble or an article, links resolved or not).
- Snapshot test `InputsSnapshotTests.inlineTokens` (a bubble in light, dark and large text, an article in light and dark).
