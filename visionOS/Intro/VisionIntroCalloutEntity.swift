import RealityKit
import SwiftUI

/// Dot on a part, a leader line and a label facing the user
final class VisionIntroCalloutEntity {
    let entity = Entity()
    
    private let dot: ModelEntity
    private let line: ModelEntity
    private let label = Entity()
    private let offset: SIMD3<Float>
    
    init(_ step: VisionIntroStep, vm: VisionIntroVM, anchor: SIMD3<Float>, offset: SIMD3<Float>) {
        self.offset = offset
        
        let isBattery = step == .battery
        
        dot = ModelEntity(
            mesh: .generateSphere(radius: 0.0017),
            materials: [VisionIntroMaterials.line(brightness: 1)]
        )
        
        line = ModelEntity(
            mesh: .generateBox(size: SIMD3(0.0006, 1, 0.0006)),
            materials: [isBattery ? VisionIntroMaterials.fill(.green) : VisionIntroMaterials.line(brightness: 0.6)]
        )
        line.orientation = simd_quatf(from: [0, 1, 0], to: simd_normalize(offset))
        
        label.components.set(ViewAttachmentComponent(rootView: VisionIntroCalloutView(vm: vm, step: step)))
        
        if offset.y == 0 {
            label.position = offset + SIMD3(offset.x < 0 ? -0.034 : 0.034, 0, 0)
        } else {
            label.position = offset + SIMD3(0, offset.y < 0 ? -0.022 : 0.022, 0)
        }
        
        entity.position = anchor
        entity.addChild(dot)
        entity.addChild(line)
        entity.addChild(label)
    }
    
    func update(appear: Double, opacity: Double) {
        entity.setIntroOpacity(min(appear * 6, 1) * opacity)
        
        let length = VisionIntroTimeline.progress(appear, from: 0, to: 0.7)
        line.scale = SIMD3(1, simd_length(offset) * Float(max(length, 0.001)), 1)
        line.position = offset * Float(length) / 2
        
        label.setIntroOpacity(VisionIntroTimeline.progress(appear, from: 0.45, to: 1))
    }
}
