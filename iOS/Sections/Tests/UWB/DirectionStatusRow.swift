import ScrechKit

struct DirectionStatusRow: View {
    let name: Text
    let state: DirectionState
    
    var body: some View {
        GridRow {
            name
                .secondary()
                .lineLimit(1)
            
            Label {
                Text(state.title)
            } icon: {
                Image(systemName: state.icon)
                    .foregroundStyle(state.color)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
