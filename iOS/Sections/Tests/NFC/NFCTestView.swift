import ScrechKit

struct NFCTestView: View {
    @State private var vm = NFCTestVM()
    
    var body: some View {
        List {
            Section {
                Button("Scan", systemImage: "wave.3.right") {
                    vm.scan()
                }
                .disabled(vm.isScanning)
            } footer: {
                Text("Use any NFC tag, key fob or transit card. Bank cards can't be scanned")
            }
            
            ForEach(vm.tags) {
                ScannedTagSection($0)
            }
        }
        .navigationTitle("NFC")
        .scrollIndicators(.never)
        .animation(.default, value: vm.tags.count)
        .sensoryFeedback(.success, trigger: vm.tags.count)
        .alert("No tag was found", isPresented: $vm.isTimedOut) {}
        .alert("The NFC test failed", isPresented: $vm.isFailed) {}
        .onDisappear {
            vm.stop()
        }
    }
}

#Preview {
    NavigationStack {
        NFCTestView()
    }
    .darkSchemePreferred()
}
