import XCTest
@testable import Reachability
import RxSwift
import RxReachability

final class StubReachability: Reachability {
    var simulatedConnection: Reachability.Connection = .unavailable

    override var connection: Reachability.Connection {
        simulatedConnection
    }

    func postChange(_ connection: Reachability.Connection) {
        simulatedConnection = connection
        NotificationCenter.default.post(name: .reachabilityChanged, object: self)
    }
}

final class NotificationTests: XCTestCase {

    func testInstanceBindingsObserveOnlyTheSpecifiedMonitor() throws {
        let monitor = try StubReachability()
        let otherMonitor = try StubReachability()
        let rx = monitor.rx

        assertBindings((rx.reachabilityChanged, rx.status, rx.isReachable, rx.isConnected, rx.isDisconnected), postChanges: {
            otherMonitor.postChange(.wifi)
            monitor.postChange(.wifi)
            monitor.postChange(.unavailable)
        }, expectedMonitors: [monitor, monitor])
    }

    func testStaticBindingsObserveAllMonitorsAndIgnoreMalformedNotifications() throws {
        let monitor = try StubReachability()
        let otherMonitor = try StubReachability()
        let rx = Reachability.rx

        assertBindings((rx.reachabilityChanged, rx.status, rx.isReachable, rx.isConnected, rx.isDisconnected), postChanges: {
            NotificationCenter.default.post(name: .reachabilityChanged, object: nil)
            NotificationCenter.default.post(name: .reachabilityChanged, object: "not reachability")
            monitor.postChange(.wifi)
            otherMonitor.postChange(.unavailable)
        }, expectedMonitors: [monitor, otherMonitor])
    }

    private typealias Bindings = (
        changed: Observable<Reachability>,
        status: Observable<Reachability.Connection>,
        reachable: Observable<Bool>,
        connected: Observable<Void>,
        disconnected: Observable<Void>
    )

    private func assertBindings(
        _ bindings: Bindings,
        postChanges: () -> Void,
        expectedMonitors: [Reachability]
    ) {
        let disposeBag = DisposeBag()
        var monitors: [ObjectIdentifier] = []
        var statuses: [Reachability.Connection] = []
        var availability: [Bool] = []
        var connects = 0
        var disconnects = 0

        bindings.changed.subscribe(onNext: { monitors.append(ObjectIdentifier($0)) }).disposed(by: disposeBag)
        bindings.status.subscribe(onNext: { statuses.append($0) }).disposed(by: disposeBag)
        bindings.reachable.subscribe(onNext: { availability.append($0) }).disposed(by: disposeBag)
        bindings.connected.subscribe(onNext: { connects += 1 }).disposed(by: disposeBag)
        bindings.disconnected.subscribe(onNext: { disconnects += 1 }).disposed(by: disposeBag)

        postChanges()

        XCTAssertEqual(monitors, expectedMonitors.map(ObjectIdentifier.init))
        XCTAssertEqual(statuses, [.wifi, .unavailable])
        XCTAssertEqual(availability, [true, false])
        XCTAssertEqual(connects, 1)
        XCTAssertEqual(disconnects, 1)
    }
}
