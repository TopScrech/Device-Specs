#if os(iOS)
import SwiftUI

/// Rear camera block, seen from behind
struct IntroCamera {
    /// Raised area around the lenses
    let base: Path?
    let baseHeight: CGFloat
    
    /// Ordered back to front, so nearer lenses cover the ones behind them
    let lenses: [IntroLens]
    let lensHeight: CGFloat
    
    /// Flash and LiDAR
    let details: [Path]
    let detailHeight: CGFloat
    let microphone: Path?
    
    /// - Parameters:
    ///   - width: Width of the device in millimeters
    ///   - scale: Units of the device per millimeter
    ///   - depthScale: Thickness of the model the camera belongs to
    init(_ layout: IntroCameraLayout, width: CGFloat, scale: CGFloat, depthScale: CGFloat) {
        var base: Path?
        
        // Millimeters above the back glass, slightly lower than the real ones
        var baseHeight: CGFloat = 0
        var lensHeight: CGFloat = 1
        
        // Millimeters from the top left corner
        var lenses: [(x: CGFloat, y: CGFloat, radius: CGFloat)] = []
        var details: [(x: CGFloat, y: CGFloat, radius: CGFloat)] = []
        var microphone: (x: CGFloat, y: CGFloat)?
        
        switch layout {
        case .iPhoneXR:
            lensHeight = 1.2
            lenses = [(13, 13.5, 6.6)]
            details = [(13, 27, 2.6)]
            microphone = (13, 22)
            
        case .iPhoneSE:
            lensHeight = 0.9
            lenses = [(12, 11, 5.2)]
            details = [(24, 11, 2.6)]
            microphone = (19.3, 11)
            
        case .iPhone16e:
            lensHeight = 1.4
            lenses = [(14.5, 15, 7.6)]
            details = [(28.5, 15, 2.8)]
            microphone = (24, 15)
            
        case .iPhoneXS:
            base = IntroShape.rounded(5, 5, 12.6, 29, corner: 6.3)
            baseHeight = 0.7
            lensHeight = 1.3
            lenses = [(11.3, 11.3, 4.9), (11.3, 27.7, 4.9)]
            details = [(11.3, 19.5, 1.9)]
            
        case .iPhone11:
            base = IntroShape.rounded(4.6, 4.6, 29.5, 29.5, corner: 8.6)
            baseHeight = 0.7
            lensHeight = 1.6
            lenses = [(12.9, 12.4, 6.6), (12.9, 26.3, 6.6)]
            details = [(26.9, 19.3, 2.7)]
            microphone = (26.9, 12.4)
            
        case .iPhone12:
            base = IntroShape.rounded(4.6, 4.6, 27.5, 27.5, corner: 7.6)
            baseHeight = 0.7
            lensHeight = 1.5
            lenses = [(12, 11.9, 5.9), (12, 24.8, 5.9)]
            details = [(25, 18.4, 2.6)]
            microphone = (25, 11.9)
            
        case .iPhone13:
            base = IntroShape.rounded(4.2, 4.2, 29.8, 29.8, corner: 8)
            baseHeight = 0.8
            lensHeight = 1.9
            lenses = [(12.4, 12.4, 6.8), (25.8, 25.8, 6.8)]
            details = [(26.6, 11.4, 2.6)]
            microphone = (11.4, 26.6)
            
        case .iPhonePro(let side, let lens, let hasLidar):
            let near = 4 + side * 0.27
            let far = 4 + side * 0.73
            let middle = 4 + side / 2
            
            base = IntroShape.rounded(4, 4, side, side, corner: side * 0.27)
            baseHeight = 1
            lensHeight = lens * 0.34
            lenses = [(near, near, lens), (far, middle, lens), (near, far, lens)]
            details = [(far + side * 0.05, 4 + side * 0.15, 2.4)] + (hasLidar ? [(far + side * 0.05, 4 + side * 0.86, 2.4)] : [])
            microphone = hasLidar ? (middle, 4 + side * 0.09) : (far + side * 0.05, 4 + side * 0.86)
            
        case .iPhone16:
            base = IntroShape.rounded(5, 5, 18.4, 39, corner: 9.2)
            baseHeight = 1
            lensHeight = 2.2
            lenses = [(14.2, 14.2, 7.6), (14.2, 34.8, 7.6)]
            details = [(31, 24.5, 2.9)]
            microphone = (31, 16)
            
        case .iPhoneAir:
            base = IntroShape.rounded(3.4, 3.4, width - 6.8, 25, corner: 12.5)
            baseHeight = 1.8
            lensHeight = 3.2
            lenses = [(16.6, 15.9, 8.6)]
            details = [(width - 15, 15.9, 3)]
            microphone = (width - 22.5, 15.9)
            
        case .iPhone17Pro:
            // The plateau stretches with the width, the lenses keep their size
            base = IntroShape.rounded(3.1, 3.1, width - 6.2, 42.9, corner: 10.1)
            baseHeight = 1.8
            lensHeight = 3.2
            lenses = [(17.5, 16, 8), (35.9, 25, 8), (17.5, 33.9, 8)]
            details = [(width - 14.8, 13.3, 3.3), (width - 14.8, 35.9, 3.3)]
            microphone = (width - 14.8, 24.6)
            
        case .iPhoneDuo:
            base = IntroShape.rounded(3.6, 3.6, 57, 23.6, corner: 11.8)
            baseHeight = 1
            lensHeight = 2
            lenses = [(14.2, 15.4, 7.8), (32.2, 15.4, 7.8)]
            details = [(48.5, 19, 2.8)]
            microphone = (48.5, 11)
            
        case .pad(let hasFlash):
            lenses = [(13, 13, 5.4)]
            details = hasFlash ? [(25, 13, 2.8)] : []
            microphone = (hasFlash ? 20 : 22, 13)
            
        case .padMini:
            lenses = [(14.5, 14.5, 6.4)]
            details = [(14.5, 28.5, 2.8)]
            microphone = (14.5, 23.4)
            
        case .padPro2018:
            lensHeight = 1.3
            lenses = [(16, 16, 6.8)]
            details = [(30, 16, 3)]
            microphone = (24.6, 16)
            
        case .padPro2020:
            base = IntroShape.rounded(6, 6, 31, 31, corner: 8)
            baseHeight = 0.9
            lensHeight = 1.9
            lenses = [(14.6, 14.2, 6.2), (14.6, 28.8, 6.2)]
            details = [(28.8, 13.6, 2.6), (28.8, 28.2, 4)]
            microphone = (28.8, 20)
            
        case .padPro2024:
            base = IntroShape.rounded(6, 6, 32, 32, corner: 9)
            baseHeight = 0.9
            lensHeight = 1.9
            lenses = [(15.6, 15.6, 7)]
            details = [(29.4, 15.6, 3), (15.6, 30, 4)]
            microphone = (29.4, 30)
        }
        
        let transform = CGAffineTransform(scaleX: scale, y: scale)
        
        self.base = base?.applying(transform)
        
        // Elevations are shortened by the pitch of the drawing and stretched along with the thickness of the device
        let elevation = scale * sin(IntroSpace.maxPitch) / depthScale
        
        self.baseHeight = baseHeight * elevation
        self.lensHeight = lensHeight * elevation
        detailHeight = (baseHeight + 0.4) * elevation
        
        self.lenses = lenses.map {
            IntroLens(center: CGPoint(x: $0.x * scale, y: $0.y * scale), radius: $0.radius * scale)
        }
        
        self.details = details.map {
            IntroShape.circle(CGPoint(x: $0.x, y: $0.y), $0.radius).applying(transform)
        }
        
        self.microphone = microphone.map {
            IntroShape.circle(CGPoint(x: $0.x, y: $0.y), 0.9).applying(transform)
        }
    }
}
#endif
