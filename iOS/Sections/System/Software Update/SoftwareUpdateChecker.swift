import Foundation
import OSLog

nonisolated struct SoftwareUpdateChecker: Sendable {
    /// "iOS", "iPadOS", "tvOS", "visionOS" or "watchOS"
    let system: String
    let device: String
    let installed: SoftwareRelease
    
    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "SoftwareUpdateChecker")
    
    @concurrent
    func latestUpdate(includingBetas: Bool) async throws -> SoftwareRelease? {
        let data = try await fetch("https://gdmf.apple.com/v2/pmv")
        let releases = try JSONDecoder().decode(AppleSoftwareCatalog.self, from: data).releases(for: device)
        
        let release = releases
            .filter { $0.isNewer(than: installed) }
            .max { $1.isNewer(than: $0) }
        
        guard includingBetas else {
            return release
        }
        
        do {
            let supportedMajors = Set(releases.compactMap(\.major))
            return try await latestBeta(newerThan: release ?? installed, supportedMajors: supportedMajors) ?? release
        } catch {
            // A failed beta lookup should not hide a public release
            Self.logger.error("Failed to check for beta software: \(error)")
            return release
        }
    }
    
    private func latestBeta(newerThan baseline: SoftwareRelease, supportedMajors: Set<Int>) async throws -> SoftwareRelease? {
        let data = try await fetch("https://developer.apple.com/news/releases/rss/releases.rss")
        
        let betas = Self.betas(in: String(decoding: data, as: UTF8.self), system: system)
            .filter { $0.isNewer(than: baseline) }
            .sorted { $0.isNewer(than: $1) }
        
        var checkedMajors = Set<Int>()
        
        for beta in betas {
            guard let major = beta.major else {
                continue
            }
            
            if supportedMajors.contains(major) {
                return beta
            }
            
            // The public catalog says nothing about a major version that is still in beta
            if checkedMajors.insert(major).inserted, try await isSupported(beta) {
                return beta
            }
        }
        
        return nil
    }
    
    static func betas(in feed: String, system: String) -> [SoftwareRelease] {
        feed
            .matches(of: /<title>(\w+) ([\d.]+) ((?:beta|RC)[^(<]*?) \((\w+)[^)<]*\)<\/title>/)
            .filter { $0.output.1 == system }
            .map {
                SoftwareRelease(
                    version: String($0.output.2),
                    build: String($0.output.4),
                    title: "\($0.output.2) \($0.output.3)"
                )
            }
    }
    
    private func isSupported(_ beta: SoftwareRelease) async throws -> Bool {
        let data = try await fetch("https://api.appledb.dev/ios/\(system);\(beta.build).json")
        return try JSONDecoder().decode(BetaFirmware.self, from: data).deviceMap.contains(device)
    }
    
    private func fetch(_ path: String) async throws -> Data {
        guard let url = URL(string: path) else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        return data
    }
}
