import SwiftUI
import simd

/// Half of a foldable or a whole device
struct SceneLeaf {
    /// Direction from the hinge, zero without one
    let side: Double
    let body: SceneBlock
    let buttons: [(block: SceneBlock, normal: SIMD3<Double>)]
    let ports: [ScenePort]
    let cameraBase: SceneBlock?
    let lenses: [SceneBlock]
    
    // Flat paths in the units of the intro
    let screen: Path
    let underDisplayCamera: Path?
    let back: Path
    let coverScreen: Path?
    let cameraDetails: [Path]
    let cameraBasePath: Path?
    let lensGlasses: [Path]
    
    let cameraBaseHeight: Double
    let lensHeight: Double
    
    init(
        _ leaf: IntroLeaf,
        model: IntroModel,
        front: CGAffineTransform,
        back: CGAffineTransform,
        depth: Double,
        elevationScale: Double
    ) {
        let camera = leaf.housing.camera
        let baseHeight = Double(camera?.baseHeight ?? 0) * elevationScale
        let lensHeight = Double(camera?.lensHeight ?? 0) * elevationScale
        let backDepth = -depth / 2
        
        side = Double(leaf.side.sign)
        body = SceneBlock(leaf.body.applying(front), from: depth / 2, to: backDepth)
        
        buttons = model.buttons.filter { $0.leaf == leaf.side }.map {
            Self.button($0, size: model.size, back: back, depth: depth)
        }
        
        ports = model.ports.filter { $0.leaf == leaf.side }.map {
            ScenePort($0, size: model.size, back: back, depth: depth)
        }
        
        cameraBase = camera?.base.map {
            SceneBlock($0.applying(back), from: backDepth, to: backDepth - baseHeight)
        }
        
        lenses = (camera?.lenses ?? []).map {
            SceneBlock(
                IntroShape.circle($0.center, $0.radius).applying(back),
                from: backDepth - baseHeight,
                to: backDepth - lensHeight
            )
        }
        
        screen = leaf.screen
        
        // Lies on one of the halves only
        underDisplayCamera = model.underDisplayCamera.flatMap {
            leaf.screen.contains($0.center) ? IntroShape.circle($0.center, $0.radius) : nil
        }
        
        self.back = leaf.housing.body
        coverScreen = leaf.housing.coverScreen
        cameraDetails = camera?.details ?? []
        cameraBasePath = camera?.base
        lensGlasses = (camera?.lenses ?? []).map { IntroShape.circle($0.center, $0.radius * 0.76) }
        cameraBaseHeight = baseHeight
        self.lensHeight = lensHeight
    }
    
    private static func button(
        _ button: IntroButton,
        size: CGSize,
        back: CGAffineTransform,
        depth: Double
    ) -> (block: SceneBlock, normal: SIMD3<Double>) {
        let bounds = button.shape.boundingRect
        
        // Starts inside of the body, so there is no gap at its rounded corners
        let corners = [(bounds.minX, -0.02), (bounds.maxX, -0.02), (bounds.maxX, button.height * 1.5), (bounds.minX, button.height * 1.5)]
            .map { button.edge.point(along: $0.0, height: $0.1, in: size).applying(back) }
        
        return (SceneBlock(corners, from: depth * 0.18, to: -depth * 0.18), button.edge.normal)
    }
}
