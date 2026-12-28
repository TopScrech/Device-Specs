import SwiftUI

/// Head with headphones that turns the way the user does, like a mirror
struct HeadDrawing: View {
    @ScaledMetric private var size = 96.0
    
    private let pose: HeadPose
    
    private let headRadii = SIMD3(0.7, 0.8, 0.92)
    private let cupRadii = SIMD3(0.15, 0.3, 0.34)
    private let bandWidth = 0.14
    
    init(roll: Double, pitch: Double, yaw: Double) {
        pose = HeadPose(roll: roll, pitch: pitch, yaw: yaw)
    }
    
    var body: some View {
        Canvas { context, size in
            context.translateBy(x: size.width / 2, y: size.height * 0.46)
            context.scaleBy(x: size.height / 2.8, y: size.height / 2.8)
            
            drawShoulders(in: context)
            
            // Everything on the far side is covered by the head
            drawNose(in: context, isNear: false)
            drawHeadphones(in: context, isNear: false)
            
            context.fill(path(pose.outline(center: .zero, radii: headRadii)), with: .color(.gray))
            
            drawEyes(in: context)
            drawNose(in: context, isNear: true)
            drawHeadphones(in: context, isNear: true)
        }
        .frame(height: size)
        .clipped()
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
    
    private func drawShoulders(in context: GraphicsContext) {
        let neck = Path(roundedRect: CGRect(x: -0.27, y: 0.5, width: 0.54, height: 0.8), cornerRadius: 0.1)
        let shoulders = Path(ellipseIn: CGRect(x: -1.05, y: 1.08, width: 2.1, height: 1.6))
        
        context.fill(neck.union(shoulders), with: .color(.gray.opacity(0.4)))
    }
    
    private func drawEyes(in context: GraphicsContext) {
        for side in [-1.0, 1] {
            guard pose.depth(surfaceNormal(x: 0.27 * side, z: 0.1)) > 0 else {
                continue
            }
            
            // Lies on the surface, so that it gets narrower as the head turns away
            let points = stride(from: 0.0, to: 2 * .pi, by: .pi / 12).map { angle in
                pose.project(surfacePoint(x: 0.27 * side + 0.075 * cos(angle), z: 0.1 + 0.11 * sin(angle)))
            }
            
            context.fill(path(points), with: .color(.white))
        }
    }
    
    private func drawNose(in context: GraphicsContext, isNear: Bool) {
        guard (pose.depth([0, 1, 0]) >= 0) == isNear else {
            return
        }
        
        let nose = path(pose.outline(center: [0, 0.8, -0.16], radii: [0.09, 0.14, 0.13]))
        
        context.fill(nose, with: .color(.gray))
        context.fill(nose, with: .color(.black.opacity(0.14)))
    }
    
    private func drawHeadphones(in context: GraphicsContext, isNear: Bool) {
        var band = Path()
        let step = Double.pi / 32
        
        for index in 0..<32 {
            let start = Double(index) * step
            let middle = start + step / 2
            
            guard (pose.depth([cos(middle), 0, sin(middle)]) >= 0) == isNear else {
                continue
            }
            
            band.move(to: pose.project(bandPoint(start)))
            band.addLine(to: pose.project(bandPoint(start + step)))
        }
        
        context.stroke(
            band,
            with: .color(.blue),
            style: StrokeStyle(lineWidth: bandWidth, lineCap: .round)
        )
        
        for side in [-1.0, 1] where (pose.depth([side, 0, 0]) >= 0) == isNear {
            let cup = path(pose.outline(center: [0.78 * side, 0, -0.02], radii: cupRadii))
            
            context.fill(cup, with: .color(.blue))
        }
    }
    
    private func bandPoint(_ angle: Double) -> SIMD3<Double> {
        [0.82 * cos(angle), 0, 1.02 * sin(angle)]
    }
    
    /// Point on the front of the head
    private func surfacePoint(x: Double, z: Double) -> SIMD3<Double> {
        let rest = 1 - pow(x / headRadii.x, 2) - pow(z / headRadii.z, 2)
        
        return [x, headRadii.y * max(0, rest).squareRoot(), z]
    }
    
    private func surfaceNormal(x: Double, z: Double) -> SIMD3<Double> {
        surfacePoint(x: x, z: z) / (headRadii * headRadii)
    }
    
    private func path(_ points: [CGPoint]) -> Path {
        Path {
            $0.addLines(points)
            $0.closeSubpath()
        }
    }
}

#Preview {
    HStack {
        HeadDrawing(roll: 0, pitch: 0, yaw: 0)
        
        HeadDrawing(roll: 0, pitch: 0, yaw: -45)
        
        HeadDrawing(roll: 20, pitch: -20, yaw: 0)
    }
    .darkSchemePreferred()
}
