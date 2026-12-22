#if os(iOS)
import SwiftUI

extension IntroDeviceRenderer {
    /// Draws an unfolded device closing like a book, its outer display ends up in front
    func drawFolding(_ context: inout GraphicsContext, home: IntroScreenshot?, cover: IntroScreenshot?, pose: IntroPose) {
        guard
            let moving = model.leaves.first(where: { $0.side == .left }),
            let still = model.leaves.first(where: { $0.side == .right })
        else {
            return
        }
        
        let front = projection.transform(IntroPlane(layer: 0, leaf: .whole))
        let space = IntroFoldSpace(model: model, fold: pose.fold, front: front)
        let detailOpacity = min((1 - pose.zoom) / 0.4, 1)
        
        // The still half only slides
        let slide = front.inverted().concatenating(space.stillTransform)
        
        // Shaded together, so the halves look like one display
        let bounds = model.body.applying(space.stillTransform).boundingRect
        
        // Fades as a whole, the edges between the halves would show through otherwise
        var frame = context
        frame.opacity = pose.frameOpacity
        
        frame.drawLayer { layer in
            var slid = layer
            slid.concatenate(slide)
            drawButtons(&slid, of: still, facingUser: false, opacity: pose.buttonOpacity)
            drawStillBody(&slid, in: bounds, fold: pose.fold)
            
            guard !space.showsBack else {
                return
            }
            
            drawMovingBody(&layer, in: space, shadedIn: bounds, fold: pose.fold)
            
            hideHinge(
                layer,
                from: hinge.top.applying(space.stillTransform),
                to: hinge.bottom.applying(space.stillTransform),
                in: bounds,
                opacity: 1
            )
        }
        
        var slid = context
        slid.concatenate(slide)
        drawStillDisplay(&slid, home: home, pose: pose, detailOpacity: detailOpacity)
        
        if space.showsBack {
            // The frame only fades once the device is almost open
            drawMovingBody(&context, in: space, shadedIn: nil, fold: pose.fold)
            drawCover(&context, moving.housing, cover: cover ?? home, in: space, pose: pose)
        } else {
            drawInnerDisplay(&context, home: home, in: space, pose: pose, detailOpacity: detailOpacity)
        }
    }
    
    // MARK: - Halves
    
    private func drawStillBody(_ context: inout GraphicsContext, in bounds: CGRect, fold: Double) {
        drawDisplayBody(&context, half(.right, fold: fold), on: IntroPlane(layer: 0, leaf: .whole), in: bounds, progress: 1, opacity: 1)
    }
    
    private func drawStillDisplay(_ context: inout GraphicsContext, home: IntroScreenshot?, pose: IntroPose, detailOpacity: Double) {
        let plane = IntroPlane(layer: 0, leaf: .whole)
        let transform = projection.transform(plane)
        
        // Completely covered while folded
        if pose.screenOn > 0, pose.fold < 1 {
            // Reaches under the other half, there would be a thin gap otherwise
            let area = Path(CGRect(x: model.size.width / 2 - 0.004, y: 0, width: model.size.width, height: model.size.height))
            drawHome(context, home, on: model.screenShape(cornerScale: 1 - cornerSpill(pose)).intersection(area), plane: plane, opacity: pose.screenOn)
        }
        
        drawScreenOutline(
            context,
            model.screenShape().applying(transform),
            within: model.half(.right).applying(transform),
            opacity: 0.3 * detailOpacity
        )
    }
    
    private func drawMovingBody(_ context: inout GraphicsContext, in space: IntroFoldSpace, shadedIn bounds: CGRect?, fold: Double) {
        let body = half(.left, fold: fold)
        
        // The outer corner moves the most
        let corner = CGPoint.zero
        let near = corner.applying(space.displayProjection)
        let far = corner.applying(space.projection(depth: space.depth))
        let steps = min(max(Int(hypot(far.x - near.x, far.y - near.y)), 1), 12)
        
        var copies = (0...steps).map { step in
            body.projected(space.projection(depth: space.depth * CGFloat(step) / CGFloat(steps)))
        }
        
        if space.showsBack {
            copies.reverse()
        }
        
        block(&context, copies: copies, lineOpacity: 0.85, lineWidth: 1, faceShades: Self.faceShades, faceBounds: bounds)
    }
    
