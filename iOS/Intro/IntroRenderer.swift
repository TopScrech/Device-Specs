#if os(iOS)
import SwiftUI

/// Draws one frame of the exploded view and its callouts
struct IntroRenderer {
    let time: Double
    let pose: IntroPose
    let home: IntroHomeSnapshot?
    let stage: CGRect
    let callouts: [IntroCallout]
    let chipName: String?
    let batteryLevel: Double
    let batteryTint: Color
    
    private let sidePadding: CGFloat = 4
    
    func draw(_ context: inout GraphicsContext, size: CGSize) {
        let projection = IntroProjection(size: size, stage: stage, pose: pose)
        
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.black))
        
        let device = IntroDeviceRenderer(
            projection: projection,
            screenCorner: IntroProjection.screenCorner(in: size, zoom: pose.zoom, displayRadius: home?.displayRadius ?? 0),
            batteryCharge: batteryLevel * batteryFill,
            batteryTint: batteryTint,
            chipName: chipName,
            glow: glow
        )
        
        device.drawBack(&context, opacity: pose.innerOpacity * pose.frameOpacity, buttonOpacity: pose.buttonOpacity * pose.frameOpacity)
        
        // The display hides the internals before it touches them
        device.drawInternals(&context, opacity: pose.innerOpacity * min(pose.gap / 0.15, 1))
        
        device.drawDisplay(
            &context,
            progress: IntroTimeline.draw(at: time),
            home: home?.image,
            screenOn: pose.screenOn,
            frameOpacity: pose.frameOpacity,
            zoom: pose.zoom
        )
        
        if pose.calloutOpacity > 0 {
            var callouts = context
            callouts.opacity = pose.calloutOpacity
            drawCallouts(&callouts, projection)
        }
    }
    
    // MARK: - Callouts
    
    private func drawCallouts(_ context: inout GraphicsContext, _ projection: IntroProjection) {
        let minX = projection.contentRange.lowerBound + sidePadding
        let maxX = projection.contentRange.upperBound - sidePadding
        
        for (index, callout) in callouts.enumerated() {
            let appear = IntroTimeline.appear(index, at: time)
            
            guard appear > 0 else {
                continue
            }
            
            let step = callout.step
            let anchor = projection.point(step.anchor, layer: step.layer, elevation: step.elevation)
            let labelY = projection.labelY(step.labelOffset, layer: step.layer)
            let isLeft = step.side == .left
            
            let value = context.resolve(
                Text(callout.value)
                    .font(.footnote.bold())
                    .foregroundStyle(callout.tint)
            )
            
            let caption = context.resolve(
                Text(callout.caption)
                    .font(.caption2.bold())
                    .tracking(0.8)
                    .foregroundStyle(.white.opacity(0.5))
            )
            
            let maxSize = CGSize(width: (maxX - minX) * 0.36, height: 60)
            let labelWidth = max(value.measure(in: maxSize).width, caption.measure(in: maxSize).width)
            
            let edgeX = isLeft ? minX + labelWidth + 6 : maxX - labelWidth - 6
            let elbow = CGPoint(x: edgeX + (isLeft ? 12 : -12), y: labelY)
            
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
            
            var label = context
            label.opacity *= labelOpacity
            
            let slide = (1 - labelOpacity) * 8
            let x = isLeft ? minX - slide : maxX + slide
            
            label.draw(value, at: CGPoint(x: x, y: labelY - 1), anchor: isLeft ? .bottomLeading : .bottomTrailing)
            label.draw(caption, at: CGPoint(x: x, y: labelY + 2), anchor: isLeft ? .topLeading : .topTrailing)
        }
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
