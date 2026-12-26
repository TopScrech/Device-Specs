import ScrechKit
import Device

struct DisplaySpecs: View {
    @ObservedObject private var store = ValueStore.shared
    
    @State private var role = DisplayVM.displays.first?.role ?? .primary
    
    private var display: DeviceDisplay? {
        DisplayVM.displays.first {
            $0.role == role
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if DisplayVM.isFoldable {
                    Picker("Display", selection: $role) {
                        Text("Inner display")
                            .tag(DisplayRole.inner)
                        
                        Text("Outer display")
                            .tag(DisplayRole.outer)
                    }
                    .pickerStyle(.segmented)
                }
                
                DisplayDrawingCard(display, model: role == .inner ? .duoOpen : .currentFolded)
                
                DisplayMetricsCard(display)
                
                if #available(iOS 27.1, *), DisplayVM.isFoldable {
                    HingeSpecsView()
                }
                
                DisplayFeaturesCard()
                
                if DisplayVM.brightness != nil {
                    DisplayBrightnessCard()
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Display")
        .scrollIndicators(.never)
    }
}

#Preview {
    NavigationStack {
        DisplaySpecs()
    }
    .darkSchemePreferred()
}
