import SwiftUI

struct ColorTestList: View {
    var body: some View {
        Section("Static colors") {
            ForEach(ColorTest.all) {
                ColorTestCard($0)
            }
        }
    }
}

#Preview {
    List {
        ColorTestList()
    }
    .darkSchemePreferred()
}
