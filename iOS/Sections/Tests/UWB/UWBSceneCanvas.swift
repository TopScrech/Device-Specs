import ScrechKit
import simd

struct UWBSceneCanvas: View, Animatable {
    let peerName: String
    let time: TimeInterval
    let attitude: SceneAttitude
    let ownDevice: SceneDevice
    let ownBend: Double
    let peerDevice: SceneDevice
    let peerBend: Double
    /// Offset of the other iPhone in meters
    var peerOffset: SIMD3<Double>
    /// Distance in meters that fits in the scene
    var range: Double
    var peerVisibility: Double
    var directionVisibility: Double
    
    var animatableData: AnimatablePair<
        AnimatablePair<Double, AnimatablePair<Double, Double>>,
        AnimatablePair<Double, AnimatablePair<Double, Double>>
    > {
        get {
            AnimatablePair(
                AnimatablePair(peerOffset.x, AnimatablePair(peerOffset.y, peerOffset.z)),
                AnimatablePair(range, AnimatablePair(peerVisibility, directionVisibility))
            )
        }
        set {
            peerOffset = [newValue.first.first, newValue.first.second.first, newValue.first.second.second]
            range = newValue.second.first
            peerVisibility = newValue.second.second.first
            directionVisibility = newValue.second.second.second
        }
    }
    
    private var unitsPerMeter: Double {
        UWBSceneLayout.radius / range
    }
    
    var body: some View {
        Canvas { context, size in
            let projection = TopDownProjection(
                origin: CGPoint(x: size.width / 2, y: size.height / 2),
                scale: min(size.width, size.height) / 7.2
            )
            
            let own = SIMD3<Double>.zero
            let peer = attitude.screenTurn.act(peerOffset) * unitsPerMeter
            
            let ownPhone = ScenePhone(
                device: ownDevice,
                bend: ownBend,
                position: own,
                orientation: attitude.screenTurn * attitude.own,
                color: .blue,
                top: attitude.interfaceTop
            )
            
            let peerPhone = ScenePhone(
                device: peerDevice,
                bend: peerBend,
                position: peer,
                orientation: attitude.screenTurn * attitude.peer,
                color: .orange
            )
            
            drawFloor(in: context, projection)
            drawRipples(in: context, projection, around: own)
            drawRangeRings(in: context, projection, around: own)
            drawDistanceRing(in: context, projection, around: own)
            
            ownPhone.drawHeading(in: context, projection)
            
            if attitude.isPeerKnown {
                peerPhone.drawHeading(in: peerContext(context), projection)
            }
            
            drawLink(in: context, projection, from: own, to: peer)
            
            // The higher iPhone covers the other one
            if peer.y > own.y {
                ownPhone.draw(in: context, projection)
                drawPeer(peerPhone, in: context, projection)
            } else {
                drawPeer(peerPhone, in: context, projection)
                ownPhone.draw(in: context, projection)
            }
            
            // Labels stay on the outer sides of both iPhones, so that they never collide
            let isPeerBehind = peerVisibility > 0 && peer.z > 0
            let labelOffset = SIMD3<Double>(0, 0, 1.4)
            
            drawLabel(
                Text("This iPhone"),
                in: context,
                size,
                at: projection.point(isPeerBehind ? own - labelOffset : own + labelOffset)
            )
            
            if let peerLabel {
                var labelContext = context
                labelContext.opacity = peerVisibility
                
                drawLabel(
                    peerLabel,
                    in: labelContext,
                    size,
                    at: projection.point(isPeerBehind ? peer + labelOffset : peer - labelOffset)
                )
            }
        }
        .caption()
    }
    
    /// Height cannot be seen from above, so it is written next to the name
    private var peerLabel: Text? {
        let height = abs(peerOffset.y).formatted(.number.precision(.fractionLength(1)))
        let isLevel = abs(peerOffset.y) < 0.1
        let heightText = isLevel ? "" : (peerOffset.y > 0 ? "↑ " : "↓ ") + height + " m"
        let label = [peerName, heightText].filter { !$0.isEmpty }.joined(separator: " ")
        
        return label.isEmpty ? nil : Text(verbatim: label)
    }
    
    /// The other iPhone is translucent while its direction is unknown
    private func peerContext(_ context: GraphicsContext) -> GraphicsContext {
        var context = context
        context.opacity = peerVisibility * (0.55 + 0.45 * directionVisibility)
        return context
    }
    
    private func drawPeer(
        _ phone: ScenePhone,
        in context: GraphicsContext,
        _ projection: TopDownProjection
    ) {
        // A layer fades the iPhone as a whole instead of each of its parts
        peerContext(context).drawLayer {
            phone.draw(in: $0, projection)
        }
    }
    
