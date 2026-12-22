#if os(iOS)
import SwiftUI

/// Captures the Home view while it is still covered by the intro.
/// Scaling the live view instead makes UIKit recalculate its safe area, which shifts the content mid-animation
enum IntroHomeSnapshot {
    /// Missing if the capture fails, the live view is shown instead
    static func capture() -> IntroScreenshot? {
        scene?.keyWindow
            .flatMap(\.rootViewController)
            .flatMap(navigationController)
            .flatMap { image(of: $0.view) }
    }
    
    /// Lays the content out for a display of another size, behind the window of the app
    static func capture(_ content: some View, size: CGSize) async -> IntroScreenshot? {
        guard let scene, let main = scene.keyWindow else {
            return nil
        }
        
        // Has to touch the edge with the vertical bar, the toolbar moves to the top otherwise
        let isBarLeading = main.safeAreaInsets.left > main.safeAreaInsets.right
        let origin = CGPoint(x: isBarLeading ? 0 : main.bounds.width - size.width, y: 0)
        
        let host = UIHostingController(rootView: content)
        host.view.frame = CGRect(origin: origin, size: size)
        host.traitOverrides.horizontalSizeClass = .compact
        
        // Windows can't be smaller than their scene, so the content is placed in a part of it
        let container = UIViewController()
        container.addChild(host)
        container.view.addSubview(host.view)
        host.didMove(toParent: container)
        
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .normal - 1
        window.overrideUserInterfaceStyle = main.traitCollection.userInterfaceStyle
        window.rootViewController = container
        window.isHidden = false
        
        defer {
            window.isHidden = true
        }
        
        // The specs load after the first layout
        try? await Task.sleep(for: .seconds(0.2))
        
        return image(of: host.view)
    }
    
    private static var scene: UIWindowScene? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
    }
    
    private static func image(of view: UIView) -> IntroScreenshot? {
        guard !view.bounds.isEmpty else {
            return nil
        }
        
        var isComplete = false
        
        let image = UIGraphicsImageRenderer(bounds: view.bounds).image { _ in
            isComplete = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
        }
        
        return isComplete ? IntroScreenshot(image) : nil
    }
    
    private static func navigationController(in controller: UIViewController) -> UINavigationController? {
        if let controller = controller as? UINavigationController {
            return controller
        }
        
        return controller.children.lazy.compactMap { navigationController(in: $0) }.first
    }
}
#endif
