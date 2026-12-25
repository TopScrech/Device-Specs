import SwiftUI
import simd

/// Small version of a device from the intro, without its internals
///
/// Everything is measured in scene units around the center of the device (x right, y up, z out of the screen)
struct SceneDevice {
    private static let unitsPerMillimeter = 0.012
    
    let leaves: [SceneLeaf]
    let cutout: Path?
    let depth: Double
    
    /// Turns the paths of the intro, which start at the top left corner, into scene units
    let frontTransform: CGAffineTransform
    let backTransform: CGAffineTransform
    
    /// - Parameters:
    ///   - millimeters: Real width of one unit of the model
    ///   - depth: Real thickness in millimeters
    init(_ model: IntroModel, millimeters: Double, depth: Double) {
        let scale = millimeters * Self.unitsPerMillimeter
        let width = Double(model.size.width) * scale
        let height = Double(model.size.height) * scale
        
        let thickness = depth * Self.unitsPerMillimeter
        let front = CGAffineTransform(a: scale, b: 0, c: 0, d: -scale, tx: -width / 2, ty: height / 2)
        
        // Mirrored, as the back is drawn the way it is seen from behind
        let back = CGAffineTransform(a: -scale, b: 0, c: 0, d: -scale, tx: width / 2, ty: height / 2)
        
        // Undoes the perspective of the intro, which shortens everything that sticks out of the back
        let elevationScale = Double(model.depthScale) / sin(IntroSpace.maxPitch) * scale
        
        self.depth = thickness
        cutout = model.cutout
        frontTransform = front
        backTransform = back
        
        leaves = model.leaves.map {
            SceneLeaf(
                $0,
                model: model,
                front: front,
                back: back,
                depth: thickness,
                elevationScale: elevationScale
            )
        }
    }
}
