import SwiftUI

struct DisplayFeatureRow: View {
    private let title: LocalizedStringKey
    private let icon: String
    private let value: String
    
    init(_ title: LocalizedStringKey, icon: String, value: String) {
        self.title = title
        self.icon = icon
        self.value = value
    }
    
    var body: some View {
        LabeledContent {
            Text(value)
        } label: {
            Label(title, systemImage: icon)
        }
    }
}
