import SwiftUI

@available(iOS 18, *)
@Observable
final class TouchVM {
    private(set) var grid = TouchGrid()
    
    private var activeTouches: [SpatialEventCollection.Event.ID: CGPoint] = [:]
    
    var touchLocations: [CGPoint] {
        Array(activeTouches.values)
    }
    
    /// Starts over, as the cells no longer match the same parts of the screen
    func resize(to size: CGSize) {
        guard size != grid.size else {
            return
        }
        
        grid = TouchGrid(size: size)
    }
    
    func handle(_ events: SpatialEventCollection) {
        // A mouse or a trackpad says nothing about the touchscreen
        for event in events where event.kind != .pointer {
            if event.phase == .active {
                activeTouches[event.id] = event.location
                grid.touch(event.location)
            } else {
                activeTouches[event.id] = nil
            }
        }
    }
    
    func endTouches() {
        activeTouches.removeAll()
    }
    
    func reset() {
        grid.reset()
    }
}
