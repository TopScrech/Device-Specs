import SwiftUI

struct AccessibilityRow: View {
    /// Space between the edge of the card and the highlight of the row
    static let inset = 12.0
    
    @FocusState private var isFocused: Bool
    @ScaledMetric private var iconWidth = 48.0
    
    private let param: AccessibilityParam
    
    init(_ param: AccessibilityParam) {
        self.param = param
    }
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: param.icon)
                .foregroundStyle(param.isEnabled ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                .frame(width: iconWidth)
                .accessibilityHidden(true)
            
            Text(param.name)
            
            Spacer()
            
            Text(param.isEnabled ? "On" : "Off")
                .foregroundStyle(param.isEnabled ? .primary : .secondary)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, HomeCardMetrics.padding - Self.inset)
        .background(
            .primary.opacity(isFocused ? 0.24 : 0),
            in: .rect(cornerRadius: HomeCardMetrics.cornerRadius - Self.inset, style: .continuous)
        )
        .animation(.smooth(duration: 0.2), value: isFocused)
        .accessibilityElement(children: .combine)
        .focusable()
        .focused($isFocused)
    }
}

#Preview {
    VStack {
        AccessibilityRow(.init("VoiceOver", icon: "voiceover", isEnabled: true))
        
        AccessibilityRow(.init("Bold Text", icon: "bold", isEnabled: false))
    }
    .darkSchemePreferred()
}
