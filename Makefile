# `xcrun swift` uses the toolchain of the selected Xcode rather than whatever
# `swift` happens to be first on PATH (swiftly, swiftenv, ...).
SWIFT ?= xcrun swift
SCHEME := RxReachability
EXAMPLE_PROJECT := RxReachability-Example/RxReachability_Example.xcodeproj
EXAMPLE_SCHEME := RxReachability_Example

.DEFAULT_GOAL := help
.PHONY: help build test test-ios test-tvos example lint docs clean

#> Show this help
help:
	@awk '/^#> / { help = substr($$0, 4); next } \
	     /^[a-zA-Z0-9_-]+:/ { if (help) printf "  \033[33m%-12s\033[0m %s\n", substr($$1, 1, index($$1, ":") - 1), help; help = "" }' \
	     $(MAKEFILE_LIST)

#> Build the package and its tests
build:
	$(SWIFT) build --build-tests

#> Run the tests on macOS
test:
	$(SWIFT) test

#> Run the tests on the newest installed iOS simulator
test-ios:
	xcodebuild test -scheme $(SCHEME) -destination "id=$$(.github/scripts/pick-simulator.sh iOS iPhone)"

#> Run the tests on the newest installed tvOS simulator
test-tvos:
	xcodebuild test -scheme $(SCHEME) -destination "id=$$(.github/scripts/pick-simulator.sh tvOS 'Apple TV')"

#> Build the example app for the iOS simulator
example:
	xcodebuild build -project $(EXAMPLE_PROJECT) -scheme $(EXAMPLE_SCHEME) \
		-destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO

#> Lint with SwiftLint; https://github.com/realm/SwiftLint
lint:
	swiftlint lint --strict

#> Build API documentation; https://github.com/realm/jazzy
docs:
	jazzy

#> Remove build artifacts
clean:
	$(SWIFT) package clean
