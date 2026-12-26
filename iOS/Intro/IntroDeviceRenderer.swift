#if os(iOS)
import SwiftUI

/// Draws the device and its parts as solid blocks
struct IntroDeviceRenderer {
    let model: IntroModel
    let projection: IntroProjection
    let batteryCharge: Double
    let batteryTint: Color
    let chipName: String?
    let glow: (IntroStep) -> Double
    
    // MARK: - Layers
    
    func drawBack(_ context: inout GraphicsContext, opacity: Double, buttonOpacity: Double) {
        for leaf in leaves(on: 2) {
            drawButtons(&context, of: leaf, facingUser: false, opacity: buttonOpacity)
            drawHousingAndCameras(&context, of: leaf, opacity: opacity)
            drawButtons(&context, of: leaf, facingUser: true, opacity: buttonOpacity)
            drawPorts(&context, of: leaf, opacity: opacity)
        }
    }
    
    func drawInternals(_ context: inout GraphicsContext, opacity: Double) {
        guard opacity > 0 else {
            return
        }
        
        context.drawLayer { layer in
            layer.opacity = opacity
            
            for leaf in leaves(on: 1) {
                drawInternals(&layer, of: leaf)
            }
        }
    }
    
    func drawDisplay(_ context: inout GraphicsContext, progress: Double, home: IntroScreenshot?, screenOn: Double, pose: IntroPose) {
        let isFlat = model.bend * pose.bend < 0.0001
        
        // Two flat halves are drawn as one, so there is no seam between them
        let parts = isFlat
            ? [(plane: IntroPlane(layer: 0, leaf: .whole), body: model.body, screen: model.screenShape())]
            : leaves(on: 0).map { (plane: IntroPlane(layer: 0, leaf: $0.side), body: $0.body, screen: $0.screen) }
        
        let bounds = parts
            .map { $0.body.applying(projection.transform($0.plane)).boundingRect }
            .reduce(CGRect.null) { $0.union($1) }
        
        // Fades out before the edges of the drawing leave the screen
        let detailOpacity = progress * min((1 - pose.zoom) / 0.4, 1)
        let glow = glow(.display)
        
        for part in parts {
            drawDisplayBody(&context, part.body, on: part.plane, in: bounds, progress: progress, opacity: pose.frameOpacity)
        }
        
        // The display is a single sheet, its halves have no edge between them while both are visible
        if !isFlat, progress >= 1, parts.allSatisfy({ projection.showsTop($0.plane) }) {
            let transform = projection.transform(IntroPlane(layer: 0, leaf: .left))
            hideHinge(context, from: hinge.top.applying(transform), to: hinge.bottom.applying(transform), in: bounds, opacity: pose.frameOpacity)
        }
        
        for part in parts {
            if glow > 0 {
                let screen = part.screen.applying(projection.transform(part.plane))
                context.fill(screen, with: .color(.white.opacity(0.14 * glow)))
            }
            
            if screenOn > 0 {
                drawHome(context, home, on: part.screen, plane: part.plane, opacity: screenOn)
            }
            
            drawScreenOutline(
                context,
                model.screenShape().applying(projection.transform(part.plane)),
                within: model.half(part.plane.leaf).applying(projection.transform(part.plane)),
                opacity: (0.3 + 0.6 * glow) * detailOpacity
            )
        }
        
        let plane = IntroPlane(layer: 0, leaf: .whole)
        
        let spill = cornerSpill(pose)
        
        if spill > 0 {
            drawHome(context, home, on: model.screenShape(cornerScale: 1 - spill), plane: plane, opacity: spill)
        }
        
        for detail in model.frontDetails {
            line(&context, detail, on: plane, opacity: 0.5 * detailOpacity)
        }
        
        if let cutout = model.cutout {
            drawCutout(context, cutout, on: plane, opacity: detailOpacity)
        }
        
        // Lies on one of the halves, so it follows the bend
        drawUnderDisplayCamera(
            context,
            on: isFlat ? plane : IntroPlane(layer: 0, leaf: .right),
            opacity: detailOpacity * (1 - screenOn)
        )
    }
    
    /// Hidden by the image once the display is on
    func drawUnderDisplayCamera(_ context: GraphicsContext, on plane: IntroPlane, opacity: Double) {
        guard opacity > 0, let camera = model.underDisplayCamera else {
            return
        }
        
        drawCutout(context, IntroShape.circle(camera.center, camera.radius), on: plane, opacity: opacity)
    }
    
