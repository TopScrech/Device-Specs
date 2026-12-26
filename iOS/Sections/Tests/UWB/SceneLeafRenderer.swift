import SwiftUI
import simd

/// Draws one leaf of a device in the style of the intro
struct SceneLeafRenderer {
    let leaf: SceneLeaf
    let phone: ScenePhone
    let projection: TopDownProjection
    
    private let rotation: simd_quatd
    private let hinge: SIMD3<Double>
    
    init(leaf: SceneLeaf, phone: ScenePhone, projection: TopDownProjection) {
        self.leaf = leaf
        self.phone = phone
        self.projection = projection
        
        // Both halves turn towards the user around the surface of the display
        rotation = simd_quatd(angle: -leaf.side * phone.bend, axis: [0, 1, 0])
        hinge = [0, 0, phone.device.depth / 2]
    }
    
    /// Height of the middle of the leaf
    var height: Double {
        place([leaf.side * 0.5, 0, 0]).y
    }
    
    func draw(in context: GraphicsContext) {
        let backDepth = -phone.device.depth / 2
        let isScreenVisible = direction([0, 0, 1]).y > 0
        
        // Parts further from the viewer are drawn first
        if isScreenVisible {
            drawCamera(in: context)
        }
        
        drawButtons(in: context, facingViewer: false)
        drawBlock(leaf.body, in: context)
        drawButtons(in: context, facingViewer: true)
        drawPorts(in: context)
        
        if isScreenVisible {
            drawScreen(in: context, transform(phone.device.frontTransform, depth: -backDepth))
        } else {
            drawBack(in: context, transform(phone.device.backTransform, depth: backDepth))
            drawCamera(in: context)
            drawCameraSurface(in: context, backDepth: backDepth)
        }
    }
    
    func outline(of block: SceneBlock) -> Path {
        ConvexHull.path(around: block.points.map { projection.point(place($0)) })
    }
    
    // MARK: - Parts
    
    private func drawScreen(in context: GraphicsContext, _ transform: CGAffineTransform) {
        let screen = leaf.screen.applying(transform)
        let bounds = leaf.screen.boundingRect
        
        context.fill(screen, with: .color(phone.color))
        
        context.fill(
            screen,
            with: .linearGradient(
                Gradient(colors: [.white.opacity(0.35), .clear, .black.opacity(0.4)]),
                startPoint: CGPoint(x: bounds.midX, y: bounds.minY).applying(transform),
                endPoint: CGPoint(x: bounds.midX, y: bounds.maxY).applying(transform)
            )
        )
        
        if let cutout = phone.device.cutout {
            context.fill(cutout.applying(transform), with: .color(.black))
        }
        
        if let camera = leaf.underDisplayCamera {
            context.fill(camera.applying(transform), with: .color(.black))
        }
    }
    
    private func drawBack(in context: GraphicsContext, _ transform: CGAffineTransform) {
        let back = leaf.back.applying(transform)
        
        context.fill(back, with: .color(Color(white: 0.15)))
        // Tells the devices apart while their screens are hidden
        context.fill(back, with: .color(phone.color.opacity(0.35)))
        context.stroke(back, with: .color(.white.opacity(0.6)), lineWidth: 0.6)
        
        if let coverScreen = leaf.coverScreen {
            context.fill(coverScreen.applying(transform), with: .color(Color(white: 0.03)))
        }
    }
    
    private func drawButtons(in context: GraphicsContext, facingViewer: Bool) {
        for button in leaf.buttons where (direction(button.normal).y > 0) == facingViewer {
            context.fill(outline(of: button.block), with: .color(Color(white: 0.5)))
        }
    }
    
    private func drawPorts(in context: GraphicsContext) {
        for port in leaf.ports where direction(port.normal).y > 0 {
            let transform = projection.planeTransform(
                at: place(port.origin),
                x: direction(port.axis),
                y: direction([0, 0, 1])
            )
            
            if let opening = port.opening?.applying(transform) {
                context.fill(opening, with: .color(.black))
                context.stroke(opening, with: .color(.white.opacity(0.75)), lineWidth: 0.5)
            }
            
            for contact in port.contacts {
                context.fill(contact.applying(transform), with: .color(Color(white: 0.72)))
            }
        }
    }
    
    private func drawCamera(in context: GraphicsContext) {
        if let base = leaf.cameraBase {
            drawBlock(base, in: context)
        }
        
        for lens in leaf.lenses {
            drawBlock(lens, in: context)
        }
    }
    
    private func drawCameraSurface(in context: GraphicsContext, backDepth: Double) {
        let device = phone.device
        let base = transform(device.backTransform, depth: backDepth - leaf.cameraBaseHeight)
        let lens = transform(device.backTransform, depth: backDepth - leaf.lensHeight)
        
        for detail in leaf.cameraDetails {
            context.fill(detail.applying(base), with: .color(Color(white: 0.75)))
        }
        
        for glass in leaf.lensGlasses {
            let path = glass.applying(lens)
            let bounds = path.boundingRect
            
            context.fill(
                path,
                with: .linearGradient(
                    Gradient(colors: [Color(white: 0.4), .black, .black]),
                    startPoint: CGPoint(x: bounds.minX, y: bounds.minY),
                    endPoint: CGPoint(x: bounds.maxX, y: bounds.maxY)
                )
            )
        }
    }
    
    /// Dark block with a light outline, like in the intro
    private func drawBlock(_ block: SceneBlock, in context: GraphicsContext) {
        let outline = outline(of: block)
        
        context.fill(outline, with: .color(Color(white: 0.12)))
        context.stroke(outline, with: .color(Color(white: 0.75)), lineWidth: 0.8)
    }
    
    // MARK: - Space
    
    private func direction(_ vector: SIMD3<Double>) -> SIMD3<Double> {
        phone.orientation.act(rotation.act(vector))
    }
    
    private func place(_ point: SIMD3<Double>) -> SIMD3<Double> {
        phone.position + phone.orientation.act(rotation.act(point - hinge) + hinge)
    }
    
    /// Maps paths of the intro onto the screen at the given depth
    private func transform(_ transform: CGAffineTransform, depth: Double) -> CGAffineTransform {
        transform.concatenating(
            projection.planeTransform(
                at: place([0, 0, depth]),
                x: direction([1, 0, 0]),
                y: direction([0, 1, 0])
            )
        )
    }
}
