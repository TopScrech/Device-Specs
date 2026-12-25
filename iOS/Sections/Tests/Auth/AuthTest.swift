import SwiftUI

struct AuthTest: View {
    @State private var vm = AuthVM()
    
    var body: some View {
        Button {
            vm.checkAvailability()
        } label: {
            HStack {
                Text("Biometric authentication")
                
                Spacer()
                
                Image(systemName: vm.isAuthenticated ? "checkmark" : vm.icon)
                    .title3()
                    .foregroundStyle(vm.isAuthenticated ? .green : .secondary)
                
                Text(vm.type)
                    .secondary()
            }
        }
        .disabled(vm.type == "None")
        .foregroundStyle(.foreground)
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

struct BiometryInfo: View {
    @State private var vm = AuthVM()
    
    var body: some View {
        LabeledContent("Biometric authentication") {
            HStack {
                if !vm.icon.isEmpty {
                    Image(systemName: vm.icon)
                        .title3()
                }
                
                Text(vm.type)
            }
            .secondary()
        }
    }
}

#Preview {
    List {
        AuthTest()
    }
    .darkSchemePreferred()
}