    private func drawFloor(in context: GraphicsContext, _ projection: TopDownProjection) {
        let extent = 3.5
        var grid = Path()
        
        let turn = attitude.screenTurn * attitude.floor
        
        func point(_ x: Double, _ z: Double) -> CGPoint {
            projection.point(turn.act([x, 0, z]))
        }
        
        for line in stride(from: -extent, through: extent, by: 0.5) {
            grid.move(to: point(line, -extent))
            grid.addLine(to: point(line, extent))
            grid.move(to: point(-extent, line))
            grid.addLine(to: point(extent, line))
        }
        
        let shading = GraphicsContext.Shading.radialGradient(
            Gradient(colors: [.secondary.opacity(0.45), .secondary.opacity(0)]),
            center: projection.origin,
            startRadius: 0,
            endRadius: projection.scale * 3
        )
        
        context.stroke(grid, with: shading, lineWidth: 1)
    }
    
    private func drawRipples(
        in context: GraphicsContext,
        _ projection: TopDownProjection,
        around position: SIMD3<Double>
    ) {
        for index in 0..<3 {
            let progress = (time / 3 + Double(index) / 3).truncatingRemainder(dividingBy: 1)
            let opacity = (1 - progress) * 0.5 * (1 - peerVisibility)
            
            context.stroke(
                projection.circle(around: position, radius: 0.6 + progress * 2),
                with: .color(.blue.opacity(opacity)),
                lineWidth: 2
            )
        }
    }
    
    /// Rings at real distances, they grow and fade as the scene zooms
    private func drawRangeRings(
        in context: GraphicsContext,
        _ projection: TopDownProjection,
        around position: SIMD3<Double>
    ) {
        for distance in UWBSceneLayout.ranges {
            let radius = distance * unitsPerMeter
            let fadeIn = min(max((radius - 0.8) / 0.2, 0), 1)
            let fadeOut = min(max((UWBSceneLayout.radius + 0.4 - radius) / 0.4, 0), 1)
            let opacity = fadeIn * fadeOut * peerVisibility
            
            guard opacity > 0 else {
                continue
            }
            
            var context = context
            context.opacity = opacity
            
            context.stroke(
                projection.circle(around: position, radius: radius),
                with: .color(.blue.opacity(0.5)),
                lineWidth: 1
            )
            
            var label = context.resolve(Text(verbatim: distance.formatted() + " m"))
            label.shading = .color(.blue)
            
            let point = projection.point([position.x - radius, 0, position.z])
            context.draw(label, at: CGPoint(x: point.x + 4, y: point.y), anchor: .leading)
        }
    }
    
    /// Without a direction, the other iPhone can be anywhere on this ring
    private func drawDistanceRing(
        in context: GraphicsContext,
        _ projection: TopDownProjection,
        around position: SIMD3<Double>
    ) {
        let radius = (peerOffset.x * peerOffset.x + peerOffset.z * peerOffset.z).squareRoot() * unitsPerMeter
        
        context.stroke(
            projection.circle(around: position, radius: radius),
            with: .color(.orange.opacity(peerVisibility * (1 - directionVisibility))),
            style: StrokeStyle(lineWidth: 2, dash: [6, 6])
        )
    }
    
    private func drawLink(
        in context: GraphicsContext,
        _ projection: TopDownProjection,
        from own: SIMD3<Double>,
        to peer: SIMD3<Double>
    ) {
        let start = projection.point(own)
        let end = projection.point(peer)
        
        var link = Path()
        link.move(to: start)
        link.addLine(to: end)
        
        context.stroke(
            link,
            with: .linearGradient(
                Gradient(colors: [
                    .blue.opacity(peerVisibility),
                    .orange.opacity(peerVisibility)
                ]),
                startPoint: start,
                endPoint: end
            ),
            style: StrokeStyle(
                lineWidth: 3,
                lineCap: .round,
                dash: [2, 8],
                dashPhase: -(time * 20).truncatingRemainder(dividingBy: 10)
            )
        )
    }
    
    private func drawLabel(
        _ text: Text,
        in context: GraphicsContext,
        _ size: CGSize,
        at point: CGPoint
    ) {
        var label = context.resolve(text)
        label.shading = .color(.secondary)
        
        let labelSize = label.measure(in: CGSize(width: size.width / 2, height: size.height))
        let halfWidth = labelSize.width / 2
        
        let rect = CGRect(
            x: min(max(point.x, halfWidth), size.width - halfWidth) - halfWidth,
            y: min(max(point.y - labelSize.height / 2, 0), size.height - labelSize.height),
            width: labelSize.width,
            height: labelSize.height
        )
        
        context.draw(label, in: rect)
    }
}
