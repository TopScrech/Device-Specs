import Foundation
import Network
import os

nonisolated enum SpeedTestLatency {
    private static let attempts = 8
    
    /// Round trips in milliseconds, empty if the server can't be reached
    static func measure(to host: String) async -> [Double] {
        var results: [Double] = []
        
        for _ in 0..<attempts {
            guard !Task.isCancelled, let result = await handshake(with: host) else {
                break
            }
            
            results.append(result)
        }
        
        return results
    }
    
    /// Keeps measuring until it's cancelled, to run alongside a transfer
    static func monitor(to host: String) async -> [Double] {
        var results: [Double] = []
        
        // The connection isn't busy yet at the start of the transfer
        try? await Task.sleep(for: .seconds(1))
        
        while !Task.isCancelled {
            if let result = await handshake(with: host) {
                results.append(result)
            }
            
            try? await Task.sleep(for: .milliseconds(200))
        }
        
        return results
    }
    
#if os(watchOS)
    private static func handshake(with host: String) async -> Double? {
        await SpeedTestHTTPLatency.roundTrip(to: host)
    }
#else
    /// Times the TCP handshake, as the server spends longer on answering a request than the request spends on the way
    private static func handshake(with host: String) async -> Double? {
        let options = NWProtocolTCP.Options()
        options.connectionTimeout = 5
        
        let connection = NWConnection(
            host: NWEndpoint.Host(host),
            port: .https,
            using: NWParameters(tls: nil, tcp: options)
        )
        
        defer {
            connection.cancel()
        }
        
        return await withTaskCancellationHandler {
            await roundTrip(of: connection)
        } onCancel: {
            connection.cancel()
        }
    }
    
    private static func roundTrip(of connection: NWConnection) async -> Double? {
        await withCheckedContinuation { continuation in
            let pending = OSAllocatedUnfairLock<CheckedContinuation<Double?, Never>?>(initialState: continuation)
            
            // The state can change again after the result is returned
            let finish: @Sendable (Double?) -> Void = { result in
                let continuation = pending.withLock {
                    let continuation = $0
                    $0 = nil
                    return continuation
                }
                
                continuation?.resume(returning: result)
            }
            
            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    connection.requestEstablishmentReport(queue: .global()) {
                        finish($0?.handshakes.first.map { $0.handshakeRTT * 1000 })
                    }
                    
                case .waiting, .failed, .cancelled:
                    finish(nil)
                    
                default:
                    break
                }
            }
            
            connection.start(queue: .global())
            
            // Cancelling before the start isn't reported
            if Task.isCancelled {
                finish(nil)
            }
        }
    }
#endif
}
