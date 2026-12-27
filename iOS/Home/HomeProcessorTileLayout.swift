#if os(iOS)
import SwiftUI

/// Moves the chip from the middle of the Home screen tile to the top of the CPU card
///
/// Expects the header, the chip, the details and the specs, in this order
nonisolated struct HomeProcessorTileLayout: Layout {
    var progress: Double
    let growth: Double
    
    private let minSpacing = 16.0
    private let chipPadding = 8.0
    private let specsSpacing = 16.0
    
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard subviews.count == 4 else {
            return .zero
        }
        
        let sizes = subviews.map {
            $0.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        }
        
        let compactHeight = sizes[0].height + sizes[1].height + sizes[2].height + minSpacing * 2
        let expandedHeight = specsOffset(chipHeight: sizes[1].height) + sizes[3].height
        let idealHeight = compactHeight + (expandedHeight - compactHeight) * progress
        
        let width = if let width = proposal.width, width.isFinite {
            width
        } else {
            sizes.map(\.width).max() ?? 0
        }
        
        let height = if let height = proposal.height, height.isFinite {
            max(height, compactHeight)
        } else {
            idealHeight
        }
        
        return CGSize(width: width, height: height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 4 else {
            return
        }
        
        let rowProposal = ProposedViewSize(width: bounds.width, height: nil)
        let headerHeight = subviews[0].sizeThatFits(rowProposal).height
        let chipHeight = subviews[1].sizeThatFits(rowProposal).height
        let detailsHeight = subviews[2].sizeThatFits(rowProposal).height
        
        // The header and the details stay where they were on the Home screen while the tile grows below them
        let compactHeight = bounds.height - growth * progress
        let compactChipY = (headerHeight + compactHeight - detailsHeight) / 2
        let expandedChipY = chipPadding + chipHeight / 2
        let specsY = specsOffset(chipHeight: chipHeight)
        
        subviews[0].place(at: bounds.origin, proposal: rowProposal)
        
        subviews[1].place(
            at: CGPoint(x: bounds.midX, y: bounds.minY + compactChipY + (expandedChipY - compactChipY) * progress),
            anchor: .center,
            proposal: rowProposal
        )
        
        subviews[2].place(
            at: CGPoint(x: bounds.minX, y: bounds.minY + compactHeight - detailsHeight),
            proposal: rowProposal
        )
        
        subviews[3].place(
            at: CGPoint(x: bounds.minX, y: bounds.minY + specsY),
            proposal: ProposedViewSize(width: bounds.width, height: max(0, bounds.height - specsY))
        )
    }
    
    private func specsOffset(chipHeight: Double) -> Double {
        chipPadding * 2 + chipHeight + specsSpacing
    }
}
#endif
