#if os(iOS)
import SwiftUI
import simd

/// Places the layers of a device in space and projects them on the screen.
/// Elevations are measured on the tilted drawing, so they are already shortened by its pitch
struct IntroSpace {
    static let maxRotation = 28 * Double.pi / 180
    static let maxPitch = acos(0.55)
    
    /// Distance between the planes of an assembled device
    private static let assembledOffset: CGFloat = 0.035
    private static let displayDistance: CGFloat = 0.912
    private static let backDistance: CGFloat = 1.017
    
    let model: IntroModel
    let pose: IntroPose
    let scale: CGSize
    var origin = CGPoint.zero
    
    /// Height of a flat layer on the tilted drawing, compared to an iPhone 18 Pro Max
    let spread: CGFloat
    
    private let ex: CGVector
    private let ey: CGVector
    private let rotation: Double
    private let pitch: Double
    private let layerOffsets: [CGFloat]
    
    /// Points per unit of elevation
    let verticalScale: CGFloat
    
    init(model: IntroModel, pose: IntroPose, scale: CGSize) {
        self.model = model
        self.pose = pose
        self.scale = scale
        
        // Rotated in its plane, then pitched away from the user
        rotation = Self.maxRotation * pose.tilt
        pitch = Self.maxPitch * pose.tilt
        
        ex = CGVector(dx: cos(rotation) * scale.width, dy: sin(rotation) * cos(pitch) * scale.width)
        ey = CGVector(dx: -sin(rotation) * scale.height, dy: cos(rotation) * cos(pitch) * scale.height)
        verticalScale = sin(pitch) / sin(Self.maxPitch) * scale.width
        
        let upright = model.uprightSize
        
        let layerHeight = (upright.width * sin(Self.maxRotation) + upright.height * cos(Self.maxRotation)) * cos(Self.maxPitch)
        spread = layerHeight / 1.278
        
        let assembled = Self.assembledOffset * model.depthScale
        let internals = assembled + Self.displayDistance * layerHeight * pose.gap
        layerOffsets = [0, internals, internals + Self.backDistance * layerHeight * pose.gap]
    }
    
    // MARK: - Placement
    
    /// Position relative to the center of the device
    private func place(_ point: CGPoint, elevation: CGFloat, layer: Int, leaf: IntroLeafSide, flip: Double) -> SIMD3<Double> {
        let isBack = layer == 2
        
        // Raised parts of the internals sink as the device closes around them
        let relief = layer == 1 && elevation > 0 ? min(pose.gap / 0.3, 1) : 1
        
        var x = point.x - model.size.width / 2
        var y = point.y - model.size.height / 2
        var z = elevation * relief * model.depthScale / sin(Self.maxPitch)
        
        // Halves of a foldable rise towards the user, the back is mirrored
        let bend = model.bend * pose.bend
        
        if bend > 0, leaf != .whole {
            let direction = isBack ? -1.0 : 1.0
            let side = leaf.sign * direction
            let distance = x * side
            
            x = x * cos(bend) - side * direction * z * sin(bend)
            z = z * cos(bend) + direction * distance * sin(bend)
        }
        
        let turn = Double(model.quarterTurns) * .pi / 2 * (isBack ? -1 : 1)
        (x, y) = (x * cos(turn) - y * sin(turn), x * sin(turn) + y * cos(turn))
        
        guard isBack else {
            return SIMD3(x, y, z)
        }
        
        // Only the back housing flips, around an axis running along its middle
        let axis = -IntroHousing.depth / 2 * model.depthScale / sin(Self.maxPitch)
        let height = z - axis
        
        (x, z) = (x * cos(flip) + height * sin(flip), axis - x * sin(flip) + height * cos(flip))
        
        return SIMD3(x, y, z)
    }
    
