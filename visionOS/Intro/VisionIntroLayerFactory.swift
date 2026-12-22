import RealityKit

/// Builds the layers of the headset, front to back along the z axis, assembled without gaps
enum VisionIntroLayerFactory {
    private static let outline = VisionIntroBlueprint.outline
    
    /// Outline of everything mounted inside the frame
    private static let interior = outline.inset(by: 0.064)
    
    // MARK: - Glass
    
    static func makeGlass() throws -> VisionIntroPart {
        let edge = outline.inset(by: 0.012)
        let front = outline.inset(by: 0.034)
        
        var builder = VisionIntroPartBuilder()
        builder.addFace(edge, z: 0.074)
        builder.addWall(edge, 0.074, edge, 0.084)
        builder.addWall(edge, 0.084, front, 0.106)
        builder.addFace(front, z: 0.106)
        builder.addLine(edge, z: 0.074)
        builder.addLine(front, z: 0.106, detail: true)
        
        return try builder.makePart()
    }
    
    /// Edge of the glass, drawn first when the intro starts
    static func makeGlassOutline() throws -> MeshResource {
        let edge = outline.inset(by: 0.012)
        let half = edge.upper.count / 2
        
        // Starts at the nose, so both ends meet at the top centre
        let points = Array(edge.lower[...half].reversed()) + edge.upper + edge.lower[half...].reversed()
        
        var mesh = VisionIntroMesh()
        mesh.addTube(
            points.map { VisionIntroBlueprint.bend(SIMD3($0.x, $0.y, 0.084)) },
            radius: 0.0019,
            closed: true
        )
        
        return try mesh.resource()
    }
    
    // MARK: - Cameras and sensors
    
    static func makeSensors() throws -> VisionIntroPart {
        var builder = VisionIntroPartBuilder()
        addCarrier(to: &builder, from: 0.036, to: 0.044)
        
        // Bracket following the lower edge of the glass
        let columns = interior.lower.filter { abs($0.x) < 0.425 }
        let bracket = VisionIntroContour(
            upper: columns.map { SIMD2($0.x, $0.y + 0.105) },
            lower: columns.map { SIMD2($0.x, $0.y + 0.006) }
        )
        builder.addSlab(bracket, from: 0.036, to: 0.05)
        
        let top = interior.upper.filter { abs($0.x) < 0.12 }
        let topBracket = VisionIntroContour(
            upper: top.map { SIMD2($0.x, $0.y - 0.006) },
            lower: top.map { SIMD2($0.x, $0.y - 0.045) }
        )
        builder.addSlab(topBracket, from: 0.036, to: 0.05)
        
        for x: Float in [-0.068, 0.068] {
            let y = VisionIntroBlueprint.height(of: topBracket.lower, at: x) + 0.02
            builder.addSlab(
                .roundedRect(center: SIMD2(x, y), size: SIMD2(0.036, 0.016), cornerRadius: 0.006),
                from: 0.05,
                to: 0.056
            )
        }
        
        func center(_ x: Float) -> SIMD2<Float> {
            SIMD2(x, VisionIntroBlueprint.height(of: bracket.lower, at: x) + 0.05)
        }
        
        // Main and tracking cameras
        for x: Float in [-0.385, -0.283, -0.2, 0.2, 0.283, 0.385] {
            addCamera(to: &builder, center: center(x), radius: abs(x) > 0.3 ? 0.024 : 0.028)
        }
        
        // Infrared illuminator and depth sensor
        builder.addSlab(.circle(center: center(-0.118), radius: 0.02), from: 0.05, to: 0.058)
        builder.addLine(.circle(center: center(-0.118), radius: 0.009), z: 0.058, detail: true)
        
        let square = center(0.118)
        builder.addSlab(.roundedRect(center: square, size: SIMD2(0.038, 0.032), cornerRadius: 0.006), from: 0.05, to: 0.058)
        builder.addLine(.roundedRect(center: square, size: SIMD2(0.018, 0.014), cornerRadius: 0.002), z: 0.058, detail: true)
        
        // Pair above the nose
        let pair = center(0)
        builder.addSlab(.roundedRect(center: pair, size: SIMD2(0.034, 0.056), cornerRadius: 0.017), from: 0.05, to: 0.06)
        
        for y: Float in [-0.012, 0.012] {
            builder.addLine(.circle(center: pair + SIMD2(0, y), radius: 0.008), z: 0.06, detail: true)
        }
        
        return try builder.makePart()
    }
    
