import ScrechKit
@preconcurrency import MultipeerConnectivity

struct MPCSessionConstants {
    nonisolated static let kKeyIdentity = "identity"
    nonisolated static let kKeyInviteToken = "inviteToken"
}

class MPCSession: NSObject, MCSessionDelegate, MCNearbyServiceBrowserDelegate, MCNearbyServiceAdvertiserDelegate {
    var peerDataHandler: (@MainActor (Data, MCPeerID) -> Void)?
    var peerConnectedHandler: (@MainActor (MCPeerID) -> Void)?
    var peerDisconnectedHandler: (@MainActor (MCPeerID) -> Void)?
    var failureHandler: (@MainActor (String) -> Void)?
    
    private nonisolated let serviceString: String
    private nonisolated(unsafe) let mcSession: MCSession
    private let localPeerID = MCPeerID(displayName: UIDevice.current.name)
    private let mcAdvertiser: MCNearbyServiceAdvertiser
    private let mcBrowser: MCNearbyServiceBrowser
    private nonisolated let identityString: String
    private nonisolated let maxNumPeers: Int
    private let inviteToken = UUID().uuidString
    private var isRunning = false
    
    // Visible peers this device is responsible for inviting
    private var peersToInvite: Set<MCPeerID> = []
    
    init(service: String, identity: String, maxPeers: Int) {
        serviceString = service
        identityString = identity
        mcSession = MCSession(peer: localPeerID, securityIdentity: nil, encryptionPreference: .required)
        
        mcAdvertiser = MCNearbyServiceAdvertiser(
            peer: localPeerID,
            discoveryInfo: [
                MPCSessionConstants.kKeyIdentity: identityString,
                MPCSessionConstants.kKeyInviteToken: inviteToken
            ],
            serviceType: serviceString
        )
        
        mcBrowser = MCNearbyServiceBrowser(peer: localPeerID, serviceType: serviceString)
        maxNumPeers = maxPeers
        
        super.init()
        mcSession.delegate = self
        mcAdvertiser.delegate = self
        mcBrowser.delegate = self
    }
    
    // MARK: - `MPCSession` public methods
    func start() {
        guard !isRunning else {
            return
        }

        isRunning = true
        mcAdvertiser.startAdvertisingPeer()
        mcBrowser.startBrowsingForPeers()
    }
    
    func suspend() {
        guard isRunning else {
            return
        }

        isRunning = false
        peersToInvite.removeAll()
        mcAdvertiser.stopAdvertisingPeer()
        mcBrowser.stopBrowsingForPeers()
    }
    
    func invalidate() {
        suspend()
        mcSession.disconnect()
    }
    
    func sendDataToAllPeers(data: Data) {
        sendData(data: data, peers: mcSession.connectedPeers, mode: .reliable)
    }
    
    /// For frequent updates, where a lost one does not matter
    func sendLiveDataToAllPeers(data: Data) {
        guard !mcSession.connectedPeers.isEmpty else {
            return
        }
        
        sendData(data: data, peers: mcSession.connectedPeers, mode: .unreliable)
    }
    
    func sendData(data: Data, peers: [MCPeerID], mode: MCSessionSendDataMode) {
        do {
            try mcSession.send(data, toPeers: peers, with: mode)
        } catch let error {
            NSLog("Error sending data: \(error)")
        }
    }
    
    // MARK: - `MPCSession` private methods
    private func peerConnected(peerID: MCPeerID) {
        if let handler = peerConnectedHandler {
            handler(peerID)
        }
        
        if mcSession.connectedPeers.count == maxNumPeers {
            suspend()
        }
    }
    
    private func peerDisconnected(peerID: MCPeerID) {
        if let handler = peerDisconnectedHandler {
            handler(peerID)
        }
        
        if mcSession.connectedPeers.count < maxNumPeers {
            start()
            retryInvite(peerID)
        }
    }
    
