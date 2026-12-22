#if os(iOS)
import SwiftUI

/// Draws one frame of the exploded view and its callouts
struct IntroRenderer {
    let model: IntroModel
    let time: Double
    let pose: IntroPose
    let home: IntroScreenshot?
    
    /// Home view on the outer display of a foldable
    let cover: IntroScreenshot?
    let stage: CGRect
    let callouts: [IntroCallout]
    let chipName: String?
    let batteryLevel: Double
    let batteryTint: Color
    
    private let sidePadding: CGFloat = 4
    
    func draw(_ context: inout GraphicsContext, size: CGSize) {
        let projection = IntroProjection(size: size, stage: stage, model: model, pose: pose)
        
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.black))
        
        let device = IntroDeviceRenderer(
            model: model,
            projection: projection,
            batteryCharge: batteryLevel * batteryFill,
            batteryTint: batteryTint,
            chipName: chipName,
            glow: glow
        )
        
        // Hides the switch between one flat display and two halves
        let flatOpacity = max(1 - pose.fold / 0.02, 0)
        
        if pose.fold > 0 {
            device.drawFolding(&context, home: home, cover: cover, pose: pose)
        }
        
        if flatOpacity >= 1 {
            drawFlat(&context, device)
        } else if flatOpacity > 0 {
            // Fades as a whole, the parts inside of the device would show through otherwise
            var faded = context
            faded.opacity = flatOpacity
            
            faded.drawLayer { layer in
                drawFlat(&layer, device)
            }
        }
        
        if pose.calloutOpacity > 0 {
            var callouts = context
            callouts.opacity = pose.calloutOpacity
            drawCallouts(&callouts, projection)
        }
    }
    
    private func drawFlat(_ context: inout GraphicsContext, _ device: IntroDeviceRenderer) {
        device.drawBack(&context, opacity: pose.innerOpacity * pose.frameOpacity, buttonOpacity: pose.buttonOpacity * pose.frameOpacity)
        
        // The display hides the internals before it touches them
        device.drawInternals(&context, opacity: pose.innerOpacity * min(pose.gap / 0.15, 1))
        
        device.drawDisplay(
            &context,
            progress: IntroTimeline.draw(at: time),
            home: home,
            screenOn: pose.screenOn,
            pose: pose
        )
    }
    
    // MARK: - Callouts
    
    private func drawCallouts(_ context: inout GraphicsContext, _ projection: IntroProjection) {
        let minX = projection.contentRange.lowerBound + sidePadding
        let maxX = projection.contentRange.upperBound - sidePadding
        let labels = model.labels
        let isLarge = projection.isLarge
        let hasColumns = model.hasLabelColumns
        let positions = hasColumns ? columnPositions(labels, projection) : labelPositions(labels, projection)
        
        let texts = callouts.map {
            texts(for: $0, isLarge: isLarge, in: context, maxWidth: (maxX - minX) * 0.36)
        }
        
        // Lines of a column end at the same distance from the drawing
        let columnWidth = texts.map(\.width).max() ?? 0
        let columnGap: CGFloat = 32
        let leftColumn = max(projection.drawingRange.lowerBound - columnGap, stage.minX + sidePadding + columnWidth)
        let rightColumn = min(projection.drawingRange.upperBound + columnGap, stage.maxX - sidePadding - columnWidth)
        
        for (index, callout) in callouts.enumerated() {
            let appear = IntroTimeline.appear(index, at: time)
            
            let step = callout.step
            
            guard appear > 0, let label = labels[step], let labelY = positions[step] else {
                continue
            }
            
            let anchor = projection.point(label.anchor, layer: step.layer)
            let isLeft = label.side == .left
            
            let direction: CGFloat = isLeft ? -1 : 1
            let text = texts[index]
            let edgeX: CGFloat
            let elbow: CGPoint
            
            if hasColumns {
                edgeX = (isLeft ? leftColumn : rightColumn) - direction * 6
                elbow = CGPoint(x: anchor.x + direction * abs(labelY - anchor.y), y: labelY)
            } else {
                edgeX = isLeft ? minX + text.width + 6 : maxX - text.width - 6
                elbow = CGPoint(x: edgeX - direction * 12, y: labelY)
            }
            
            var leader = Path()
            leader.move(to: anchor)
            leader.addLine(to: elbow)
            leader.addLine(to: CGPoint(x: edgeX, y: labelY))
            
            let lineProgress = min(appear / 0.6, 1)
            
            context.stroke(leader.trimmedPath(from: 0, to: lineProgress), with: .color(.white.opacity(0.45)), lineWidth: 0.8)
            context.fill(dot(at: anchor, radius: 2.5), with: .color(callout.tint))
            
            let labelOpacity = max((appear - 0.4) / 0.6, 0)
            
            guard labelOpacity > 0 else {
                continue
            }
            
            context.fill(dot(at: CGPoint(x: edgeX, y: labelY), radius: 1.5), with: .color(.white.opacity(0.6 * labelOpacity)))
            
            var faded = context
            faded.opacity *= labelOpacity
            
            let slide = direction * (1 - labelOpacity) * 8
            let x = hasColumns ? (isLeft ? leftColumn : rightColumn) : (isLeft ? minX : maxX)
            
            // Columns are aligned to the drawing, other labels to the edges of the screen
            let isLeading = isLeft != hasColumns
            
            faded.draw(text.value, at: CGPoint(x: x + slide, y: labelY - 1), anchor: isLeading ? .bottomLeading : .bottomTrailing)
            faded.draw(text.caption, at: CGPoint(x: x + slide, y: labelY + 2), anchor: isLeading ? .topLeading : .topTrailing)
        }
    }
    
    private func texts(
        for callout: IntroCallout,
        isLarge: Bool,
        in context: GraphicsContext,
        maxWidth: CGFloat
    ) -> (value: GraphicsContext.ResolvedText, caption: GraphicsContext.ResolvedText, width: CGFloat) {
        let value = context.resolve(
            Text(callout.value)
                .font(isLarge ? .title3.bold() : .footnote.bold())
                .foregroundStyle(callout.tint)
        )
        
        let caption = context.resolve(
            Text(callout.caption)
                .font(isLarge ? .footnote.bold() : .caption2.bold())
                .tracking(0.8)
                .foregroundStyle(.white.opacity(0.5))
        )
        
        let maxSize = CGSize(width: maxWidth, height: 60)
        
        return (value, caption, max(value.measure(in: maxSize).width, caption.measure(in: maxSize).width))
    }
    
    /// Moves labels down when there is not enough space between them
    private func labelPositions(_ labels: [IntroStep: IntroLabel], _ projection: IntroProjection) -> [IntroStep: CGFloat] {
        let spacing: CGFloat = projection.isLarge ? 48 : 32
        var bottoms: [IntroSide: CGFloat] = [:]
        var positions: [IntroStep: CGFloat] = [:]
        
        let items = labels
            .map { (step: $0.key, side: $0.value.side, y: projection.labelY($0.value.offset, layer: $0.key.layer)) }
            .sorted { $0.y < $1.y }
        
        for item in items {
            let y = max(item.y, (bottoms[item.side] ?? -.infinity) + spacing)
            bottoms[item.side] = y
            positions[item.step] = y
        }
        
        return positions
    }
    
    private func dot(at point: CGPoint, radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2))
    }
    
    private func index(of step: IntroStep) -> Int? {
        callouts.firstIndex { $0.step == step }
    }
    
    private func glow(for step: IntroStep) -> Double {
        index(of: step).map { IntroTimeline.glow($0, at: time) } ?? 0
    }
    
    private var batteryFill: Double {
        index(of: .battery).map { IntroTimeline.batteryFill($0, at: time) } ?? 0
    }
}
#endif
