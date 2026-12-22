#if os(iOS)
import SwiftUI

/// Rotates the phone between a front view and an exploded isometric view, then zooms into its display
struct IntroProjection {
    private static let maxRotation = 28 * Double.pi / 180
    private static let maxPitch = acos(0.55)
    
    /// Distance between the planes of an assembled phone, in phone units
    private static let assembledOffset: CGFloat = 0.035
    private static let displayDistance: CGFloat = 1.165
    private static let backDistance: CGFloat = 1.3
    private static let bottomMargin: CGFloat = 0.1
    private static let contentRatio: CGFloat = 0.72
    
    /// Horizontal range shared by the drawing and its labels
    let contentRange: ClosedRange<CGFloat>
    
    /// Points per phone unit along each side of the phone, before it is tilted
    let unitScale: CGSize
    
    private let scale: CGFloat
    private let lift: CGFloat
    private let ex: CGVector
    private let ey: CGVector
    private let origin: CGPoint
    private let layerOffsets: [CGFloat]
    private let reliefs: [CGFloat]
    private let flip: CGFloat
    
    init(size: CGSize, stage: CGRect, pose: IntroPose) {
        let height = IntroBlueprint.height
        let tilt = CGFloat(pose.tilt)
        
        let (finalEx, finalEy) = Self.axes(tilt: 1)
        let finalWidth = finalEx.dx - finalEy.dx * height
        let finalOffset = Self.assembledOffset + Self.displayDistance + Self.backDistance
        let finalHeight = finalEx.dy + finalEy.dy * height + finalOffset + Self.bottomMargin
        
        let frontScale = Self.frontScale(in: size)
        let finalScale = min(stage.width * Self.contentRatio / finalWidth, stage.height / finalHeight)
        let scale = frontScale + (finalScale - frontScale) * tilt
        
        // The display stretches slightly on the way to match the proportions of the real one
        let screen = Self.screenSize(in: size, zoom: pose.zoom)
        let frontScreen = Self.screenSize(in: size, zoom: 0)
        let scaleX = scale * screen.width / frontScreen.width
        let scaleY = scale * screen.height / frontScreen.height
        
        let (unitEx, unitEy) = Self.axes(tilt: pose.tilt)
        let ex = CGVector(dx: unitEx.dx * scaleX, dy: unitEx.dy * scaleX)
        let ey = CGVector(dx: unitEy.dx * scaleY, dy: unitEy.dy * scaleY)
        
        let internals = Self.assembledOffset + Self.displayDistance * pose.gap
        let back = internals + Self.backDistance * pose.gap
        let lift = sin(Self.maxPitch * tilt) / sin(Self.maxPitch)
        
        self.scale = scale
        unitScale = CGSize(width: scaleX, height: scaleY)
        self.lift = lift
        self.ex = ex
        self.ey = ey
        layerOffsets = [0, internals, back]
        
        flip = .pi * pose.backFlip
        
        // Raised parts of the internals sink as the phone closes around them
        reliefs = [1, min(pose.gap / 0.3, 1), 1]
        
        let width = ex.dx - ey.dx * height
        let stackHeight = ex.dy + ey.dy * height + (back + Self.bottomMargin) * lift * scale
        
        let center = CGPoint(
            x: stage.midX + (size.width / 2 - stage.midX) * pose.centering,
            y: stage.midY + (size.height / 2 - stage.midY) * pose.centering
        )
        
        origin = CGPoint(
            x: center.x - width / 2 - ey.dx * height,
            y: center.y - stackHeight / 2
        )
        
        let contentWidth = min(stage.width, max(finalWidth * finalScale / Self.contentRatio, 340))
        contentRange = stage.midX - contentWidth / 2...stage.midX + contentWidth / 2
    }
    
