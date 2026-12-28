import SwiftUI

/// Settings that watchOS exposes to apps, which are fewer than on iOS
/// They come from the environment, so the list updates on its own
struct AccessibilitySpecs: View {
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverEnabled
    @Environment(\.legibilityWeight) private var legibilityWeight
    @Environment(\.accessibilityShowBorders) private var isButtonShapesEnabled
    @Environment(\.accessibilityReduceTransparency) private var isReduceTransparencyEnabled
    @Environment(\.accessibilityDifferentiateWithoutColor) private var isDifferentiateWithoutColorEnabled
    @Environment(\.accessibilityInvertColors) private var isInvertColorsEnabled
    @Environment(\.accessibilityReduceMotion) private var isReduceMotionEnabled
    @Environment(\.accessibilitySwitchControlEnabled) private var isSwitchControlEnabled
    
    private var groups: [AccessibilityGroup] {
        [
            .init("Speech", params: [
                .init("VoiceOver", icon: "voiceover", isEnabled: isVoiceOverEnabled)
            ]),
            .init("Display and text", params: [
                .init("Bold Text", icon: "bold", isEnabled: legibilityWeight == .bold),
                .init("Button Shapes", icon: "button.horizontal", isEnabled: isButtonShapesEnabled),
                .init("Reduce Transparency", icon: "square.on.square", isEnabled: isReduceTransparencyEnabled),
                .init("Should Differentiate Without Color", icon: "triangle.circle", isEnabled: isDifferentiateWithoutColorEnabled),
                .init("Invert Colors", icon: "circle.righthalf.filled", isEnabled: isInvertColorsEnabled)
            ]),
            .init("Motion", params: [
                .init("Reduce Motion", icon: "figure.walk.motion", isEnabled: isReduceMotionEnabled)
            ]),
            .init("Touch and control", params: [
                .init("Switch Control", icon: "square.grid.3x3.middle.filled", isEnabled: isSwitchControlEnabled)
            ])
        ]
    }
    
    var body: some View {
        let groups = groups
        let params = groups.flatMap(\.params)
        let enabledCount = params.count(where: \.isEnabled)
        
        List {
            Section {
                AccessibilitySummary(enabledCount: enabledCount, totalCount: params.count)
            }
            
            ForEach(groups) { group in
                Section {
                    ForEach(group.params) {
                        AccessibilityItem($0)
                    }
                } header: {
                    Text(group.title)
                }
            }
        }
        .navigationTitle("Accessibility")
        .animation(.default, value: enabledCount)
    }
}

#Preview {
    NavigationStack {
        AccessibilitySpecs()
    }
    .darkSchemePreferred()
}
