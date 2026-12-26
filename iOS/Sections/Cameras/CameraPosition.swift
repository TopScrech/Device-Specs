import SwiftUI

enum CameraPosition: CaseIterable, Identifiable {
    case back, front
    
    var id: Self { self }
    
    var title: LocalizedStringKey {
        switch self {
        case .back: "Back"
        case .front: "Front"
        }
    }
}