    /// Anchor of the camera callout, one of the two main cameras
    static var cameraCenter: SIMD3<Float> {
        SIMD3(-0.2, VisionIntroBlueprint.height(of: interior.lower, at: -0.2) + 0.056, 0.066)
    }
    
    private static func addCamera(to builder: inout VisionIntroPartBuilder, center: SIMD2<Float>, radius: Float) {
        builder.addSlab(.circle(center: center, radius: radius), from: 0.05, to: 0.064)
        builder.addLine(.circle(center: center, radius: radius * 0.68), z: 0.064, detail: true)
        builder.addLine(.circle(center: center, radius: radius * 0.34), z: 0.064)
    }
    
    // MARK: - Logic boards and fans
    
    static func makeBoards() throws -> VisionIntroPart {
        var builder = VisionIntroPartBuilder()
        addCarrier(to: &builder, from: 0.004, to: 0.012)
        
        for side: Float in [-1, 1] {
            builder.addSlab(board(side: side), from: 0.004, to: 0.016)
            
            // Connectors along the inner and lower edges
            for index in 0..<3 {
                builder.addSlab(
                    .roundedRect(
                        center: SIMD2(side * (0.215 + 0.03 * Float(index)), 0.022 + 0.012 * Float(index)),
                        size: SIMD2(0.016, 0.022),
                        cornerRadius: 0.003
                    ),
                    from: 0.016,
                    to: 0.021,
                    detail: true
                )
            }
        }
        
        // Power and wireless parts next to the coprocessor
        builder.addSlab(
            .roundedRect(center: SIMD2(0.228, 0.115), size: SIMD2(0.042, 0.066), cornerRadius: 0.005),
            from: 0.016,
            to: 0.023,
            detail: true
        )
        
        builder.addSlab(
            .roundedRect(center: SIMD2(0.128, 0.005), size: SIMD2(0.07, 0.032), cornerRadius: 0.005),
            from: 0.016,
            to: 0.023,
            detail: true
        )
        
        for center in VisionIntroBlueprint.fanCenters {
            addFan(to: &builder, center: center)
        }
        
        return try builder.makePart()
    }
    
    static func makeChip(center: SIMD2<Float>, size: SIMD2<Float>) throws -> VisionIntroPart {
        var builder = VisionIntroPartBuilder()
        builder.addSlab(.roundedRect(center: center, size: size, cornerRadius: 0.008), from: 0.016, to: 0.028)
        
        return try builder.makePart()
    }
    
    private static func board(side: Float) -> VisionIntroContour {
        let count = 24
        
        let columns = (0...count).map {
            let x = 0.045 + (0.31 - 0.045) * Float($0) / Float(count)
            return side < 0 ? -(0.31 + 0.045 - x) : x
        }
        
        return VisionIntroContour(
            upper: columns.map { SIMD2($0, VisionIntroBlueprint.height(of: interior.upper, at: $0) - 0.028) },
            lower: columns.map {
                // Leaves room for the fan
                let progress = min(max((abs($0) - 0.17) / 0.1, 0), 1)
                return SIMD2($0, -0.032 + 0.055 * progress * progress * (3 - 2 * progress))
            }
        )
    }
    
    private static func addFan(to builder: inout VisionIntroPartBuilder, center: SIMD2<Float>) {
        builder.addRing(
            .circle(center: center, radius: 0.082, segments: 32),
            .circle(center: center, radius: 0.07, segments: 32),
            from: 0.002,
            to: 0.022
        )
        builder.addFace(.circle(center: center, radius: 0.07, segments: 32), z: 0.006)
        builder.addSlab(.circle(center: center, radius: 0.024), from: 0.006, to: 0.02)
        
        for blade in 0..<13 {
            let start = 2 * Float.pi * Float(blade) / 13
            
            let points = (0...8).map { step -> SIMD3<Float> in
                let progress = Float(step) / 8
                let radius = 0.026 + 0.04 * progress
                let angle = start + 0.55 * progress
                
                return SIMD3(center.x + cos(angle) * radius, center.y + sin(angle) * radius, 0.014)
            }
            
            builder.addLine(points, closed: false, detail: true)
        }
    }
    
    // MARK: - Displays and lenses
    
