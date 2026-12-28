import SwiftUI

/// Average load of all cores
struct CPULoadText: View {
    @Environment(ProcessorVM.self) private var vm
    
    var body: some View {
        Text(vm.averageCPUUsage, format: .percent.precision(.fractionLength(0)))
            .monospacedDigit()
            .contentTransition(.numericText())
            .animation(.smooth, value: vm.averageCPUUsage)
    }
}
