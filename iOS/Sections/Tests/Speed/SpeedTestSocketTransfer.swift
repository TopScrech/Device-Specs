import Foundation
import os

/// Speaks the ndt7 protocol of M-Lab, which always uses a single connection
nonisolated final class SpeedTestSocketTransfer: SpeedTestTransferring {
    private struct State {
        var bytes: Int64 = 0
        var hasFailed = false
        var tasks: [Task<Void, Never>] = []
    }
    
    /// Limits of the protocol
    private static let minMessageSize = 1 << 13
    private static let maxReceivedMessageSize = 1 << 24
    
    /// Smaller than allowed, as the progress is only known after a whole message
    private static let maxSentMessageSize = 1 << 20
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "SpeedTestSocketTransfer")
    private let direction: SpeedTestDirection
    private let session: URLSession
    private let socket: URLSessionWebSocketTask?
    private let state = OSAllocatedUnfairLock(initialState: State())
    
    let location: String?
    
    init(_ direction: SpeedTestDirection, server: SpeedTestMLabServer) {
        self.direction = direction
        location = server.location?.city
        
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 10
        
        let session = URLSession(configuration: configuration)
        self.session = session
        
        socket = server.url(for: direction).map {
            var request = URLRequest(url: $0)
            request.setValue("net.measurementlab.ndt.v7", forHTTPHeaderField: "Sec-WebSocket-Protocol")
            
            return session.webSocketTask(with: request)
        }
        
        socket?.maximumMessageSize = Self.maxReceivedMessageSize
    }
    
    var bytes: Int64 {
        state.withLock { $0.bytes }
    }
    
    var hasFailed: Bool {
        state.withLock { $0.hasFailed }
    }
    
    func start() {
        guard let socket else {
            state.withLock { $0.hasFailed = true }
            return
        }
        
        socket.resume()
        
        // The server also sends its own measurements during the upload, they have to be read but aren't needed
        var tasks = [
            Task {
                await perform {
                    try await self.receive(from: socket)
                }
            }
        ]
        
        if direction == .upload {
            tasks.append(Task {
                await perform {
                    try await self.send(to: socket)
                }
            })
        }
        
        state.withLock { [tasks] in $0.tasks = tasks }
    }
    
    func stop() {
        state.withLock { $0.tasks }.forEach { $0.cancel() }
        socket?.cancel(with: .normalClosure, reason: nil)
        session.invalidateAndCancel()
    }
    
    private func perform(_ transfer: () async throws -> Void) async {
        do {
            try await transfer()
        } catch {
            // Stopping the test closes the connection too
            guard !Task.isCancelled else {
                return
            }
            
            logger.error("Transfer failed after \(self.bytes) bytes, error: \(error)")
            state.withLock { $0.hasFailed = true }
        }
    }
    
    private func receive(from socket: URLSessionWebSocketTask) async throws {
        while !Task.isCancelled {
            let message = try await socket.receive()
            
            if direction == .download, case .data(let data) = message {
                state.withLock { $0.bytes += Int64(data.count) }
            }
        }
    }
    
    private func send(to socket: URLSessionWebSocketTask) async throws {
        let payload = Self.randomData(count: Self.maxSentMessageSize)
        var size = Self.minMessageSize
        var sent: Int64 = 0
        
        while !Task.isCancelled {
            try await socket.send(.data(payload.prefix(size)))
            sent += Int64(size)
            state.withLock { [size] in $0.bytes += Int64(size) }
            
            // Slow connections keep the small messages, as the protocol recommends
            if size < Self.maxSentMessageSize, sent >= Int64(size) * 16 {
                size *= 2
            }
        }
    }
    
    /// - Parameter count: Has to be a multiple of 8
    private static func randomData(count: Int) -> Data {
        var generator = SystemRandomNumberGenerator()
        let words = (0..<count / 8).map { _ in generator.next() }
        
        return words.withUnsafeBytes { Data($0) }
    }
}
