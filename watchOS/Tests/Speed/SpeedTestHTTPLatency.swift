import Foundation
import os

/// Replaces `NWConnection`, which watchOS only allows for calls and audio streaming
nonisolated enum SpeedTestHTTPLatency {
    private final class MetricsDelegate: NSObject, URLSessionTaskDelegate {
        private let state = OSAllocatedUnfairLock<Double?>(initialState: nil)
        
        var roundTrip: Double? {
            state.withLock { $0 }
        }
        
        func urlSession(_ session: URLSession, task: URLSessionTask, didFinishCollecting metrics: URLSessionTaskMetrics) {
            // The TCP handshake, which ends when the TLS one starts
            guard
                let transaction = metrics.transactionMetrics.last,
                let start = transaction.connectStartDate,
                let end = transaction.secureConnectionStartDate
            else {
                return
            }
            
            let milliseconds = end.timeIntervalSince(start) * 1000
            state.withLock { $0 = milliseconds }
        }
    }
    
    /// Milliseconds, missing if the server can't be reached
    static func roundTrip(to host: String) async -> Double? {
        guard let url = URL(string: "https://\(host)/") else {
            return nil
        }
        
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 5)
        request.httpMethod = "HEAD"
        
        // A new session makes a new connection
        let session = URLSession(configuration: .ephemeral)
        let delegate = MetricsDelegate()
        
        defer {
            session.invalidateAndCancel()
        }
        
        // Any response will do, even an error
        _ = try? await session.data(for: request, delegate: delegate)
        
        return delegate.roundTrip
    }
}
