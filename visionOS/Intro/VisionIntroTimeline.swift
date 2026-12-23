import Foundation

enum VisionIntroTimeline {
    static let drawEnd = 0.95
    static let openStart = 1.15
    static let openEnd = 2.3
    static let firstCallout = 2.4
    static let calloutInterval = 0.5
    static let calloutDuration = 0.45
    static let batteryDuration = 0.9
    
    /// The last highlight is gone by then
    static let settleDuration = 0.5
    
    // Outro, counted from the tap on the button
    static let mergeStart = 0.1
    static let mergeEnd = 0.95
    static let spinStart = 0.45
    static let spinEnd = 1.75
    static let screenOnStart = 1.65
    static let screenOnEnd = 2.15
    static let zoomStart = 2.3
    static let outroDuration = 3.5
    
    private static let assembledWidth = 0.4
    private static let explodedWidth = 0.172
    private static let wornWidth = 0.42
    
    /// The system cuts everything off a short way outside the window, so the headset is gone before it gets there
    private static let passedWidth = 1.3
    
    static func pose(at time: Double, outroTime: Double) -> VisionIntroPose {
        let open = progress(time, from: openStart, to: openEnd)
        
        var pose = VisionIntroPose()
        pose.draw = progress(time, from: 0, to: drawEnd)
        
        // The glass turns solid first and hides the layers behind it, then the frame shows up around it
        pose.solid = progress(time, from: drawEnd - 0.4, to: drawEnd - 0.05)
        pose.frameOpacity = progress(time, from: drawEnd - 0.05, to: drawEnd + 0.3)
        pose.gap = open
        pose.offset = open
        pose.yaw = -50 * open
        pose.pitch = 13 * open
        pose.width = assembledWidth + (explodedWidth - assembledWidth) * open
        pose.accessories = progress(time, from: openEnd - 0.4, to: openEnd + 0.1)
        
        guard outroTime > 0 else {
            return pose
        }
        
        let merge = progress(outroTime, from: mergeStart, to: mergeEnd)
        let spin = progress(outroTime, from: spinStart, to: spinEnd)
        
        pose.gap *= 1 - merge
        pose.offset *= 1 - merge
        pose.yaw += (-180 - pose.yaw) * spin
        pose.pitch *= 1 - spin
        pose.width += (wornWidth - pose.width) * spin
        pose.accessories *= 1 - progress(outroTime, from: 0, to: 0.3)
        pose.calloutOpacity = 1 - progress(outroTime, from: 0, to: 0.25)
        pose.screenOn = progress(outroTime, from: screenOnStart, to: screenOnEnd)
        pose.zoom = clamp((outroTime - zoomStart) / (outroDuration - zoomStart))
        
        pose.presence = 1 - progress(pose.zoom, from: 0.66, to: 1)
        
        // Grows by a constant ratio like an object coming closer, after a soft start
        let approach = pose.zoom * pose.zoom * (1.7 - 0.7 * pose.zoom)
        pose.width *= pow(passedWidth / wornWidth, approach)
        
        return pose
    }
    
    static func total(calloutCount: Int, hasBattery: Bool) -> Double {
        let last = calloutStart(max(calloutCount - 1, 0))
        
        return last + (hasBattery ? batteryDuration : calloutDuration) + 0.2
    }
    
    static func calloutStart(_ index: Int) -> Double {
        firstCallout + Double(index) * calloutInterval
    }
    
    static func appear(_ index: Int, at time: Double) -> Double {
        clamp((time - calloutStart(index)) / calloutDuration)
    }
    
    /// Peaks as a callout appears, then fades while the next one takes over
    static func glow(_ index: Int, at time: Double) -> Double {
        let elapsed = time - calloutStart(index)
        
        guard elapsed > 0 else {
            return 0
        }
        
        return elapsed < 0.15 ? elapsed / 0.15 : clamp(1 - (elapsed - 0.15) / 0.9)
    }
    
    static func batteryFill(_ index: Int, at time: Double) -> Double {
        progress(time, from: calloutStart(index), to: calloutStart(index) + batteryDuration)
    }
    
    static func progress(_ time: Double, from start: Double, to end: Double) -> Double {
        let value = clamp((time - start) / (end - start))
        
        return value * value * value * (value * (value * 6 - 15) + 10)
    }
    
    static func clamp(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}
