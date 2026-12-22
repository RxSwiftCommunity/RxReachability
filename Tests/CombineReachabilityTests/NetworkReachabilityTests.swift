import Combine
import Network
import XCTest
@testable import CombineReachability

@available(iOS 13, macOS 10.15, tvOS 13, *)
final class NetworkReachabilityTests: XCTestCase {
    func testEachSubscriptionStartsLazilyAndReceivesItsInitialStatus() {
        var monitors: [StubPathMonitor] = []
        let publisher = NetworkReachability.statusPublisher {
            let monitor = StubPathMonitor(initialStatus: .requiresConnection)
            monitors.append(monitor)
            return monitor
        }
        XCTAssertTrue(monitors.isEmpty)

        var firstUpdates: [NWPath.Status] = []
        var secondUpdates: [NWPath.Status] = []
        let first = publisher.sink { firstUpdates.append($0) }
        let second = publisher.sink { secondUpdates.append($0) }

        XCTAssertEqual(monitors.map(\.startCount), [1, 1])
        XCTAssertEqual(firstUpdates, [.requiresConnection])
        XCTAssertEqual(secondUpdates, [.requiresConnection])

        first.cancel()
        XCTAssertEqual(monitors.map(\.cancelCount), [1, 0])
        second.cancel()
        XCTAssertEqual(monitors.map(\.cancelCount), [1, 1])
    }

    func testEmitsOnlyDistinctConsecutiveStatuses() {
        let monitor = StubPathMonitor()
        var received: [NWPath.Status] = []
        let subscription = NetworkReachability.statusPublisher { monitor }.sink { received.append($0) }
        XCTAssertTrue(received.isEmpty)

        for status in [NWPath.Status.satisfied, .satisfied, .unsatisfied, .unsatisfied, .satisfied] {
            monitor.emit(status)
        }

        XCTAssertEqual(received, [.satisfied, .unsatisfied, .satisfied])
        subscription.cancel()
    }

    func testCancellationStopsMonitorAndIgnoresLateUpdates() {
        let monitor = StubPathMonitor(initialStatus: .unsatisfied)
        var received: [NWPath.Status] = []
        let subscription = NetworkReachability.statusPublisher { monitor }.sink { received.append($0) }

        subscription.cancel()
        subscription.cancel()
        monitor.emit(.satisfied)

        XCTAssertEqual(monitor.cancelCount, 1)
        XCTAssertEqual(received, [.unsatisfied])
    }

    func testSystemMonitorReportsAnInitialStatus() {
        let initialStatus = expectation(description: "The system path monitor reports its initial status")
        let subscription = NetworkReachability.statusPublisher()
            .first()
            .sink { _ in initialStatus.fulfill() }
        wait(for: [initialStatus], timeout: 5)
        subscription.cancel()
    }
}

@available(iOS 13, macOS 10.15, tvOS 13, *)
private final class StubPathMonitor: PathMonitoring {
    private let initialStatus: NWPath.Status?
    private var onUpdate: (@Sendable (NWPath.Status) -> Void)?
    private(set) var startCount = 0
    private(set) var cancelCount = 0

    init(initialStatus: NWPath.Status? = nil) {
        self.initialStatus = initialStatus
    }

    func start(onUpdate: @escaping @Sendable (NWPath.Status) -> Void) {
        startCount += 1
        self.onUpdate = onUpdate
        if let initialStatus {
            onUpdate(initialStatus)
        }
    }

    func cancel() {
        cancelCount += 1
    }

    func emit(_ status: NWPath.Status) {
        onUpdate?(status)
    }
}
