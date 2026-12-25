import SwiftUI

struct DeviceSpecs: View {
#if os(iOS)
    @ObservedObject private var store = ValueStore.shared
    private let expansion: HomeTileExpansion
    
    init(_ expansion: HomeTileExpansion = HomeTileExpansion()) {
        self.expansion = expansion
    }
#endif

    @Environment(DeviceVM.self) private var vm
    @Environment(\.scenePhase) private var scenePhase

    @State private var thermalState = ThermalStateVM()
    
    var body: some View {
        List {
#if os(iOS)
            Section {
                HomeTileRow(expansion) {
                    HomeDeviceTile(isNameHidden: expansion.isNameHidden)
                }
            }
#else
            LabeledContent("Device", value: DeviceVM.deviceIdentifier)
            LabeledContent("Identifier", value: DeviceVM.hardwareIdentifier)
#endif
            
            LabeledContent("Name", value: DeviceVM.deviceName)
            LabeledContent("Announcement date", value: DeviceVM.announcementDate)
            LabeledContent("Release date", value: DeviceVM.releaseDate)
            LabeledContent("Internal name", value: vm.internalName)
            
            VStack(alignment: .leading, spacing: 5) {
                Text("Identifier for vendor")
                
                Text(vm.vendorID)
                    .secondary()
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
            }
            
            Section {
                LabeledContent("Thermal state") {
                    Text(thermalState.title)
                }
            }
            
            Section("Capabilities") {
                LabeledContent("Bluetooth", value: DeviceVM.bluetoothVersion)
#if os(iOS) || os(visionOS)
                BiometryInfo()
#endif
                
#if os(iOS)
                LabeledContent("Wireless Charging", value: DeviceVM.hasWirelessCharging.yesOrNo())
                LabeledContent("MagSafe", value: DeviceVM.isMagsafeSupported.yesOrNo())
#endif
#if os(iOS) || os(watchOS)
                LabeledContent("5G", value: DeviceVM.supports5G.yesOrNo())
#endif
#if os(iOS)
                LabeledContent("Dynamic Island", value: DeviceVM.hasDynamicIsland.yesOrNo())
                LabeledContent("Dock connector", value: DeviceVM.dockConnector)
                LabeledContent("Force Touch", value: vm.isForceTouchAvailable)
#endif
                LabeledContent("Ultra Wideband", value: DeviceVM.uwbSupport.title)
            }
            
            Section("Water resistance") {
                LabeledContent("Rating", value: DeviceVM.waterResistance)
#if os(watchOS)
                LabeledContent("System rating", value: vm.waterResistanceSystemRating)
#endif
                LabeledContent("Description", value: DeviceVM.waterResistanceDescription)
            }
#if os(watchOS)
            DeviceWatchInfo()
#endif
            
#if os(iOS)
            Volume()
#endif
        }
        .navigationTitle("Device")
        .scrollIndicators(.never)
        .task {
            await thermalState.monitor()
        }
        .onChange(of: scenePhase) {
            if scenePhase == .active {
                thermalState.refresh()
            }
        }
    }
}

#Preview {
    NavigationStack {
        DeviceSpecs()
    }
    .darkSchemePreferred()
    .environment(DeviceVM())
#if os(iOS)
    .environment(DevicePictureVM())
#endif
}
