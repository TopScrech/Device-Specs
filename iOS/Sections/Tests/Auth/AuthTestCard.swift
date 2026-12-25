import SwiftUI

struct AuthTestCard: View {
    @State private var vm = AuthVM()
    
    private var isSupported: Bool {
        vm.type != "None"
    }
    
    private var icon: String {
        if vm.isAuthenticated {
            "checkmark"
        } else {
            vm.icon.isEmpty ? "lock" : vm.icon
        }
    }
    
    var body: some View {
        Button {
            vm.checkAvailability()
        } label: {
            TestLabel(
                vm.icon.isEmpty ? "Biometric authentication" : LocalizedStringKey(vm.type),
                icon: icon,
                detail: isSupported ? nil : "Unsupported",
                tint: vm.isAuthenticated ? .green : nil
            )
        }
        .buttonStyle(.plain)
        .disabled(!isSupported)
        .animation(.default, value: vm.isAuthenticated)
        .accessibilityAddTraits(vm.isAuthenticated ? .isSelected : [])
        .alert("Error", isPresented: $vm.alertError) {
            if vm.canRetry {
                Button("Try again") {
                    vm.checkAvailability()
                }
                
                Button("Cancel", role: .cancel) {}
            }
        } message: {
            Text(vm.errorMessage)
        }
    }
}

#Preview {
    TestGrid {
        AuthTestCard()
    }
    .padding()
    .darkSchemePreferred()
}
