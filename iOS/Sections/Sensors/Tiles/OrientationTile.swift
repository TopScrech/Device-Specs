import SwiftUI

struct OrientationTile: View {
    @Environment(OrientationVM.self) private var orientation
    
    var body: some View {
        SensorStatusTile("Orientation", icon: "rotate.3d", value: orientation.orientation)
    }
}
