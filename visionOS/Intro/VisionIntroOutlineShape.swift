import SwiftUI

/// Silhouette of the headset, centred in the available space
struct VisionIntroOutlineShape: Shape {
    /// Width of the headset in points
    let width: Double
    
    /// Stays behind the solid part of the frame from any viewing angle
    private static let contour = VisionIntroBlueprint.outline.inset(by: 0.036).points
    
    nonisolated func path(in rect: CGRect) -> Path {
        MainActor.assumeIsolated {
            var path = Path()
            
            path.addLines(Self.contour.map {
                CGPoint(x: rect.midX + Double($0.x) * width, y: rect.midY - Double($0.y) * width)
            })
            path.closeSubpath()
            
            return path
        }
    }
}
