#if os(iOS)
import SwiftUI

/// Rotates the device between a front view and an exploded isometric view, then zooms into its display
struct IntroProjection {
    private static let contentRatio: CGFloat = 0.72
    
    /// Horizontal range shared by the drawing and its labels
    let contentRange: ClosedRange<CGFloat>
    
    /// Horizontal range of the exploded view itself
    let drawingRange: ClosedRange<CGFloat>
    
    /// Tablets and unfolded devices have space for larger labels
    let isLarge: Bool
    
    private var space: IntroSpace
    
    /// Points per unit along each side of the screen, before the device is tilted
    var unitScale: CGSize {
        space.scale
    }
    
    init(size: CGSize, stage: CGRect, model: IntroModel, pose: IntroPose) {
        var final = IntroPose()
        final.tilt = 1
        final.gap = 1
        final.bend = pose.bend
        
        let finalBounds = IntroSpace(model: model, pose: final, scale: CGSize(width: 1, height: 1)).bounds
        let front = Self.frontScale(in: size, model: model)
        
        let finalScale = min(
            stage.width * Self.contentRatio / finalBounds.width,
            stage.height / (finalBounds.height + 0.1)
        )
        
        let base = front + (finalScale - front) * pose.tilt
        
        // The display stretches slightly on the way to match the proportions of the real one
        let screen = Self.screenSize(in: size, model: model, zoom: pose.zoom)
        let frontScreen = Self.screenSize(in: size, model: model, zoom: 0)
        
        var space = IntroSpace(model: model, pose: pose, scale: CGSize(
            width: base * screen.width / frontScreen.width,
            height: base * screen.height / frontScreen.height
        ))
        
        let bounds = space.bounds
        let screenCenter = CGPoint(x: model.screen.midX, y: model.screen.midY).applying(space.transform(layer: 0, leaf: .whole))
        
        // The display is not always in the middle of the device, but it has to end up in the middle of the screen
        let content = CGPoint(
            x: bounds.midX + (screenCenter.x - bounds.midX) * pose.centering,
            y: bounds.midY + (screenCenter.y - bounds.midY) * pose.centering
        )
        
        space.origin = CGPoint(
            x: stage.midX + (size.width / 2 - stage.midX) * pose.centering - content.x,
            y: stage.midY + (size.height / 2 - stage.midY) * pose.centering - content.y
        )
        
        self.space = space
        
        isLarge = min(size.width, size.height) > 600
        
        let drawingWidth = finalBounds.width * finalScale
        drawingRange = stage.midX - drawingWidth / 2...stage.midX + drawingWidth / 2
        
        let contentWidth = min(stage.width, max(drawingWidth / Self.contentRatio, isLarge ? 640 : 340))
        contentRange = stage.midX - contentWidth / 2...stage.midX + contentWidth / 2
    }
    
    /// Size of the drawn display while the device faces the user
    private static func screenSize(in size: CGSize, model: IntroModel, zoom: Double) -> CGSize {
        let scale = frontScale(in: size, model: model)
        let width = scale * model.uprightScreenSize.width
        let height = scale * model.uprightScreenSize.height
        
        guard width > 0, height > 0 else {
            return CGSize(width: 1, height: 1)
        }
        
        // Growing by a constant ratio keeps the zoom speed even
        return CGSize(
            width: width * pow(size.width / width, zoom),
            height: height * pow(size.height / height, zoom)
        )
    }
    
    private static func frontScale(in size: CGSize, model: IntroModel) -> CGFloat {
        let upright = model.uprightSize
        
        return min(size.height * 0.62 / upright.height, size.width * 0.5 / upright.width)
    }
    
    // MARK: - Planes
    
    func transform(_ plane: IntroPlane, elevation: CGFloat = 0) -> CGAffineTransform {
        space.transform(layer: plane.layer, leaf: plane.leaf, elevation: elevation)
    }
    
    func transform(edge: IntroEdge, leaf: IntroLeafSide, height: CGFloat = 0) -> CGAffineTransform {
        space.transform(edge: edge, leaf: leaf, height: height)
    }
    
    func point(_ anchor: IntroAnchor, layer: Int) -> CGPoint {
        anchor.point.applying(transform(IntroPlane(layer: layer, leaf: anchor.leaf), elevation: anchor.elevation))
    }
    
    func center(of rect: CGRect, on plane: IntroPlane) -> CGPoint {
        CGPoint(x: rect.midX, y: rect.midY).applying(transform(plane))
    }
    
    /// Position of a label counted from the top of its layer, stretches with the height of the drawing
    func labelY(_ offset: CGFloat, layer: Int) -> CGFloat {
        space.layerTop(layer) + offset * space.spread * space.verticalScale
    }
    
    /// Whether the upper side of a layer faces the user, false once the back housing is flipped
    func showsTop(_ plane: IntroPlane) -> Bool {
        space.facesUser(layer: plane.layer, leaf: plane.leaf)
    }
    
    func shows(_ edge: IntroEdge, leaf: IntroLeafSide) -> Bool {
        space.facesUser(edge: edge, leaf: leaf)
    }
}
#endif
