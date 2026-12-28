import Foundation
import os

/// Keeps several connections busy until it's stopped, as a single one often can't use the whole bandwidth
nonisolated final class SpeedTestTransfer: NSObject, SpeedTestTransferring, URLSessionDataDelegate {
    private struct State {
        var sessions: [URLSession] = []
        var bytes: Int64 = 0
        var location: String?
        var activeConnections = SpeedTestTransfer.connectionCount
        var retriesLeft = 8
    }
    
#if os(watchOS)
    /// Apple Watch has less memory and a slower network
    private static let connectionCount = 4
#else
    private static let connectionCount = 10
#endif
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "SpeedTestTransfer")
    private let direction: SpeedTestDirection
    private let provider: SpeedTestProvider
    private let state = OSAllocatedUnfairLock(initialState: State())
    
    init(_ direction: SpeedTestDirection, provider: SpeedTestProvider) {
        self.direction = direction
        self.provider = provider
    }
    
    var bytes: Int64 {
        state.withLock { $0.bytes }
    }
    
    /// Where the server is, known after the first response
    var location: String? {
        state.withLock { $0.location }
    }
    
    /// The remaining connections are enough to go on if some of them are lost
    var hasFailed: Bool {
        state.withLock { $0.activeConnections == 0 }
    }
    
    func start() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.urlCache = nil
        configuration.timeoutIntervalForRequest = 10
        
        // Requests of the same session would share one connection
        let sessions = (0..<Self.connectionCount).map { _ in
            URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
        }
        
        state.withLock { $0.sessions = sessions }
        sessions.forEach(startTask)
    }
    
    /// Has to be called, as the sessions retain their delegate
    func stop() {
        let sessions = state.withLock {
            let sessions = $0.sessions
            $0.sessions = []
            return sessions
        }
        
        sessions.forEach { $0.invalidateAndCancel() }
    }
    
    private func startTask(in session: URLSession) {
        // Creating a task in an invalidated session would crash
        state.withLock {
            guard $0.sessions.contains(session) else {
                return
            }
            
            provider.task(for: direction, in: session)?.resume()
        }
    }
    
    func urlSession(
        _ session: URLSession,
        dataTask: URLSessionDataTask,
        didReceive response: URLResponse
    ) async -> URLSession.ResponseDisposition {
        let response = response as? HTTPURLResponse
        
        guard let response, response.statusCode == 200 else {
            let retryAfter = response?.value(forHTTPHeaderField: "Retry-After") ?? "-"
            logger.error("Server responded with \(response?.statusCode ?? 0), retry after \(retryAfter, privacy: .public), transferred \(self.bytes) bytes")
            
            return .cancel
        }
        
        let location = provider.location(from: response)
        state.withLock { $0.location = location }
        
        return .allow
    }
    
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        guard direction == .download else {
            return
        }
        
        state.withLock { $0.bytes += Int64(data.count) }
    }
    
    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didSendBodyData bytesSent: Int64,
        totalBytesSent: Int64,
        totalBytesExpectedToSend: Int64
    ) {
        state.withLock { $0.bytes += bytesSent }
    }
    
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        if error == nil {
            startTask(in: session)
            return
        }
        
        // Rejected requests are cancelled, and repeating them would only prolong the rate limit
        let isRejected = (error as? URLError)?.code == .cancelled
        
        let canRetry: Bool? = state.withLock {
            // Stopping the test cancels the tasks too
            guard !$0.sessions.isEmpty else {
                return nil
            }
            
            guard !isRejected, $0.retriesLeft > 0 else {
                $0.activeConnections -= 1
                return false
            }
            
            $0.retriesLeft -= 1
            return true
        }
        
        guard let canRetry else {
            return
        }
        
        if let error, !isRejected {
            logger.error("Transfer failed, retrying: \(canRetry), error: \(error)")
        }
        
        if canRetry {
            Task {
                try? await Task.sleep(for: .milliseconds(500))
                startTask(in: session)
            }
        }
    }
}
