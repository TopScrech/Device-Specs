import ScrechKit
import OSLog

struct AppIconSettings: View {
    @EnvironmentObject private var store: ValueStore
    
    private let columns = [
        GridItem(.adaptive(minimum: 70, maximum: 70), spacing: 10)
    ]
    
    var body: some View {
        if UIApplication.shared.supportsAlternateIcons {
            Section("App Icon") {
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(AppIcon.allCases) { icon in
                        AppIconCard(icon, isSelected: store.currentIcon == icon) {
                            changeIcon(icon)
                        }
                    }
                }
            }
        }
    }
    
    private func changeIcon(_ icon: AppIcon) {
        guard icon != store.currentIcon else { return }
        
        Task {
            do {
                try await UIApplication.shared.setAlternateIconName(icon.alternateName)
                
                withAnimation(.easeInOut) {
                    store.currentIcon = icon
                }
            } catch {
                Logger().error("Failed to change app icon: \(error)")
            }
        }
    }
}

#Preview {
    List {
        AppIconSettings()
    }
    .darkSchemePreferred()
    .environmentObject(ValueStore())
}