    private func project(_ position: SIMD3<Double>, layer: Int) -> CGPoint {
        let lift = layerOffsets[layer] - position.z * sin(Self.maxPitch)
        
        return CGPoint(
            x: origin.x + ex.dx * position.x + ey.dx * position.y,
            y: origin.y + ex.dy * position.x + ey.dy * position.y + lift * verticalScale
        )
    }
    
    /// Positive if a direction points towards the user
    private func depth(_ direction: SIMD3<Double>) -> Double {
        (direction.x * sin(rotation) + direction.y * cos(rotation)) * sin(pitch) + direction.z * cos(pitch)
    }
    
    // MARK: - Planes
    
    func transform(layer: Int, leaf: IntroLeafSide, elevation: CGFloat = 0) -> CGAffineTransform {
        let flip = Double.pi * pose.backFlip
        
        let place = { (x: CGFloat, y: CGFloat) in
            project(place(CGPoint(x: x, y: y), elevation: elevation, layer: layer, leaf: leaf, flip: flip), layer: layer)
        }
        
        return Self.transform(from: place)
    }
    
    /// x goes along the edge, y is the elevation
    func transform(edge: IntroEdge, leaf: IntroLeafSide, height: CGFloat) -> CGAffineTransform {
        let flip = Double.pi * pose.backFlip
        
        let place = { (x: CGFloat, y: CGFloat) in
            let point = edge.point(along: x, height: height, in: model.size)
            
            return project(place(point, elevation: y, layer: 2, leaf: leaf, flip: flip), layer: 2)
        }
        
        return Self.transform(from: place)
    }
    
    private static func transform(from place: (CGFloat, CGFloat) -> CGPoint) -> CGAffineTransform {
        let origin = place(0, 0)
        let x = place(1, 0)
        let y = place(0, 1)
        
        return CGAffineTransform(
            a: x.x - origin.x,
            b: x.y - origin.y,
            c: y.x - origin.x,
            d: y.y - origin.y,
            tx: origin.x,
            ty: origin.y
        )
    }
    
    func facesUser(layer: Int, leaf: IntroLeafSide) -> Bool {
        let flip = Double.pi * pose.backFlip
        let top = place(.zero, elevation: 0, layer: layer, leaf: leaf, flip: flip)
        let bottom = place(.zero, elevation: -1, layer: layer, leaf: leaf, flip: flip)
        
        return depth(top - bottom) >= 0
    }
    
    func facesUser(edge: IntroEdge, leaf: IntroLeafSide) -> Bool {
        let flip = Double.pi * pose.backFlip
        let inner = place(edge.point(along: 0, height: 0, in: model.size), elevation: 0, layer: 2, leaf: leaf, flip: flip)
        let outer = place(edge.point(along: 0, height: 1, in: model.size), elevation: 0, layer: 2, leaf: leaf, flip: flip)
        
        return depth(outer - inner) > 0.0001
    }
    
    // MARK: - Bounds
    
    /// Area covered by all layers, the flip is ignored to keep the device in place
    var bounds: CGRect {
        (0..<3).map(bounds).reduce(.null) { $0.union($1) }
    }
    
    func layerTop(_ layer: Int) -> CGFloat {
        bounds(of: layer).minY
    }
    
    private func bounds(of layer: Int) -> CGRect {
        let width = model.size.width
        let height = model.size.height
        
        let corners = model.leaves.flatMap { leaf in
            let range: [CGFloat] = switch leaf.side {
            case .whole: [0, width]
            case .left: layer == 2 ? [width / 2, width] : [0, width / 2]
            case .right: layer == 2 ? [0, width / 2] : [width / 2, width]
            }
            
            return range.flatMap { x in
                [0, height].map { y in
                    project(place(CGPoint(x: x, y: y), elevation: 0, layer: layer, leaf: leaf.side, flip: 0), layer: layer)
                }
            }
        }
        
        let xs = corners.map(\.x)
        let ys = corners.map(\.y)
        
        guard let minX = xs.min(), let maxX = xs.max(), let minY = ys.min(), let maxY = ys.max() else {
            return .null
        }
        
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }
}
#endif
