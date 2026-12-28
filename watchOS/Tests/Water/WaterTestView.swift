import SwiftUI

struct WaterTestView: View {
    @State private var vm = WaterVM()
    
    var body: some View {
        List {
            Section {
                LabeledContent("Underwater", value: vm.isSubmerged.yesOrNo())
                
                LabeledContent("Depth", value: vm.depth?.formatted(format(fractionLength: 1)) ?? "-")
                
                // Shown in the unit of the region
                LabeledContent(
                    "Water temperature",
                    value: vm.temperature?.formatted(
                        .measurement(width: .abbreviated, numberFormatStyle: .number.precision(.fractionLength(1)))
                    ) ?? "-"
                )
                
                LabeledContent("Water pressure", value: kilopascals(vm.pressure))
                
                LabeledContent("Surface pressure", value: kilopascals(vm.surfacePressure))
            } footer: {
                if vm.isDenied {
                    Text("Allow Motion & Fitness access in Settings to run this test")
                } else {
                    Text("Submerge the watch to see the readings, no deeper than 6 m")
                }
            }
            .monospacedDigit()
        }
        .navigationTitle("Water")
        .alert("The water test failed", isPresented: $vm.isFailed) {}
        // Keeps running in the background, as the screen can turn off under water
        .onAppear {
            vm.start()
        }
        .onDisappear {
            vm.stop()
        }
    }
    
    private func kilopascals(_ pressure: Measurement<UnitPressure>?) -> String {
        pressure?.converted(to: .kilopascals).formatted(format(fractionLength: 1)) ?? "-"
    }
    
    private func format<Unit: Dimension>(fractionLength: Int) -> Measurement<Unit>.FormatStyle {
        .measurement(
            width: .abbreviated,
            usage: .asProvided,
            numberFormatStyle: .number.precision(.fractionLength(fractionLength))
        )
    }
}

#Preview {
    NavigationStack {
        WaterTestView()
    }
    .darkSchemePreferred()
}
