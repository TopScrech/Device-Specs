import SwiftUI

struct TorchTest: View {
    @State private var torch = TorchVM()
    
    private var icon: String {
        torch.isTorchOn ? "flashlight.on.fill" : "flashlight.off.fill"
    }
    
    var body: some View {
        Button {
            torch.toggleTorch()
        } label: {
            TestLabel("Flashlight", icon: icon, tint: torch.isTorchOn ? .yellow : nil)
        }
        .buttonStyle(.plain)
        .animation(.easeOut(duration: 0.15), value: torch.isTorchOn)
        .accessibilityAddTraits(torch.isTorchOn ? .isSelected : [])
#if targetEnvironment(simulator)
        .disabled(true)
#endif
    }
}

#Preview {
    TestGrid {
        TorchTest()
    }
    .padding()
    .darkSchemePreferred()
}
