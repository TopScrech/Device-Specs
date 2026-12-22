#if os(iOS)
import SwiftUI

/// Captures the Home view while it is still covered by the intro.
/// Scaling the live view instead makes UIKit recalculate its safe area, which shifts the content mid-animation
struct IntroHomeSnapshot {
    /// Missing if the capture fails, the live view is shown instead
    let image: Image?
    
    /// Corner radius of the real display
    let displayRadius: CGFloat
    
    static func capture() -> IntroHomeSnapshot? {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        
        guard let window = scene?.keyWindow else {
            return nil
        }
        
        return IntroHomeSnapshot(image: image(in: window), displayRadius: displayRadius(of: window))
    }
    
    private static func image(in window: UIWindow) -> Image? {
        guard
            let root = window.rootViewController,
            let view = navigationController(in: root)?.view,
            !view.bounds.isEmpty
        else {
            return nil
        }
        
        var isComplete = false
        
        let image = UIGraphicsImageRenderer(bounds: view.bounds).image { _ in
            isComplete = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
        }
        
        return isComplete ? Image(uiImage: image) : nil
    }
    
    private static func displayRadius(of window: UIWindow) -> CGFloat {
        if #available(iOS 26, *) {
            // A full-screen view with concentric corners takes the radius of the display
            let probe = UIView(frame: window.bounds)
            probe.isUserInteractionEnabled = false
            probe.cornerConfiguration = .corners(radius: .containerConcentric())
            
            window.addSubview(probe)
            window.layoutIfNeeded()
            let radius = probe.effectiveRadius(corner: .topLeft)
            probe.removeFromSuperview()
            
            if radius > 0 {
                return radius
            }
        }
        
        // Displays with a Home button have square corners
        guard window.safeAreaInsets.bottom > 0 else {
            return 0
        }
        
        // The smallest radius among the remaining devices, so no gaps are left in the corners
        return UIDevice.current.userInterfaceIdiom == .phone ? 39 : 18
    }
    
    private static func navigationController(in controller: UIViewController) -> UINavigationController? {
        if let controller = controller as? UINavigationController {
            return controller
        }
        
        return controller.children.lazy.compactMap { navigationController(in: $0) }.first
    }
}
#endif
