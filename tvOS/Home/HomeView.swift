import ScrechKit

struct HomeView: View {
    @ObservedObject private var store = ValueStore.shared
    
    @State private var processor = ProcessorVM()
    @State private var display = DisplayVM()
    @State private var system = SystemVM()
    @State private var softwareUpdate = SoftwareUpdateVM()
    @State private var device = DeviceVM()
    @State private var memory = MemoryVM()
    @State private var connectivity = ConnectivityVM()
    @State private var thermalState = ThermalStateVM()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: HomeCardMetrics.spacing) {
                // A navigation title would stay in place and overlap the cards while they scroll
                Text("Device Specs")
                    .largeTitle(.bold)
                    .accessibilityAddTraits(.isHeader)
                
                if let color = thermalState.warningColor {
                    WarningCard(thermalState.warningTitle, icon: "flame.fill", color: color)
                }
                
                HomeGrid()
                    .environment(processor)
                    .environment(display)
                    .environment(system)
                    .environment(softwareUpdate)
                    .environment(device)
                    .environment(memory)
                    .environment(connectivity)
            }
        }
        .background {
            HomeBackgroundView()
        }
        // Lets the focused card grow past the edges
        .scrollClipDisabled()
        .scrollIndicators(.never)
        .task {
            memory.getDiskInfo()
        }
        .task(id: store.checkBetaSoftware) {
            await softwareUpdate.check(includingBetas: store.checkBetaSoftware)
        }
        .task {
            await thermalState.monitor()
        }
        .task {
            for await _ in NotificationCenter.default.notifications(named: UIApplication.didBecomeActiveNotification) {
                memory.getMemoryUsage()
                memory.getDiskInfo()
                thermalState.refresh()
            }
        }
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
    .darkSchemePreferred()
}
