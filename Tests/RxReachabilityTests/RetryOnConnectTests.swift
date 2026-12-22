import XCTest
import RxSwift
import RxReachability

private struct TestError: Error, Equatable {
    let attempt: Int
}

final class RetryOnConnectTests: XCTestCase {

    private let timeout = DispatchTimeInterval.seconds(2)

    func testRetriesOnlyOnConnectedEvents() throws {
        let monitor = try StubReachability()
        assertReconnects(using: monitor) { $0.retryOnConnect(timeout: timeout) }
        assertReconnects(using: monitor) { $0.retryOnConnect(timeout: timeout) { $0 is TestError } }
        assertReconnects(using: monitor) { $0.retryLatestOnConnect(timeout: timeout) { $0 is TestError } }
    }

    private func assertReconnects(
        using monitor: StubReachability,
        apply: (Observable<Int>) -> Observable<Int>
    ) {
        var attempts = 0
        let source = Observable<Int>.deferred {
            attempts += 1
            return attempts <= 2 ? .error(TestError(attempt: attempts)) : .just(42)
        }
        var values: [Int] = []
        let subscription = apply(source).subscribe(
            onNext: { values.append($0) },
            onError: { XCTFail("Unexpected error: \($0)") }
        )
        defer { subscription.dispose() }

        XCTAssertEqual(attempts, 1)
        monitor.postChange(.unavailable)
        XCTAssertEqual(attempts, 1)
        monitor.postChange(.wifi)
        XCTAssertEqual(attempts, 2)
        monitor.postChange(.wifi)
        XCTAssertEqual(attempts, 3)
        XCTAssertEqual(values, [42])
    }

    func testSuccessfulSourceCompletesWithoutAConnectionEvent() {
        let source = Observable.just(42)
        let sequences = [
            source.retryOnConnect(timeout: timeout),
            source.retryOnConnect(timeout: timeout, predicate: { _ in true }),
            source.retryLatestOnConnect(timeout: timeout, predicate: { _ in true })
        ]

        for sequence in sequences {
            var values: [Int] = []
            var completed = false
            let subscription = sequence.subscribe(
                onNext: { values.append($0) },
                onError: { XCTFail("Unexpected error: \($0)") },
                onCompleted: { completed = true }
            )
            defer { subscription.dispose() }
            XCTAssertEqual(values, [42])
            XCTAssertTrue(completed)
        }
    }

    func testPredicateRejectionForwardsOriginalErrorWithoutWaiting() {
        let originalError = TestError(attempt: 1)
        let source = Observable<Int>.error(originalError)

        for sequence in [
            source.retryOnConnect(timeout: timeout, predicate: { _ in false }),
            source.retryLatestOnConnect(timeout: timeout, predicate: { _ in false })
        ] {
            var receivedError: TestError?
            let subscription = sequence.subscribe(onError: { receivedError = $0 as? TestError })
            defer { subscription.dispose() }
            XCTAssertEqual(receivedError, originalError)
        }
    }

    func testReconnectWaitsExpireWithoutAConnection() {
        let source = Observable<Int>.error(TestError(attempt: 1))
        let shortTimeout = DispatchTimeInterval.milliseconds(20)
        let sequences = [
            source.retryOnConnect(timeout: shortTimeout),
            source.retryOnConnect(timeout: shortTimeout, predicate: { _ in true }),
            source.retryLatestOnConnect(timeout: shortTimeout, predicate: { _ in true })
        ]

        let timeoutEvents = expectation(description: "Every reconnect wait expires")
        timeoutEvents.expectedFulfillmentCount = sequences.count
        let disposeBag = DisposeBag()
        for sequence in sequences {
            sequence.subscribe(onError: { error in
                guard case RxError.timeout = error else { return XCTFail("Expected timeout, got \(error)") }
                timeoutEvents.fulfill()
            }).disposed(by: disposeBag)
        }
        wait(for: [timeoutEvents], timeout: 2)
    }
}
