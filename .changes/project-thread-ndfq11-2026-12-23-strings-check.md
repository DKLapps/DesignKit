---
bump: patch
---
An app can check that it has the translations of DesignKit's strings, and the rules its agent reads say who adds them. No API changes.

### Gallery and tooling
- `scripts/designkit_strings.py`: lists DesignKit's string keys an app's code needs and its catalogue lacks, by language, in a `Localizable.xcstrings` or in `<language>.lproj/Localizable.strings`. It asks only for the keys of the components the app uses, and says which would show the raw key.
- The block of rules for the apps (docs/agents.md) says that the app adds the translations of DesignKit's keys, and names the check.
- docs/localization-keys.md and `Sources/` are held to the same keys by a test.
- The release bot writes the version into README.md.