    private func drawCutout(_ context: GraphicsContext, _ shape: Path, on plane: IntroPlane, opacity: Double) {
        let cutout = shape.applying(projection.transform(plane))
        
        context.fill(cutout, with: .color(.black.opacity(opacity)))
        context.stroke(cutout, with: .color(.white.opacity(0.5 * opacity)), lineWidth: 0.8)
    }
    
    /// Fills the corners once the frame is gone, a real display hides them but screen recordings don't
    func cornerSpill(_ pose: IntroPose) -> Double {
        max((pose.zoom - 0.95) / 0.05, 0)
    }
    
    var hinge: (top: CGPoint, bottom: CGPoint) {
        (CGPoint(x: model.size.width / 2, y: 0), CGPoint(x: model.size.width / 2, y: model.size.height))
    }
    
    /// Paints over the outlines two halves of a display have in the middle
    func hideHinge(_ context: GraphicsContext, from start: CGPoint, to end: CGPoint, in bounds: CGRect, opacity: Double) {
        let length = hypot(end.x - start.x, end.y - start.y)
        
        guard length > 4 else {
            return
        }
        
        // Keeps the outline of the device at both ends
        let inset = CGVector(dx: (end.x - start.x) / length, dy: (end.y - start.y) / length)
        
        let hinge = Path {
            $0.move(to: CGPoint(x: start.x + inset.dx, y: start.y + inset.dy))
            $0.addLine(to: CGPoint(x: end.x - inset.dx, y: end.y - inset.dy))
        }
        
        var context = context
        context.opacity = opacity
        context.stroke(hinge, with: faceShading(in: bounds, shades: Self.faceShades), lineWidth: 3)
    }
    
    /// Outline of the whole display limited to one of its halves, so there is no line between them
    func drawScreenOutline(_ context: GraphicsContext, _ screen: Path, within half: Path, opacity: Double) {
        var context = context
        context.clip(to: half)
        context.stroke(screen, with: .color(.white.opacity(opacity)), lineWidth: 0.8)
    }
    
    /// Parts of the device ordered back to front
    private func leaves(on layer: Int) -> [IntroLeaf] {
        guard model.isFoldable else {
            return model.leaves
        }
        
        let distance = { (leaf: IntroLeaf) in
            let bounds = layer == 2 ? leaf.housing.body.boundingRect : leaf.body.boundingRect
            
            return projection.center(of: bounds, on: IntroPlane(layer: layer, leaf: leaf.side)).y
        }
        
        return model.leaves.sorted { distance($0) < distance($1) }
    }
    
    // MARK: - Display
    
    func drawDisplayBody(_ context: inout GraphicsContext, _ body: Path, on plane: IntroPlane, in bounds: CGRect, progress: Double, opacity: Double) {
        guard progress >= 1 else {
            let transform = projection.transform(plane)
            let outline = model.body.applying(transform).trimmedPath(from: 0, to: progress)
            
            var context = context
            context.clip(to: model.half(plane.leaf).applying(transform))
            context.stroke(outline, with: .color(.white.opacity(0.9)), lineWidth: 1.2)
            return
        }
        
        context.drawLayer { layer in
            layer.opacity = opacity
            solid(&layer, body, on: plane, from: -0.035, to: 0, faceBounds: bounds)
        }
    }
    
    /// Draws the Home view in device units, so it rotates together with the display
    func drawHome(_ context: GraphicsContext, _ home: IntroScreenshot?, on shape: Path, plane: IntroPlane, opacity: Double) {
        var context = context
        context.opacity = opacity
        context.concatenate(projection.transform(plane))
        
        guard let home else {
            // Without a snapshot the display is a window to the live view behind the intro
            context.blendMode = .destinationOut
            context.fill(shape, with: .color(.black))
            return
        }
        
        context.clip(to: shape)
        drawUpright(&context, home, in: model.screen)
    }
    
