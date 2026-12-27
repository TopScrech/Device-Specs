import ScrechKit

/// Live exposure of the selected lens
struct CameraReadingsView: View {
    @Environment(CameraTestVM.self) private var vm
    
    var body: some View {
        HStack {
            Text(verbatim: "ISO \(vm.readings.isoLabel)")
            
            Text(verbatim: vm.readings.exposureLabel)
            
            if let aperture = vm.selectedLens?.device.lensAperture, aperture > 0 {
                Text(verbatim: "ƒ/" + aperture.formatted(.number.precision(.fractionLength(0...2))))
            }
        }
        .footnote()
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .accessibilityElement(children: .combine)
        .task {
            await vm.updateReadings()
        }
    }
}
