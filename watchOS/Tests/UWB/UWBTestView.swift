import ScrechKit

struct UWBTestView: View {
    @State private var vm = WatchRangingVM()
    
    var body: some View {
        VStack {
            WatchRangingView(distance: vm.distance)
            
            if vm.isDenied {
                Text("Allow Device Specs to access nearby devices in Settings")
            } else if vm.distance == nil {
                Text("Open the Ultra Wideband test on your iPhone")
            }
        }
        .footnote()
        .multilineTextAlignment(.center)
        .padding(.horizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("Ultra Wideband")
        .onAppear {
            vm.start()
        }
        .onDisappear {
            vm.stop()
        }
    }
}

#Preview {
    NavigationStack {
        UWBTestView()
    }
    .darkSchemePreferred()
}
