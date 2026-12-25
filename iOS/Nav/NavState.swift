import SwiftUI

@Observable
final class NavState {
    var path = NavigationPath()
    
    /// Page that hides the status bar, as the modifier of the root view overrides the ones inside of it
    private var statusBarHider: UUID?
    
    var isStatusBarHidden: Bool {
        statusBarHider != nil
    }
    
    func hideStatusBar(for page: UUID) {
        statusBarHider = page
    }
    
    /// Does nothing if another page has already taken over, as it can appear before the previous one disappears
    func showStatusBar(for page: UUID) {
        if statusBarHider == page {
            statusBarHider = nil
        }
    }
    
    func navigate(_ navDestination: NavDestinations) {
        path.append(navDestination)
    }
    
    func dismiss() {
        path.removeLast()
    }
}
