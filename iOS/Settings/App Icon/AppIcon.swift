import SwiftUI

enum AppIcon: String, Identifiable, CaseIterable {
    case iPhone, iPad, iPhoneDuo = "iPhone Duo", visionPro = "Vision Pro"
    
    var id: String { rawValue }
    
    /// Name of the .icon file, nil for the primary icon
    var alternateName: String? {
        self == .iPhone ? nil : rawValue
    }
    
    var img: ImageResource {
        switch self {
        case .iPhone:    .iPhoneIcon
        case .iPad:      .iPadIcon
        case .iPhoneDuo: .iPhoneDuoIcon
        case .visionPro: .visionProIcon
        }
    }
}