    /// Fills an area with an image, regardless of how the device is held
    func drawUpright(_ context: inout GraphicsContext, _ image: IntroScreenshot, in area: CGRect) {
        let isUpright = model.quarterTurns.isMultiple(of: 2)
        let bounds = isUpright ? area.size : CGSize(width: area.height, height: area.width)
        let unit = projection.unitScale
        
        let scale = max(
            bounds.width * unit.width / image.size.width,
            bounds.height * unit.height / image.size.height
        )
        
        let size = CGSize(
            width: image.size.width * scale / unit.width,
            height: image.size.height * scale / unit.height
        )
        
        context.concatenate(model.upright(around: CGPoint(x: area.midX, y: area.midY)))
        context.draw(image.image(scale: scale), in: CGRect(x: -size.width / 2, y: -size.height / 2, width: size.width, height: size.height))
    }
    
    // MARK: - Back housing
    
    private func drawHousingAndCameras(_ context: inout GraphicsContext, of leaf: IntroLeaf, opacity: Double) {
        guard opacity > 0 else {
            return
        }
        
        let plane = IntroPlane(layer: 2, leaf: leaf.side)
        let housing = leaf.housing
        
        context.drawLayer { layer in
            layer.opacity = opacity
            
            // Parts further from the user are drawn first
            if projection.showsTop(plane) {
                drawHousing(&layer, housing, on: plane)
                drawSurface(&layer, housing, on: plane)
                drawCamera(&layer, housing.camera, on: plane)
            } else {
                drawCamera(&layer, housing.camera, on: plane)
                drawHousing(&layer, housing, on: plane)
                drawCavity(&layer, housing, on: plane)
            }
        }
    }
    
    private func drawHousing(_ context: inout GraphicsContext, _ housing: IntroHousing, on plane: IntroPlane) {
        solid(&context, housing.body, on: plane, from: -IntroHousing.depth, to: 0)
    }
    
    /// Everything flat on the back glass
    private func drawSurface(_ context: inout GraphicsContext, _ housing: IntroHousing, on plane: IntroPlane) {
        let transform = projection.transform(plane)
        
        if let coverScreen = housing.coverScreen {
            context.fill(coverScreen.applying(transform), with: .color(Color(white: 0.03)))
            line(&context, coverScreen, on: plane, opacity: 0.5)
        }
        
        for detail in housing.details {
            line(&context, detail, on: plane, opacity: 0.25)
        }
        
        for contact in housing.contacts {
            drawContact(&context, contact.applying(transform))
        }
        
        if let magSafe = housing.magSafe {
            for shape in [magSafe.ring, magSafe.bar] {
                context.fill(shape.applying(transform), with: .color(Color(white: 0.72)))
            }
        }
    }
    
    private func drawCamera(_ context: inout GraphicsContext, _ camera: IntroCamera?, on plane: IntroPlane) {
        guard let camera else {
            return
        }
        
        let glow = glow(.camera)
        let showsTop = projection.showsTop(plane)
        
        let drawBase = { (context: inout GraphicsContext) in
            if let base = camera.base {
                solid(&context, base, on: plane, from: 0, to: camera.baseHeight, glow: glow * 0.3)
            }
        }
        
        if showsTop {
            drawBase(&context)
            
            for detail in camera.details {
                solid(&context, detail, on: plane, from: camera.baseHeight, to: camera.detailHeight, lineOpacity: 0.6)
            }
            
            if let microphone = camera.microphone {
                line(&context, microphone, on: plane, elevation: camera.baseHeight, opacity: 0.6)
            }
        }
        
        let transform = projection.transform(plane)
        
        // Nearer lenses cover the ones behind them
        let lenses = camera.lenses.sorted {
            $0.center.applying(transform).y < $1.center.applying(transform).y
        }
        
        for lens in lenses {
            drawLens(&context, lens, of: camera, on: plane, showsTop: showsTop, glow: glow)
        }
        
        if !showsTop {
            drawBase(&context)
        }
    }
    
    private func drawLens(_ context: inout GraphicsContext, _ lens: IntroLens, of camera: IntroCamera, on plane: IntroPlane, showsTop: Bool, glow: Double) {
        solid(&context, IntroShape.circle(lens.center, lens.radius), on: plane, from: camera.baseHeight, to: camera.lensHeight, glow: glow)
        
        guard showsTop else {
            return
        }
        
        let glass = IntroShape.circle(lens.center, lens.radius * 0.76)
            .applying(projection.transform(plane, elevation: camera.lensHeight))
        
        context.fill(glass, with: .linearGradient(
            Gradient(colors: [Color(white: 0.3), .black, .black]),
            startPoint: CGPoint(x: glass.boundingRect.minX, y: glass.boundingRect.minY),
            endPoint: CGPoint(x: glass.boundingRect.maxX, y: glass.boundingRect.maxY)
        ))
        
        context.stroke(glass, with: .color(.white.opacity(0.45 + 0.4 * glow)), lineWidth: 0.8)
        line(&context, IntroShape.circle(lens.center, lens.radius * 0.36), on: plane, elevation: camera.lensHeight, opacity: 0.4 + 0.6 * glow)
    }
    
