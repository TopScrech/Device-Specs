import SwiftUI

struct HardwareSpecs: View {
    @State private var vm = HardwareVM()
    
    var body: some View {
        List {
            Section("Hardware Overview") {
                SpecItem("Model Name", param: vm.modelName)
                SpecItem("Model Identifier", param: vm.modelIdentifier)
                SpecItem("Model Number", param: vm.modelNumber)
                SpecItem("Chip", param: vm.chip)
                SpecItem("Total Number of Cores", param: vm.totalNumberOfCores)
                SpecItem("Memory", param: vm.memory)
                SpecItem("System Firmware Version", param: vm.systemFirmwareVersion)
                SpecItem("OS Loader Version", param: vm.osLoaderVersion)
                SpecItem("Serial Number (system)", param: vm.serialNumber)
                SpecItem("Hardware UUID", param: vm.hardwareUUID)
                SpecItem("Provisioning UDID", param: vm.provisioningUDID)
                SpecItem("Activation Lock Status", param: vm.activationLockStatus)
            }
            
            ForEach(NSScreen.screens, id: \.self) { screen in
                Section(screen.localizedName) {
                    LabeledContent("Color gamut", value: ColorGamut.name(of: screen))
                }
            }
        }
        .navigationTitle("Hardware Info")
        .onAppear {
            vm.fetchHardwareInfo()
        }
    }
}

#Preview {
    NavigationStack {
        HardwareSpecs()
    }
    .darkSchemePreferred()
}
