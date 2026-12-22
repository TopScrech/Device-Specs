#if os(iOS)
import SwiftUI

/// Draws the phone and its parts as solid blocks
struct IntroDeviceRenderer {
    let projection: IntroProjection
    let screenCorner: CGFloat
    let batteryCharge: Double
    let batteryTint: Color
    let glow: (IntroStep) -> Double
    
    // MARK: - Layers
    
    func drawBack(_ context: inout GraphicsContext, opacity: Double, buttonOpacity: Double) {
        drawButtons(&context, opacity: buttonOpacity) {
            !projection.shows($0)
        }
        
        drawHousingAndCameras(&context, opacity: opacity)
        
        drawButtons(&context, opacity: buttonOpacity) {
            projection.shows($0)
        }
    }
    
    private func drawHousingAndCameras(_ context: inout GraphicsContext, opacity: Double) {
        guard opacity > 0 else {
            return
        }
        
        context.drawLayer { layer in
            layer.opacity = opacity
            
            // Parts further from the user are drawn first
            if projection.showsTop(layer: 2) {
                drawHousing(&layer)
                line(&layer, IntroBlueprint.backGlass, layer: 2, opacity: 0.25)
                line(&layer, IntroBlueprint.magSafe, layer: 2, opacity: 0.35, dash: [2, 4])
                drawCameras(&layer)
            } else {
                drawCameras(&layer)
                drawHousing(&layer)
                drawCavity(&layer)
            }
        }
    }
    
    private func drawButtons(_ context: inout GraphicsContext, opacity: Double, where isIncluded: (IntroButtonSide) -> Bool) {
        guard opacity > 0 else {
            return
        }
        
        context.drawLayer { layer in
            layer.opacity = opacity
            
            for button in IntroButtonSide.allCases.filter(isIncluded).flatMap(IntroBlueprint.buttons) {
                solid(
                    &layer,
                    button,
                    layer: 2,
                    from: IntroBlueprint.buttonElevation.lowerBound,
                    to: IntroBlueprint.buttonElevation.upperBound,
                    lineWidth: 0.8
                )
            }
        }
    }
    
    func drawInternals(_ context: inout GraphicsContext, opacity: Double) {
        guard opacity > 0 else {
            return
        }
        
        context.drawLayer { layer in
            layer.opacity = opacity
            
            drawBoard(&layer)
            drawBattery(&layer)
        }
    }
    
    func drawDisplay(_ context: inout GraphicsContext, progress: Double, home: Image?, screenOn: Double, frameOpacity: Double, zoom: Double) {
        if progress < 1 {
            let body = IntroBlueprint.body(screenCorner: screenCorner).applying(projection.transform(layer: 0))
            context.stroke(body.trimmedPath(from: 0, to: progress), with: .color(.white.opacity(0.9)), lineWidth: 1.2)
        } else {
            context.drawLayer { layer in
                layer.opacity = frameOpacity
                solid(&layer, IntroBlueprint.body(screenCorner: screenCorner), layer: 0, from: -0.035, to: 0)
            }
        }
        
        // Fades out before the edges of the drawing leave the screen
        let detailOpacity = progress * min((1 - zoom) / 0.4, 1)
        let glow = glow(.display)
        let shape = IntroBlueprint.screen(corner: screenCorner)
        let screen = shape.applying(projection.transform(layer: 0))
        
        if glow > 0 {
            context.fill(screen, with: .color(.white.opacity(0.14 * glow)))
        }
        
        if screenOn > 0 {
            drawHome(context, home, on: shape, opacity: screenOn)
        }
        
        // Fills the corners once the frame is gone, a real display hides them but screen recordings don't
        let spill = max((zoom - 0.95) / 0.05, 0)
        
        if spill > 0 {
            let corners = IntroBlueprint.screen(corner: screenCorner * (1 - spill))
            drawHome(context, home, on: corners, opacity: spill)
        }
        
        line(&context, shape, layer: 0, opacity: (0.3 + 0.6 * glow) * detailOpacity)
        
        let island = IntroBlueprint.island.applying(projection.transform(layer: 0))
        context.fill(island, with: .color(.black.opacity(detailOpacity)))
        context.stroke(island, with: .color(.white.opacity(0.5 * detailOpacity)), lineWidth: 0.8)
    }
    
