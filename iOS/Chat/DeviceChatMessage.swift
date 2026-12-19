import Foundation
import ChitChat

struct DeviceChatMessage: Identifiable, Codable {
    var id = UUID()
    let role: ChatMessageRole
    var text: String
    var name: String?

    init(role: ChatMessageRole, text: String, name: String? = nil) {
        self.role = role
        self.text = text
        self.name = name
    }

    private enum CodingKeys: String, CodingKey {
        case id, isUser, text, name
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        role = try container.decode(Bool.self, forKey: .isUser) ? .user : .assistant
        text = try container.decode(String.self, forKey: .text)
        name = try container.decodeIfPresent(String.self, forKey: .name)
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(role == .user, forKey: .isUser)
        try container.encode(text, forKey: .text)
        try container.encodeIfPresent(name, forKey: .name)
    }

    var renderedText: AttributedString {
        do {
            return try AttributedString(
                markdown: text,
                options: AttributedString.MarkdownParsingOptions(
                    interpretedSyntax: .inlineOnlyPreservingWhitespace,
                    failurePolicy: .returnPartiallyParsedIfPossible
                )
            )
        } catch {
            return AttributedString(text)
        }
    }
}