    /// Inside of the back housing, a tray that receives the internals
    private func drawCavity(_ context: inout GraphicsContext, _ housing: IntroHousing, on plane: IntroPlane) {
        let floor = -0.02
        let rim = housing.cavity.applying(projection.transform(plane, elevation: -IntroHousing.depth))
        
        var cavity = context
        cavity.clip(to: rim)
        cavity.fill(rim, with: .color(Color(white: 0.03)))
        
        let base = housing.cavity.applying(projection.transform(plane, elevation: floor))
        cavity.fill(base, with: .color(Color(white: 0.09)))
        line(&cavity, housing.cavity, on: plane, elevation: floor, opacity: 0.35)
        
        for ring in housing.coil {
            line(&cavity, ring, on: plane, elevation: floor, opacity: 0.45)
        }
        
        if let magSafe = housing.magSafe {
            drawMagnets(&cavity, magSafe, on: plane, floor: floor)
        }
        
        for lens in housing.camera?.lenses ?? [] {
            line(&cavity, IntroShape.circle(lens.center, lens.radius), on: plane, elevation: floor, opacity: 0.5)
            line(&cavity, IntroShape.circle(lens.center, lens.radius * 0.6), on: plane, elevation: floor, opacity: 0.3)
        }
        
        context.stroke(rim, with: .color(.white.opacity(0.6)), lineWidth: 0.8)
    }
    
    /// Magnets in a shallow tray on the inside of the back housing
    private func drawMagnets(_ context: inout GraphicsContext, _ magSafe: IntroMagSafe, on plane: IntroPlane, floor: CGFloat) {
        let transform = projection.transform(plane, elevation: floor)
        
        context.fill(magSafe.tray.applying(transform), with: .color(Color(white: 0.16)))
        context.fill(magSafe.trayHole.applying(transform), with: .color(Color(white: 0.09)))
        line(&context, magSafe.tray, on: plane, elevation: floor, opacity: 0.45)
        line(&context, magSafe.trayHole, on: plane, elevation: floor, opacity: 0.45)
        
        // Lower than the gaps are wide, so the sides never reach the next magnet
        for magnet in magSafe.magnets {
            solid(&context, magnet, on: plane, from: floor - 0.005, to: floor, lineOpacity: 0.3, lineWidth: 0.3, faceShades: (0.85, 0.65))
        }
    }
    
    // MARK: - Buttons
    
    func drawButtons(_ context: inout GraphicsContext, of leaf: IntroLeaf, facingUser: Bool, opacity: Double) {
        let buttons = model.buttons.filter {
            $0.leaf == leaf.side && projection.shows($0.edge, leaf: leaf.side) == facingUser
        }
        
        guard opacity > 0, !buttons.isEmpty else {
            return
        }
        
        context.drawLayer { layer in
            layer.opacity = opacity
            
            for button in buttons {
                drawButton(&layer, button, facesUser: facingUser)
            }
        }
    }
    
    private func drawButton(_ context: inout GraphicsContext, _ button: IntroButton, facesUser: Bool) {
        let base = projection.transform(edge: button.edge, leaf: button.leaf)
        let cap = projection.transform(edge: button.edge, leaf: button.leaf, height: button.height)
        
        block(
            &context,
            button.shape,
            near: facesUser ? cap : base,
            far: facesUser ? base : cap,
            lineOpacity: 0.85,
            lineWidth: 0.6,
            faceShades: (0.32, 0.2)
        )
        
        if facesUser, let inset = button.inset {
            context.stroke(inset.applying(cap), with: .color(.white.opacity(0.45)), lineWidth: 0.5)
        }
    }
    
    // MARK: - Ports
    
