#if os(iOS)
import SwiftUI

extension IntroModel {
    private static let chips: [IntroStep] = [.processor, .memory, .storage]
    
    /// Keeps the leader lines short, regardless of how the device is held
    var labels: [IntroStep: IntroLabel] {
        guard hasFlexibleLabels else {
            return anchors.reduce(into: [:]) { labels, item in
                let (step, anchors) = item
                labels[step] = anchors.last.map { IntroLabel(anchor: $0, side: step.side, offset: step.labelOffset) }
            }
        }
        
        var exploded = IntroPose()
        exploded.tilt = 1
        exploded.gap = 1
        
        let space = IntroSpace(model: self, pose: exploded, scale: CGSize(width: 1, height: 1))
        var labels: [IntroStep: IntroLabel] = [:]
        
        let display = hasLabelColumns
            ? displayCorners.max { position($0, layer: 0, in: space).x < position($1, layer: 0, in: space).x }
            : anchors[.display]?.first
        
        labels[.display] = display.map {
            IntroLabel(anchor: $0, side: .right, offset: IntroStep.display.labelOffset)
        }
        
        labels[.camera] = anchors[.camera]?.first.map {
            IntroLabel(anchor: $0, side: position($0, layer: 2, in: space).x > 0.2 ? .right : .left, offset: IntroStep.camera.labelOffset)
        }
        
        let chips = Self.chips
            .compactMap { step -> (step: IntroStep, anchors: [IntroAnchor], position: CGPoint)? in
                guard let anchors = anchors[step], !anchors.isEmpty else {
                    return nil
                }
                
                // Corners of the same chip average to its center
                let points = anchors.map { position($0, layer: 1, in: space) }
                
                let center = CGPoint(
                    x: points.map(\.x).reduce(0, +) / CGFloat(points.count),
                    y: points.map(\.y).reduce(0, +) / CGFloat(points.count)
                )
                
                return (step, anchors, center)
            }
            .sorted { $0.position.y < $1.position.y }
        
        // The empty corners are at the top left and the bottom right
        let score = chips.reduce(0) { $0 + $1.position.x + $1.position.y }
        let chipSide: IntroSide = score > 0.3 ? .right : .left
        let offsets: [CGFloat] = chipSide == .left ? [0.1, 0.42, 0.74] : [0.32, 0.64, 0.96]
        
        let direction: CGFloat = chipSide == .left ? -1 : 1
        
        // In columns the lines of a row go above its nearest chip if it is the lowest one
        let isNearestLowest = chips.last.map { last in
            chips.allSatisfy { $0.position.x * direction <= last.position.x * direction }
        } ?? false
        
        let slope: CGFloat = hasLabelColumns && isNearestLowest ? -1 : 1
        
        for (chip, offset) in zip(chips, offsets) {
            // The corner next to the label
            let anchor = chip.anchors.max {
                let first = position($0, layer: 1, in: space)
                let second = position($1, layer: 1, in: space)
                
                return first.x * direction + first.y * slope < second.x * direction + second.y * slope
            }
            
            labels[chip.step] = anchor.map {
                IntroLabel(anchor: $0, side: chipSide, offset: offset)
            }
        }
        
        let battery = anchors[.battery]?.max {
            position($0, layer: 1, in: space).x * direction > position($1, layer: 1, in: space).x * direction
        }
        
        labels[.battery] = battery.map {
            IntroLabel(anchor: $0, side: chipSide == .left ? .right : .left, offset: chipSide == .left ? 1 : 0.5)
        }
        
        return labels
    }
    
    /// Points close to the corners of an unfolded display
    private var displayCorners: [IntroAnchor] {
        [0.14, 0.86].flatMap { x in
            [0.2, 0.8].map { y in
                IntroAnchor(
                    point: CGPoint(x: screen.minX + screen.width * x, y: screen.minY + screen.height * y),
                    elevation: 0,
                    leaf: x < 0.5 ? .left : .right
                )
            }
        }
    }
    
    /// Position on the exploded drawing, counted from the center of its layer
    private func position(_ anchor: IntroAnchor, layer: Int, in space: IntroSpace) -> CGPoint {
        let point = anchor.point.applying(space.transform(layer: layer, leaf: anchor.leaf))
        let center = CGPoint(x: size.width / 2, y: size.height / 2).applying(space.transform(layer: layer, leaf: .whole))
        
        return CGPoint(x: point.x - center.x, y: point.y - center.y)
    }
}
#endif
