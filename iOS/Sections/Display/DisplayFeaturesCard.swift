import SwiftUI

/// Display hardware support of the whole device
struct DisplayFeaturesCard: View {
    var body: some View {
        VStack(spacing: 12) {
            DisplayFeatureRow("Refresh rate", icon: "speedometer", value: "\(DisplayVM.refreshRate) Hz")
            
            Divider()
            
            DisplayFeatureRow("Color gamut", icon: "paintpalette", value: ColorGamut.current)
            
            Divider()
            
            DisplayFeatureRow("HDR display", icon: "sparkles.tv", value: DisplayVM.supportsHDR.yesOrNo())
            
            Divider()
            
            DisplayFeatureRow("HDR playback", icon: "play.rectangle", value: DisplayVM.supportsHDRPlayback.yesOrNo())
            
            Divider()
            
            DisplayFeatureRow("Rounded corners", icon: "app", value: DisplayVM.roundedCorners.yesOrNo())
            
            Divider()
            
            DisplayFeatureRow("Dynamic Island", icon: "platter.filled.top.iphone", value: DisplayVM.hasDynamicIsland.yesOrNo())
            
            Divider()
            
            DisplayFeatureRow("Force Touch", icon: "hand.tap", value: DisplayVM.isForceTouchAvailable.yesOrNo())
        }
        .labelStyle(SpecLabelStyle())
        .homeCard()
    }
}

#Preview {
    DisplayFeaturesCard()
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .darkSchemePreferred()
}
