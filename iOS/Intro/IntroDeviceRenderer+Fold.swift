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
            
            if space.showsBack {
                drawStillBody(&slid, in: bounds, fold: pose.fold)
            } else {
                drawBentBody(&layer, in: space, shadedIn: bounds)
            }
        }
        
        var slid = context
        slid.concatenate(slide)
        drawStillDisplay(&slid, home: home, in: space, pose: pose)
        
        drawUnderDisplayCamera(
            slid,
            on: IntroPlane(layer: 0, leaf: .whole),
            opacity: detailOpacity * (1 - pose.screenOn)
        )
        
        if space.showsBack {
            drawScreenOutline(
                slid,
                model.screenShape().applying(front),
                within: model.half(.right).applying(front),
                opacity: 0.3 * detailOpacity
            )
            
            // The frame only fades once the device is almost open
            drawMovingBody(&context, in: space, fold: pose.fold)
            drawCover(&context, moving.housing, cover: cover ?? home, in: space, pose: pose)
        } else {
            drawBend(&context, home: home, in: space, shadedIn: bounds, pose: pose)
            drawInnerDisplay(&context, home: home, in: space, shadedIn: bounds, pose: pose)
            context.stroke(space.bent(model.screenShape()), with: .color(.white.opacity(0.3 * detailOpacity)), lineWidth: 0.8)
        }
    }
    
    // MARK: - Unfolded side
    
    /// Both halves as one block that follows the bend
    private func drawBentBody(_ context: inout GraphicsContext, in space: IntroFoldSpace, shadedIn bounds: CGRect) {
        let corner = CGPoint.zero
        let near = space.place(corner)
        let far = space.place(corner, depth: space.depth)
        let steps = min(max(Int(hypot(far.x - near.x, far.y - near.y)), 1), 12)
        
        let copies = (0...steps).map { step in
            space.bent(model.body, depth: space.depth * CGFloat(step) / CGFloat(steps))
        }
        
        block(&context, copies: copies, lineOpacity: 0.85, lineWidth: 1, faceShades: Self.faceShades, faceBounds: bounds)
    }
    
    /// Draws the curved part of the display in strips, each one a bit further turned than the previous one
    private func drawBend(
        _ context: inout GraphicsContext,
        home: IntroScreenshot?,
        in space: IntroFoldSpace,
        shadedIn bounds: CGRect,
        pose: IntroPose
    ) {
        // Every strip reaches under the next one, there would be thin gaps otherwise
        let overlap: CGFloat = 0.006
        let screen = model.screen
        
        for (near, far) in zip(space.bend, space.bend.dropFirst()) {
            let area = CGRect(x: far.x - overlap, y: screen.minY, width: near.x - far.x + overlap, height: screen.height)
            let strip = space.bent(Path(area))
            
            // It would show through the edges of the image
            if pose.screenOn < 1 {
                context.fill(strip, with: faceShading(in: bounds, shades: Self.faceShades))
            }
            
            if pose.screenOn > 0 {
                if let home {
                    var image = context
                    image.opacity = pose.screenOn
                    image.clip(to: strip)
                    image.concatenate(space.transform(from: far.x, to: near.x))
                    drawUpright(&image, home, in: screen)
                } else {
                    cutOut(context, strip, opacity: pose.screenOn)
                }
            }
            
            context.fill(strip, with: .linearGradient(
                Gradient(colors: [.black.opacity(shade(near.angle)), .black.opacity(shade(far.angle))]),
                startPoint: space.place(CGPoint(x: near.x, y: screen.midY)),
                endPoint: space.place(CGPoint(x: far.x, y: screen.midY))
            ))
        }
    }
    
    // MARK: - Halves
    
    private func drawStillBody(_ context: inout GraphicsContext, in bounds: CGRect, fold: Double) {
        drawDisplayBody(&context, half(.right, fold: fold), on: IntroPlane(layer: 0, leaf: .whole), in: bounds, progress: 1, opacity: 1)
    }
    
    private func drawStillDisplay(_ context: inout GraphicsContext, home: IntroScreenshot?, in space: IntroFoldSpace, pose: IntroPose) {
        // Completely covered while folded
        guard pose.screenOn > 0, pose.fold < 1 else {
            return
        }
        
        // Reaches under the other part, there would be a thin gap otherwise
        let start = space.bend[0].x - 0.004
        let area = Path(CGRect(x: start, y: 0, width: model.size.width, height: model.size.height))
        let screen = model.screenShape(cornerScale: 1 - cornerSpill(pose)).intersection(area)
        
        drawHome(context, home, on: screen, plane: IntroPlane(layer: 0, leaf: .whole), opacity: pose.screenOn)
    }
    
    private func drawMovingBody(_ context: inout GraphicsContext, in space: IntroFoldSpace, fold: Double) {
        let body = half(.left, fold: fold)
        
        // The outer corner moves the most
        let corner = CGPoint.zero
        let near = corner.applying(space.displayProjection)
        let far = corner.applying(space.projection(depth: space.depth))
        let steps = min(max(Int(hypot(far.x - near.x, far.y - near.y)), 1), 12)
        
        // Seen from its outer side, so the furthest copy from the display is the nearest to the user
        let copies = (0...steps).reversed().map { step in
            body.projected(space.projection(depth: space.depth * CGFloat(step) / CGFloat(steps)))
        }
        
        block(&context, copies: copies, lineOpacity: 0.85, lineWidth: 1, faceShades: Self.faceShades)
    }
    
    /// Flat part of the moving half
    private func drawInnerDisplay(
        _ context: inout GraphicsContext,
        home: IntroScreenshot?,
        in space: IntroFoldSpace,
        shadedIn bounds: CGRect,
        pose: IntroPose
    ) {
        let end = space.bend[space.bend.count - 1].x
        
        let screen = model.screenShape(cornerScale: 1 - cornerSpill(pose))
            .intersection(Path(CGRect(x: 0, y: 0, width: end, height: model.size.height)))
            .projected(space.displayProjection)
        
        // The last strip of the bend would show through while the display is off
        if pose.screenOn < 1 {
            context.fill(screen, with: faceShading(in: bounds, shades: Self.faceShades))
        }
        
        if pose.screenOn > 0 {
            if let home {
                drawImage(context, home, in: model.screen, on: screen, projection: space.displayProjection, shift: space.shift, opacity: pose.screenOn)
            } else {
                cutOut(context, screen, opacity: pose.screenOn)
            }
        }
        
        context.fill(screen, with: .color(.black.opacity(shade(space.angle))))
    }
    
    private func drawCover(_ context: inout GraphicsContext, _ housing: IntroHousing, cover: IntroScreenshot?, in space: IntroFoldSpace, pose: IntroPose) {
        guard let coverScreen = housing.coverScreen else {
            return
        }
        
        let projection = space.backProjection
        let screen = coverScreen.projected(projection)
        
        context.fill(screen, with: .color(Color(white: 0.03)))
        
        if pose.coverOn > 0, let cover {
            drawImage(context, cover, in: coverScreen.boundingRect, on: screen, projection: projection, shift: space.shift, opacity: pose.coverOn)
        }
        
        context.fill(screen, with: .color(.black.opacity(shade(space.angle))))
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
    
    /// Without a snapshot the display is a window to the live view behind the intro
    private func cutOut(_ context: GraphicsContext, _ shape: Path, opacity: Double) {
        var window = context
        window.opacity = opacity
        window.blendMode = .destinationOut
        window.fill(shape, with: .color(.black))
    }
    
    /// The display gets darker as it turns away from the user
    private func shade(_ angle: Double) -> Double {
        0.45 * sin(angle)
    }
}
#endif
