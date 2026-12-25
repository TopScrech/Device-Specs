import SwiftUI
import simd

/// A device seen from above, turned around its center
struct ScenePhone {
    let device: SceneDevice
    
    /// Angle between each half of a foldable and a flat surface, in radians
    let bend: Double
    let position: SIMD3<Double>
    let orientation: simd_quatd
    let color: Color
    
    /// Where the iPhone heads when it lies flat, in its own axes
    var top = SIMD3<Double>(0, 1, 0)
    
    func draw(in context: GraphicsContext, _ projection: TopDownProjection) {
        // The higher half of a foldable covers the other one
        let leaves = device.leaves
            .map { SceneLeafRenderer(leaf: $0, phone: self, projection: projection) }
            .sorted { $0.height < $1.height }
        
        var shadowContext = context
        shadowContext.addFilter(.blur(radius: projection.scale * 0.08))
        shadowContext.translateBy(x: 0, y: projection.scale * 0.08)
        
        for leaf in leaves {
            shadowContext.fill(leaf.outline(of: leaf.leaf.body), with: .color(.black.opacity(0.4)))
        }
        
        for leaf in leaves {
            leaf.draw(in: context)
        }
    }
    
    /// Shows where the back of the iPhone points, or its top when it lies flat
    func drawHeading(in context: GraphicsContext, _ projection: TopDownProjection) {
        guard
            let heading = DeviceHeading.angle(back: orientation.act([0, 0, -1]), top: orientation.act(top))
        else {
            return
        }
        
        let center = projection.point(position)
        let radius = projection.scale * 1.7
        let ahead = Angle.radians(heading) - .degrees(90)
        
        var cone = Path()
        cone.move(to: center)
        
        cone.addArc(
            center: center,
            radius: radius,
            startAngle: ahead - .degrees(25),
            endAngle: ahead + .degrees(25),
            clockwise: false
        )
        
        cone.closeSubpath()
        
        context.fill(
            cone,
            with: .radialGradient(
                Gradient(colors: [color.opacity(0.7), color.opacity(0)]),
                center: center,
                startRadius: 0,
                endRadius: radius
            )
        )
    }
}
