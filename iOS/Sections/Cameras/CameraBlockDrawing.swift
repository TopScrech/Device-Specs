import SwiftUI

/// Cameras of a device as drawn in the intro, large enough to fill a card
struct CameraBlockDrawing {
    private let model: IntroModel
    private let position: CameraPosition
    private let plane: IntroPlane
    private let pose: IntroPose
    
    init(_ model: IntroModel, position: CameraPosition) {
        self.model = model
        self.position = position
        plane = IntroPlane(layer: position == .back ? 2 : 0, leaf: .whole)
        
        var pose = IntroPose()
        pose.tilt = 1
        pose.bend = 0
        
        // From the front, the back housing lies under the display with its cameras facing down
        pose.backFlip = position == .back ? 0 : 1
        self.pose = pose
    }
    
    func draw(_ context: inout GraphicsContext, size: CGSize) {
        guard size.width > 0, size.height > 0, let area = position == .back ? backArea : frontArea else {
            return
        }
        
        // The drawing grows evenly with its stage, so one measurement is enough to find the right size
        let reference = area.applying(projection(stage: 1000, size: size).transform(plane)).boundingRect
        let scale = min(size.width / reference.width, size.height / reference.height)
        let projection = projection(stage: 1000 * scale, size: size)
        let bounds = area.applying(projection.transform(plane)).boundingRect
        
        context.translateBy(x: size.width / 2 - bounds.midX, y: size.height / 2 - bounds.midY)
        
        let renderer = IntroDeviceRenderer(
            model: model,
            projection: projection,
            batteryCharge: 0,
            batteryTint: .white,
            chipName: nil,
            glow: { _ in 0 }
        )
        
        renderer.drawBack(&context, opacity: 1, buttonOpacity: 1)
        
        if position == .front {
            renderer.drawDisplay(&context, progress: 1, home: nil, screenOn: 0, pose: pose)
            drawFrontCamera(&context, transform: projection.transform(plane))
        }
    }
    
    /// Same glass as the rear lenses, but level with the display
    private func drawFrontCamera(_ context: inout GraphicsContext, transform: CGAffineTransform) {
        let lens = model.frontCamera
        let glass = IntroShape.circle(lens.center, lens.radius).applying(transform)
        let bounds = glass.boundingRect
        
        context.fill(glass, with: .linearGradient(
            Gradient(colors: [Color(white: 0.3), .black, .black]),
            startPoint: CGPoint(x: bounds.minX, y: bounds.minY),
            endPoint: CGPoint(x: bounds.maxX, y: bounds.maxY)
        ))
        
        context.stroke(glass, with: .color(.white.opacity(0.85)), lineWidth: 1)
        
        let pupil = IntroShape.circle(lens.center, lens.radius * 0.45).applying(transform)
        context.stroke(pupil, with: .color(.white.opacity(0.4)), lineWidth: 0.8)
    }
    
    /// Front camera together with its cutout, wide enough to show the top of a phone
    private var frontArea: Path? {
        let lens = model.frontCamera
        let camera = IntroShape.circle(lens.center, lens.radius).boundingRect
        let bounds = model.cutout.map { camera.union($0.boundingRect) } ?? camera
        
        return Path(Self.padded(bounds, minimum: CGSize(width: lens.radius * 36, height: lens.radius * 16), margin: lens.radius))
    }
    
    /// Keeps a single small lens from filling the whole card
    private static func padded(_ bounds: CGRect, minimum: CGSize, margin: CGFloat) -> CGRect {
        let extraWidth = max(0, minimum.width - bounds.width) / 2
        let extraHeight = max(0, minimum.height - bounds.height) / 2
        
        return bounds.insetBy(dx: -extraWidth - margin, dy: -extraHeight - margin)
    }
    
    /// Camera block with some space around it
    private var backArea: Path? {
        guard let camera = model.leaves.first?.housing.camera, let lens = camera.lenses.first else {
            return nil
        }
        
        var bounds = camera.base?.boundingRect ?? .null
        
        for lens in camera.lenses {
            bounds = bounds.union(IntroShape.circle(lens.center, lens.radius).boundingRect)
        }
        
        for detail in camera.details {
            bounds = bounds.union(detail.boundingRect)
        }
        
        return Path(Self.padded(bounds, minimum: CGSize(width: lens.radius * 5, height: lens.radius * 5), margin: lens.radius * 0.4))
    }
    
    private func projection(stage side: CGFloat, size: CGSize) -> IntroProjection {
        IntroProjection(
            size: size,
            stage: CGRect(x: 0, y: 0, width: side, height: side),
            model: model,
            pose: pose
        )
    }
}
