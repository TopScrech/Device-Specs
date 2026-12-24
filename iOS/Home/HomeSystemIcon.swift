import SwiftUI

/// Apple's icon for the running major iOS version, when the app ships one
struct HomeSystemIcon: View {
    private static let versions = [17, 18, 26, 27]
    
    private let major = ProcessInfo.processInfo.operatingSystemVersion.majorVersion
    
    @ScaledMetric private var size = 112.0
    
    var body: some View {
        if Self.versions.contains(major) {
            Image("iOS \(major)")
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .accessibilityHidden(true)
        }
    }
}
