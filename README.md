![Logo](https://raw.githubusercontent.com/RxSwiftCommunity/RxReachability/master/Assets/Logo.png)

RxReachability
=========
[![GitHub release](https://img.shields.io/github/release/RxSwiftCommunity/rxreachability.svg)](https://github.com/RxSwiftCommunity/rxreachability/releases)
[![CI](https://github.com/RxSwiftCommunity/RxReachability/actions/workflows/ci.yml/badge.svg?branch=develop)](https://github.com/RxSwiftCommunity/RxReachability/actions/workflows/ci.yml)
[![Swift Package Manager](https://img.shields.io/badge/Swift_Package_Manager-compatible-brightgreen.svg?style=flat)](https://www.swift.org/documentation/package-manager/)
[![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20macOS%20%7C%20tvOS%20%7C%20visionOS-lightgrey.svg?style=flat)](Package.swift)
[![License](https://img.shields.io/github/license/RxSwiftCommunity/RxReachability.svg?style=flat)](LICENSE)
[![Documentation](https://img.shields.io/badge/documentation-DocC-blue.svg?style=flat)](https://community.rxswift.org/RxReachability/)

RxReachability adds easy to use RxSwift bindings for [ReachabilitySwift](https://github.com/ashleymills/Reachability.swift).
You can react to network reachability changes and even retry observables when network comes back up.

## Available APIs

The full API reference is at [community.rxswift.org/RxReachability](https://community.rxswift.org/RxReachability/).

RxReachability adds the following RxSwift bindings:

- `reachabilityChanged: Observable<Reachability>`
- `status: Observable<Reachability.Connection>`
- `isReachable: Observable<Bool>`
- `isConnected: Observable<Void>`
- `isDisconnected: Observable<Void>`

## Common Usage

#### 1. Be sure to store an instance of `Reachability` in your `ViewController` or similar, and start/stop the notifier on `viewWillAppear` and `viewWillDisappear` methods.

```swift
class ViewController: UIViewController {

  let disposeBag = DisposeBag()
  var reachability: Reachability?

  override func viewDidLoad() {
    super.viewDidLoad()
    reachability = try? Reachability()
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    try? reachability?.startNotifier()
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    reachability?.stopNotifier()
  }
}

```

#### 2. Subscribe to any of the bindings to know when a change happens.

```swift
extension ViewController {

  func bindReachability() {

    reachability?.rx.reachabilityChanged
      .subscribe(onNext: { (reachability: Reachability) in
        print("Reachability changed: \(reachability.connection)")
      })
      .disposed(by: disposeBag)

    reachability?.rx.status
      .subscribe(onNext: { (status: Reachability.Connection) in
        print("Reachability status changed: \(status)")
      })
      .disposed(by: disposeBag)

    reachability?.rx.isReachable
      .subscribe(onNext: { (isReachable: Bool) in
        print("Is reachable: \(isReachable)")
      })
      .disposed(by: disposeBag)

    reachability?.rx.isConnected
      .subscribe(onNext: {
        print("Is connected")
      })
      .disposed(by: disposeBag)

    reachability?.rx.isDisconnected
      .subscribe(onNext: {
        print("Is disconnected")
      })
      .disposed(by: disposeBag)
  }
```

## Static Usage

#### 1. Be sure to store an instance of `Reachability` somewhere on your `AppDelegate` or similar, and start the notifier.

```swift
import Reachability

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

  var reachability: Reachability?

  func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    reachability = try? Reachability()
    try? reachability?.startNotifier()
    return true
  }
}

```

#### 2. Subscribe to any of the bindings to know when a change happens.

```swift
import Reachability
import RxReachability
import RxSwift

class ViewController: UIViewController {

  let disposeBag = DisposeBag()

  override func viewDidLoad() {
    super.viewDidLoad()

    Reachability.rx.reachabilityChanged
      .subscribe(onNext: { (reachability: Reachability) in
        print("Reachability changed: \(reachability.connection)")
      })
      .disposed(by: disposeBag)

    Reachability.rx.status
      .subscribe(onNext: { (status: Reachability.Connection) in
        print("Reachability status changed: \(status)")
      })
      .disposed(by: disposeBag)

    Reachability.rx.isReachable
      .subscribe(onNext: { (isReachable: Bool) in
        print("Is reachable: \(isReachable)")
      })
      .disposed(by: disposeBag)

    Reachability.rx.isConnected
      .subscribe(onNext: {
        print("Is connected")
      })
      .disposed(by: disposeBag)

    Reachability.rx.isDisconnected
      .subscribe(onNext: {
        print("Is disconnected")
      })
      .disposed(by: disposeBag)
  }
```

## Advanced Usage

With RxReachability you can also add a retry when network comes back up with a given timeout.
This does require you to have a stored instance of Reachability though.

```swift
func request(somethingId: Int) -> Observable<Something> {
  return network.request(.something(somethingId))
    .retryOnConnect(timeout: .seconds(30))
    .map { Something(JSON: $0) }
}
```

## Swift concurrency

Use RxSwift’s `Observable.values` to observe reachability with `for try await`. The [DocC guide](https://community.rxswift.org/RxReachability/documentation/rxreachability/) shows how to report the current state and stop the notifier when the task ends.

## Combine

Starting with version 2.1.0, select the `CombineReachability` product in SwiftPM.
The target uses Apple's Combine and Network frameworks and has no RxSwift dependency.
It supports iOS 13+, macOS 10.15+, tvOS 13+, and visionOS.

```swift
.product(name: "CombineReachability", package: "RxReachability")
```

`NetworkReachability.statusPublisher()` emits the initial `NWPath.Status` reported
by the system and subsequent distinct statuses. Keep the subscription alive to
receive updates or cancel it to stop monitoring. The DocC guide shows an
[example using Combine](https://community.rxswift.org/RxReachability/documentation/rxreachability/#Observe-changes-with-Combine).

## Requirements

- Swift 5.9+ / Xcode 15+
- iOS 12+, macOS 10.13+, tvOS 12+, visionOS 1+
- [RxSwift](https://github.com/ReactiveX/RxSwift) 6
- [Reachability.swift](https://github.com/ashleymills/Reachability.swift) 5.2.4+, the first release with a complete privacy manifest

watchOS is not supported because Reachability.swift relies on `SystemConfiguration`, which is unavailable there.

## Installation

RxReachability is distributed through the Swift Package Manager.

In Xcode, choose **File > Add Package Dependencies...** and enter:

```
https://github.com/RxSwiftCommunity/RxReachability
```

Or add it to your `Package.swift`:

```swift
dependencies: [
  .package(url: "https://github.com/RxSwiftCommunity/RxReachability", from: "2.1.0")
],
targets: [
  .target(name: "MyTarget", dependencies: ["RxReachability"])
]
```

### CocoaPods and Carthage

CocoaPods and Carthage are no longer supported. `1.2.1` is the last version published to CocoaPods; it stays available but will not receive updates. To migrate, remove the pod or Cartfile entry and add the Swift package instead.

## Example

Open `RxReachability-Example/RxReachability_Example.xcodeproj` and run the `RxReachability_Example` scheme. The example app uses the package from the repository root, so there is nothing to install first.

## Development

```sh
make build      # build the package and tests
make test       # run the tests on macOS
make test-ios   # run the tests on an iOS simulator
make lint       # SwiftLint
make docs       # build the DocC site into .build/docs
```

CI runs SwiftPM tests on the newest and previous Xcode and runs platform checks for every pull request; see [.github/workflows/ci.yml](.github/workflows/ci.yml).

DocC builds on pull requests and publishes to GitHub Pages when documentation inputs change on `develop` or when a release is published; see [.github/workflows/docs.yml](.github/workflows/docs.yml).

## License

This library belongs to _RxSwiftCommunity_.

RxReachability is available under the MIT license. See the LICENSE file for more info.
