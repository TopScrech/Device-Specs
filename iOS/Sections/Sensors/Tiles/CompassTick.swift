import SwiftUI

struct CompassTick: View {
    let isMajor: Bool
    
    var body: some View {
        Capsule()
            .fill(isMajor ? .primary : .tertiary)
            .frame(width: 2, height: isMajor ? 12 : 7)
            .frame(maxHeight: .infinity, alignment: .top)
    }
}
