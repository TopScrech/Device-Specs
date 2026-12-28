import SwiftUI

/// Label with the icon vertically centered next to a multiline title, instead of aligned to its first line
struct CenteredLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.icon
            
            configuration.title
        }
    }
}

extension LabelStyle where Self == CenteredLabelStyle {
    static var centered: Self {
        CenteredLabelStyle()
    }
}
