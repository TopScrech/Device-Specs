import SwiftUI

/// Label with a smaller gap than the system one, and icons of the same width so that the titles line up
struct ListLabelStyle: LabelStyle {
    @ScaledMetric private var iconWidth = 48.0
    
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 16) {
            configuration.icon
                .frame(width: iconWidth)
            
            configuration.title
        }
    }
}

extension LabelStyle where Self == ListLabelStyle {
    static var list: Self {
        ListLabelStyle()
    }
}
