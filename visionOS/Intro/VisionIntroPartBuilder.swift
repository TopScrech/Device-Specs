import RealityKit

/// Draws solid parts with near-black faces and thin light edges
struct VisionIntroPartBuilder {
    private var faces = VisionIntroMesh()
    private var edges = VisionIntroMesh()
    private var details = VisionIntroMesh()
    
    private let isBent: Bool
    private let edgeRadius: Float
    private let detailRadius: Float
    
    /// Vertical range covered by the shading of the faces
    private let shadeRange: ClosedRange<Float>
    
    init(
        isBent: Bool = true,
        edgeRadius: Float = 0.0019,
        detailRadius: Float = 0.0012,
        shadeRange: ClosedRange<Float> = -0.28...0.28
    ) {
        self.isBent = isBent
        self.edgeRadius = edgeRadius
        self.detailRadius = detailRadius
        self.shadeRange = shadeRange
    }
    
    // MARK: - Solids
    
    mutating func addSlab(_ contour: VisionIntroContour, from back: Float, to front: Float, detail: Bool = false) {
        addFace(contour, z: back)
        addFace(contour, z: front)
        addWall(contour, back, contour, front)
        addLine(contour, z: front, detail: detail)
        addLine(contour, z: back, detail: detail)
    }
    
    /// Slab with a hole, both contours must have the same number of points
    mutating func addRing(
        _ outer: VisionIntroContour,
        _ inner: VisionIntroContour,
        from back: Float,
        to front: Float,
        detail: Bool = false
    ) {
        addWall(outer, back, inner, back)
        addWall(outer, front, inner, front)
        addWall(outer, back, outer, front)
        addWall(inner, back, inner, front)
        
        for contour in [outer, inner] {
            addLine(contour, z: back, detail: detail)
            addLine(contour, z: front, detail: detail)
        }
    }
    
    mutating func addFace(_ contour: VisionIntroContour, z: Float) {
        let steps = 8
        
        // Inner rows let the face follow the wrap of the headset
        let rows = (0...steps).map { step -> [SIMD3<Float>] in
            let progress = Float(step) / Float(steps)
            
            return zip(contour.upper, contour.lower).map { upper, lower in
                place(upper + (lower - upper) * progress, z)
            }
        }
        
        faces.addStrip(rows, shade: shade)
    }
    
    mutating func addWall(_ first: VisionIntroContour, _ firstZ: Float, _ second: VisionIntroContour, _ secondZ: Float) {
        addWall([
            first.points.map { SIMD3($0.x, $0.y, firstZ) },
            second.points.map { SIMD3($0.x, $0.y, secondZ) }
        ])
    }
    
    /// Closed wall through rows of flat points
    mutating func addWall(_ rows: [[SIMD3<Float>]]) {
        faces.addStrip(rows.map { row in
            (row + row.prefix(1)).map(place)
        }, shade: shade)
    }
    
    /// Open surface through rows of flat points
    mutating func addSurface(_ rows: [[SIMD3<Float>]]) {
        faces.addStrip(rows.map { $0.map(place) }, shade: shade)
    }
    
    // MARK: - Lines
    
    mutating func addLine(_ contour: VisionIntroContour, z: Float, detail: Bool = false) {
        addLine(contour.points.map { SIMD3($0.x, $0.y, z) }, closed: true, detail: detail)
    }
    
    mutating func addLine(_ points: [SIMD3<Float>], closed: Bool, detail: Bool = false) {
        let path = points.map(place)
        
        if detail {
            details.addTube(path, radius: detailRadius, closed: closed)
        } else {
            edges.addTube(path, radius: edgeRadius, closed: closed)
        }
    }
    
    // MARK: - Output
    
    func makePart() throws -> VisionIntroPart {
        try VisionIntroPart(
            faces: faces.isEmpty ? nil : faces.resource(),
            edges: edges.isEmpty ? nil : edges.resource(),
            details: details.isEmpty ? nil : details.resource()
        )
    }
    
    private func place(_ point: SIMD2<Float>, _ z: Float) -> SIMD3<Float> {
        place(SIMD3(point.x, point.y, z))
    }
    
    private func place(_ point: SIMD3<Float>) -> SIMD3<Float> {
        isBent ? VisionIntroBlueprint.bend(point) : point
    }
    
    private func shade(_ point: SIMD3<Float>) -> SIMD2<Float> {
        let progress = (point.y - shadeRange.lowerBound) / (shadeRange.upperBound - shadeRange.lowerBound)
        return SIMD2(0.5, min(max(progress, 0.02), 0.98))
    }
}
