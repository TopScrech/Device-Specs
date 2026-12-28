import SwiftUI

struct TouchGridCanvas: View {
#if os(watchOS)
    private static let touchRadius = 28.0
#else
    private static let touchRadius = 44.0
#endif
    
    let grid: TouchGrid
    let touches: [CGPoint]
    
    var body: some View {
        Canvas { context, _ in
            for cell in 0..<grid.cellCount {
                let path = Path(grid.frame(of: cell))
                
                if grid.touchedCells.contains(cell) {
                    context.fill(path, with: .color(.green))
                }
                
                context.stroke(path, with: .color(.gray.opacity(0.4)))
            }
            
            // Larger than a fingertip to stay visible around it
            for touch in touches {
                let circle = Path(
                    ellipseIn: CGRect(origin: touch, size: .zero)
                        .insetBy(dx: -Self.touchRadius, dy: -Self.touchRadius)
                )
                
                context.fill(circle, with: .color(.blue.opacity(0.3)))
                context.stroke(circle, with: .color(.blue), lineWidth: 3)
            }
        }
    }
}

#Preview {
    let grid = {
        var grid = TouchGrid(size: CGSize(width: 390, height: 800))
        
        for step in 0..<40 {
            grid.touch(CGPoint(x: step * 9, y: step * 15))
        }
        
        return grid
    }()
    
    TouchGridCanvas(grid: grid, touches: [CGPoint(x: 200, y: 400)])
        .darkSchemePreferred()
}
