import SwiftUI

/// Covers the Home view, which shows up inside the headset once its displays turn on
struct VisionIntroBackdropView: View {
    @Environment(VisionIntroVM.self) private var vm
    @Environment(\.physicalMetrics) private var metrics
    
    var body: some View {
        let pose = vm.pose
        
        Color.black
            .overlay {
                VisionIntroOutlineShape(width: metrics.convert(pose.width * vm.fit, from: .meters))
                    .fill(.black.opacity(pose.screenOn))
                    .blendMode(.destinationOut)
            }
            .compositingGroup()
            .opacity(pose.presence)
            .ignoresSafeArea()
    }
}