    /// Draws the Home view in phone units, so it rotates together with the display
    private func drawHome(_ context: GraphicsContext, _ home: Image?, on shape: Path, opacity: Double) {
        var context = context
        context.opacity = opacity
        context.concatenate(projection.transform(layer: 0))
        
        guard let home else {
            // Without a snapshot the display is a window to the live view behind the intro
            context.blendMode = .destinationOut
            context.fill(shape, with: .color(.black))
            return
        }
        
        let image = context.resolve(home)
        let bounds = shape.boundingRect
        let unit = projection.unitScale
        
        let scale = max(
            bounds.width * unit.width / image.size.width,
            bounds.height * unit.height / image.size.height
        )
        
        let size = CGSize(
            width: image.size.width * scale / unit.width,
            height: image.size.height * scale / unit.height
        )
        
        context.clip(to: shape)
        
        context.draw(image, in: CGRect(
            x: bounds.midX - size.width / 2,
            y: bounds.midY - size.height / 2,
            width: size.width,
            height: size.height
        ))
    }
    
    private func drawHousing(_ context: inout GraphicsContext) {
        solid(&context, IntroBlueprint.body(screenCorner: screenCorner), layer: 2, from: -IntroBlueprint.housingDepth, to: 0)
    }
    
    private func drawCameras(_ context: inout GraphicsContext) {
        let glow = glow(.camera)
        let plateauTop = 0.045
        let lensTop = 0.09
        let showsTop = projection.showsTop(layer: 2)
        
        let drawPlateau = { (context: inout GraphicsContext) in
            solid(&context, IntroBlueprint.plateau, layer: 2, from: 0, to: plateauTop, glow: glow * 0.3)
        }
        
        if showsTop {
            drawPlateau(&context)
            
            for detail in [IntroBlueprint.flash, IntroBlueprint.lidar] {
                solid(&context, detail, layer: 2, from: plateauTop, to: plateauTop + 0.008, lineOpacity: 0.6)
            }
            
            line(&context, IntroBlueprint.microphone, layer: 2, elevation: plateauTop, opacity: 0.6)
        }
        
        for center in IntroBlueprint.lensCenters {
            let radius = IntroBlueprint.lensRadius
            
            solid(&context, IntroBlueprint.circle(center, radius), layer: 2, from: plateauTop, to: lensTop, glow: glow)
            
            guard showsTop else {
                continue
            }
            
            let glass = IntroBlueprint.circle(center, radius * 0.76).applying(projection.transform(layer: 2, elevation: lensTop))
            
            context.fill(glass, with: .linearGradient(
                Gradient(colors: [Color(white: 0.3), .black, .black]),
                startPoint: CGPoint(x: glass.boundingRect.minX, y: glass.boundingRect.minY),
                endPoint: CGPoint(x: glass.boundingRect.maxX, y: glass.boundingRect.maxY)
            ))
            
            context.stroke(glass, with: .color(.white.opacity(0.45 + 0.4 * glow)), lineWidth: 0.8)
            line(&context, IntroBlueprint.circle(center, radius * 0.36), layer: 2, elevation: lensTop, opacity: 0.4 + 0.6 * glow)
        }
        
        if !showsTop {
            drawPlateau(&context)
        }
    }
    
    /// Inside of the back housing, a tray that receives the internals
    private func drawCavity(_ context: inout GraphicsContext) {
        let floor = -0.02
        let rim = IntroBlueprint.cavity.applying(projection.transform(layer: 2, elevation: -IntroBlueprint.housingDepth))
        
        var cavity = context
        cavity.clip(to: rim)
        cavity.fill(rim, with: .color(Color(white: 0.03)))
        
        let base = IntroBlueprint.cavity.applying(projection.transform(layer: 2, elevation: floor))
        cavity.fill(base, with: .color(Color(white: 0.09)))
        line(&cavity, IntroBlueprint.cavity, layer: 2, elevation: floor, opacity: 0.35)
        
        // Charging coil
        for scale in [1, 0.9, 0.8, 0.7] {
            let coil = IntroBlueprint.circle(IntroBlueprint.magSafeCenter, IntroBlueprint.magSafeRadius * scale)
            line(&cavity, coil, layer: 2, elevation: floor, opacity: 0.4)
        }
        
        for center in IntroBlueprint.lensCenters {
            line(&cavity, IntroBlueprint.circle(center, IntroBlueprint.lensRadius), layer: 2, elevation: floor, opacity: 0.5)
            line(&cavity, IntroBlueprint.circle(center, IntroBlueprint.lensRadius * 0.6), layer: 2, elevation: floor, opacity: 0.3)
        }
        
        context.stroke(rim, with: .color(.white.opacity(0.6)), lineWidth: 0.8)
    }
    
