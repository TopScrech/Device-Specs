import Foundation

/// The only place that knows about the server, so that it can be replaced
nonisolated enum SpeedTestServer {
    static let host = "speed.cloudflare.com"
    
    /// Cloudflare blocks downloads of 10 MB and more for an hour after about a dozen of them
    private static let requestSize = 9_000_000
    
    /// Shared between all the uploads to keep it in memory only once
    private static let uploadBody = Data(count: requestSize)
    
    /// Every response has an identifier that ends with the code of the data center
    static func location(from response: HTTPURLResponse) -> String? {
        response.value(forHTTPHeaderField: "CF-Ray")?
            .split(separator: "-")
            .dropFirst()
            .last
            .map { SpeedTestLocation.name(of: String($0)) }
    }
    
    static func task(for direction: SpeedTestDirection, in session: URLSession) -> URLSessionTask? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = host
        
        switch direction {
        case .download:
            components.path = "/__down"
            components.queryItems = [URLQueryItem(name: "bytes", value: String(requestSize))]
            
            return components.url.map {
                session.dataTask(with: $0)
            }
            
        case .upload:
            components.path = "/__up"
            
            return components.url.map {
                var request = URLRequest(url: $0)
                request.httpMethod = "POST"
                request.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
                
                return session.uploadTask(with: request, from: uploadBody)
            }
        }
    }
}
