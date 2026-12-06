import XCTest
import Reachability
import RxBlocking
import RxSwift
@testable import RxReachability

private struct TestError: Error, Equatable {}

final class RetryOnConnectTests: XCTestCase {

    private var reachability: Reachability!

    override func setUpWithError() throws {
        reachability = try Reachability()
        try XCTSkipIf(reachability.connection == .unavailable, "Needs a network connection")
        // Reading `connection` sets the flags, and Reachability then posts
        // `reachabilityChanged` asynchronously on the main queue. Let that
        // (and anything left over from earlier tests) go out before the test
        // starts, or it would count as a reconnect.
        drainMainRunLoop()
    }

    override func tearDown() {
        drainMainRunLoop()
        reachability = nil
    }

    private func drainMainRunLoop() {
        RunLoop.main.run(until: Date().addingTimeInterval(0.25))
    }

    /// Fails the first `failures` subscriptions, then emits `value` and completes.
    private func flaky(failures: Int, value: Int = 42) -> (Observable<Int>, () -> Int) {
        var attempts = 0
        let source = Observable<Int>.deferred {
            attempts += 1
            return attempts <= failures ? .error(TestError()) : .just(value)
        }
        return (source, { attempts })
    }

    /// Posts a "connected" notification shortly after the retry starts waiting.
    private func postConnected() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [reachability] in
            NotificationCenter.default.post(name: .reachabilityChanged, object: reachability)
        }
    }

    func test_retryOnConnect_retriesWhenConnected() throws {
        let (source, attempts) = flaky(failures: 1)
        postConnected()
        let result = try source.retryOnConnect(timeout: .seconds(2)).toBlocking(timeout: 3).toArray()
        XCTAssertEqual(result, [42])
        XCTAssertEqual(attempts(), 2)
    }

    func test_retryOnConnect_timesOutWithoutConnection() {
        let (source, _) = flaky(failures: 1)
        XCTAssertThrowsError(
            try source.retryOnConnect(timeout: .milliseconds(100)).toBlocking(timeout: 3).toArray()
        ) { error in
            guard case RxError.timeout = error else { return XCTFail("Expected timeout, got \(error)") }
        }
    }

    func test_retryOnConnectPredicate_retriesMatchingErrors() throws {
        let (source, attempts) = flaky(failures: 1)
        postConnected()
        let result = try source
            .retryOnConnect(timeout: .seconds(2)) { $0 is TestError }
            .toBlocking(timeout: 3)
            .toArray()
        XCTAssertEqual(result, [42])
        XCTAssertEqual(attempts(), 2)
    }

    func test_retryOnConnectPredicate_timesOutWithoutConnection() {
        let (source, _) = flaky(failures: 1)
        XCTAssertThrowsError(
            try source
                .retryOnConnect(timeout: .milliseconds(100)) { _ in true }
                .toBlocking(timeout: 3)
                .toArray()
        ) { error in
            guard case RxError.timeout = error else { return XCTFail("Expected timeout, got \(error)") }
        }
    }

    func test_retryLatestOnConnect_retriesMatchingErrors() throws {
        let (source, attempts) = flaky(failures: 1)
        postConnected()
        let result = try source
            .retryLatestOnConnect(timeout: .seconds(2)) { $0 is TestError }
            .toBlocking(timeout: 3)
            .toArray()
        XCTAssertEqual(result, [42])
        XCTAssertEqual(attempts(), 2)
    }

    func test_retryLatestOnConnect_timesOutWithoutConnection() {
        let (source, _) = flaky(failures: 1)
        XCTAssertThrowsError(
            try source
                .retryLatestOnConnect(timeout: .milliseconds(100)) { _ in true }
                .toBlocking(timeout: 3)
                .toArray()
        ) { error in
            guard case RxError.timeout = error else { return XCTFail("Expected timeout, got \(error)") }
        }
    }

    func test_succeedsWithoutRetrying() throws {
        let (source, attempts) = flaky(failures: 0)
        let result = try source.retryOnConnect(timeout: .seconds(1)).toBlocking(timeout: 2).toArray()
        XCTAssertEqual(result, [42])
        XCTAssertEqual(attempts(), 1)
    }
}