    private func drawPorts(_ context: inout GraphicsContext, of leaf: IntroLeaf, opacity: Double) {
        let ports = model.ports.filter {
            $0.leaf == leaf.side && projection.shows($0.edge, leaf: leaf.side)
        }
        
        guard opacity > 0, !ports.isEmpty else {
            return
        }
        
        context.drawLayer { layer in
            layer.opacity = opacity
            
            for port in ports {
                let transform = projection.transform(edge: port.edge, leaf: port.leaf)
                
                if let opening = port.opening?.applying(transform) {
                    layer.fill(opening, with: .color(.black))
                    layer.stroke(opening, with: .color(.white.opacity(0.75)), lineWidth: 0.8)
                }
                
                for contact in port.contacts {
                    drawContact(&layer, contact.applying(transform))
                }
            }
        }
    }
    
    /// Metal pin of a connector
    private func drawContact(_ context: inout GraphicsContext, _ contact: Path) {
        context.fill(contact, with: .color(Color(white: 0.72)))
    }
    
    // MARK: - Internals
    
    private func drawInternals(_ context: inout GraphicsContext, of leaf: IntroLeaf) {
        let plane = IntroPlane(layer: 1, leaf: leaf.side)
        let internals = leaf.internals
        
        for board in internals.parts where board.bottom < 0 {
            drawPart(&context, board, on: plane)
        }
        
        var blocks: [(distance: CGFloat, draw: (inout GraphicsContext) -> Void)] = internals.parts
            .filter { $0.bottom >= 0 }
            .map { part in
                // A lid lies on top of its chip
                let distance = projection.center(of: part.shape.boundingRect, on: plane).y + part.bottom
                
                return (distance, { drawPart(&$0, part, on: plane) })
            }
        
        blocks += internals.batteries.map { battery in
            let distance = projection.center(of: battery.body.boundingRect, on: plane).y
            
            return (distance, { drawBattery(&$0, battery, on: plane) })
        }
        
        for block in blocks.sorted(by: { $0.distance < $1.distance }) {
            block.draw(&context)
        }
        
        if let lid = internals.lid {
            drawChipName(&context, on: lid, plane: plane)
        }
    }
    
    private func drawPart(_ context: inout GraphicsContext, _ part: IntroPart, on plane: IntroPlane) {
        solid(
            &context,
            part.shape,
            on: plane,
            from: part.bottom,
            to: part.top,
            glow: part.step.map(glow) ?? 0,
            lineOpacity: part.lineOpacity,
            lineWidth: part.lineWidth
        )
    }
    
    /// Printed on the lid of the processor, so it follows the perspective of the chip
    private func drawChipName(_ context: inout GraphicsContext, on lid: CGRect, plane: IntroPlane) {
        guard let chipName else {
            return
        }
        
        let text = context.resolve(
            Text(chipName)
                .font(.title.bold())
                .foregroundStyle(.white.opacity(0.9))
        )
        
        let unit = projection.unitScale
        let size = text.measure(in: CGSize(width: 1000, height: 1000))
        
        // Keeps the same size on the lid regardless of the name and the text size setting
        let scale = min(
            lid.width * unit.width * 0.5 / size.width,
            lid.height * unit.height * 0.35 / size.height
        )
        
        var surface = context
        surface.concatenate(projection.transform(plane, elevation: IntroInternals.lidElevation))
        surface.concatenate(model.upright(around: CGPoint(x: lid.midX, y: lid.midY)))
        surface.scaleBy(x: scale / unit.width, y: scale / unit.height)
        surface.draw(text, at: .zero)
    }
    
    private func drawBattery(_ context: inout GraphicsContext, _ battery: IntroBattery, on plane: IntroPlane) {
        let glow = glow(.battery)
        let transform = projection.transform(plane, elevation: IntroBattery.top)
        let cell = battery.cell.applying(transform)
        
        solid(&context, battery.body, on: plane, from: IntroBattery.bottom, to: IntroBattery.top, glow: glow * 0.4)
        
        var fill = context
        fill.clip(to: cell)
        
        fill.fill(chargedArea(of: battery).applying(transform), with: .linearGradient(
            Gradient(colors: [batteryTint.opacity(0.45), batteryTint.opacity(0.85)]),
            startPoint: CGPoint(x: cell.boundingRect.midX, y: cell.boundingRect.minY),
            endPoint: CGPoint(x: cell.boundingRect.midX, y: cell.boundingRect.maxY)
        ))
        
        context.stroke(cell, with: .color(batteryCharge > 0 ? batteryTint : .white.opacity(0.3)), lineWidth: 0.8 + glow)
    }
    