    private func drawInnerDisplay(
        _ context: inout GraphicsContext,
        home: IntroScreenshot?,
        in space: IntroFoldSpace,
        pose: IntroPose,
        detailOpacity: Double
    ) {
        let screen = model.screenShape(cornerScale: 1 - cornerSpill(pose))
            .intersection(model.half(.left))
            .projected(space.displayProjection)
        
        if pose.screenOn > 0 {
            if let home {
                drawImage(context, home, in: model.screen, on: screen, projection: space.displayProjection, shift: space.shift, opacity: pose.screenOn)
            } else {
                var window = context
                window.opacity = pose.screenOn
                window.blendMode = .destinationOut
                window.fill(screen, with: .color(.black))
            }
        }
        
        context.fill(screen, with: .color(.black.opacity(shade(space))))
        
        drawScreenOutline(
            context,
            model.screenShape().projected(space.displayProjection),
            within: model.half(.left).projected(space.displayProjection),
            opacity: 0.3 * detailOpacity
        )
    }
    
    private func drawCover(_ context: inout GraphicsContext, _ housing: IntroHousing, cover: IntroScreenshot?, in space: IntroFoldSpace, pose: IntroPose) {
        guard let coverScreen = housing.coverScreen else {
            return
        }
        
        let projection = space.backProjection
        let screen = coverScreen.projected(projection)
        
        context.fill(screen, with: .color(Color(white: 0.03)))
        
        if pose.screenOn > 0, let cover {
            drawImage(context, cover, in: coverScreen.boundingRect, on: screen, projection: projection, shift: space.shift, opacity: pose.screenOn)
        }
        
        context.fill(screen, with: .color(.black.opacity(shade(space))))
        context.stroke(screen, with: .color(.white.opacity(0.5)), lineWidth: 0.8)
        
        for detail in housing.details {
            let camera = detail.projected(projection)
            context.fill(camera, with: .color(.black))
            context.stroke(camera, with: .color(.white.opacity(0.5)), lineWidth: 0.8)
        }
    }
    
    // MARK: - Drawing
    
    /// Fills a part of the device with an image that keeps its perspective
    private func drawImage(
        _ context: GraphicsContext,
        _ image: IntroScreenshot,
        in bounds: CGRect,
        on shape: Path,
        projection: ProjectionTransform,
        shift: CGFloat,
        opacity: Double
    ) {
        // Flat position close to the final one, the filter does the rest
        let flat = CGAffineTransform(translationX: shift, y: 0)
            .concatenating(self.projection.transform(IntroPlane(layer: 0, leaf: .whole)))
        
        var context = context
        context.opacity = opacity
        context.clip(to: shape)
        
        // Without perspective the filter is a waste, it is slow with a large image
        if abs(projection.m13) < 0.0001 {
            context.concatenate(CGAffineTransform(
                a: projection.m11 / projection.m33,
                b: projection.m12 / projection.m33,
                c: projection.m21 / projection.m33,
                d: projection.m22 / projection.m33,
                tx: projection.m31 / projection.m33,
                ty: projection.m32 / projection.m33
            ))
        } else {
            context.addFilter(.projectionTransform(ProjectionTransform(flat.inverted()).concatenating(projection)))
            context.concatenate(flat)
        }
        
        drawUpright(&context, image, in: bounds)
    }
    
    /// A half of the body, its corners at the hinge are only rounded once the outer display is visible
    private func half(_ side: IntroLeafSide, fold: Double) -> Path {
        let width = model.size.width / 2
        let bounds = CGRect(x: side == .left ? 0 : width, y: 0, width: width, height: model.size.height)
        let outer = model.bodyCorner
        let hinge = 0.036 * max(fold * 2 - 1, 0)
        
        return IntroShape.rounded(bounds, corners: side == .left
            ? RectangleCornerRadii(topLeading: outer, bottomLeading: outer, bottomTrailing: hinge, topTrailing: hinge)
            : RectangleCornerRadii(topLeading: hinge, bottomLeading: hinge, bottomTrailing: outer, topTrailing: outer))
    }
    
    /// The moving half gets darker as it turns away from the user
    private func shade(_ space: IntroFoldSpace) -> Double {
        0.45 * sin(space.angle)
    }
}
#endif
