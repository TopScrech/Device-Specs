import Foundation
import OSLog

/// Finished tests, the newest ones first
@Observable
final class SpeedTestHistory {
#if os(tvOS)
    /// The only persistent place that apps can write to on Apple TV, the system can clear it when the storage runs low
    private static let directory = URL.cachesDirectory
#else
    private static let directory = URL.applicationSupportDirectory
#endif
    private static let url = directory.appending(path: "SpeedTests.json")
    private static let limit = 100
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "SpeedTestHistory")
    
    private(set) var records: [SpeedTestRecord]
    
    /// Mock records never touch the file
    @ObservationIgnored private let isMock: Bool
    @ObservationIgnored private var isLoaded = false
    
    init() {
        records = []
        isMock = false
    }
    
    init(mock records: [SpeedTestRecord]) {
        self.records = records
        isMock = true
    }
    
    func load() {
        guard !isMock, !isLoaded else {
            return
        }
        
        isLoaded = true
        
        guard FileManager.default.fileExists(atPath: Self.url.path(percentEncoded: false)) else {
            return
        }
        
        do {
            records = try JSONDecoder().decode([SpeedTestRecord].self, from: Data(contentsOf: Self.url))
        } catch {
            logger.error("Failed to load the history: \(error)")
        }
    }
    
    func add(_ results: SpeedTestResults) {
        load()
        records.insert(SpeedTestRecord(results: results), at: 0)
        records = Array(records.prefix(Self.limit))
        save()
    }
    
    func delete(at offsets: IndexSet) {
        for index in offsets.reversed() {
            records.remove(at: index)
        }
        
        save()
    }
    
    private func save() {
        guard !isMock else {
            return
        }
        
        do {
            try FileManager.default.createDirectory(at: Self.directory, withIntermediateDirectories: true)
            try JSONEncoder().encode(records).write(to: Self.url, options: .atomic)
        } catch {
            logger.error("Failed to save the history: \(error)")
        }
    }
}
