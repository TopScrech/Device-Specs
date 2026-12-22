import RealityKit
import SwiftUI

/// Solid part of the headset that can light up on its own
final class VisionIntroPart {
    let entity = Entity()
    
    private var faces: ModelEntity?
    private var edges: ModelEntity?
    private var details: ModelEntity?
    private var glow = -1.0
    
    init(faces: MeshResource?, edges: MeshResource?, details: MeshResource?) {
        self.faces = faces.map { ModelEntity(mesh: $0) }
        self.edges = edges.map { ModelEntity(mesh: $0) }
        self.details = details.map { ModelEntity(mesh: $0) }
        
        for child in [self.faces, self.edges, self.details].compactMap({ $0 }) {
            entity.addChild(child)
        }
        
        setGlow(0)
    }
    
    func setGlow(_ value: Double) {
        guard value != glow else {
            return
        }
        
        glow = value
        
        faces?.model?.materials = [VisionIntroMaterials.face(brightness: 0.42 + 0.58 * value)]
        edges?.model?.materials = [VisionIntroMaterials.line(brightness: 0.82 + 0.18 * value)]
        details?.model?.materials = [VisionIntroMaterials.line(brightness: 0.34 + 0.4 * value)]
    }
    
    func setFacesOpacity(_ opacity: Double) {
        faces?.setIntroOpacity(opacity)
    }
}
