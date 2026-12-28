import SwiftUI

struct DeviceSpecs: View {
#if os(iOS)
    @ObservedObject private var store = ValueStore.shared
#endif
    
#if os(iOS) || os(tvOS)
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
#if os(iOS) || os(tvOS)
            Section {
                HomeTileRow(expansion) {
                    HomeDeviceTile(isNameHidden: expansion.isNameHidden)
                }
            }
#else
            LabeledContent("Device", value: DeviceVM.deviceIdentifier)
                .focusableRow()
            
            LabeledContent("Identifier", value: DeviceVM.hardwareIdentifier)
                .focusableRow()
#endif
            
            LabeledContent("Name", value: DeviceVM.deviceName)
                .focusableRow()
            
            LabeledContent("Announcement date", value: DeviceVM.announcementDate)
                .focusableRow()
            
            LabeledContent("Release date", value: DeviceVM.releaseDate)
                .focusableRow()
            
            LabeledContent("Internal name", value: vm.internalName)
                .focusableRow()
            
            VStack(alignment: .leading, spacing: 5) {
                Text("Identifier for vendor")
                
                Text(vm.vendorID)
                    .secondary()
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
            }
            .focusableRow()
            
            Section {
                LabeledContent("Thermal state") {
                    Text(thermalState.title)
                }
                .focusableRow()
            }
            
            Section("Connectivity") {
                LabeledContent("Wi-Fi", value: DeviceVM.wifiVersion)
                    .focusableRow()
                
                LabeledContent("Bluetooth", value: DeviceVM.bluetoothVersion)
                    .focusableRow()
#if os(iOS) || os(watchOS)
                LabeledContent("5G", value: DeviceVM.supports5G.yesOrNo())
                    .focusableRow()
#endif
                LabeledContent("Ultra Wideband", value: DeviceVM.uwbSupport.title)
                    .focusableRow()
            }
            
#if os(iOS) || os(visionOS)
            Section("Capabilities") {
                BiometryInfo()
                
#if os(iOS)
                LabeledContent("Wireless Charging", value: DeviceVM.hasWirelessCharging.yesOrNo())
                    .focusableRow()
                
                LabeledContent("MagSafe", value: DeviceVM.isMagsafeSupported.yesOrNo())
                    .focusableRow()
                
                LabeledContent("Dock connector", value: DeviceVM.dockConnector)
                    .focusableRow()
#endif
            }
#endif
            
            Section("Water resistance") {
                LabeledContent("Rating", value: DeviceVM.waterResistance)
                    .focusableRow()
#if os(watchOS)
                LabeledContent("System rating", value: vm.waterResistanceSystemRating)
                    .focusableRow()
#endif
                LabeledContent("Description", value: DeviceVM.waterResistanceDescription)
                    .focusableRow()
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
