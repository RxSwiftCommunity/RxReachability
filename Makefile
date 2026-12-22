# `xcrun swift` uses the toolchain of the selected Xcode rather than whatever
# `swift` happens to be first on PATH (swiftly, swiftenv, ...).
SWIFT ?= xcrun swift
SCHEME := RxReachability
TEST_SCHEME := RxReachability-Package
EXAMPLE_PROJECT := RxReachability-Example/RxReachability_Example.xcodeproj
EXAMPLE_SCHEME := RxReachability_Example
# DocC output. DOCS_BASE_PATH is the path the site is served under:
# https://community.rxswift.org/RxReachability/
DOCS_BUILD_DIR := .build/docc
DOCS_SITE_DIR := .build/docs
DOCS_BASE_PATH ?= RxReachability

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
	xcodebuild test -scheme $(TEST_SCHEME) -destination "id=$$(.github/scripts/pick-simulator.sh iOS iPhone)"

#> Run the tests on the newest installed tvOS simulator
test-tvos:
	xcodebuild test -scheme $(TEST_SCHEME) -destination "id=$$(.github/scripts/pick-simulator.sh tvOS 'Apple TV')"

#> Build the example app for the iOS simulator
example:
	xcodebuild build -project $(EXAMPLE_PROJECT) -scheme $(EXAMPLE_SCHEME) \
		-destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO

#> Lint with SwiftLint; https://github.com/realm/SwiftLint
lint:
	swiftlint lint --strict

#> Build the DocC site for static hosting into .build/docs
docs:
	xcodebuild docbuild -scheme $(SCHEME) -destination 'generic/platform=iOS' \
		-derivedDataPath $(DOCS_BUILD_DIR) -quiet
	xcrun docc process-archive transform-for-static-hosting \
		"$$(find $(DOCS_BUILD_DIR)/Build/Products -type d -name '$(SCHEME).doccarchive' | head -n 1)" \
		--hosting-base-path $(DOCS_BASE_PATH) \
		--output-path $(DOCS_SITE_DIR)
	@# The site root has no page of its own; send it to the module's landing page.
	printf '%s\n' '<!DOCTYPE html>' \
		'<meta charset="utf-8">' \
		'<title>RxReachability</title>' \
		'<meta http-equiv="refresh" content="0; url=documentation/rxreachability/">' \
		'<a href="documentation/rxreachability/">RxReachability documentation</a>' \
		> $(DOCS_SITE_DIR)/index.html

#> Remove build artifacts
clean:
	$(SWIFT) package clean
