import SwiftUI
import Device

struct SensorsSpecs: View {
    @State private var location = LocationVM()
    @State private var orientation = OrientationVM()
    @State private var altitude = AltitudeVM()
    @State private var pressure = PressureVM()
    @State private var magnetic = MagneticVM()
    @State private var activity = ActivityVM()
    @State private var proximity = ProximityVM()
    
    /// Only the iPhone Duo has an outer display
    private let isFoldable = DisplayVM.displays.contains { $0.role == .outer }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                CompassTile()
                
                AltimeterTile()
                
                TestGrid {
                    RotationTile()
                    
                    AccelerationTile()
                    
                    LocationTile()
                    
                    if let field = magnetic.rawMagneticField {
                        MagneticFieldTile(field)
                    }
                    
                    OrientationTile()
                    
                    ProximityTile()
                    
                    if #available(iOS 27.1, *), isFoldable {
                        HingeTile()
                    }
                    
                    if activity.status == .authorized {
                        ActivityTile()
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .background {
            SensorBodyView()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Sensors")
        .monospacedDigit()
        .scrollIndicators(.never)
        .environment(location)
        .environment(orientation)
        .environment(altitude)
        .environment(pressure)
        .environment(activity)
        .environment(proximity)
        .onAppear {
            location.onAppear()
            orientation.onAppear()
            altitude.onAppear()
            pressure.onAppear()
            magnetic.onAppear()
            activity.onAppear()
            proximity.onAppear()
        }
    }
}

#Preview {
    NavigationStack {
        SensorsSpecs()
    }
    .darkSchemePreferred()
}
