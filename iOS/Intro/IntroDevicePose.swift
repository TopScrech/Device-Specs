#if os(iOS)
import SwiftUI
import Device

/// How the real device is held, the drawing copies it
struct IntroDevicePose {
    let fold: IntroFold?
    let quarterTurns: Int
    
    /// Angle between each half of a foldable and a flat surface, in radians
    let bend: Double
    
    /// Outer display of an unfolded device in points, turned the same way as the inner one
    let coverSize: CGSize?
    
    init(windowSize: CGSize, scale: CGFloat, orientation: UIInterfaceOrientation, hingeAngle: Angle?, device: Device = .current) {
        fold = Self.fold(windowSize, scale: scale, hingeAngle: hingeAngle, device: device)
        
        // Turns of the display from its portrait orientation
        let turns = switch orientation {
        case .landscapeLeft: 1
        case .landscapeRight: -1
        case .portraitUpsideDown: 2
        default: 0
        }
        
        // The unfolded device is drawn in landscape
        quarterTurns = fold == .open ? turns - 1 : turns
        
        bend = fold == .open ? min(max((180 - (hingeAngle?.degrees ?? 180)) / 2, 0), 75) * .pi / 180 : 0
        
        coverSize = fold == .open ? Self.coverSize(scale: scale, isTurned: !quarterTurns.isMultiple(of: 2), device: device) : nil
    }
    
    private static func coverSize(scale: CGFloat, isTurned: Bool, device: Device) -> CGSize? {
        guard scale > 0, let cover = device.displays?.first(where: { $0.role == .outer })?.resolution else {
            return nil
        }
        
        let short = CGFloat(min(cover.width, cover.height)) / scale
        let long = CGFloat(max(cover.width, cover.height)) / scale
        
        return isTurned ? CGSize(width: long, height: short) : CGSize(width: short, height: long)
    }
    
    private static func fold(_ windowSize: CGSize, scale: CGFloat, hingeAngle: Angle?, device: Device) -> IntroFold? {
        guard let cover = device.displays?.first(where: { $0.role == .outer }) else {
            return nil
        }
        
        // Windows on the inner display can be as small as the outer one, the hinge tells them apart
        if let hingeAngle, hingeAngle.degrees > 90 {
            return .open
        }
        
        let length = max(windowSize.width, windowSize.height) * scale
        
        return length <= CGFloat(max(cover.resolution.width, cover.resolution.height)) + 1 ? .closed : .open
    }
}
#endif
