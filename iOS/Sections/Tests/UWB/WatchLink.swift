import OSLog
import WatchConnectivity

/// Exchanges data between an iPhone and its paired Apple Watch while the app is open on both
final class WatchLink: NSObject {
    static var isSupported: Bool {
        WCSession.isSupported()
    }
    
    /// Stays the delegate after the test is closed, as messages can't be sent or received without one
    private static var current: WatchLink?
    
    var reachableHandler: (() -> Void)?
    var unreachableHandler: (() -> Void)?
    var dataHandler: ((Data) -> Void)?
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "WatchLink")
    
    func start() {
        Self.current = self
        
        let session = WCSession.default
        session.delegate = self
        
        if session.activationState == .activated {
            handleReachability()
        } else {
            session.activate()
        }
    }
    
    func stop() {
        reachableHandler = nil
        unreachableHandler = nil
        dataHandler = nil
    }
    
    func send(_ data: Data) {
        let session = WCSession.default
        
        // The test could have been reopened before the previous page is gone
        guard Self.current === self, session.activationState == .activated, session.isReachable else {
            return
        }
        
        // Called on a background queue
        session.sendMessageData(data, replyHandler: nil) { @Sendable [logger] error in
            logger.error("Failed to send a message: \(error)")
        }
    }
    
    private func handleReachability() {
        if WCSession.default.isReachable {
            reachableHandler?()
        } else {
            unreachableHandler?()
        }
    }
}

extension WatchLink: WCSessionDelegate {
    nonisolated func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: (any Error)?
    ) {
        Task { @MainActor [weak self] in
            self?.handleReachability()
        }
    }
    
    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        Task { @MainActor [weak self] in
            self?.handleReachability()
        }
    }
    
    nonisolated func session(_ session: WCSession, didReceiveMessageData messageData: Data) {
        Task { @MainActor [weak self] in
            self?.dataHandler?(messageData)
        }
    }
    
#if os(iOS)
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
    
    /// Connects to the new watch after switching between several of them
    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
#endif
}
