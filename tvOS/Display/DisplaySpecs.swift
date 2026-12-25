import SwiftUI

struct DisplaySpecs: View {
    var body: some View {
        List {
            LabeledContent("Screen resolution", value: DisplayVM.resolution)
            LabeledContent("Refresh rate", value: DisplayVM.refreshRate)
            
            LabeledContent("HDR display", value: DisplayVM.supportsHDR.yesOrNo())
            
            LabeledContent("HDR playback", value: DisplayVM.supportsHDRPlayback.yesOrNo())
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
