/// Server that is used for the whole test
nonisolated struct SpeedTestEndpoint {
    let host: String
    
    private let provider: SpeedTestProvider
    private let mLabServer: SpeedTestMLabServer?
    
    /// Fails if M-Lab doesn't assign a server, for example because of its daily limit
    init(_ provider: SpeedTestProvider) async throws {
        self.provider = provider
        
        if let host = provider.host {
            self.host = host
            mLabServer = nil
        } else {
            let server = try await SpeedTestMLabServer.nearest()
            host = server.hostname
            mLabServer = server
        }
    }
    
    func transfer(_ direction: SpeedTestDirection) -> any SpeedTestTransferring {
        if let mLabServer {
            SpeedTestSocketTransfer(direction, server: mLabServer)
        } else {
            SpeedTestTransfer(direction, provider: provider)
        }
    }
}
