import SwiftUI
import simd

struct UWBSceneView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    let peerName: String
    let distance: Double?
    let direction: SIMD3<Double>?
    var isDirectionReliable = true
    let range: Double
    var attitude = SceneAttitude()
    var ownDevice = SceneDevice(.current)
    var ownBend = 0.0
    var peerDevice = SceneDevice(.unknown)
    var peerBend = 0.0
    
    private var showsDirection: Bool {
        direction != nil && isDirectionReliable
    }
    
    private var peerOffset: SIMD3<Double> {
        UWBSceneLayout.peerOffset(distance: distance, direction: direction)
    }
    
    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            UWBSceneCanvas(
                peerName: peerName,
                time: reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate,
                attitude: attitude,
                ownDevice: ownDevice,
                ownBend: ownBend,
                peerDevice: peerDevice,
                peerBend: peerBend,
                peerOffset: peerOffset,
                range: range,
                peerVisibility: distance == nil ? 0 : 1,
                directionVisibility: showsDirection ? 1 : 0
            )
            .animation(reduceMotion ? nil : .smooth(duration: 0.25), value: peerOffset)
            .animation(reduceMotion ? nil : .smooth, value: range)
            .animation(reduceMotion ? nil : .smooth, value: distance == nil)
            .animation(reduceMotion ? nil : .smooth, value: showsDirection)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel(peerName.isEmpty ? Text("This iPhone") : Text(peerName))
    }
}

#Preview("Direction") {
    UWBSceneView(
        peerName: "iPhone",
        distance: 2,
        direction: [0.5, 0.2, -0.84],
        range: 2
    )
}

#Preview("Distance only") {
    UWBSceneView(peerName: "iPhone", distance: 2, direction: nil, range: 2)
}

#Preview("Searching") {
    UWBSceneView(peerName: "", distance: nil, direction: nil, range: 2)
}

#Preview("Charging ports") {
    // Tops point down, so the bottom edges face the viewer
    let upsideDown = simd_quatd(angle: -.pi / 3, axis: [1, 0, 0])
    
    var attitude = SceneAttitude()
    attitude.update(own: upsideDown, peer: upsideDown)
    
    return UWBSceneView(
        peerName: "iPhone",
        distance: 2,
        direction: [0.5, 0.2, -0.84],
        range: 2,
        attitude: attitude,
        ownDevice: SceneDevice(.duoOpen, millimeters: 84.1, depth: 5.48)
    )
}
