#if os(iOS)
import CoreGraphics

extension IntroHardware {
    /// Front camera in the units of a device, seen from the front
    func frontCamera(size: CGSize, screen: CGRect, cutout: CGRect?) -> IntroLens {
        let unit = 1 / width
        
        switch front {
        case .island, .smallIsland:
            let island = cutout ?? .zero
            
            return IntroLens(
                center: CGPoint(x: island.maxX - island.height / 2, y: island.midY),
                radius: island.height * 0.3
            )
            
        case .wideNotch, .notch:
            let notch = cutout ?? .zero
            
            // Moved to the other side of the sensors when the notch became smaller
            let position = front == .notch ? 0.2 : 0.74
            
            return IntroLens(
                center: CGPoint(x: notch.minX + notch.width * position, y: notch.midY),
                radius: notch.height * 0.28
            )
            
        case .homeButton:
            // Phones have an earpiece in the middle
            let offset = width > 100 ? 0 : 10 * unit
            
            return IntroLens(center: CGPoint(x: size.width / 2 - offset, y: screen.minY / 2), radius: 1.6 * unit)
            
        case .clean:
            return IntroLens(center: CGPoint(x: size.width / 2, y: screen.minY / 2), radius: 1.6 * unit)
            
        case .cleanLandscape:
            return IntroLens(center: CGPoint(x: (size.width + screen.maxX) / 2, y: size.height / 2), radius: 1.6 * unit)
        }
    }
}
#endif
