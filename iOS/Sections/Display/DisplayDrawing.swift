import SwiftUI
import Device

/// Front of a device as drawn in the intro, with dimension lines around its display
struct DisplayDrawing {
    private static let margin = 20.0
    private static let lineGap = 14.0
    private static let labelGap = 8.0
    private static let capLength = 8.0
    
    private let model: IntroModel
    private let display: DeviceDisplay?
    
    init(_ model: IntroModel, display: DeviceDisplay?) {
        self.model = model
        self.display = display
    }
    
    func draw(_ context: inout GraphicsContext, size: CGSize) {
        let widthLabel = display.map { label("\(pixels(of: $0).width) px", in: context) }
        let heightLabel = display.map { label("\(pixels(of: $0).height) px", in: context) }
        
        let limit = CGSize(width: size.width / 3, height: size.height / 3)
        let widthLabelSize = widthLabel?.measure(in: limit) ?? .zero
        let heightLabelSize = heightLabel?.measure(in: limit) ?? .zero
        
        // Equal space on both sides keeps the device in the middle of the card
        let side = Self.margin + Self.lineGap + Self.labelGap + heightLabelSize.width
        let bottom = Self.margin + Self.lineGap + Self.labelGap + widthLabelSize.height
        
        let area = CGRect(
            x: side,
            y: Self.margin,
            width: size.width - side * 2,
            height: size.height - Self.margin - bottom
        )
        
        guard area.width > 0, area.height > 0 else {
            return
        }
        
        let projection = projection(in: area)
        let transform = projection.transform(IntroPlane(layer: 0, leaf: .whole))
        drawDevice(&context, projection: projection)
        
        guard let display, let widthLabel, let heightLabel else {
            return
        }
        
        let body = model.body.applying(transform).boundingRect
        let screen = model.screen.applying(transform)
        
        drawDiagonal(context, display, on: screen)
        
        let bottomLine = body.maxY + Self.lineGap
        drawDimension(context, from: CGPoint(x: screen.minX, y: bottomLine), to: CGPoint(x: screen.maxX, y: bottomLine))
        context.draw(widthLabel, at: CGPoint(x: screen.midX, y: bottomLine + Self.labelGap), anchor: .top)
        
        let sideLine = body.maxX + Self.lineGap
        drawDimension(context, from: CGPoint(x: sideLine, y: screen.minY), to: CGPoint(x: sideLine, y: screen.maxY))
        context.draw(heightLabel, at: CGPoint(x: sideLine + Self.labelGap, y: screen.midY), anchor: .leading)
    }
    
    private func label(_ text: String, in context: GraphicsContext) -> GraphicsContext.ResolvedText {
        context.resolve(
            Text(verbatim: text)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.white.opacity(0.7))
        )
    }
    
    /// Turned the same way as the drawing
    private func pixels(of display: DeviceDisplay) -> (width: Int, height: Int) {
        let resolution = display.resolution
        let short = min(resolution.width, resolution.height)
        let long = max(resolution.width, resolution.height)
        
        return model.screen.width > model.screen.height ? (long, short) : (short, long)
    }
    
    // MARK: - Device
    
    private var pose: IntroPose {
        var pose = IntroPose()
        pose.bend = 0
        
        // From the front, the back housing lies under the display with its cameras facing down
        pose.backFlip = 1
        
        return pose
    }
    
    private func projection(in area: CGRect) -> IntroProjection {
        // A device facing the user takes up only a part of the size, so a larger one makes it fill the area
        IntroProjection(
            size: CGSize(width: area.width / 0.5, height: area.height / 0.62),
            stage: area,
            model: model,
            pose: pose
        )
    }
    
    private func drawDevice(_ context: inout GraphicsContext, projection: IntroProjection) {
        let renderer = IntroDeviceRenderer(
            model: model,
            projection: projection,
            batteryCharge: 0,
            batteryTint: .white,
            chipName: nil,
            glow: { _ in 0 }
        )
        
        renderer.drawBack(&context, opacity: 1, buttonOpacity: 1)
        renderer.drawDisplay(&context, progress: 1, home: nil, screenOn: 0, pose: pose)
    }
    
    // MARK: - Dimensions
    
    /// Runs between the corners the display would have without rounding, as its size is measured this way
    private func drawDiagonal(_ context: GraphicsContext, _ display: DeviceDisplay, on screen: CGRect) {
        let size = context.resolve(
            Text(verbatim: DisplayVM.diagonalDescription(display))
                .font(.title.bold().monospacedDigit())
                .foregroundStyle(.white)
        )
        
        let center = CGPoint(x: screen.midX, y: screen.midY)
        let labelSize = size.measure(in: screen.size)
        
        let gap = CGRect(
            x: center.x - labelSize.width / 2,
            y: center.y - labelSize.height / 2,
            width: labelSize.width,
            height: labelSize.height
        ).insetBy(dx: -Self.labelGap, dy: -Self.labelGap)
        
        var line = context
        line.clip(to: Path(gap), options: .inverse)
        
        drawDimension(
            line,
            from: CGPoint(x: screen.minX, y: screen.maxY),
            to: CGPoint(x: screen.maxX, y: screen.minY),
            opacity: 0.9
        )
        
        context.draw(size, at: center)
    }
    
    /// Line with a short cap across each end
    private func drawDimension(_ context: GraphicsContext, from start: CGPoint, to end: CGPoint, opacity: Double = 0.5) {
        let length = hypot(end.x - start.x, end.y - start.y)
        
        guard length > 0 else {
            return
        }
        
        let cap = CGVector(
            dx: -(end.y - start.y) / length * Self.capLength / 2,
            dy: (end.x - start.x) / length * Self.capLength / 2
        )
        
        let line = Path {
            $0.move(to: start)
            $0.addLine(to: end)
            
            for point in [start, end] {
                $0.move(to: CGPoint(x: point.x - cap.dx, y: point.y - cap.dy))
                $0.addLine(to: CGPoint(x: point.x + cap.dx, y: point.y + cap.dy))
            }
        }
        
        context.stroke(line, with: .color(.white.opacity(opacity)), lineWidth: 1)
    }
}
