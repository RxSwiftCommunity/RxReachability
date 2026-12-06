import XCTest
import Reachability
import RxBlocking
import RxSwift
@testable import RxReachability

/// Drives the observables by posting `reachabilityChanged` directly, so these tests
/// don't depend on the host's network or on the notifier's timing.
final class NotificationTests: XCTestCase {

    private var reachability: Reachability!
    private var disposeBag: DisposeBag!

    override func setUpWithError() throws {
        reachability = try Reachability()
        disposeBag = DisposeBag()
    }

    override func tearDown() {
        disposeBag = nil
        reachability = nil
    }

    private func post(_ object: Any?, after delay: TimeInterval = 0.05) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            NotificationCenter.default.post(name: .reachabilityChanged, object: object)
        }
    }

    private func isUp(_ reachability: Reachability) -> Bool {
        reachability.connection != .unavailable
    }

    // MARK: - Instance observables

    func test_instance_reachabilityChanged_emitsPostedObject() throws {
        post(reachability)
        let value = try reachability.rx.reachabilityChanged.toBlocking(timeout: 2).first()
        XCTAssertTrue(value === reachability)
    }

    func test_instance_ignoresOtherReachabilityInstances() throws {
        let other = try Reachability()
        var received = [Reachability]()
        reachability.rx.reachabilityChanged
            .subscribe(onNext: { received.append($0) })
            .disposed(by: disposeBag)
        NotificationCenter.default.post(name: .reachabilityChanged, object: other)
        XCTAssertTrue(received.isEmpty)
    }

    func test_instance_status_isReachable_connected_disconnected() throws {
        var statuses = [Reachability.Connection]()
        var reachable = [Bool]()
        var connected = 0
        var disconnected = 0
        let rx = reachability.rx
        rx.status.subscribe(onNext: { statuses.append($0) }).disposed(by: disposeBag)
        rx.isReachable.subscribe(onNext: { reachable.append($0) }).disposed(by: disposeBag)
        rx.isConnected.subscribe(onNext: { connected += 1 }).disposed(by: disposeBag)
        rx.isDisconnected.subscribe(onNext: { disconnected += 1 }).disposed(by: disposeBag)

        NotificationCenter.default.post(name: .reachabilityChanged, object: reachability)

        XCTAssertEqual(statuses, [reachability.connection])
        XCTAssertEqual(reachable, [isUp(reachability)])
        XCTAssertEqual(connected, isUp(reachability) ? 1 : 0)
        XCTAssertEqual(disconnected, isUp(reachability) ? 0 : 1)
    }

    // MARK: - Static observables

    func test_static_reachabilityChanged_skipsNonReachabilityObjects() throws {
        var received = [Reachability]()
        Reachability.rx.reachabilityChanged
            .subscribe(onNext: { received.append($0) })
            .disposed(by: disposeBag)
        NotificationCenter.default.post(name: .reachabilityChanged, object: nil)
        NotificationCenter.default.post(name: .reachabilityChanged, object: "not reachability")
        NotificationCenter.default.post(name: .reachabilityChanged, object: reachability)
        XCTAssertEqual(received.count, 1)
        XCTAssertTrue(received.first === reachability)
    }

    func test_static_status_isReachable_connected_disconnected() throws {
        var statuses = [Reachability.Connection]()
        var reachable = [Bool]()
        var connected = 0
        var disconnected = 0
        Reachability.rx.status.subscribe(onNext: { statuses.append($0) }).disposed(by: disposeBag)
        Reachability.rx.isReachable.subscribe(onNext: { reachable.append($0) }).disposed(by: disposeBag)
        Reachability.rx.isConnected.subscribe(onNext: { connected += 1 }).disposed(by: disposeBag)
        Reachability.rx.isDisconnected.subscribe(onNext: { disconnected += 1 }).disposed(by: disposeBag)

        NotificationCenter.default.post(name: .reachabilityChanged, object: reachability)

        XCTAssertEqual(statuses, [reachability.connection])
        XCTAssertEqual(reachable, [isUp(reachability)])
        XCTAssertEqual(connected, isUp(reachability) ? 1 : 0)
        XCTAssertEqual(disconnected, isUp(reachability) ? 0 : 1)
    }
}