    // The browser reports a visible peer only once, so failed invites have to be retried manually
    private func retryInvite(_ peerID: MCPeerID) {
        guard peersToInvite.contains(peerID) else {
            return
        }
        
        Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(500))
            self?.invite(peerID)
        }
    }
    
    private func invite(_ peerID: MCPeerID) {
        guard
            isRunning,
            peersToInvite.contains(peerID),
            !mcSession.connectedPeers.contains(peerID),
            mcSession.connectedPeers.count < maxNumPeers
        else {
            return
        }
        
        mcBrowser.invitePeer(peerID, to: mcSession, withContext: nil, timeout: 10)
    }
    
    private func handleSessionStateChange(_ state: MCSessionState, peerID: MCPeerID) {
        switch state {
        case .connected:
            peerConnected(peerID: peerID)
            
        case .notConnected:
            peerDisconnected(peerID: peerID)
            
        case .connecting:
            break
            
        @unknown default:
            assertionFailure("Unhandled MCSessionState")
        }
    }
    
    private func handleReceivedData(_ data: Data, from peerID: MCPeerID) {
        peerDataHandler?(data, peerID)
    }
    
    private func handleBrowsingFailure() {
        failureHandler?(String(localized: "Unable to browse for peers, check Local Network access"))
    }
    
    private func handleAdvertisingFailure() {
        failureHandler?(String(localized: "Unable to advertise peer, check Local Network access"))
    }
    
    private func handleFoundPeer(_ peerID: MCPeerID, info: [String: String]?) {
        guard isRunning, info?[MPCSessionConstants.kKeyIdentity] == identityString else {
            return
        }
        
        // Both devices discover each other, but simultaneous invites collide and time out,
        // so only the one with the greater token sends it
        // Older app versions have no token and are always invited
        if let peerToken = info?[MPCSessionConstants.kKeyInviteToken], inviteToken <= peerToken {
            return
        }
        
        peersToInvite.insert(peerID)
        invite(peerID)
    }
    
    private func handleLostPeer(_ peerID: MCPeerID) {
        peersToInvite.remove(peerID)
    }
    
    // MARK: - `MCSessionDelegate`
    nonisolated internal func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        Task { @MainActor [weak self] in
            self?.handleSessionStateChange(state, peerID: peerID)
        }
    }
    
    nonisolated internal func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        Task { @MainActor [weak self] in
            self?.handleReceivedData(data, from: peerID)
        }
    }
    
    nonisolated internal func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {
        // The sample app intentional omits this implementation
    }
    
    nonisolated internal func session(_ session: MCSession,
                                      didStartReceivingResourceWithName resourceName: String,
                                      fromPeer peerID: MCPeerID,
                                      with progress: Progress) {
        // The sample app intentional omits this implementation
    }
    
    nonisolated internal func session(
        _ session: MCSession,
        didFinishReceivingResourceWithName resourceName: String,
        fromPeer peerID: MCPeerID,
        at localURL: URL?,
        withError error: Error?
    ) {
        // The sample app intentional omits this implementation
    }
    
    // MARK: - `MCNearbyServiceBrowserDelegate`.
    nonisolated internal func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String: String]?) {
        Task { @MainActor [weak self] in
            self?.handleFoundPeer(peerID, info: info)
        }
    }
    
    nonisolated internal func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        Task { @MainActor [weak self] in
            self?.handleLostPeer(peerID)
        }
    }
    
    nonisolated internal func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: any Error) {
        Task { @MainActor [weak self] in
            self?.handleBrowsingFailure()
        }
    }
    
    // MARK: - `MCNearbyServiceAdvertiserDelegate`
    nonisolated internal func advertiser(
        _ advertiser: MCNearbyServiceAdvertiser,
        didReceiveInvitationFromPeer peerID: MCPeerID,
        withContext context: Data?,
        invitationHandler: @escaping (Bool, MCSession?) -> Void
    ) {
        if mcSession.connectedPeers.count < maxNumPeers {
            invitationHandler(true, mcSession)
        } else {
            invitationHandler(false, nil)
        }
    }
    
    nonisolated internal func advertiser(
        _ advertiser: MCNearbyServiceAdvertiser,
        didNotStartAdvertisingPeer error: any Error
    ) {
        Task { @MainActor [weak self] in
            self?.handleAdvertisingFailure()
        }
    }
}
