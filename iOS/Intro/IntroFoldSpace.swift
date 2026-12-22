#if os(iOS)
import SwiftUI

/// Folds the left half of an unfolded device over the right one, while the device faces the user.
/// Unlike the rest of the intro it has perspective, a half turning towards the user would only get narrower otherwise
struct IntroFoldSpace {
    /// Distance from the user in widths of a half
    private static let distance = 4.5
    
    /// 0 is unfolded, pi is folded
    let angle: Double
    
    /// Moves the device along its width, so it stays in the middle of the screen
    let shift: CGFloat
    
    /// Thickness of a half
    let depth: CGFloat
    
    private let size: CGSize
    private let front: CGAffineTransform
    private let viewpoint: CGPoint
    
    /// `front` places the unfolded device on the screen
    init(model: IntroModel, fold: Double, front: CGAffineTransform) {
        angle = .pi * fold
        size = model.size
        depth = 0.1 * model.depthScale
        shift = -model.size.width / 4 * (1 - cos(angle)) / 2
        viewpoint = CGPoint(x: model.size.width / 2, y: model.size.height / 2).applying(front)
        self.front = front
    }
    
    /// Position of the half that stays in place
    var stillTransform: CGAffineTransform {
        CGAffineTransform(translationX: shift, y: 0).concatenating(front)
    }
    
    /// Whether the outer side of the moving half is visible
    var showsBack: Bool {
        let near = CGPoint(x: size.width / 2, y: 0).applying(displayProjection)
        let far = CGPoint(x: 0, y: 0).applying(displayProjection)
        let below = CGPoint(x: size.width / 2, y: size.height).applying(displayProjection)
        
        return turnsClockwise(near, far, below) != turnsClockwise(
            CGPoint(x: size.width / 2, y: 0).applying(front),
            CGPoint.zero.applying(front),
            CGPoint(x: size.width / 2, y: size.height).applying(front)
        )
    }
    
    /// Places the display side of the moving half
    var displayProjection: ProjectionTransform {
        projection(depth: 0)
    }
    
    /// Places the outer side of the moving half, which is drawn as seen from behind
    var backProjection: ProjectionTransform {
        let mirror = CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: size.width, ty: 0)
        
        return ProjectionTransform(mirror).concatenating(projection(depth: depth))
    }
    
    /// Places a plane of the moving half, at a depth below its display
    func projection(depth: CGFloat) -> ProjectionTransform {
        let hinge = size.width / 2
        let sine = sin(angle)
        let cosine = cos(angle)
        
        // Position and height above the display, both linear along the width: value = slope * x + offset
        let xOffset = hinge - hinge * cosine - depth * sine + shift
        let zOffset = hinge * sine - depth * cosine
        
        // Everything is scaled around the viewpoint by distance / (distance - z)
        let perspective = CGPoint(x: sine / Self.distance, y: 1 - zOffset / Self.distance)
        
        let origin = CGPoint(
            x: front.a * xOffset + front.tx - viewpoint.x,
            y: front.b * xOffset + front.ty - viewpoint.y
        )
        
        var result = ProjectionTransform()
        result.m13 = perspective.x
        result.m23 = 0
        result.m33 = perspective.y
        result.m11 = front.a * cosine + viewpoint.x * result.m13
        result.m12 = front.b * cosine + viewpoint.y * result.m13
        result.m21 = front.c
        result.m22 = front.d
        result.m31 = origin.x + viewpoint.x * result.m33
        result.m32 = origin.y + viewpoint.y * result.m33
        
        return result
    }
    
    private func turnsClockwise(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> Bool {
        (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x) > 0
    }
}
#endif
