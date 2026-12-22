#if os(iOS)
import SwiftUI

extension IntroInternals {
    /// Board along the top with a leg running down beside an L-shaped battery
    static func phone(height: CGFloat) -> IntroInternals {
        var internals = topBoard(leg: true)
        let top: CGFloat = 0.56
        let bottom = height - 0.06
        
        let body = IntroShape.polygon([
            CGPoint(x: 0.05, y: top), CGPoint(x: 0.63, y: top), CGPoint(x: 0.63, y: 1.34),
            CGPoint(x: 0.95, y: 1.34), CGPoint(x: 0.95, y: bottom), CGPoint(x: 0.05, y: bottom)
        ], corner: 0.06)
        
        let cell = IntroShape.polygon([
            CGPoint(x: 0.085, y: top + 0.035), CGPoint(x: 0.595, y: top + 0.035), CGPoint(x: 0.595, y: 1.375),
            CGPoint(x: 0.915, y: 1.375), CGPoint(x: 0.915, y: bottom - 0.035), CGPoint(x: 0.085, y: bottom - 0.035)
        ], corner: 0.035)
        
        internals.batteries = [IntroBattery(body: body, cell: cell)]
        
        return internals
    }
    
    /// Half of a foldable with the main board and the larger battery
    static func duoMain(x: CGFloat, height: CGFloat) -> IntroInternals {
        var internals = topBoard(leg: false, x: x)
        internals.addBattery(CGRect(x: x + 0.05, y: 0.56, width: 0.86, height: height - 0.62), corner: 0.06, inset: 0.035)
        
        return internals
    }
    
    /// Half of a foldable with the smaller battery and the charging port
    static func duoSecondary(height: CGFloat) -> IntroInternals {
        var internals = IntroInternals()
        let board = CGRect(x: 0.06, y: height - 0.32, width: 0.86, height: 0.26)
        
        internals.addBattery(CGRect(x: 0.06, y: 0.06, width: 0.86, height: height - 0.44), corner: 0.06, inset: 0.035)
        internals.addBoard(IntroShape.rounded(board, corner: 0.035))
        internals.addBlock(CGRect(x: 0.1, y: board.minY + 0.05, width: 0.2, height: 0.16))
        internals.addBlock(CGRect(x: 0.36, y: board.minY + 0.09, width: 0.16, height: 0.12), top: 0.04)
        internals.addPassives([(0.4, board.minY + 0.035), (0.46, board.minY + 0.035)])
        internals.addBlock(CGRect(x: 0.58, y: board.minY + 0.05, width: 0.28, height: 0.16))
        
        return internals
    }
    
    private static func topBoard(leg: Bool, x: CGFloat = 0) -> IntroInternals {
        var internals = IntroInternals()
        
        if leg {
            internals.addBoard(IntroShape.polygon([
                CGPoint(x: 0.05, y: 0.06), CGPoint(x: 0.95, y: 0.06), CGPoint(x: 0.95, y: 1.27),
                CGPoint(x: 0.69, y: 1.27), CGPoint(x: 0.69, y: 0.5), CGPoint(x: 0.05, y: 0.5)
            ], corner: 0.035))
            
            internals.addPassives([
                (0.74, 0.45), (0.8, 0.45), (0.86, 0.45),
                (0.75, 0.82), (0.81, 0.82), (0.87, 0.82)
            ])
        } else {
            internals.addBoard(IntroShape.rounded(x + 0.05, 0.06, 0.86, 0.44, corner: 0.035))
        }
        
        internals.addPassives([0.31, 0.67].flatMap { column in
            [0.16, 0.22, 0.28, 0.34].map { (x + column, $0) }
        })
        
        internals.addChip(CGRect(x: x + 0.1, y: 0.15, width: 0.18, height: 0.26), step: .storage)
        internals.addProcessor(CGRect(x: x + 0.35, y: 0.13, width: 0.29, height: 0.29), lidInset: 0.02)
        internals.addChip(CGRect(x: x + 0.72, y: 0.15, width: leg ? 0.18 : 0.15, height: 0.24), step: .memory)
        
        if leg {
            internals.addBlock(CGRect(x: 0.735, y: 0.56, width: 0.17, height: 0.2))
            internals.addBlock(CGRect(x: 0.735, y: 0.9, width: 0.17, height: 0.3))
        }
        
        return internals
    }
    
