import SwiftUI

struct GPUFamilies: View {
    private var vm = GPUFamiliesVM()
    
    var body: some View {
        List {
            Section {
                ForEach(vm.supportedFamilies) {
                    Text($0.name)
                        .focusableRow()
                }
            }
            
            Section("Unsupported") {
                ForEach(vm.unsupportedFamilies) {
                    Text($0.name)
                        .focusableRow()
                }
            }
        }
        .navigationTitle("GPU families")
        .scrollIndicators(.never)
    }
}

#Preview {
    NavigationStack {
        GPUFamilies()
    }
    .darkSchemePreferred()
}
