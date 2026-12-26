import Foundation

/// Server of Measurement Lab, assigned for a single test
nonisolated struct SpeedTestMLabServer: Decodable {
    struct Location: Decodable {
        let city: String?
    }
    
    private struct Response: Decodable {
        let results: [SpeedTestMLabServer]
    }
    
    let hostname: String
    let location: Location?
    
    /// Contain an access token that expires soon
    let urls: [String: URL]
    
    static func nearest() async throws -> SpeedTestMLabServer {
        guard let url = URL(string: "https://locate.measurementlab.net/v2/nearest/ndt/ndt7") else {
            throw URLError(.badURL)
        }
        
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
        let (data, response) = try await URLSession.shared.data(for: request)
        
        let status = (response as? HTTPURLResponse)?.statusCode
        
        // The documented status is 204, once the device reaches the limit of 40 tests per day
        if status == 204 || status == 429 {
            throw SpeedTestFailure.dailyLimit
        }
        
        guard
            status == 200,
            let server = try JSONDecoder().decode(Response.self, from: data).results.first
        else {
            throw SpeedTestFailure.connection
        }
        
        return server
    }
    
    func url(for direction: SpeedTestDirection) -> URL? {
        let path = switch direction {
        case .download: "download"
        case .upload: "upload"
        }
        
        // M-Lab asks the apps to identify themselves
        return urls["wss:///ndt/v7/\(path)"]?.appending(queryItems: [
            URLQueryItem(name: "client_name", value: Bundle.main.bundleIdentifier ?? "ndt7-client-swift")
        ])
    }
}
