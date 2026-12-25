---
bump: minor
---
A share card led by a picture: a game's art, an album's cover or a place's photo from edge to edge, in its own colour, instead of a dark gradient.

### Added

- `ShareCardFrame(format:brand:brandIcon:caption:cover:style:content:)`: a card led by a picture. Wide art opens it and melts into the page of its colour (`PagePalette`); a square cover lies on its own blur; with neither, a stand-in image in a soft light on the style's gradient. The content is centred under the picture, black or white by it, and the caption is a quiet line by the brand. A Stories card keeps everything but the art clear of what Instagram draws over it.
- `ShareCard.Cover.make(art:picture:standIn:)`: the picture, its colours and its blur, worked out once off the main thread, for `ShareCardSheet`'s `load`. The blur is dithered, has no dark rim, and is moved towards the page until the caption reads on it, 4.5:1 and more.
- `ShareCard.font(_:weight:)`: Inter at a fixed size, for a card's text.
- `ShareCardStat(alignment:typeface:)`: a centred number, and one in Inter.

### Gallery and tooling

- `ShareCardFrame`'s page leads its card by art, a cover or a stand-in.
