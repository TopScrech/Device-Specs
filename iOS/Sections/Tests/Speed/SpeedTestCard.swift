import SwiftUI

struct SpeedTestCard: View {
    @Environment(NavState.self) private var nav
    
    @AppStorage("speed_test_privacy_alert_accepted") private var hasAcceptedPrivacyAlert = false
    
    @State private var isPrivacyAlertPresented = false
    
    var body: some View {
        Button(action: open) {
            TestLabel("Network speed", icon: "speedometer")
        }
        .alert("Your data may be shared", isPresented: $isPrivacyAlertPresented) {
            Button("Continue") {
                hasAcceptedPrivacyAlert = true
                nav.navigate(.toSpeedTest)
            }
            
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Any provider may save your IP address and test results")
        }
    }
    
    private func open() {
        if hasAcceptedPrivacyAlert {
            nav.navigate(.toSpeedTest)
        } else {
            isPrivacyAlertPresented = true
        }
    }
}

#Preview {
    TestGrid {
        SpeedTestCard()
    }
    .buttonStyle(.plain)
    .padding()
    .darkSchemePreferred()
    .environment(NavState())
}
