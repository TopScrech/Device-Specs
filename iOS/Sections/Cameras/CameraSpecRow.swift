import ScrechKit

struct CameraSpecRow: View {
    private let title: LocalizedStringKey
    private let value: String
    
    init(_ title: LocalizedStringKey, value: String) {
        self.title = title
        self.value = value
    }
    
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
            
            Spacer()
            
            Text(value)
                .secondary()
                .multilineTextAlignment(.trailing)
        }
        .subheadline()
        .accessibilityElement(children: .combine)
    }
}
