import SwiftUI

/// Invisible view that turns the readings to match the display and the orientation the app is shown in
///
/// The inner display of the iPhone Duo is turned compared to the hardware axes, which follow the outer one
struct SensorBodyView: UIViewRepresentable {
    @Environment(OrientationVM.self) private var orientation
    @Environment(LocationVM.self) private var location
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        
        orientation.follow(view)
        location.follow(view)
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {}
}
