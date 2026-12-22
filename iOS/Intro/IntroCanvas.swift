#if os(iOS)
import SwiftUI

/// Full-screen drawing of the phone, its display shows the Home view once it turns on
struct IntroCanvas: View, Animatable {
    let time: Double
    var outroTime: Double
    let home: IntroHomeSnapshot?
    let stage: CGRect
    let callouts: [IntroCallout]
    let chipName: String?
    let batteryLevel: Double
    let batteryTint: Color
    
    var animatableData: Double {
        get { outroTime }
        set { outroTime = newValue }
    }
    
    var body: some View {
        Canvas { canvas, size in
            let renderer = IntroRenderer(
                time: time,
                pose: IntroTimeline.pose(at: time, outroTime: outroTime),
                home: home,
                stage: stage,
                callouts: callouts,
                chipName: chipName,
                batteryLevel: batteryLevel,
                batteryTint: batteryTint
            )
            
            renderer.draw(&canvas, size: size)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: outroTime >= IntroTimeline.flipEnd)
        .sensoryFeedback(.impact(weight: .medium), trigger: outroTime >= IntroTimeline.mergeEnd)
    }
}
#endif
