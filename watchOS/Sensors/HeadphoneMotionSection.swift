import ScrechKit

/// Shows how the head is turned while headphones with motion sensors are worn
struct HeadphoneMotionSection: View {
    @Environment(HeadphoneMotionVM.self) private var headphones
    
    var body: some View {
        Section("Headphones") {
            if headphones.hasMotion {
                HeadphoneMotionReadings()
                
                Button("Reset", systemImage: "arrow.counterclockwise", action: headphones.resetYaw)
                    .accessibilityHint("Yaw")
            } else {
                Text("Not connected")
                    .secondary()
            }
        }
    }
}

#Preview {
    List {
        HeadphoneMotionSection()
    }
    .environment(HeadphoneMotionVM())
    .darkSchemePreferred()
}
