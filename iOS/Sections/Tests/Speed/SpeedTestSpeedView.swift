import SwiftUI

/// Switches to gigabits, as separators of thousands look like decimal ones in some regions
struct SpeedTestSpeedView: View {
    private let speed: Double?
    
    /// - Parameter speed: Megabits per second
    init(_ speed: Double?) {
        self.speed = speed
    }
    
    var body: some View {
        if let speed, speed >= 1000 {
            SpeedTestValueView(speed / 1000, unit: "Gbps", fractionLength: 2)
        } else {
            SpeedTestValueView(speed, unit: "Mbps")
        }
    }
}

#Preview {
    VStack {
        SpeedTestSpeedView(427.9)
        
        SpeedTestSpeedView(3724)
    }
    .darkSchemePreferred()
}
