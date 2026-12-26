import SwiftUI

/// Both halves of a foldable seen from the side, flat at 180 degrees
nonisolated struct HingeShape: Shape {
    var degrees: Double
    
    var animatableData: Double {
        get { degrees }
        set { degrees = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        let hinge = CGPoint(x: rect.midX, y: rect.maxY)
        let length = min(rect.width / 2, rect.height)
        let halfAngle = degrees / 2 * .pi / 180
        let x = sin(halfAngle) * length
        let y = cos(halfAngle) * length
        
        return Path { path in
            path.move(to: CGPoint(x: hinge.x - x, y: hinge.y - y))
            path.addLine(to: hinge)
            path.addLine(to: CGPoint(x: hinge.x + x, y: hinge.y - y))
        }
    }
}

#Preview {
    HingeShape(degrees: 120)
        .stroke(.orange, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
        .frame(width: 72, height: 36)
        .darkSchemePreferred()
}