    /// Size of the drawn display while the phone faces the user
    nonisolated static func screenSize(in size: CGSize, zoom: Double) -> CGSize {
        let scale = frontScale(in: size)
        let inset = IntroBlueprint.screenInset * 2
        let width = scale * (1 - inset)
        let height = scale * (IntroBlueprint.height - inset)
        
        guard width > 0, height > 0 else {
            return CGSize(width: 1, height: 1)
        }
        
        // Growing by a constant ratio keeps the zoom speed even
        return CGSize(
            width: width * pow(size.width / width, zoom),
            height: height * pow(size.height / height, zoom)
        )
    }
    
    /// Corner of the drawn display in phone units, ends up matching the real one
    static func screenCorner(in size: CGSize, zoom: Double, displayRadius: CGFloat) -> CGFloat {
        let inset = IntroBlueprint.screenInset * 2
        let finalScale = max(size.width / (1 - inset), size.height / (IntroBlueprint.height - inset))
        
        guard finalScale > 0 else {
            return IntroBlueprint.screenCorner
        }
        
        return IntroBlueprint.screenCorner + (displayRadius / finalScale - IntroBlueprint.screenCorner) * zoom
    }
    
    private nonisolated static func frontScale(in size: CGSize) -> CGFloat {
        min(size.height * 0.62 / IntroBlueprint.height, size.width * 0.5)
    }
    
    /// Orthographic projection of a phone rotated in its plane, then pitched away from the user
    private static func axes(tilt: Double) -> (CGVector, CGVector) {
        let rotation = maxRotation * tilt
        let squash = cos(maxPitch * tilt)
        
        return (
            CGVector(dx: cos(rotation), dy: sin(rotation) * squash),
            CGVector(dx: -sin(rotation), dy: cos(rotation) * squash)
        )
    }
    
    func transform(layer: Int, elevation: CGFloat = 0) -> CGAffineTransform {
        // Only the back housing flips, around the axis running along its middle
        let angle = layer == 2 ? flip : 0
        let axis = -IntroBlueprint.housingDepth / 2
        let height = elevation * (elevation > 0 ? reliefs[layer] : 1) - axis
        
        let x = 0.5 - 0.5 * cos(angle) + height / sin(Self.maxPitch) * sin(angle)
        let z = axis + 0.5 * sin(angle) * sin(Self.maxPitch) + height * cos(angle)
        
        return CGAffineTransform(
            a: ex.dx * cos(angle),
            b: ex.dy * cos(angle) + sin(angle) * sin(Self.maxPitch) * scale * lift,
            c: ey.dx,
            d: ey.dy,
            tx: origin.x + ex.dx * x,
            ty: labelY(0, layer: layer) + ex.dy * x - z * scale * lift
        )
    }
    
    /// Plane parallel to an edge of the back housing: x goes along the length of the phone, y is the elevation
    func transform(side: IntroButtonSide, height: CGFloat = 0) -> CGAffineTransform {
        let top = transform(layer: 2)
        let bottom = transform(layer: 2, elevation: -1)
        let origin = CGPoint(x: side.x + side.outward * height, y: 0).applying(top)
        
        return CGAffineTransform(
            a: top.c,
            b: top.d,
            c: top.tx - bottom.tx,
            d: top.ty - bottom.ty,
            tx: origin.x,
            ty: origin.y
        )
    }
    
    func point(_ point: CGPoint, layer: Int, elevation: CGFloat) -> CGPoint {
        point.applying(transform(layer: layer, elevation: elevation))
    }
    
    func labelY(_ offset: CGFloat, layer: Int) -> CGFloat {
        origin.y + (layerOffsets[layer] + offset) * scale * lift
    }
    
    /// Whether the upper side of a layer faces the user, false once the back housing is flipped
    func showsTop(layer: Int) -> Bool {
        let transform = transform(layer: layer)
        
        return transform.a * transform.d - transform.b * transform.c >= 0
    }
    
    /// Whether an edge of the back housing faces the user
    func shows(_ side: IntroButtonSide) -> Bool {
        let top = transform(layer: 2)
        let bottom = transform(layer: 2, elevation: -IntroBlueprint.housingDepth)
        let facing = top.c * (top.ty - bottom.ty) - top.d * (top.tx - bottom.tx)
        
        return side == .volume ? facing > 0 : facing < 0
    }
}
#endif
