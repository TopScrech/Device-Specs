#if os(iOS)
import SwiftUI

/// Keeps the display at full brightness while a page is open and restores the previous value afterwards
final class BrightnessLock {
    static let shared = BrightnessLock()
    
    /// Page that holds the lock, as a new one can appear before the previous one disappears
    private var holder: UUID?
    
    /// Kept until the brightness is fully restored, so reopening a page midway does not capture a transitional value
    private var previousBrightness: Double?
    private var isPaused = false
    private var animation: Task<Void, Never>?
    
    func lock(for page: UUID) {
        if previousBrightness == nil {
            previousBrightness = DisplayVM.brightness
        }
        
        holder = page
        isPaused = false
        animate(to: 100)
    }
    
    /// Does nothing if another page has already taken over
    func unlock(for page: UUID) {
        guard holder == page else { return }
        
        holder = nil
        isPaused = false
        
        guard let previousBrightness else { return }
        
        animate(to: previousBrightness) {
            self.previousBrightness = nil
        }
    }
    
    /// Gives the brightness back while the app is inactive, without an animation as the app can be suspended midway
    func pause() {
        guard holder != nil, !isPaused, let previousBrightness else { return }
        
        isPaused = true
        stopAnimation()
        DisplayVM.setBrightness(previousBrightness)
    }
    
    func resume() {
        guard holder != nil, isPaused else { return }
        
        isPaused = false
        animate(to: 100)
    }
    
    /// Reverts changes made by the system or the user while the lock is held
    func enforce() {
        guard
            holder != nil, !isPaused, animation == nil,
            let brightness = DisplayVM.brightness, brightness < 100
        else { return }
        
        DisplayVM.setBrightness(100)
    }
    
    /// The system does not animate the screen brightness, so it is changed in small eased steps
    private func animate(to target: Double, completion: @escaping () -> Void = {}) {
        stopAnimation()
        
        let start = DisplayVM.brightness ?? target
        
        animation = Task {
            let clock = ContinuousClock()
            let startTime = clock.now
            let duration = Duration.seconds(0.4)
            var progress = 0.0
            
            while progress < 1 {
                try? await Task.sleep(for: .milliseconds(16))
                
                guard !Task.isCancelled else { return }
                
                progress = min((clock.now - startTime) / duration, 1)
                let eased = progress * progress * (3 - 2 * progress)
                DisplayVM.setBrightness(start + (target - start) * eased)
            }
            
            animation = nil
            completion()
        }
    }
    
    private func stopAnimation() {
        animation?.cancel()
        animation = nil
    }
}
#endif