    /// Displays, removed when the user looks through the lenses
    static func makeDisplays() throws -> VisionIntroPart {
        var builder = VisionIntroPartBuilder()
        
        for center in VisionIntroBlueprint.displayCenters {
            builder.addSlab(
                .roundedRect(center: center, size: SIMD2(0.2, 0.172), cornerRadius: 0.028),
                from: -0.03,
                to: -0.006
            )
            builder.addLine(
                .roundedRect(center: center, size: SIMD2(0.156, 0.13), cornerRadius: 0.008),
                z: -0.006,
                detail: true
            )
        }
        
        return try builder.makePart()
    }
    
    /// Plate with two openings for the lenses
    static func makeOptics() throws -> VisionIntroPart {
        var builder = VisionIntroPartBuilder()
        
        for z: Float in [-0.045, -0.032] {
            addLensPlateFace(to: &builder, z: z)
            builder.addLine(interior, z: z)
        }
        
        builder.addWall(interior, -0.045, interior, -0.032)
        
        for center in VisionIntroBlueprint.displayCenters {
            let radius = VisionIntroBlueprint.lensRadius
            let opening = VisionIntroContour.ellipse(center: center, radius: radius, segments: 36)
            let barrel = VisionIntroContour.ellipse(center: center, radius: radius + 0.014, segments: 36)
            
            builder.addRing(barrel, opening, from: -0.066, to: -0.045)
            builder.addWall(opening, -0.045, opening, -0.032)
            builder.addLine(opening, z: -0.032)
        }
        
        return try builder.makePart()
    }
    
    private static func addLensPlateFace(to builder: inout VisionIntroPartBuilder, z: Float) {
        let radius = VisionIntroBlueprint.lensRadius
        let inner = VisionIntroBlueprint.displayCenters[1].x - radius.x
        let outer = VisionIntroBlueprint.displayCenters[1].x + radius.x
        let width = interior.upper.last?.x ?? 0
        
        func addColumns(from start: Float, to end: Float, split: SIMD2<Float>?) {
            let columns = (0...36).map {
                start + (end - start) * (1 - cos(Float.pi * Float($0) / 36)) / 2
            }
            
            let top = columns.map { SIMD2($0, VisionIntroBlueprint.height(of: interior.upper, at: $0)) }
            let bottom = columns.map { SIMD2($0, VisionIntroBlueprint.height(of: interior.lower, at: $0)) }
            
            guard let split else {
                builder.addFace(VisionIntroContour(upper: top, lower: bottom), z: z)
                return
            }
            
            let heights = columns.map {
                let offset = ($0 - split.x) / radius.x
                return max(1 - offset * offset, 0).squareRoot() * radius.y
            }
            
            let lensTop = zip(columns, heights).map { SIMD2($0, split.y + $1) }
            let lensBottom = zip(columns, heights).map { SIMD2($0, split.y - $1) }
            
            builder.addFace(VisionIntroContour(upper: top, lower: lensTop), z: z)
            builder.addFace(VisionIntroContour(upper: lensBottom, lower: bottom), z: z)
        }
        
        addColumns(from: -width, to: -outer, split: nil)
        addColumns(from: -outer, to: -inner, split: VisionIntroBlueprint.displayCenters[0])
        addColumns(from: -inner, to: inner, split: nil)
        addColumns(from: inner, to: outer, split: VisionIntroBlueprint.displayCenters[1])
        addColumns(from: outer, to: width, split: nil)
    }
    
    // MARK: - Frame
    
