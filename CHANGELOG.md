# CHANGELOG

The changelog for `RxReachability`. Also see the [releases](https://github.com/RxSwiftCommunity/RxReachability/releases) on GitHub.

--------------------------------------
## [2.1.0](https://github.com/RxSwiftCommunity/RxReachability/releases/tag/2.1.0)

### Added

- Optional `CombineReachability` SwiftPM product for observing the system network path with Combine. Each subscription emits the initial status, suppresses consecutive duplicate statuses, and stops monitoring on cancellation.

### Changed

- Test both SwiftPM products on the Apple platform matrix and enforce 100% coverage across both targets.

### Documentation

- Add a Combine example to DocC and document how to select the dependency-free product in SwiftPM.

## [2.0.1](https://github.com/RxSwiftCommunity/RxReachability/releases/tag/2.0.1)

### Fixed

- Forward the original error immediately when the predicate rejects it in `retryOnConnect(timeout:predicate:)` or `retryLatestOnConnect(timeout:predicate:)`.
- Fix Swift Dependabot resolution on Linux by declaring RxCocoa only on Apple hosts.

### Changed

- Use deterministic reachability tests and enforce 100% line, function, and region coverage on both CI toolchains.
- Group Apple CI checks by runner architecture and report uncovered code using the actual SwiftPM test bundle.
- Validate DocC on pull requests and publish documentation updates from `develop`.

### Documentation

- Clarify the reachability and retry API reference and show how to observe connection changes with RxSwift's `Observable.values` and async/await.

## [2.0.0](https://github.com/RxSwiftCommunity/RxReachability/releases/tag/2.0.0)

### Added

- GitHub Actions CI: SwiftPM build and tests on the newest Xcode and the previous major, simulator tests on iOS and tvOS, visionOS and Mac Catalyst builds, an example app build and SwiftLint
- Dependabot for GitHub Actions and Swift package dependencies
- DocC documentation, published to GitHub Pages when a release is published
- visionOS support
- Tests for every public observable and the `retryOnConnect` operators, with a code coverage floor in CI
- Release workflow: pushing an `X.Y.Z` tag on `master` creates the GitHub release from this changelog and deploys the docs (see `RELEASING.md`)

### Changed

- closes #50 Requires Reachability.swift 5.2.4 or later, the first release with a complete privacy manifest
- Requires Swift 5.9 (Xcode 15) or later
- Minimum deployment targets are now iOS 12, macOS 10.13 and tvOS 12
- The example app uses the local Swift package instead of CocoaPods
- Updated RxSwift to 6.10.2 in `Package.resolved`

### Removed

- CocoaPods support (`RxReachability.podspec`). `1.2.1` remains available on CocoaPods
- Carthage support (`Cartfile`)
- Travis CI configuration
- Jazzy documentation (`.jazzy.yaml` and the generated `docs/` folder), replaced by DocC
- The `/rebase` comment workflow, which depended on an archived action
- Linux test manifests; Reachability.swift does not build on Linux

### Fixed

- Retroactive conformance warning for `Reachability: ReactiveCompatible` on Swift 6

## [1.2.1](https://github.com/RxSwiftCommunity/RxReachability/releases/tag/1.2.1)

### Added

- closes #33 Jazzy Docs https://RxSwiftCommunity.gitub.io/RxReachability/
- closes #34 Added Swift PM unit tests
- Added this CHANGELOG.md

### Changed

### Fixed

- closes #45 Fixes Swift PM

## [1.2.0](https://github.com/RxSwiftCommunity/RxReachability/releases/tag/1.2.0)

### Added

- Swift PM support

### Changed

- Update to RxSwift 6

## [1.1.0](https://github.com/RxSwiftCommunity/RxReachability/releases/tag/1.1.0)

### Added

### Changed

- Swift 5
