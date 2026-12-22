import RealityKit

/// Collects triangles before they are turned into a RealityKit mesh
struct VisionIntroMesh {
    private var positions: [SIMD3<Float>] = []
    private var coordinates: [SIMD2<Float>] = []
    private var indices: [UInt32] = []
    
    var isEmpty: Bool {
        indices.isEmpty
    }
    
    /// Connects rows of points, every row must have the same number of points
    mutating func addStrip(_ rows: [[SIMD3<Float>]], shade: (SIMD3<Float>) -> SIMD2<Float>) {
        guard let width = rows.first?.count, width > 1 else {
            return
        }
        
        let base = UInt32(positions.count)
        
        for row in rows {
            positions += row
            coordinates += row.map(shade)
        }
        
        for row in 0..<rows.count - 1 {
            for column in 0..<width - 1 {
                let first = base + UInt32(row * width + column)
                let second = first + UInt32(width)
                
                indices += [first, second, first + 1, first + 1, second, second + 1]
            }
        }
    }
    
    /// Round line along a path. The texture coordinate runs from 0 at the first point to 1 in the middle and back,
    /// or up to 1 at the last point of an open path
    mutating func addTube(_ path: [SIMD3<Float>], radius: Float, closed: Bool) {
        var points: [SIMD3<Float>] = []
        
        for point in path where points.last.map({ simd_distance($0, point) > 1e-5 }) ?? true {
            points.append(point)
        }
        
        if closed, let first = points.first, let last = points.last, simd_distance(first, last) < 1e-5 {
            points.removeLast()
        }
        
        guard points.count > 1 else {
            return
        }
        
        let count = points.count
        
        let tangents = points.indices.map { index in
            let previous = closed ? points[(index + count - 1) % count] : points[max(index - 1, 0)]
            let next = closed ? points[(index + 1) % count] : points[min(index + 1, count - 1)]
            
            return simd_normalize(next - previous)
        }
        
        let helper: SIMD3<Float> = abs(tangents[0].z) < 0.8 ? [0, 0, 1] : [1, 0, 0]
        var normal = simd_normalize(simd_cross(tangents[0], helper))
        var normals = [normal]
        
        // Carries the normal along the path, so the tube never twists
        for index in 1..<count {
            normal = simd_quatf(from: tangents[index - 1], to: tangents[index]).act(normal)
            normals.append(normal)
        }
        
        var twist: Float = 0
        
        if closed {
            let end = simd_quatf(from: tangents[count - 1], to: tangents[0]).act(normal)
            twist = atan2(simd_dot(simd_cross(end, normals[0]), tangents[0]), simd_dot(end, normals[0]))
        }
        
        let sides = 8
        
        let rows = (0..<(closed ? count + 1 : count)).map { step -> [SIMD3<Float>] in
            let index = step % count
            let start = twist * Float(step) / Float(count)
            let binormal = simd_cross(tangents[index], normals[index])
            
            return (0...sides).map {
                let angle = start + 2 * .pi * Float($0) / Float(sides)
                return points[index] + (normals[index] * cos(angle) + binormal * sin(angle)) * radius
            }
        }
        
        let base = positions.count
        addStrip(rows) { _ in .zero }
        
        for row in rows.indices {
            let progress = Float(row) / Float(rows.count - 1)
            let value = closed ? 1 - abs(2 * progress - 1) : progress
            
            for side in 0...sides {
                coordinates[base + row * (sides + 1) + side] = SIMD2(value, 0.5)
            }
        }
    }
    
    func resource() throws -> MeshResource {
        var descriptor = MeshDescriptor()
        descriptor.positions = MeshBuffers.Positions(positions)
        descriptor.textureCoordinates = MeshBuffers.TextureCoordinates(coordinates)
        descriptor.primitives = .triangles(indices)
        
        return try .generate(from: [descriptor])
    }
}
