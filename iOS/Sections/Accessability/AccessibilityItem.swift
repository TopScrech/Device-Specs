import SwiftUI

struct AccessibilityItem: View {
    private let param: AccessibilityParam
    
    init(_ param: AccessibilityParam) {
        self.param = param
    }
    
    var body: some View {
        LabeledContent {
            Text(param.isEnabled ? "On" : "Off")
                .foregroundStyle(param.isEnabled ? .primary : .secondary)
        } label: {
            Label {
                Text(param.name)
            } icon: {
                Image(systemName: param.icon)
                    .foregroundStyle(param.isEnabled ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            }
        }
#if os(tvOS)
        .focusable()
#endif
    }
}

#Preview {
    List {
        AccessibilityItem(
            .init("VoiceOver", icon: "voiceover", isEnabled: true)
        )
        
        AccessibilityItem(
            .init("Bold Text", icon: "bold", isEnabled: false)
        )
    }
    .darkSchemePreferred()
}
