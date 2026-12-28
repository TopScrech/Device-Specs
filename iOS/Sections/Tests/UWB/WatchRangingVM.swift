import Foundation
@preconcurrency import NearbyInteraction
import OSLog

/// Measures the distance between an iPhone and its paired Apple Watch, runs on both of them
@Observable
final class WatchRangingVM: NSObject {
    private nonisolated struct TokenBox: @unchecked Sendable {
        let tokens: [NIDiscoveryToken]
    }
    
    /// Meters, missing while searching
    private(set) var distance: Double?
    private(set) var isDenied = false
    
    @ObservationIgnored private var session: NISession?
    @ObservationIgnored private var peerToken: NIDiscoveryToken?
    @ObservationIgnored private var link: WatchLink?
    @ObservationIgnored private var lastUpdate = Date.distantPast
    @ObservationIgnored private var timeoutTask: Task<Void, Never>?
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "WatchRangingVM")
    
    func start() {
        guard link == nil, WatchLink.isSupported, DeviceCapabilities.isUltraWidebandAvailable else {
            return
        }
        
        let link = WatchLink()
        
        link.reachableHandler = { [weak self] in
            self?.shareToken(isReply: false)
        }
        
        link.unreachableHandler = { [weak self] in
            self?.handlePeerLeft()
        }
        
        link.dataHandler = { [weak self] in
            self?.receive($0)
        }
        
        self.link = link
        startSession()
        link.start()
        
        timeoutTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                self?.hideOutdatedDistance()
            }
        }
    }
    
    func stop() {
        guard link != nil else {
            return
        }
        
        timeoutTask?.cancel()
        timeoutTask = nil
        
        // Nearby Interaction reports the end of the session too late or not at all
        send(WatchRangingMessage())
        link?.stop()
        link = nil
        endSession()
    }
    
    private func startSession() {
        endSession()
        
        let session = NISession()
        session.delegate = self
        self.session = session
    }
    
    private func endSession() {
        session?.delegate = nil
        session?.invalidate()
        session = nil
        peerToken = nil
        distance = nil
    }
    
    /// Goes back to searching, the devices exchange tokens again once the other one returns
    private func handlePeerLeft() {
        if peerToken != nil {
            startSession()
        }
    }
    
    /// Covers everything that isn't reported, such as the other app being terminated
    private func hideOutdatedDistance() {
        if distance != nil, Date.now.timeIntervalSince(lastUpdate) > 5 {
            distance = nil
        }
    }
    
    /// A new session has a new token, so the other device has to get it
    private func restart() {
        guard link != nil else {
            return
        }
        
        startSession()
        shareToken(isReply: false)
    }
    
    private func shareToken(isReply: Bool) {
        guard let token = session?.discoveryToken else {
            return
        }
        
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: token, requiringSecureCoding: true)
            send(WatchRangingMessage(token: data, isReply: isReply))
        } catch {
            logger.error("Failed to encode the discovery token: \(error)")
        }
    }
    
    private func send(_ message: WatchRangingMessage) {
        do {
            link?.send(try JSONEncoder().encode(message))
        } catch {
            logger.error("Failed to encode a message: \(error)")
        }
    }
    
    private func receive(_ data: Data) {
        do {
            let message = try JSONDecoder().decode(WatchRangingMessage.self, from: data)
            
            guard let tokenData = message.token else {
                handlePeerLeft()
                return
            }
            
            guard let token = try NSKeyedUnarchiver.unarchivedObject(ofClass: NIDiscoveryToken.self, from: tokenData) else {
                return
            }
            
            if !message.isReply {
                shareToken(isReply: true)
            }
            
            guard token != peerToken else {
                return
            }
            
            peerToken = token
            session?.run(NINearbyPeerConfiguration(peerToken: token))
        } catch {
            logger.error("Failed to decode the discovery token: \(error)")
        }
    }
    
    /// Late callbacks of the previous session are ignored
    private func isCurrent(_ id: ObjectIdentifier) -> Bool {
        session.map(ObjectIdentifier.init) == id
    }
    
    private func handleRemoval(_ tokens: [NIDiscoveryToken], reason: NINearbyObject.RemovalReason) {
        guard let peerToken, tokens.contains(peerToken) else {
            return
        }
        
        distance = nil
        
        if reason == .timeout {
            rerun()
        } else {
            restart()
        }
    }
    
    private func rerun() {
        if let session, let configuration = session.configuration {
            session.run(configuration)
        }
    }
    
    private func handleInvalidation(isDenied: Bool) async {
        endSession()
        self.isDenied = isDenied
        
        guard !isDenied else {
            return
        }
        
        // Keeps a permanent failure from restarting the session in a loop
        try? await Task.sleep(for: .seconds(1))
        
        if session == nil {
            restart()
        }
    }
}

extension WatchRangingVM: NISessionDelegate {
    nonisolated func session(_ session: NISession, didUpdate nearbyObjects: [NINearbyObject]) {
        let id = ObjectIdentifier(session)
        
        guard let distance = nearbyObjects.first?.distance else {
            return
        }
        
        Task { @MainActor [weak self] in
            if let self, isCurrent(id) {
                lastUpdate = .now
                self.distance = Double(max(distance, 0))
            }
        }
    }
    
    nonisolated func session(
        _ session: NISession,
        didRemove nearbyObjects: [NINearbyObject],
        reason: NINearbyObject.RemovalReason
    ) {
        let id = ObjectIdentifier(session)
        let box = TokenBox(tokens: nearbyObjects.map(\.discoveryToken))
        
        Task { @MainActor [weak self] in
            if let self, isCurrent(id) {
                handleRemoval(box.tokens, reason: reason)
            }
        }
    }
    
    nonisolated func sessionWasSuspended(_ session: NISession) {
        let id = ObjectIdentifier(session)
        
        Task { @MainActor [weak self] in
            if let self, isCurrent(id) {
                distance = nil
            }
        }
    }
    
    nonisolated func sessionSuspensionEnded(_ session: NISession) {
        let id = ObjectIdentifier(session)
        
        Task { @MainActor [weak self] in
            if let self, isCurrent(id) {
                rerun()
            }
        }
    }
    
    nonisolated func session(_ session: NISession, didInvalidateWith error: any Error) {
        let id = ObjectIdentifier(session)
        let isDenied = (error as? NIError)?.code == .userDidNotAllow
        
        Task { @MainActor [weak self] in
            if let self, isCurrent(id) {
                await handleInvalidation(isDenied: isDenied)
            }
        }
    }
}
