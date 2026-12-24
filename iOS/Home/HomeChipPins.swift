import SwiftUI

struct HomeChipPins: View {
    /// Pin length as a share of the chip body size
    static let inset = 0.18
    
    private let count = 6
    
    var body: some View {
        Canvas { context, size in
            let pinLength = size.width * Self.inset / (1 + Self.inset * 2)
            let body = CGRect(origin: .zero, size: size).insetBy(dx: pinLength, dy: pinLength)
            let pinWidth = max(body.width * 0.035, 2)
            let step = body.width / Double(count + 1)
            
            for index in 1...count {
                let offset = step * Double(index) - pinWidth / 2
                
                let pins = [
                    CGRect(x: body.minX + offset, y: 0, width: pinWidth, height: pinLength * 0.8),
                    CGRect(x: body.minX + offset, y: body.maxY + pinLength * 0.2, width: pinWidth, height: pinLength * 0.8),
                    CGRect(x: 0, y: body.minY + offset, width: pinLength * 0.8, height: pinWidth),
                    CGRect(x: body.maxX + pinLength * 0.2, y: body.minY + offset, width: pinLength * 0.8, height: pinWidth)
                ]
                
                for pin in pins {
                    context.fill(Path(roundedRect: pin, cornerRadius: pinWidth / 2), with: .color(.gray.opacity(0.7)))
                }
            }
        }
    }
}
