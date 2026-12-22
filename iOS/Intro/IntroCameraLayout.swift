#if os(iOS)
import CoreGraphics

/// Rear camera designs, named after the first device that had them
enum IntroCameraLayout {
    case iPhoneXR, iPhoneXS, iPhoneSE, iPhone11, iPhone12, iPhone13, iPhone16, iPhone16e, iPhoneAir, iPhone17Pro
    
    /// Heights are relative to the thickness, which doubles when the device is folded
    case iPhoneDuo(isFolded: Bool)
    
    /// Three lenses on a square, the length of its side is in millimeters
    case iPhonePro(side: CGFloat, lens: CGFloat, hasLidar: Bool)
    
    case pad(hasFlash: Bool)
    case padMini, padPro2018, padPro2020, padPro2024
}
#endif
