import SwiftUI

/// Focus square with the sun that moves together with the exposure
struct CameraFocusView: View {
    let exposureBias: Double
    
    @State private var isShrunk = false
    
    var body: some View {
        Rectangle()
            .stroke(.yellow, lineWidth: 1)
            .frame(width: 76, height: 76)
            .scaleEffect(isShrunk ? 1 : 1.5)
            .overlay {
                Image(systemName: "sun.max.fill")
                    .foregroundStyle(.yellow)
                    .offset(x: 54, y: exposureBias * -30)
            }
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(.easeOut(duration: 0.25)) {
                    isShrunk = true
                }
            }
    }
}