    static func makeFrame() throws -> VisionIntroPart {
        var builder = VisionIntroPartBuilder()
        builder.addRing(outline, outline.inset(by: 0.052), from: -0.066, to: 0.072)
        
        let top = VisionIntroRim(outline.upper)
        let bottom = VisionIntroRim(outline.lower)
        
        // Digital Crown, on the right when worn
        let crown = top.distance(atX: -0.375)
        addKnob(to: &builder, rim: top, at: crown, contour: .circle(radius: 0.031), heights: [0, 0.01], detail: true)
        addKnob(to: &builder, rim: top, at: crown, contour: .circle(radius: 0.036), heights: [0.01, 0.034])
        
        for tick in 0..<28 {
            let angle = 2 * Float.pi * Float(tick) / 28
            let along = crown + cos(angle) * 0.0365
            let depth = sin(angle) * 0.0365
            
            builder.addLine([
                top.point(at: along, z: depth, height: 0.013),
                top.point(at: along, z: depth, height: 0.031)
            ], closed: false, detail: true)
        }
        
        // Top button
        addKnob(
            to: &builder,
            rim: top,
            at: top.distance(atX: 0.365),
            contour: .roundedRect(size: SIMD2(0.082, 0.03), cornerRadius: 0.015),
            heights: [0, 0.01]
        )
        
        // Power connector, on the left when worn
        addKnob(
            to: &builder,
            rim: top,
            at: top.distance(atX: 0.499),
            contour: .circle(radius: 0.014),
            heights: [0, 0.007]
        )
        
        // Air outlets on top
        for x: Float in [-0.15, 0.15] {
            addOpening(
                to: &builder,
                rim: top,
                at: top.distance(atX: x),
                contour: .roundedRect(size: SIMD2(0.25, 0.028), cornerRadius: 0.014)
            )
        }
        
        // Air intakes at the bottom, three staggered rows on each side
        for side: Float in [-1, 1] {
            let start = bottom.distance(atX: side * 0.35)
            
            for row in -1...1 {
                for column in 0..<7 {
                    let shift = (Float(column) + (row == 0 ? 0.5 : 0)) * 0.026
                    
                    addOpening(
                        to: &builder,
                        rim: bottom,
                        at: start + side * shift,
                        contour: .circle(center: SIMD2(0, Float(row) * 0.024), radius: 0.0085, segments: 10),
                        flipped: true
                    )
                }
            }
            
            // Downward cameras
            let camera = bottom.distance(atX: side * 0.225)
            addOpening(
                to: &builder,
                rim: bottom,
                at: camera,
                contour: .roundedRect(size: SIMD2(0.06, 0.036), cornerRadius: 0.018),
                flipped: true
            )
            addOpening(to: &builder, rim: bottom, at: camera, contour: .circle(radius: 0.012), flipped: true)
        }
        
        return try builder.makePart()
    }
    
    /// Solid standing on the outer wall of the frame
    private static func addKnob(
        to builder: inout VisionIntroPartBuilder,
        rim: VisionIntroRim,
        at distance: Float,
        contour: VisionIntroContour,
        heights: [Float],
        detail: Bool = false
    ) {
        let rows = heights.map { height in
            contour.points.map { rim.point(at: distance + $0.x, z: $0.y, height: height) }
        }
        
        builder.addWall(rows)
        
        if let cap = heights.last {
            // The upper and lower edges run along the wall, so the cap can be filled between them
            builder.addSurface([contour.upper, contour.lower].map { edge in
                edge.map { rim.point(at: distance + $0.x, z: $0.y, height: cap) }
            })
        }
        
        for row in rows {
            builder.addLine(row, closed: true, detail: detail)
        }
    }
    
    private static func addOpening(
        to builder: inout VisionIntroPartBuilder,
        rim: VisionIntroRim,
        at distance: Float,
        contour: VisionIntroContour,
        flipped: Bool = false
    ) {
        // Follows the curved wall on the long straight edges
        let points = contour.subdivided(maxLength: 0.01).points
        
        builder.addLine(
            points.map { rim.point(at: distance + $0.x, z: $0.y, height: 0.001, flipped: flipped) },
            closed: true,
            detail: true
        )
    }
    
    // MARK: - Light seal
    
    static func makeSeal() throws -> VisionIntroPart {
        let outer = [outline.inset(by: 0.02), outline.inset(by: 0.034)]
        let inner = [outline.inset(by: 0.05), outline.inset(by: 0.07)]
        let front: Float = -0.066
        let back: Float = -0.19
        
        var builder = VisionIntroPartBuilder()
        builder.addWall(outer[0], front, outer[1], back)
        builder.addWall(inner[0], front, inner[1], back)
        builder.addWall(outer[0], front, inner[0], front)
        builder.addWall(outer[1], back, inner[1], back)
        
        builder.addLine(outer[0], z: front)
        builder.addLine(inner[0], z: front)
        builder.addLine(outer[1], z: back)
        builder.addLine(inner[1], z: back)
        
        // Seam between the fabric and the cushion
        builder.addLine(outline.inset(by: 0.0305), z: -0.155, detail: true)
        
        return try builder.makePart()
    }
    
    // MARK: - Shared
    
    /// Thin ring carrying the parts of a layer
    private static func addCarrier(to builder: inout VisionIntroPartBuilder, from back: Float, to front: Float) {
        builder.addRing(interior, outline.inset(by: 0.078), from: back, to: front)
    }
}
