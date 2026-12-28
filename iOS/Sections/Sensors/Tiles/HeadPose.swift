import CoreGraphics
import simd

/// Rotation of a head seen from the front and mirrored, so that turning to the right moves the face to the right
///
/// The axes follow the headphones: X points to the right ear, Y to the front and Z to the top of the head
nonisolated struct HeadPose {
    /// The base of the head, which stays in place while the rest of it turns
    private static let pivot = SIMD3(0, 0, -0.7)
    
    private let rotation: simd_quatd
    
    /// - Parameters: Angles in degrees, in the order Core Motion applies them
    init(roll: Double, pitch: Double, yaw: Double) {
        rotation = simd_quatd(angle: yaw * .pi / 180, axis: [0, 0, 1])
        * simd_quatd(angle: pitch * .pi / 180, axis: [1, 0, 0])
        * simd_quatd(angle: roll * .pi / 180, axis: [0, 1, 0])
    }
    
    /// How much a direction points at the viewer, negative when it points away
    func depth(_ direction: SIMD3<Double>) -> Double {
        rotation.act(direction).y
    }
    
    func project(_ point: SIMD3<Double>) -> CGPoint {
        let turned = rotation.act(point - Self.pivot) + Self.pivot
        
        return CGPoint(x: turned.x, y: -turned.z)
    }
    
    /// Outline of an ellipsoid whose axes follow the ones of the head
    func outline(center: SIMD3<Double>, radii: SIMD3<Double>) -> [CGPoint] {
        let middle = project(center)
        
        // Rows of the rotation for the horizontal and the vertical axis of the display
        let horizontal = rotation.inverse.act([1, 0, 0]) * radii
        let vertical = rotation.inverse.act([0, 0, -1]) * radii
        
        // The farthest point of an ellipsoid in each direction of the display
        return stride(from: 0.0, to: 2 * .pi, by: .pi / 24).map { angle in
            let farthest = simd_normalize(horizontal * cos(angle) + vertical * sin(angle))
            
            return CGPoint(
                x: middle.x + simd_dot(horizontal, farthest),
                y: middle.y + simd_dot(vertical, farthest)
            )
        }
    }
}