    /// Rises from the edge that is at the bottom while the device is held
    private func chargedArea(of battery: IntroBattery) -> Path {
        let bounds = battery.cell.boundingRect
        let turns = ((model.quarterTurns % 4) + 4) % 4
        let edge: CGRectEdge = [.maxYEdge, .maxXEdge, .minYEdge, .minXEdge][turns]
        let length = turns.isMultiple(of: 2) ? bounds.height : bounds.width
        
        return Path(bounds.divided(atDistance: length * batteryCharge, from: edge).slice)
    }
    
    // MARK: - Primitives
    
    static let faceShades = (top: 0.15, bottom: 0.07)
    
    func faceShading(in bounds: CGRect, shades: (top: Double, bottom: Double)) -> GraphicsContext.Shading {
        .linearGradient(
            Gradient(colors: [Color(white: shades.top), Color(white: shades.bottom)]),
            startPoint: CGPoint(x: bounds.midX, y: bounds.minY),
            endPoint: CGPoint(x: bounds.midX, y: bounds.maxY)
        )
    }
    
    /// A block with an outlined silhouette, dark sides and a lit face towards the user
    private func solid(
        _ context: inout GraphicsContext,
        _ shape: Path,
        on plane: IntroPlane,
        from bottom: CGFloat,
        to top: CGFloat,
        glow: Double = 0,
        lineOpacity: Double = 0.85,
        lineWidth: CGFloat = 1,
        faceShades: (top: Double, bottom: Double) = Self.faceShades,
        faceBounds: CGRect? = nil
    ) {
        let showsTop = projection.showsTop(plane)
        
        block(
            &context,
            shape,
            near: projection.transform(plane, elevation: showsTop ? top : bottom),
            far: projection.transform(plane, elevation: showsTop ? bottom : top),
            glow: glow,
            lineOpacity: lineOpacity,
            lineWidth: lineWidth,
            faceShades: faceShades,
            faceBounds: faceBounds
        )
    }
    
    /// Extrudes a shape between two parallel planes
    private func block(
        _ context: inout GraphicsContext,
        _ shape: Path,
        near: CGAffineTransform,
        far: CGAffineTransform,
        glow: Double = 0,
        lineOpacity: Double,
        lineWidth: CGFloat,
        faceShades: (top: Double, bottom: Double),
        faceBounds: CGRect? = nil
    ) {
        let face = shape.applying(near)
        let depth = CGVector(dx: far.tx - near.tx, dy: far.ty - near.ty)
        let length = hypot(depth.dx, depth.dy)
        
        // Small parts need closer copies, their tight corners look jagged otherwise
        let steps = max(Int(max(length, min(length * 3, 18)).rounded(.up)), 1)
        
        let copies = (0...steps).map { step in
            let progress = CGFloat(step) / CGFloat(steps)
            return face.offsetBy(dx: depth.dx * progress, dy: depth.dy * progress)
        }
        
        block(&context, copies: copies, glow: glow, lineOpacity: lineOpacity, lineWidth: lineWidth, faceShades: faceShades, faceBounds: faceBounds)
    }
    
    /// Overlapping copies merge into the silhouette of the extruded shape, the first one is the nearest
    func block(
        _ context: inout GraphicsContext,
        copies: [Path],
        glow: Double = 0,
        lineOpacity: Double,
        lineWidth: CGFloat,
        faceShades: (top: Double, bottom: Double),
        faceBounds: CGRect? = nil
    ) {
        guard let face = copies.first else {
            return
        }
        
        var silhouette = Path()
        
        for copy in copies {
            silhouette.addPath(copy)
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
        
        let shades = (top: faceShades.top + 0.3 * glow, bottom: faceShades.bottom + 0.2 * glow)
        context.fill(face, with: faceShading(in: faceBounds ?? face.boundingRect, shades: shades))
        
        context.stroke(face, with: .color(lineColor), lineWidth: lineWidth)
    }
    
    func line(
        _ context: inout GraphicsContext,
        _ shape: Path,
        on plane: IntroPlane,
        elevation: CGFloat = 0,
        opacity: Double
    ) {
        context.stroke(
            shape.applying(projection.transform(plane, elevation: elevation)),
            with: .color(.white.opacity(opacity)),
            style: StrokeStyle(lineWidth: 0.8, lineCap: .round)
        )
    }
}
#endif
