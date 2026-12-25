import SwiftUI

struct BatterySpecs: View {
    @Environment(BatteryVM.self) private var vm
#if os(iOS)
    private let expansion: HomeTileExpansion
    
    init(_ expansion: HomeTileExpansion = HomeTileExpansion()) {
        self.expansion = expansion
    }
#endif
    
    var body: some View {
        List {
#if os(iOS)
            Section {
                HomeTileRow(expansion) {
                    HomeBatteryTile(isNameHidden: expansion.isNameHidden)
                }
            }
#else
            BatteryLevel()
            BatteryState()
#endif
            
            LabeledContent("Low power mode", value: vm.lowPowerMode.yesOrNo())
            LabeledContent("Voltage", value: vm.voltage)
            LabeledContent("Capacity", value: vm.capacity)
            LabeledContent("Energy", value: vm.energyCapacity)
        }
        .navigationTitle("Battery")
        .environment(vm)
        .refreshableTask {
            vm.fetchBatteryInfo()
        }
#if !os(watchOS)
        .task {
            for await _ in NotificationCenter.default.notifications(named: UIApplication.didBecomeActiveNotification) {
                vm.fetchBatteryInfo()
            }
        }
#endif
    }
}

#Preview {
    NavigationStack {
        BatterySpecs()
    }
    .environment(BatteryVM())
    .darkSchemePreferred()
}
