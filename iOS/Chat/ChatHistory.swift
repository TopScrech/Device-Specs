import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

@available(iOS 26, *)
struct ChatHistory: Codable {
    var messages: [DeviceChatMessage]
    var transcript: Transcript
    var usesPrivateCloudCompute: Bool

    private static let url = URL.applicationSupportDirectory.appending(path: "Chat.json")

    static func load() throws -> ChatHistory? {
        guard FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) else { return nil }

        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(ChatHistory.self, from: data)
    }

    func save() throws {
        try FileManager.default.createDirectory(at: .applicationSupportDirectory, withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(self)
        try data.write(to: Self.url, options: .atomic)
    }

    static func delete() throws {
        guard FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) else { return }

        try FileManager.default.removeItem(at: url)
    }
}
