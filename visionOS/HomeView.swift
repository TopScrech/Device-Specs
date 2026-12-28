import AutoUpdate
import ScrechKit

struct HomeView: View {
    @ObservedObject private var store = ValueStore.shared
    
    @State private var battery = BatteryVM()
    @State private var processor = ProcessorVM()
    @State private var system = SystemVM()
    @State private var softwareUpdate = SoftwareUpdateVM()
    @State private var device = DeviceVM()
    @State private var memory = MemoryVM()
    @State private var connectivity = ConnectivityVM()
    
    @State private var sheetChat = false
    @State private var sheetSettings = false
    @State private var updateChecker = AppStoreUpdateChecker(appID: 6624303981)
    
    var body: some View {
        List {
            SpecsLink("Device", icon: "info.circle", spec: DeviceVM.deviceIdentifier) {
                DeviceSpecs()
                    .environment(device)
            }
            
            SpecsLink("System", icon: "apple.terminal", spec: SystemVM.operatingSystem, update: softwareUpdate.update?.title) {
                SystemSpecs()
                    .environment(system)
                    .environment(softwareUpdate)
            }
            
            SpecsLink("Display", icon: "iphone") {
                DisplaySpecs()
            }
            
            SpecsLink("Processor", icon: "cpu", spec: processor.cpuNameAndTechnology) {
                ProcessorSpecs()
                    .environment(processor)
            }
            
            SpecsLink("Memory", icon: "memorychip", spec: memory.totalRamAndDisk) {
                MemorySpecs()
                    .environment(memory)
            }
            
            SpecsLink("Battery", icon: "battery.100percent.bolt", spec: battery.batteryLevel) {
                BatterySpecs()
                    .environment(battery)
            }
            .symbolRenderingMode(.multicolor)
            
            SpecsLink("Network", icon: "network", spec: connectivity.type) {
                NetworkSpecs()
                    .environment(connectivity)
            }
            
            SpecsLink("Accessibility", icon: "accessibility") {
                AccessibilitySpecs()
            }
            
            Section {
#if DEBUG
                SpecsLink("Sensors", icon: "barometer") {
                    SensorsView()
                }
#endif
                NavigationLink {
                    AuthTest()
                } label: {
                    Label("Tests", systemImage: "testtube.2")
                }
            }
        }
        .navigationTitle("Device Specs")
        .foregroundStyle(.foreground)
        .appStoreOverlay($updateChecker.alertUpdate, id: updateChecker.configuration.appID)
        .task {
            guard let currentVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String else {
                return
            }
            
            await updateChecker.checkForUpdates(currentVersion: currentVersion)
        }
        .task(id: store.checkBetaSoftware) {
            await softwareUpdate.check(includingBetas: store.checkBetaSoftware)
        }
        .sheet($sheetChat) {
            NavigationStack {
                ChatView()
            }
        }
        .sheet($sheetSettings) {
            NavigationStack {
                SettingsView()
            }
        }
        .onChange(of: store.introCompleted) {
            // Replaying the intro from the debug settings should end on the Home view
            sheetSettings = false
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                SFButton("gear") {
                    sheetSettings = true
                }
                .keyboardShortcut("s")
            }
            
            if store.isAIAgentRegionAllowed {
                ToolbarItem(placement: .topBarTrailing) {
                    SFButton("siri") {
                        sheetChat = true
                    }
                    .symbolRenderingMode(.multicolor)
                    .keyboardShortcut("a")
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
    .darkSchemePreferred()
    .environment(BatteryVM())
    .environment(ProcessorVM())
    .environment(SystemVM())
    .environment(DeviceVM())
    .environment(MemoryVM())
    .environment(ConnectivityVM())
}
