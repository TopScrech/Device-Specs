import ScrechKit

struct HomeView: View {
    @ObservedObject private var store = ValueStore.shared
    
    @State private var battery = BatteryVM()
    @State private var processor = ProcessorVM()
    @State private var display = DisplayVM()
    @State private var system = SystemVM()
    @State private var softwareUpdate = SoftwareUpdateVM()
    @State private var device = DeviceVM()
    @State private var memory = MemoryVM()
    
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
            
            SpecsLink("Display", icon: "iphone", spec: DisplayVM.diagonalSize.replacing("≈", with: "")) {
                DisplaySpecs()
                    .environment(display)
            }
            
            SpecsLink("Processor", icon: "cpu", spec: "\(ProcessorVM.cpuName) • \(ProcessorVM.techNode)") {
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
            
            SpecsLink("Network", icon: "network") {
                NetworkSpecs()
            }
            
            Section {
                SpecsLink("Sensors", icon: "barometer") {
                    SensorsView()
                }
                
                SpecsLink("Tests", icon: "testtube.2") {
                    TestList()
                }
            }
            
            Section {
                SpecsLink("Settings", icon: "gear") {
                    SettingsView()
                }
            }
        }
        .navigationTitle("Device Specs")
        .task(id: store.checkBetaSoftware) {
            await softwareUpdate.check(includingBetas: store.checkBetaSoftware)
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
    .environment(DisplayVM())
    .environment(SystemVM())
    .environment(DeviceVM())
    .environment(MemoryVM())
}
