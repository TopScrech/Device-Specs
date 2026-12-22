import RealityKit
import SwiftUI

/// External battery pack with its cable and a green charge level
final class VisionIntroBattery {
    let entity = Entity()
    
    /// Point the callout leads to
    static let anchor = SIMD3<Float>(-0.045, 0, 0.022)
    
    /// The cable leaves the pack here
    static let plug = SIMD3<Float>(0.044, 0.041, 0.01)
    
    private static let size = SIMD2<Float>(0.125, 0.075)
    private static let fillSize = SIMD2<Float>(0.114, 0.064)
    
    private let part: VisionIntroPart
    private let level = Entity()
    private var fill = 0.0
    
    init() throws {
        var pack = VisionIntroPartBuilder(
            isBent: false,
            edgeRadius: 0.00043,
            detailRadius: 0.00028,
            shadeRange: -0.04...0.04
        )
        pack.addSlab(.roundedRect(size: Self.size, cornerRadius: 0.017), from: 0, to: 0.02)
        pack.addSlab(
            .roundedRect(center: SIMD2(Self.plug.x, Self.size.y / 2), size: SIMD2(0.012, 0.008), cornerRadius: 0.002),
            from: 0.005,
            to: 0.015
        )
        pack.addLine(.roundedRect(size: Self.fillSize, cornerRadius: 0.0118), z: 0.02, detail: true)
        part = try pack.makePart()
        
        // Filled from the left by masking, the rounded corners keep their shape
        level.isEnabled = false
        entity.addChild(part.entity)
        entity.addChild(level)
    }
    
    func setGlow(_ value: Double) {
        part.setGlow(value)
    }
    
    /// `fill` is the charge from 0 to 1
    func setFill(_ fill: Double) {
        guard fill != self.fill else {
            return
        }
        
        self.fill = fill
        
        guard fill > 0.01 else {
            level.isEnabled = false
            return
        }
        
        let half = Self.fillSize / 2
        let edge = -half.x + Self.fillSize.x * Float(min(fill, 1))
        let full = VisionIntroContour.roundedRect(size: Self.fillSize, cornerRadius: 0.0118)
        
        // Points beyond the level collapse onto it
        let contour = full.map { SIMD2(min($0.x, edge), $0.y) }
        
        var mesh = VisionIntroMesh()
        mesh.addStrip([contour.upper, contour.lower].map { row in
            row.map { SIMD3($0.x, $0.y, 0.0207) }
        }) { _ in SIMD2(0.5, 0.5) }
        
        guard let resource = try? mesh.resource() else {
            return
        }
        
        level.components.set(ModelComponent(mesh: resource, materials: [VisionIntroMaterials.fill(Color(red: 0.17, green: 0.68, blue: 0.31))]))
        level.isEnabled = true
    }
}
