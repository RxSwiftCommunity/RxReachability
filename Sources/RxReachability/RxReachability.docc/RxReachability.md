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

## Topics

### Observing reachability

- ``RxSwift/Reactive``

### Retrying when the connection returns

- ``RxSwift/ObservableType/retryOnConnect(timeout:)``
- ``RxSwift/ObservableType/retryOnConnect(timeout:predicate:)``
- ``RxSwift/ObservableType/retryLatestOnConnect(timeout:predicate:)``
