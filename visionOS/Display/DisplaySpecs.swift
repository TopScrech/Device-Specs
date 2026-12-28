import SwiftUI
import AVFoundation
import Device

struct DisplaySpecs: View {
    var body: some View {
        List {
            if let ppi = Device.current.display?.ppi.description {
                LabeledContent("PPI", value: ppi)
            }

            LabeledContent("Color gamut", value: ColorGamut.current)

            LabeledContent("HDR playback", value: AVPlayer.eligibleForHDRPlayback.yesOrNo())

            LabeledContent("Brightness", value: "Unavailable")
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
