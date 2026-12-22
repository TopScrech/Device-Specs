import RealityKit
import SwiftUI

/// Headset made of layers that can move apart
final class VisionIntroHeadset {
    let entity = Entity()
    
    /// Distance between two layers in the exploded view, in metres
    private static let spacing: Float = 0.152
    
    /// Flattens the row, a plain window has little room in depth
    private static let depthRatio: Float = 0.12
    
    private static let viewingDistance = 1.2
    
    /// Depth of the headset stops growing here, while the user moves into it
    private static let maxDepthWidth = 0.42
    
    private var layers: [VisionIntroLayer: Entity] = [:]
    private let glass: VisionIntroPart
    private let glassOutline: ModelEntity
    private var drawn = -1.0
    private let displays: VisionIntroPart
    private let optics: VisionIntroPart
    private var glowing: [VisionIntroStep: [VisionIntroPart]] = [:]
    
    init(model: VisionIntroModel?) throws {
        let sensors = try VisionIntroLayerFactory.makeSensors()
        let boards = try VisionIntroLayerFactory.makeBoards()
        let frame = try VisionIntroLayerFactory.makeFrame()
        let seal = try VisionIntroLayerFactory.makeSeal()
        glass = try VisionIntroLayerFactory.makeGlass()
        
        let chipSize = SIMD2<Float>(repeating: 0.088)
        let chip = try VisionIntroLayerFactory.makeChip(center: VisionIntroBlueprint.chipCenter, size: chipSize)
        let coprocessor = try VisionIntroLayerFactory.makeChip(center: VisionIntroBlueprint.coprocessorCenter, size: chipSize)
        let memory = try VisionIntroLayerFactory.makeChip(center: VisionIntroBlueprint.memoryCenter, size: SIMD2(0.042, 0.066))
        let storage = try VisionIntroLayerFactory.makeChip(center: VisionIntroBlueprint.storageCenter, size: SIMD2(0.07, 0.032))
        
        displays = try VisionIntroLayerFactory.makeDisplays()
        optics = try VisionIntroLayerFactory.makeOptics()
        
        glassOutline = ModelEntity(mesh: try VisionIntroLayerFactory.makeGlassOutline())
        
        let parts: [VisionIntroLayer: [VisionIntroPart]] = [
            .glass: [glass],
            .sensors: [sensors],
            .boards: [boards, chip, coprocessor, memory, storage],
            .optics: [optics, displays],
            .frame: [frame],
            .seal: [seal]
        ]
        
        for (layer, parts) in parts {
            let node = Entity()
            
            for part in parts {
                node.addChild(part.entity)
            }
            
            entity.addChild(node)
            layers[layer] = node
        }
        
        layers[.glass]?.addChild(glassOutline)
        
        glowing = [
            .camera: [sensors],
            .processor: [chip, coprocessor],
            .memory: [memory],
            .storage: [storage],
            .display: [displays]
        ]
        
        if let model {
            addMarking(model.chip, at: VisionIntroBlueprint.chipCenter, to: chip)
            addMarking(model.coprocessor, at: VisionIntroBlueprint.coprocessorCenter, to: coprocessor)
        }
    }
    
    func apply(_ pose: VisionIntroPose) {
        let width = Float(pose.width)
        
        for (layer, node) in layers {
            node.orientation = Self.orientation(of: layer, pose: pose)
            node.scale = SIMD3(width, width, Float(min(pose.width, Self.maxDepthWidth)))
            node.position = Self.position(of: layer, pose: pose)
            
            switch layer {
            case .glass: glass.entity.setIntroOpacity(pose.solid)
            case .frame: node.setIntroOpacity(pose.frameOpacity)
            default: node.isEnabled = pose.frameOpacity > 0
            }
            
            // The lit displays fill the lenses, so nothing in front of them is needed anymore
            if layer.isRemovedWhenWorn, pose.screenOn > 0 {
                node.isEnabled = false
            }
        }
        
        displays.entity.isEnabled = pose.screenOn == 0
        
        if pose.zoom > 0 {
            // The lenses are too close to be seen once the headset is on
            optics.entity.setIntroOpacity(1 - VisionIntroTimeline.progress(pose.zoom, from: 0, to: 0.45))
        }
        
        if pose.draw != drawn {
            drawn = pose.draw
            
            glassOutline.model?.materials = [
                drawn < 1 ? VisionIntroMaterials.drawnLine(progress: drawn) : VisionIntroMaterials.line(brightness: 0.82)
            ]
        }
    }
    
    func setGlow(_ value: Double, for step: VisionIntroStep) {
        for part in glowing[step] ?? [] {
            part.setGlow(value)
        }
    }
    
    /// Place of a flat point of a layer, for a given pose
    static func place(_ point: SIMD3<Float>, on layer: VisionIntroLayer, pose: VisionIntroPose) -> SIMD3<Float> {
        let local = VisionIntroBlueprint.bend(point) * Float(pose.width)
        
        return position(of: layer, pose: pose) + orientation(of: layer, pose: pose).act(local)
    }
    
    private static func orientation(of pose: VisionIntroPose) -> simd_quatf {
        let pitch = simd_quatf(angle: Float(pose.pitch) * .pi / 180, axis: [1, 0, 0])
        let yaw = simd_quatf(angle: Float(pose.yaw) * .pi / 180, axis: [0, 1, 0])
        
        return pitch * yaw
    }
    
    /// Turns every layer towards the user, so they all show the same side from the middle of the window
    private static func orientation(of layer: VisionIntroLayer, pose: VisionIntroPose) -> simd_quatf {
        var pose = pose
        let position = Double(position(of: layer, pose: pose).x)
        pose.yaw -= atan(position / viewingDistance) * 180 / .pi
        
        return orientation(of: pose)
    }
    
    private static func position(of layer: VisionIntroLayer, pose: VisionIntroPose) -> SIMD3<Float> {
        var axis = orientation(of: pose).act([0, 0, 1])
        axis.z *= depthRatio
        
        return axis * (layer.offset * spacing * Float(pose.gap))
    }
    
    private func addMarking(_ text: String, at center: SIMD2<Float>, to part: VisionIntroPart) {
        let mesh = MeshResource.generateText(text, extrusionDepth: 0.01, font: .systemFont(ofSize: 1, weight: .semibold))
        let marking = ModelEntity(mesh: mesh, materials: [VisionIntroMaterials.line(brightness: 1)])
        let bounds = mesh.bounds
        let scale: Float = 0.042
        
        let surface = VisionIntroBlueprint.bend(SIMD3(center.x, center.y, 0.0286))
        let side = VisionIntroBlueprint.bend(SIMD3(center.x + 0.01, center.y, 0.0286))
        let above = VisionIntroBlueprint.bend(SIMD3(center.x, center.y + 0.01, 0.0286))
        let right = simd_normalize(side - surface)
        let front = simd_normalize(simd_cross(right, above - surface))
        let up = simd_cross(front, right)
        
        marking.orientation = simd_quatf(simd_float3x3(right, up, front))
        marking.scale = SIMD3(repeating: scale)
        marking.position = surface - marking.orientation.act(SIMD3(bounds.center.x, bounds.center.y, 0) * scale)
        part.entity.addChild(marking)
    }
}
