import SwiftUI
import simd

/// Connector on an edge of a device
struct ScenePort {
    let normal: SIMD3<Double>
    
    /// Start of the edge in the middle of the device
    let origin: SIMD3<Double>
    
    /// One unit of the intro along the edge
    let axis: SIMD3<Double>
    
    // Flat paths: x goes along the edge in the units of the intro, y is the depth in scene units
    let opening: Path?
    let contacts: [Path]
    
    init(_ port: IntroPort, size: CGSize, back: CGAffineTransform, depth: Double) {
        let start = port.edge.point(along: 0, height: 0, in: size).applying(back)
        let end = port.edge.point(along: 1, height: 0, in: size).applying(back)
        
        normal = port.edge.normal
        origin = [start.x, start.y, 0]
        axis = [end.x - start.x, end.y - start.y, 0]
        
        let bounds = port.contacts.reduce(port.opening?.boundingRect ?? .null) { $0.union($1.boundingRect) }
        
        // Connectors of the intro are drawn smaller than its body, so their size and position scale differently
        let center = -depth / 2 - bounds.midY / IntroHousing.depth * depth
        let scale = depth / IntroPort.Scale.bodyElevation
        
        let transform = CGAffineTransform(a: 1, b: 0, c: 0, d: -scale, tx: 0, ty: center + bounds.midY * scale)
        
        opening = port.opening?.applying(transform)
        contacts = port.contacts.map { $0.applying(transform) }
    }
}
