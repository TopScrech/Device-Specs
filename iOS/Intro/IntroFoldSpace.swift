#if os(iOS)
import SwiftUI

/// Folds the left half of an unfolded device over the right one, while the device faces the user.
/// The display bends along a smooth curve between its flat halves.
/// Unlike the rest of the intro it has perspective, a half turning towards the user would only get narrower otherwise
struct IntroFoldSpace {
    /// Distance from the user in widths of a half
    private static let distance = 4.5
    
    /// Width of the curved part of an almost flat display
    private static let bendWidth: CGFloat = 0.4
    
    /// The curve gets tighter until the inner display can't be seen anymore
    private static let sharpAngle = 95 * Double.pi / 180
    private static let bendSteps = 24
    
    /// 0 is unfolded, pi is folded
    let angle: Double
    
    /// Moves the device along its width, so it stays in the middle of the screen
    let shift: CGFloat
    
    /// Thickness of a half
    let depth: CGFloat
    
    /// Cross-section of the display from the still half to the moving one
    let bend: [IntroFoldPoint]
    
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
        bend = Self.bend(around: model.size.width / 2, angle: angle)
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
    
    // MARK: - Flat part of the moving half
    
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
        let end = bend[bend.count - 1]
        let sine = sin(angle)
        let cosine = cos(angle)
        
        // Position and height above the display, both linear along the width: value = slope * x + offset
        let xOffset = end.position - end.x * cosine - depth * sine + shift
        let zOffset = end.height + end.x * sine - depth * cosine
        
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
    
    // MARK: - Whole device
    
    /// Bends a shape drawn on the unfolded device, at a depth below its display
    func bent(_ path: Path, depth: CGFloat = 0) -> Path {
        path.mapped(splitAt: bend.map(\.x)) {
            place($0, depth: depth)
        }
    }
    
    /// Places a point of the unfolded device
    func place(_ point: CGPoint, depth: CGFloat = 0) -> CGPoint {
        let section = section(at: point.x)
        let height = section.height - depth * cos(section.angle)
        let position = section.position - depth * sin(section.angle) + shift
        let flat = CGPoint(x: position, y: point.y).applying(front)
        let scale = Self.distance / (Self.distance - height)
        
        return CGPoint(
            x: viewpoint.x + (flat.x - viewpoint.x) * scale,
            y: viewpoint.y + (flat.y - viewpoint.y) * scale
        )
    }
    
    /// Places a narrow strip of the bend, which is close enough to flat
    func transform(from start: CGFloat, to end: CGFloat) -> CGAffineTransform {
        let middle = (start + end) / 2
        let top = place(CGPoint(x: middle, y: 0))
        let bottom = place(CGPoint(x: middle, y: size.height))
        let left = place(CGPoint(x: start, y: size.height / 2))
        let right = place(CGPoint(x: end, y: size.height / 2))
        
        let x = CGVector(dx: (right.x - left.x) / (end - start), dy: (right.y - left.y) / (end - start))
        let y = CGVector(dx: (bottom.x - top.x) / size.height, dy: (bottom.y - top.y) / size.height)
        
        return CGAffineTransform(a: x.dx, b: x.dy, c: y.dx, d: y.dy, tx: top.x - x.dx * middle, ty: top.y - x.dy * middle)
    }
    
    private func section(at x: CGFloat) -> IntroFoldPoint {
        let first = bend[0]
        let last = bend[bend.count - 1]
        
        if x >= first.x {
            return IntroFoldPoint(x: x, position: x, height: 0, angle: 0)
        }
        
        if x <= last.x {
            let distance = last.x - x
            
            return IntroFoldPoint(
                x: x,
                position: last.position - distance * cos(angle),
                height: last.height + distance * sin(angle),
                angle: angle
            )
        }
        
        let progress = (first.x - x) / (first.x - last.x) * CGFloat(bend.count - 1)
        let index = min(Int(progress), bend.count - 2)
        
        return bend[index].mixed(with: bend[index + 1], by: progress - CGFloat(index))
    }
    
    /// Follows the display from one flat half to the other, its angle eases in and out, so there is no edge on either side
    private static func bend(around hinge: CGFloat, angle: Double) -> [IntroFoldPoint] {
        let tightness = min(angle / sharpAngle, 1)
        let width = bendWidth * (1 - tightness * tightness * tightness)
        
        guard width > 0.001 else {
            return [IntroFoldPoint(x: hinge, position: hinge, height: 0, angle: angle)]
        }
        
        let step = width / CGFloat(bendSteps)
        let start = hinge + width / 2
        var points = [IntroFoldPoint(x: start, position: start, height: 0, angle: 0)]
        
        for index in 1...bendSteps {
            let previous = points[index - 1]
            let progress = Double(index) / Double(bendSteps)
            let next = angle * progress * progress * (3 - 2 * progress)
            let middle = (previous.angle + next) / 2
            
            points.append(IntroFoldPoint(
                x: start - step * CGFloat(index),
                position: previous.position - step * cos(middle),
                height: previous.height + step * sin(middle),
                angle: next
            ))
        }
        
        return points
    }
    
    private func turnsClockwise(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> Bool {
        (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x) > 0
    }
}
#endif
