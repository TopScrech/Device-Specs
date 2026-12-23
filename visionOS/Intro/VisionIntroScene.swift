import RealityKit
import SwiftUI

/// Moves everything inside the RealityView
final class VisionIntroScene {
    /// Everything a frame depends on
    private struct Frame: Equatable {
        let time: Double
        let outroTime: Double
        let fit: Double
        let batteryLevel: Double
    }
    
    let root = Entity()
    
    private static let exploded = VisionIntroTimeline.pose(at: VisionIntroTimeline.firstCallout, outroTime: 0)
    
    /// Keeps the whole drawing in front of the window
    private static let depth: Float = 0.18
    
    /// Balances the wrap of the layers, which all reach to the right
    private static let explodedCenter = SIMD3<Float>(-0.036, 0.008, 0)
    private static let batteryPosition = SIMD3<Float>(0.265, -0.12, 0.02)
    
    private let vm: VisionIntroVM
    private let headset: VisionIntroHeadset
    private let battery: VisionIntroBattery
    private let accessories = Entity()
    private let content = Entity()
    private var frame: Frame?
    private var callouts: [(step: VisionIntroStep, entity: VisionIntroCalloutEntity)] = []
    
    init(vm: VisionIntroVM) throws {
        self.vm = vm
        
        headset = try VisionIntroHeadset(model: vm.model)
        battery = try VisionIntroBattery()
        
        battery.entity.position = Self.batteryPosition
        battery.entity.orientation = simd_quatf(angle: 0.24, axis: [1, 0, 0]) * simd_quatf(angle: -0.5, axis: [0, 1, 0])
        
        accessories.addChild(battery.entity)
        accessories.addChild(try makeCable())
        
        content.addChild(headset.entity)
        content.addChild(accessories)
        root.addChild(content)
        root.position.z = Self.depth
        
        for step in vm.steps {
            let entity = VisionIntroCalloutEntity(
                step,
                vm: vm,
                anchor: anchor(of: step),
                offset: Self.labelOffset(of: step)
            )
            
            content.addChild(entity.entity)
            callouts.append((step, entity))
        }
        
        update()
    }
    
    func update() {
        let frame = Frame(time: vm.time, outroTime: vm.outroTime, fit: vm.fit, batteryLevel: vm.batteryLevel)
        
        // Nothing moves while the intro waits for the button
        guard frame != self.frame else {
            return
        }
        
        self.frame = frame
        
        let pose = vm.pose
        
        root.scale = SIMD3(repeating: Float(vm.fit))
        content.position = Self.explodedCenter * Float(pose.offset)
        headset.apply(pose)
        accessories.setIntroOpacity(pose.accessories)
        
        root.setIntroOpacity(pose.presence)
        
        for (index, callout) in callouts.enumerated() {
            let glow = VisionIntroTimeline.glow(index, at: vm.time) * pose.calloutOpacity
            
            callout.entity.update(
                appear: VisionIntroTimeline.appear(index, at: vm.time),
                opacity: pose.calloutOpacity
            )
            
            if callout.step == .battery {
                battery.setGlow(glow)
                battery.setFill(frame.batteryLevel * VisionIntroTimeline.batteryFill(index, at: vm.time))
            } else {
                headset.setGlow(glow, for: callout.step)
            }
        }
    }
    
    // MARK: - Layout
    
    private func anchor(of step: VisionIntroStep) -> SIMD3<Float> {
        func chip(_ center: SIMD2<Float>, x: Float = 0, y: Float = 0) -> SIMD3<Float> {
            VisionIntroHeadset.place(SIMD3(center.x + x, center.y + y, 0.03), on: .boards, pose: Self.exploded)
        }
        
        return switch step {
        case .camera:
            VisionIntroHeadset.place(VisionIntroLayerFactory.cameraCenter, on: .sensors, pose: Self.exploded)
            
        case .processor: chip(VisionIntroBlueprint.chipCenter, x: 0.026, y: 0.031)
        case .memory: chip(VisionIntroBlueprint.memoryCenter)
        case .storage: chip(VisionIntroBlueprint.storageCenter)
            
        case .display:
            VisionIntroHeadset.place(
                SIMD3(VisionIntroBlueprint.displayCenters[0], -0.004),
                on: .optics,
                pose: Self.exploded
            )
            
        case .battery:
            battery.entity.position + battery.entity.orientation.act(VisionIntroBattery.anchor)
        }
    }
    
    /// From the anchor to the end of the leader line
    private static func labelOffset(of step: VisionIntroStep) -> SIMD3<Float> {
        switch step {
        case .camera: [0, -0.074, 0]
        case .memory: [-0.05, 0.097, 0]
        case .processor: [0.014, 0.0982, 0]
        case .storage: [0, -0.115, 0]
        case .display: [0.02, 0.1068, 0]
        case .battery: [-0.075, 0, 0]
        }
    }
    
    private func makeCable() throws -> Entity {
        let start = VisionIntroHeadset.place(SIMD3(0.508, -0.03, 0), on: .frame, pose: Self.exploded)
        let end = battery.entity.position + battery.entity.orientation.act(VisionIntroBattery.plug)
        let first = start + SIMD3(0.05, -0.03, 0)
        let second = end + SIMD3(0.01, 0.06, 0)
        
        let points = (0...40).map { step -> SIMD3<Float> in
            let t = Float(step) / 40
            let u = 1 - t
            let head = start * (u * u * u) + first * (3 * u * u * t)
            
            return head + second * (3 * u * t * t) + end * (t * t * t)
        }
        
        var mesh = VisionIntroMesh()
        mesh.addTube(points, radius: 0.0009, closed: false)
        
        return ModelEntity(mesh: try mesh.resource(), materials: [VisionIntroMaterials.line(brightness: 0.62)])
    }
}
