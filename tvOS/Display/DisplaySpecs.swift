import SwiftUI

struct DisplaySpecs: View {
    var body: some View {
        List {
            LabeledContent("Screen resolution", value: DisplayVM.resolution)
                .focusableRow()
            
            LabeledContent("Aspect ratio", value: DisplayVM.aspectRatio)
                .focusableRow()
            
            LabeledContent("Refresh rate", value: DisplayVM.refreshRate)
                .focusableRow()
            
            LabeledContent("Color gamut", value: ColorGamut.current)
                .focusableRow()
            
            LabeledContent("HDR display", value: DisplayVM.supportsHDR.yesOrNo())
                .focusableRow()
            
            LabeledContent("HDR playback", value: DisplayVM.supportsHDRPlayback.yesOrNo())
                .focusableRow()
        }
        .navigationTitle("Display")
    }
}

#Preview {
    NavigationStack {
        DisplaySpecs()
    }
    .darkSchemePreferred()
}