    // MARK: - iPad
    
    /// Board along the middle, with a battery and two speakers on each side
    static func padCenter(height: CGFloat) -> IntroInternals {
        var internals = IntroInternals()
        let left: CGFloat = 0.395
        let width: CGFloat = 0.21
        
        for y in [0.045, height - 0.145] {
            internals.addBlock(CGRect(x: 0.05, y: y, width: 0.3, height: 0.1), corner: 0.02, top: 0.04)
            internals.addBlock(CGRect(x: 0.65, y: y, width: 0.3, height: 0.1), corner: 0.02, top: 0.04)
        }
        
        internals.addBoard(IntroShape.rounded(left, 0.045, width, height - 0.09, corner: 0.02))
        internals.addPadChips(x: left, width: width, top: 0.1, bottom: height - 0.1)
        
        for x in [0.045, 0.635] {
            internals.addBattery(CGRect(x: x, y: 0.18, width: 0.32, height: height - 0.36), corner: 0.03, inset: 0.018)
        }
        
        return internals
    }
    
    /// Board along the right edge beside two battery cells
    static func padSide(height: CGFloat) -> IntroInternals {
        var internals = padEdge(height: height)
        
        for x in [0.045, 0.385] {
            internals.addBattery(CGRect(x: x, y: 0.17, width: 0.32, height: height - 0.34), corner: 0.03, inset: 0.018)
        }
        
        return internals
    }
    
    /// Board along the right edge beside a single battery cell
    static func padMini(height: CGFloat) -> IntroInternals {
        var internals = padEdge(height: height)
        internals.addBattery(CGRect(x: 0.045, y: 0.17, width: 0.66, height: height - 0.34), corner: 0.04, inset: 0.022)
        
        return internals
    }
    
    private static func padEdge(height: CGFloat) -> IntroInternals {
        var internals = IntroInternals()
        let left: CGFloat = 0.745
        
        for y in [0.045, height - 0.135] {
            internals.addBlock(CGRect(x: 0.05, y: y, width: 0.3, height: 0.09), corner: 0.02, top: 0.04)
            internals.addBlock(CGRect(x: 0.4, y: y, width: 0.3, height: 0.09), corner: 0.02, top: 0.04)
        }
        
        internals.addBoard(IntroShape.rounded(left, 0.045, 0.21, height - 0.09, corner: 0.02))
        internals.addPadChips(x: left, width: 0.21, top: 0.1, bottom: height - 0.1)
        
        return internals
    }
    
    /// Storage, processor and memory from the top to the bottom, followed by shields and the charging port
    private mutating func addPadChips(x: CGFloat, width: CGFloat, top: CGFloat, bottom: CGFloat) {
        let middle = x + width / 2
        let row = [middle - 0.05, middle, middle + 0.05]
        
        addChip(CGRect(x: middle - 0.06, y: top, width: 0.12, height: 0.15), step: .storage, corner: 0.008)
        addPassives(row.map { ($0, top + 0.18) }, scale: 0.7)
        addProcessor(CGRect(x: middle - 0.08, y: top + 0.235, width: 0.16, height: 0.16), lidInset: 0.012)
        addPassives(row.map { ($0, top + 0.425) }, scale: 0.7)
        addChip(CGRect(x: middle - 0.06, y: top + 0.48, width: 0.12, height: 0.11), step: .memory, corner: 0.008)
        addPassives(row.map { ($0, top + 0.62) }, scale: 0.7)
        
        let shield = top + 0.68
        let port = bottom - 0.07
        
        addBlock(CGRect(x: middle - 0.075, y: shield, width: 0.15, height: max(port - 0.05 - shield, 0.05)), corner: 0.01)
        addBlock(CGRect(x: middle - 0.05, y: port, width: 0.1, height: 0.09), corner: 0.012, top: 0.04)
    }
}
#endif
