import SwiftUI

/// Looks straight down at the scene (x right, y up, z towards the user), so ahead is up on the screen
struct TopDownProjection {
    let origin: CGPoint
    let scale: Double
    
    func point(_ position: SIMD3<Double>) -> CGPoint {
        CGPoint(x: origin.x + position.x * scale, y: origin.y + position.z * scale)
    }
    
    func circle(around position: SIMD3<Double>, radius: Double) -> Path {
        let center = point(position)
        let size = radius * scale
        
        return Path(ellipseIn: CGRect(x: center.x - size, y: center.y - size, width: size * 2, height: size * 2))
    }
    
    /// Maps flat paths onto a plane, the axes are the directions of x and y
    func planeTransform(
        at position: SIMD3<Double>,
        x: SIMD3<Double>,
        y: SIMD3<Double>
    ) -> CGAffineTransform {
        let point = point(position)
        
        return CGAffineTransform(
            a: x.x * scale,
            b: x.z * scale,
            c: y.x * scale,
            d: y.z * scale,
            tx: point.x,
            ty: point.y
        )
    }
}
