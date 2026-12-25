import SwiftUI

struct ScannedTagSection: View {
    private let tag: ScannedTag
    
    init(_ tag: ScannedTag) {
        self.tag = tag
    }
    
    var body: some View {
        Section {
            LabeledContent("Type", value: tag.type)
            
            LabeledContent("Identifier", value: tag.identifier)
                .monospacedDigit()
                .textSelection(.enabled)
        }
    }
}

#Preview {
    List {
        ScannedTagSection(.init(type: "MIFARE Ultralight", identifier: Data([0x04, 0xA2, 0x3F, 0x1B])))
    }
    .darkSchemePreferred()
}
