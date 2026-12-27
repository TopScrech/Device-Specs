import SwiftUI

struct HomeProcessorCard: View {
    var body: some View {
        HomeExpandingCard { _ in
            HomeProcessorTile()
        } page: {
            ProcessorSpecs($0)
        }
    }
}
