# ``RxReachability``

RxSwift bindings for Reachability.swift: observe network reachability and retry work when the connection returns.

## Overview

RxReachability adds an `rx` namespace to [Reachability.swift](https://github.com/ashleymills/Reachability.swift)
and retry operators to every RxSwift observable.

Keep a `Reachability` instance alive and start its notifier, then subscribe to the bindings you need:

```swift
let reachability = try Reachability()
try reachability.startNotifier()

reachability.rx.isReachable
  .subscribe(onNext: { isReachable in
    print("Is reachable: \(isReachable)")
  })
  .disposed(by: disposeBag)
```

Each binding exists twice. The instance properties, such as `reachability.rx.isReachable`, report changes of
that one instance. The static properties, such as `Reachability.rx.isReachable`, report changes of any
instance whose notifier is running.

To retry a failed observable once the network is back, use one of the retry operators.
They rely on the static bindings, so a `Reachability` notifier has to be running somewhere in the app:

```swift
func request(somethingId: Int) -> Observable<Something> {
  return network.request(.something(somethingId))
    .retryOnConnect(timeout: .seconds(30))
    .map { Something(JSON: $0) }
}
```

The predicate overloads forward errors that fail the predicate immediately. Errors
that match wait for a connected event and fail with `RxError.timeout` if the
wait expires.

## Observe changes with async/await

RxSwift 6.5 and later expose `Observable.values` as an async sequence. This example
reports the initial state followed by changes. It requires iOS 13+, macOS 10.15+,
tvOS 13+, or visionOS.

```swift
import Reachability
import RxReachability
import RxSwift

@available(iOS 13, macOS 10.15, tvOS 13, *)
@MainActor
func logReachability() async throws {
  let reachability = try Reachability()
  let updates = reachability.rx.isReachable
    .startWith(reachability.connection != .unavailable)
    .distinctUntilChanged()
    .values

  try reachability.startNotifier()
  defer { reachability.stopNotifier() }

  for try await isReachable in updates {
    print("Is reachable: \(isReachable)")
  }
}
```

Run this function in a task and cancel the task when observation should end.
Creating the sequence before starting the notifier lets it receive startup changes.

## Topics

### Observing reachability

- ``RxSwift/Reactive``

### Retrying when the connection returns

- ``RxSwift/ObservableType/retryOnConnect(timeout:)``
- ``RxSwift/ObservableType/retryOnConnect(timeout:predicate:)``
- ``RxSwift/ObservableType/retryLatestOnConnect(timeout:predicate:)``
