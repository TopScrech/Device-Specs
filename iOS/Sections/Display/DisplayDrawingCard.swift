import SwiftUI
import Device

/// The current device from the front with the measurements of its display
struct DisplayDrawingCard: View {
    private let display: DeviceDisplay?
    private let model: IntroModel
    
    init(_ display: DeviceDisplay?, model: IntroModel) {
        self.display = display
        self.model = model
    }
    
    var body: some View {
        Canvas { context, size in
            DisplayDrawing(model, display: display).draw(&context, size: size)
        }
        .frame(height: 340)
        .homeSurface()
        // The drawing has white outlines, so it needs a dark card in both appearances
        .environment(\.colorScheme, .dark)
        .accessibilityHidden(true)
    }
}

#Preview("iPhone") {
    ScrollView {
        ForEach(["iPhone18,1", "iPhone14,5", "iPhone14,6"], id: \.self) {
            let device = Device(identifier: $0)
            
            DisplayDrawingCard(device.display, model: .device(device, isPad: false))
        }
    }
    .darkSchemePreferred()
}

#Preview("iPad") {
    ScrollView {
        ForEach(["iPad16,3", "iPad14,1"], id: \.self) {
            let device = Device(identifier: $0)
            
            DisplayDrawingCard(device.display, model: .device(device, isPad: true))
        }
    }
    .darkSchemePreferred()
}

#Preview("iPhone Duo") {
    ScrollView {
        DisplayDrawingCard(
            DeviceDisplay(role: .inner, diagonal: 7.6, resolution: .init(width: 1878, height: 2670), ppi: 430),
            model: .duoOpen
        )
        
        DisplayDrawingCard(
            DeviceDisplay(role: .outer, diagonal: 5.4, resolution: .init(width: 1398, height: 2034), ppi: 460),
            model: .duoClosed
        )
    }
    .darkSchemePreferred()
}
