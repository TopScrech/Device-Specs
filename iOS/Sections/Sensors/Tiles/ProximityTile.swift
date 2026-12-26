import SwiftUI

struct ProximityTile: View {
    @Environment(ProximityVM.self) private var proximity
    
    private var isNear: Bool {
        proximity.isDeviceCloseToUser
    }
    
    var body: some View {
        SensorStatusTile(
            "Proximity",
            icon: isNear ? "sensor.fill" : "sensor",
            value: isNear ? String(localized: "Near") : String(localized: "Far"),
            tint: isNear ? .green : nil
        )
    }
}
