import SwiftUI
import Device

/// The current device around its back or front cameras
struct CameraBlockCard: View {
    private let position: CameraPosition
    private let model: IntroModel
    
    init(_ position: CameraPosition, model: IntroModel = .currentFolded) {
        self.position = position
        self.model = model
    }
    
    var body: some View {
        Canvas { context, size in
            CameraBlockDrawing(model, position: position).draw(&context, size: size)
        }
        .frame(height: 240)
        .homeSurface()
        .clipShape(.rect(cornerRadius: HomeCardMetrics.cornerRadius, style: .continuous))
        // The drawing has white outlines, so it needs a dark card in both appearances
        .environment(\.colorScheme, .dark)
        .accessibilityHidden(true)
    }
}

#Preview("Back") {
    ScrollView {
        CameraBlockCard(.back, model: .duoClosed)
        
        ForEach(["iPhone11,8", "iPhone15,4", "iPhone17,1", "iPhone18,1", "iPhone18,4", "iPad16,3"], id: \.self) {
            CameraBlockCard(.back, model: .device(Device(identifier: $0), isPad: $0.hasPrefix("iPad")))
        }
    }
    .darkSchemePreferred()
}

#Preview("Front") {
    ScrollView {
        CameraBlockCard(.front, model: .duoClosed)
        
        ForEach(["iPhone19,3", "iPhone14,5", "iPhone12,1", "iPhone14,6", "iPad16,3", "iPad14,1"], id: \.self) {
            CameraBlockCard(.front, model: .device(Device(identifier: $0), isPad: $0.hasPrefix("iPad")))
        }
    }
    .darkSchemePreferred()
}
