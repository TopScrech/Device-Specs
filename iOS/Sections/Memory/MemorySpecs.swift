import SwiftUI

struct MemorySpecs: View {
#if os(iOS)
    @ObservedObject private var store = ValueStore.shared
#endif

    @Environment(MemoryVM.self) private var vm
    
    var body: some View {
        Group {
#if os(iOS)
            MemoryCards()
#else
            MemoryList()
#endif
        }
        .navigationTitle("Memory")
        .numericTransition()
        .monospacedDigit()
        .task {
            while !Task.isCancelled {
                vm.getMemoryUsage()
                vm.getDiskInfo()
                
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    break
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        MemorySpecs()
    }
    .environment(MemoryVM())
    .darkSchemePreferred()
}
