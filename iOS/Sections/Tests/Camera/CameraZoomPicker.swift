import ScrechKit

struct CameraZoomPicker: View {
    @Environment(CameraTestVM.self) private var vm
    
    var body: some View {
        HStack(spacing: 6) {
            ForEach(vm.zoomStops, id: \.self) { stop in
                let isSelected = stop == vm.selectedZoomStop
                
                Button {
                    vm.setZoom(stop)
                } label: {
                    Text(verbatim: isSelected ? Self.format(vm.zoom) + "×" : Self.shortFormat(stop))
                        .font(isSelected ? .footnote : .caption2)
                        .bold()
                        .monospacedDigit()
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                        .foregroundStyle(isSelected ? .yellow : .white)
                        .frame(width: isSelected ? 40 : 30, height: isSelected ? 40 : 30)
                        .background(.black.opacity(0.45), in: .circle)
                        .frame(minWidth: 40, minHeight: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: Self.format(stop) + "×"))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 6)
        .background(.black.opacity(0.2), in: .capsule)
        .animation(.snappy, value: vm.selectedZoomStop)
        .sensoryFeedback(.selection, trigger: vm.selectedZoomStop)
    }
    
    private static func format(_ zoom: Double) -> String {
        zoom.formatted(.number.precision(.fractionLength(0...1)))
    }
    
    /// Drops the leading zero, as in the Camera app
    private static func shortFormat(_ zoom: Double) -> String {
        let text = format(zoom)
        
        return zoom < 1 && text.hasPrefix("0") ? String(text.dropFirst()) : text
    }
}
