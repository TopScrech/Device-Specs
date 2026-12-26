import SwiftUI

/// Gives icons of different widths the same space, so the titles line up
struct CameraFeatureLabelStyle: LabelStyle {
    @ScaledMetric private var iconWidth = 24.0
    
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.icon
                .frame(width: iconWidth)
            
            configuration.title
        }
    }
}
