#if os(iOS)
import Foundation

enum IntroTimeline {
    static let drawDuration = 0.9
    static let tiltStart = 0.8
    static let tiltEnd = 1.8
    static let openingFlipStart = 1.0
    static let firstCallout = 1.9
    static let calloutInterval = 0.5
    static let calloutDuration = 0.45
    static let batteryDuration = 1.0
    static let batteryPulseCount = 14
    
    // Outro, counted from the tap on the button
    static let flipStart = 0.1
    static let flipEnd = 0.9
    static let mergeStart = 0.85
    static let mergeEnd = 1.45
    static let facingStart = 1.4
    static let facingEnd = 2.25
    static let screenOnStart = 1.55
    static let screenOnEnd = 2.1
    
    /// Leaves a moment to see the assembled device before zooming in
    static let zoomStart = facingEnd + 0.45
    
    // An unfolded device closes while its outer display turns on, then opens on the way to the user
    static let foldStart = facingEnd + 0.25
    static let foldEnd = foldStart + 0.75
    static let foldedZoomStart = foldEnd + 0.3
    
    /// A foldable straightens while zooming in, the real display already has its angle
    static let unbendEnd = zoomStart + 0.55
    
    static func outroDuration(folds: Bool) -> Double {
        folds ? foldedZoomStart + 1.35 : zoomStart + 1
    }
    
    /// `folds` closes an unfolded device in the outro
    static func pose(at time: Double, outroTime: Double, folds: Bool = false) -> IntroPose {
        let tilt = tilt(at: time)
        
        guard outroTime > 0 else {
            return IntroPose(
                tilt: tilt,
                gap: tilt,
                // Turns the cameras towards the user while the device comes apart
                backFlip: 1 - progress(time, from: openingFlipStart, to: tiltEnd),
                // Turns solid while still hidden behind the finished display
                innerOpacity: progress(time, from: drawDuration, to: drawDuration + 0.1),
                buttonOpacity: clamp(draw(at: time) * 2 - 1)
            )
        }
        
        let facing = progress(outroTime, from: facingStart, to: facingEnd)
        let merging = progress(outroTime, from: mergeStart, to: mergeEnd)
        
        var pose = IntroPose()
        pose.tilt = tilt * (1 - facing)
        pose.gap = tilt * (1 - merging)
        pose.backFlip = progress(outroTime, from: flipStart, to: flipEnd)
        pose.innerOpacity = tilt
        pose.calloutOpacity = 1 - progress(outroTime, from: 0, to: 0.25)
        pose.centering = facing
        pose.zoom = zoom(at: outroTime, folds: folds)
        
        if folds {
            pose.bend = 1 - facing
            
            // Opens together with the zoom, so both land at the same moment
            let folding = progress(outroTime, from: foldStart, to: foldEnd)
            pose.fold = folding * (1 - pose.zoom)
            pose.coverOn = folding
            
            // Turns on while covered by the other half, so it is only seen while unfolding
            pose.screenOn = pose.zoom > 0 ? 1 : 0
        } else {
            pose.bend = 1 - progress(outroTime, from: zoomStart, to: unbendEnd)
            pose.screenOn = progress(outroTime, from: screenOnStart, to: screenOnEnd)
        }
        
        // Fades while leaving the screen, its corners would otherwise disappear at once
        pose.frameOpacity = 1 - progress(pose.zoom, from: 0.8, to: 0.95)
        
        return pose
    }
    
    static func zoom(at outroTime: Double, folds: Bool) -> Double {
        let start = folds ? foldedZoomStart : zoomStart
        let value = clamp((outroTime - start) / (outroDuration(folds: folds) - start))
        
        // Lands softer than the other steps, the last frames move by less than a pixel
        return value * value * value * (value * (value * 6 - 15) + 10)
    }
    
    static func total(calloutCount: Int, batteryIndex: Int?) -> Double {
        let calloutsEnd = calloutStart(max(calloutCount - 1, 0)) + calloutDuration + 0.3
        
        guard let batteryIndex else {
            return calloutsEnd
        }
        
        return max(calloutsEnd, calloutStart(batteryIndex) + batteryDuration + 0.1)
    }
    
    /// Speeds up as the battery fills
    static func batteryFill(_ index: Int, at time: Double) -> Double {
        let value = clamp((time - calloutStart(index)) / batteryDuration)
        
        return value * (0.3 + 0.7 * value)
    }
    
    /// Number of haptic pulses played so far, evenly spaced by charge, so they get faster with the fill
    static func batteryPulse(_ index: Int?, at time: Double) -> Int {
        guard let index else {
            return 0
        }
        
        return Int(batteryFill(index, at: time) * Double(batteryPulseCount))
    }
    
    static func draw(at time: Double) -> Double {
        ease(clamp(time / drawDuration))
    }
    
    static func tilt(at time: Double) -> Double {
        ease(clamp((time - tiltStart) / (tiltEnd - tiltStart)))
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
        
        if elapsed < 0.15 {
            return elapsed / 0.15
        }
        
        return clamp(1 - (elapsed - 0.15) / 0.9)
    }
    
    /// Index of the latest visible callout, used to trigger haptics
    static func calloutIndex(at time: Double, count: Int) -> Int {
        (0..<count).last { time >= calloutStart($0) } ?? -1
    }
    
    private static func progress(_ time: Double, from start: Double, to end: Double) -> Double {
        ease(clamp((time - start) / (end - start)))
    }
    
    private static func clamp(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
    
    private static func ease(_ value: Double) -> Double {
        value * value * (3 - 2 * value)
    }
}
#endif
