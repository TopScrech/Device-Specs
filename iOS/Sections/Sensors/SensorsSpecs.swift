import SwiftUI
import Device

struct SensorsSpecs: View {
    @State private var location = LocationVM()
    @State private var orientation = OrientationVM()
    @State private var altimeter = AltimeterVM()
    @State private var magnetic = MagneticVM()
    @State private var activity = ActivityVM()
    @State private var proximity = ProximityVM()
    @State private var headphones = HeadphoneMotionVM()
    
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
                    
                    if headphones.isAvailable {
                        HeadphoneMotionTile()
                    }
                    
                    if #available(iOS 27.1, *), DisplayVM.isFoldable {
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
        .environment(altimeter)
        .environment(activity)
        .environment(proximity)
        .environment(headphones)
        .onAppear {
            location.onAppear()
            orientation.onAppear()
            altimeter.onAppear()
            magnetic.onAppear()
            activity.onAppear()
            proximity.onAppear()
            headphones.onAppear()
        }
    }
}

#Preview {
    NavigationStack {
        SensorsSpecs()
    }
    .darkSchemePreferred()
}
