import SwiftUI

/// Opens the test once the user knows that their data may be shared
struct SpeedTestCard: View {
    @AppStorage("speed_test_privacy_alert_accepted") private var hasAcceptedPrivacyAlert = false
    
    @State private var isPrivacyAlertPresented = false
    
    @Binding var isPresented: Bool
    
    var body: some View {
        Button(action: open) {
            TestLabel("Network speed", icon: "speedometer")
        }
        .alert("Your data may be shared", isPresented: $isPrivacyAlertPresented) {
            Button("Continue") {
                hasAcceptedPrivacyAlert = true
                isPresented = true
            }
            
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Any provider may save your IP address and test results")
        }
    }
    
    private func open() {
        if hasAcceptedPrivacyAlert {
            isPresented = true
        } else {
            isPrivacyAlertPresented = true
        }
    }
}

#Preview {
    @Previewable @State var isPresented = false
    
    TestGrid {
        SpeedTestCard(isPresented: $isPresented)
    }
    .buttonStyle(.plain)
    .padding()
    .darkSchemePreferred()
}
