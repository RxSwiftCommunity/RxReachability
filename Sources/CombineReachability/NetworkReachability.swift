import Combine
import Dispatch
import Network

/// Publishes updates to the system's default network path.
@available(iOS 13, macOS 10.15, tvOS 13, *)
public enum NetworkReachability {
    /// Creates a publisher that starts a separate path monitor for each subscription.
    ///
    /// The first value is the initial path status reported by the system.
    /// Consecutive equal statuses are suppressed. Cancelling the subscription
    /// stops its monitor. Use `receive(on:)` to choose a delivery scheduler.
    ///
    /// A satisfied path indicates that the system has a route a connection could use.
    /// The result of a request still depends on its destination.
    public static func statusPublisher() -> AnyPublisher<NWPath.Status, Never> {
        statusPublisher(makeMonitor: NWPathMonitor.init)
    }

    static func statusPublisher(
        makeMonitor: @escaping () -> any PathMonitoring
    ) -> AnyPublisher<NWPath.Status, Never> {
        Deferred {
            let monitor = makeMonitor()
            let updates = StatusUpdates()
            monitor.start { status in
                updates.subject.send(status)
            }

            return updates.subject
                .compactMap { $0 }
                .removeDuplicates()
                .handleEvents(receiveCancel: monitor.cancel)
        }
        .eraseToAnyPublisher()
    }
}

@available(iOS 13, macOS 10.15, tvOS 13, *)
protocol PathMonitoring {
    func start(onUpdate: @escaping @Sendable (NWPath.Status) -> Void)
    func cancel()
}

@available(iOS 13, macOS 10.15, tvOS 13, *)
extension NWPathMonitor: PathMonitoring {
    func start(onUpdate: @escaping @Sendable (NWPath.Status) -> Void) {
        pathUpdateHandler = { path in onUpdate(path.status) }
        start(queue: DispatchQueue(label: "org.rxswift.CombineReachability"))
    }
}

// CurrentValueSubject synchronizes sending and subscription changes. The
// immutable reference is shared with the monitor's sendable update handler.
@available(iOS 13, macOS 10.15, tvOS 13, *)
private final class StatusUpdates: @unchecked Sendable {
    let subject = CurrentValueSubject<NWPath.Status?, Never>(nil)
}
