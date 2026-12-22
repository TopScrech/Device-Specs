#if os(iOS)
import SwiftUI

extension IntroRenderer {
    /// Vertical positions that let every line leave the drawing horizontally without crossing the others
    func columnPositions(_ labels: [IntroStep: IntroLabel], _ projection: IntroProjection) -> [IntroStep: CGFloat] {
        let anchors = labels.reduce(into: [IntroStep: CGPoint]()) {
            $0[$1.key] = projection.point($1.value.anchor, layer: $1.key.layer)
        }
        
        var positions = anchors.mapValues(\.y)
        
        // The processor is always between them
        guard
            let memory = anchors[.memory],
            let storage = anchors[.storage],
            let side = labels[.memory]?.side
        else {
            return positions
        }
        
        let spacing: CGFloat = projection.isLarge ? 54 : 38
        let isMemoryUpper = memory.y < storage.y
        let (upper, lower) = isMemoryUpper ? (memory, storage) : (storage, memory)
        let isRow = abs(upper.x - lower.x) > abs(upper.y - lower.y)
        let top: CGFloat
        
        if !isRow {
            top = (upper.y + lower.y) / 2 - spacing
        } else if (lower.x > upper.x) == (side == .right) {
            // The lowest chip is the nearest one, lines of the others go above it
            top = lower.y + spacing * 0.25 - spacing * 2
        } else {
            top = upper.y - spacing * 0.25
        }
        
        positions[isMemoryUpper ? .memory : .storage] = top
        positions[.processor] = top + spacing
        positions[isMemoryUpper ? .storage : .memory] = top + spacing * 2
        
        if labels[.display]?.side == side, let display = positions[.display] {
            positions[.display] = min(display, top - spacing)
        }
        
        return positions
    }
}
#endif