    private func drawBoard(_ context: inout GraphicsContext) {
        let processorGlow = glow(.processor)
        
        solid(&context, IntroBlueprint.board, layer: 1, from: -0.025, to: 0)
        
        for passive in IntroBlueprint.passives {
            solid(&context, passive, layer: 1, from: 0, to: 0.012, lineOpacity: 0.4, lineWidth: 0.6)
        }
        
        solid(&context, IntroBlueprint.storage, layer: 1, from: 0, to: 0.035, glow: glow(.storage))
        solid(&context, IntroBlueprint.processor, layer: 1, from: 0, to: 0.03, glow: processorGlow)
        solid(&context, IntroBlueprint.processorLid, layer: 1, from: 0.03, to: 0.06, glow: processorGlow)
        solid(&context, IntroBlueprint.memory, layer: 1, from: 0, to: 0.035, glow: glow(.memory))
        solid(&context, IntroBlueprint.modem, layer: 1, from: 0, to: 0.025, lineOpacity: 0.55)
        solid(&context, IntroBlueprint.shield, layer: 1, from: 0, to: 0.03, lineOpacity: 0.55)
    }
    
    private func drawBattery(_ context: inout GraphicsContext) {
        let top = 0.05
        let glow = glow(.battery)
        let transform = projection.transform(layer: 1, elevation: top)
        let cell = IntroBlueprint.batteryCell.applying(transform)
        
        solid(&context, IntroBlueprint.battery, layer: 1, from: -0.025, to: top, glow: glow * 0.4)
        
        var fill = context
        fill.clip(to: cell)
        
        fill.fill(IntroBlueprint.batteryCharge(batteryCharge).applying(transform), with: .linearGradient(
            Gradient(colors: [batteryTint.opacity(0.45), batteryTint.opacity(0.85)]),
            startPoint: CGPoint(x: cell.boundingRect.midX, y: cell.boundingRect.minY),
            endPoint: CGPoint(x: cell.boundingRect.midX, y: cell.boundingRect.maxY)
        ))
        
        context.stroke(cell, with: .color(batteryCharge > 0 ? batteryTint : .white.opacity(0.3)), lineWidth: 0.8 + glow)
    }
    
    // MARK: - Primitives
    
    /// A block with an outlined silhouette, dark sides and a lit face towards the user
    private func solid(
        _ context: inout GraphicsContext,
        _ shape: Path,
        layer: Int,
        from bottom: CGFloat,
        to top: CGFloat,
        glow: Double = 0,
        lineOpacity: Double = 0.85,
        lineWidth: CGFloat = 1
    ) {
        let showsTop = projection.showsTop(layer: layer)
        let near = projection.transform(layer: layer, elevation: showsTop ? top : bottom)
        let far = projection.transform(layer: layer, elevation: showsTop ? bottom : top)
        let face = shape.applying(near)
        let depth = CGVector(dx: far.tx - near.tx, dy: far.ty - near.ty)
        let steps = max(Int(hypot(depth.dx, depth.dy).rounded(.up)), 1)
        
        // Overlapping copies merge into the silhouette of the extruded shape
        var silhouette = Path()
        
        for step in 0...steps {
            let progress = CGFloat(step) / CGFloat(steps)
            silhouette.addPath(face.offsetBy(dx: depth.dx * progress, dy: depth.dy * progress))
        }
        
        let lineColor = Color.white.opacity(lineOpacity + (1 - lineOpacity) * glow)
        
        // The fill covers the inner half of the stroke, leaving a clean outer edge
        context.stroke(silhouette, with: .color(.black), style: StrokeStyle(lineWidth: lineWidth * 2, lineJoin: .round))
        
        if glow > 0 {
            var halo = context
            halo.addFilter(.shadow(color: .white.opacity(0.8 * glow), radius: 7))
            halo.fill(face, with: .color(.white))
        }
        
        context.stroke(silhouette, with: .color(lineColor), style: StrokeStyle(lineWidth: lineWidth * 2, lineJoin: .round))
        context.fill(silhouette, with: .color(Color(white: 0.05)))
        
        let bounds = face.boundingRect
        
        context.fill(face, with: .linearGradient(
            Gradient(colors: [Color(white: 0.15 + 0.3 * glow), Color(white: 0.07 + 0.2 * glow)]),
            startPoint: CGPoint(x: bounds.midX, y: bounds.minY),
            endPoint: CGPoint(x: bounds.midX, y: bounds.maxY)
        ))
        
        context.stroke(face, with: .color(lineColor), lineWidth: lineWidth)
    }
    
    private func line(
        _ context: inout GraphicsContext,
        _ shape: Path,
        layer: Int,
        elevation: CGFloat = 0,
        opacity: Double,
        dash: [CGFloat] = []
    ) {
        context.stroke(
            shape.applying(projection.transform(layer: layer, elevation: elevation)),
            with: .color(.white.opacity(opacity)),
            style: StrokeStyle(lineWidth: 0.8, lineCap: .round, dash: dash)
        )
    }
}
#endif
