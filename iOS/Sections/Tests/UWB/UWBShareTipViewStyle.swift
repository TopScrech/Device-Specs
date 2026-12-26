import ScrechKit
import TipKit

/// Adds a share button, as actions of a tip cannot present a share sheet
struct UWBShareTipViewStyle: TipViewStyle {
    private static let appURL = URL(string: "https://apps.apple.com/app/id6624303981")
    
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .top) {
            configuration.image?
                .title()
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            
            VStack(alignment: .leading) {
                configuration.title?
                    .headline()
                    .fixedSize(horizontal: false, vertical: true)
                
                if let url = Self.appURL {
                    ShareLink(item: url)
                        .buttonStyle(.bordered)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Button("Close", systemImage: "xmark") {
                configuration.tip.invalidate(reason: .tipClosed)
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.plain)
            .secondary()
        }
        .padding()
    }
}
