import SwiftUI

extension View {
    func withNavDestinations() -> some View {
        self.navigationDestination(for: NavDestinations.self) { destination in
            switch destination {
            case .toSettings:
                SettingsView()

            case .toDebugSettings:
                DebugSettings()

            case .toSensors:
                SensorsSpecs()
                
            case .toUwbTest:
                UWBTestView()
                
            case .toSpeedTest:
                SpeedTestView()
                
            case .toTests:
                TestList()
            }
        }
    }
}
