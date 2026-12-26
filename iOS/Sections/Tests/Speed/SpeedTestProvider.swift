import Foundation

/// The only place that knows about the servers, so that they can be replaced
nonisolated enum SpeedTestProvider: String, Codable, CaseIterable {
    case cloudflare, apple, mLab
    
    /// Cloudflare blocks downloads of 10 MB and more for an hour after about a dozen of them
    private static let requestSize = 9_000_000
    
    /// Shared between all the uploads to keep it in memory only once
    private static let uploadBody = Data(count: requestSize)
    
    /// Missing if a server is assigned for every test
    var host: String? {
        switch self {
        case .cloudflare: "speed.cloudflare.com"
        case .apple: "mensura.cdn-apple.com"
        case .mLab: nil
        }
    }
    
    func location(from response: HTTPURLResponse) -> String? {
        switch self {
        case .cloudflare:
            // Every response has an identifier that ends with the code of the data center
            response.value(forHTTPHeaderField: "CF-Ray")?
                .split(separator: "-")
                .dropFirst()
                .last
                .map { SpeedTestLocation.name(of: String($0)) }
            
        case .apple:
            response.value(forHTTPHeaderField: "Via")
                .flatMap(SpeedTestAppleLocation.name)
            
        case .mLab:
            nil
        }
    }
    
    func task(for direction: SpeedTestDirection, in session: URLSession) -> URLSessionTask? {
        guard let url = url(for: direction) else {
            return nil
        }
        
        switch direction {
        case .download:
            return session.dataTask(with: url)
            
        case .upload:
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
            
            return session.uploadTask(with: request, from: Self.uploadBody)
        }
    }
    
    private func url(for direction: SpeedTestDirection) -> URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = host
        
        switch (self, direction) {
        case (.cloudflare, .download):
            components.path = "/__down"
            components.queryItems = [URLQueryItem(name: "bytes", value: String(Self.requestSize))]
            
        case (.cloudflare, .upload):
            components.path = "/__up"
            
        case (.apple, .download):
            // The file is 4 GB, so the test always stops before its end
            components.path = "/api/v1/gm/large"
            
        case (.apple, .upload):
            components.path = "/api/v1/gm/slurp"
            
        case (.mLab, _):
            return nil
        }
        
        return components.url
    }
}
