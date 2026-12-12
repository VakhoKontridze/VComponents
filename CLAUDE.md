# VComponents

## Resources

Projects that build against this library, such as its demo, are in the `projects` registry.

## Project Notes

Rules specific to this project, beyond the shared skills.

- **Checks.** Build with `xcodebuild -scheme VComponents -destination 'generic/platform=iOS Simulator' build -quiet` and again with `-destination 'platform=macOS'`. Tests run through `VComponents.xctestplan`, with `xcodebuild -scheme VComponents -destination 'platform=macOS' test`, and again with `-destination 'platform=iOS Simulator,name=<iPhone>' -parallel-testing-enabled NO`. The test target mirrors the source tree, and a package test target has no host app, so a device destination can't run it.
- **Changelog updates.** A change a library user would notice, such as a fix, a new or changed API, or a changed behavior, adds its `CHANGELOG.md` entry in the same change, without asking. It goes under the open version at the top, the one with no release date or link. When none is open, its version is agreed with the user first: a fix or a small improvement bumps the patch, a new feature or property the minor, and each version takes the next build number. A new major is prepared from July and released in September or October.
- **Changelog.** Every bullet for one Utilities concept, its type and its `View+` overloads alike, goes under one `Core - Utilities` section.
