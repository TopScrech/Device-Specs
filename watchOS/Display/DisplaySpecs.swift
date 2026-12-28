import SwiftUI

struct DisplaySpecs: View {
    var body: some View {
        List {
            Section {
                LabeledContent("Screen resolution", value: DisplayVM.resolution)
                
                LabeledContent("Screen size", value: DisplayVM.diagonalSize)
                
                LabeledContent("Aspect ratio", value: DisplayVM.aspectRatio)
                
                LabeledContent("Pixel density", value: DisplayVM.pixelDencity ?? "-")
            }
            
            LabeledContent("Color gamut", value: ColorGamut.current)
            
            LabeledContent("Rounded corners", value: DisplayVM.roundedCorners.yesOrNo())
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
