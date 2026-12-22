# Branching and releases

## Branches

- `develop` is the default branch. Open feature and fix PRs against `develop`.
- `master` contains released code only. It changes only through a release PR from `develop`.
- Every published version is an `X.Y.Z` tag (no `v` prefix) on `master`. Tags are never moved or deleted once pushed.

Merge `develop` into `master` with a merge commit, not squash or rebase, so both branches share history.

## CI

`.github/workflows/ci.yml` runs on every PR, on pushes to `develop` and `master`, and weekly:

- `swift test` on macOS with the newest and previous Xcode, with 100% line, function, and region coverage
- `xcodebuild test` on iOS and tvOS simulators; visionOS and Mac Catalyst builds
- the example app build and SwiftLint
- SwiftPM dependency graph resolution on Linux, the environment used by Swift Dependabot

## Cutting a release

1. On `develop`, open a PR that turns `## Unreleased` in `CHANGELOG.md` into `## [X.Y.Z](https://github.com/RxSwiftCommunity/RxReachability/releases/tag/X.Y.Z)` and updates the version in the README's installation snippet.
2. Once that PR is merged, open a PR from `develop` into `master` titled `Release X.Y.Z`. Merge it with a merge commit when CI is green.
3. Tag the merge commit on `master` and push the tag:

   ```sh
   git switch master && git pull
   git tag -a X.Y.Z -m "RxReachability X.Y.Z"
   git push origin X.Y.Z
   ```

4. `.github/workflows/release.yml` checks that the tag is on `master` and has a CHANGELOG entry, runs the tests and creates the GitHub release. The notes are the CHANGELOG section and an install snippet, followed by GitHub's list of merged pull requests (configured in `.github/release.yml`).
5. The release workflow then starts `.github/workflows/docs.yml` on `develop` (the only branch the github-pages environment lets deploy), which builds the DocC site and deploys it to GitHub Pages: https://community.rxswift.org/RxReachability/
6. Swift Package Manager and the Swift Package Index pick up the tag on their own.
7. Fast-forward `develop` to `master` so the release merge commit is on both branches:

   ```sh
   git switch develop && git merge --ff-only master && git push origin develop
   ```

## CocoaPods and Carthage

RxReachability is no longer published to CocoaPods or Carthage. `1.2.1` stays on CocoaPods trunk, but new releases are Swift Package Manager only.
