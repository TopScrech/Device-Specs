import SwiftUI
import Device

/// The numbers people compare displays by
struct DisplayMetricsCard: View {
    private let display: DeviceDisplay?
    
    init(_ display: DeviceDisplay?) {
        self.display = display
    }
    
    var body: some View {
        Grid(alignment: .leading, verticalSpacing: 16) {
            GridRow {
                SpecMetric("Screen size", value: display.map(DisplayVM.diagonalDescription) ?? DisplayVM.diagonalSize)
                
                SpecMetric("Pixel density", value: display.map { "\($0.ppi) PPI" } ?? "-")
            }
            
            GridRow {
                SpecMetric("Screen resolution", value: display.map(DisplayVM.resolutionDescription) ?? DisplayVM.resolution)
                
                SpecMetric("Aspect ratio", value: display?.resolution.formattedAspectRatio ?? DisplayVM.aspectRatio)
            }
        }
        .monospacedDigit()
        .homeCard()
    }
}

#Preview {
    DisplayMetricsCard(Device(identifier: "iPhone18,1").display)
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .darkSchemePreferred()
}
