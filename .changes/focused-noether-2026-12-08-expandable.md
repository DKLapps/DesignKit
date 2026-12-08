---
bump: minor
---
A part of a screen that opens and closes: a title or a summary line with a chevron, and what opens under it, unclipped, for closed loans, a trip's participants or a form's "Advanced" group.

### Added

- `ExpandableSection(_:count:isExpanded:spacing:content:)`: a section header's title with how many things it holds, a chevron that turns from down to up, and the content rising in under it. Nothing is clipped, so glass cards inside keep their glow (the system's `DisclosureGroup` cuts it). VoiceOver reads the line as a heading, expanded or collapsed (`section.expanded`, `section.collapsed`).
- `ExpandableSection(isExpanded:spacing:label:content:)`: the same under a summary line of your own, avatars and names for a trip's participants.
- `ExpandableSectionTitle`: the title with its count, in a section header's look.
- `FormSection(header:footer:isExpanded:content:)`: a form section whose title opens and closes it; closed, only the title and its chevron show.

### Migration

- A section opened and closed by hand (a header button with a rotating chevron over `if isExpanded { … }`) becomes an `ExpandableSection`; an app adds the keys `section.expanded` and `section.collapsed` to its string catalog (docs/localization-keys.md):

```swift
ExpandableSection("Closed", count: closedLoans.count, isExpanded: $isClosedSectionExpanded) {
    ForEach(closedLoans) { loan in LoanCard(loan: loan) }
}
```

### Gallery and tooling

- An `ExpandableSection` page (a title or a summary line, the count, how many items) with its code and cases, and an "Expandable" switch on `FormSection`'s page.
- Snapshots of the section closed and open and of a closed `FormSection`, in light, dark and large text.
