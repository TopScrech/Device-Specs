import ScrechKit

struct AppIconCard: View {
    private let icon: AppIcon
    private let isSelected: Bool
    private let action: () -> Void
    
    init(_ icon: AppIcon, isSelected: Bool, action: @escaping () -> Void) {
        self.icon = icon
        self.isSelected = isSelected
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            ZStack {
                if isSelected {
                    // The icons are almost black, so a blurred copy would be invisible in dark mode
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.primary)
                        .frame(70)
                        .blur(radius: 5)
                }
                
                Image(icon.img)
                    .resizable()
                    .frame(64)
                    .clipShape(.rect(cornerRadius: 16))
            }
            .frame(70)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: icon.rawValue))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack {
        AppIconCard(.iPhone, isSelected: true) {}
        
        AppIconCard(.visionPro, isSelected: false) {}
    }
    .darkSchemePreferred()
}
