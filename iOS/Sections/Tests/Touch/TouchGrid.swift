import CoreGraphics

/// Splits the screen into roughly finger-sized cells and remembers the touched ones
struct TouchGrid {
#if os(watchOS)
    private static let preferredCellSize = 32.0
#else
    private static let preferredCellSize = 44.0
#endif
    
    let size: CGSize
    let columns: Int
    let rows: Int
    
    private(set) var touchedCells = Set<Int>()
    
    init(size: CGSize = .zero) {
        self.size = size
        columns = Self.count(along: size.width)
        rows = Self.count(along: size.height)
    }
    
    var cellCount: Int {
        columns * rows
    }
    
    var progress: Double {
        cellCount == 0 ? 0 : Double(touchedCells.count) / Double(cellCount)
    }
    
    var isComplete: Bool {
        cellCount > 0 && touchedCells.count == cellCount
    }
    
    /// Only marks the cell under the reported point, as filling the gaps between the points could hide a dead zone
    mutating func touch(_ point: CGPoint) {
        guard
            cellCount > 0,
            (0...size.width).contains(point.x),
            (0...size.height).contains(point.y)
        else {
            return
        }
        
        let column = min(Int(point.x / size.width * Double(columns)), columns - 1)
        let row = min(Int(point.y / size.height * Double(rows)), rows - 1)
        
        touchedCells.insert(row * columns + column)
    }
    
    mutating func reset() {
        touchedCells.removeAll()
    }
    
    func frame(of cell: Int) -> CGRect {
        let width = size.width / Double(columns)
        let height = size.height / Double(rows)
        
        return CGRect(
            x: Double(cell % columns) * width,
            y: Double(cell / columns) * height,
            width: width,
            height: height
        )
    }
    
    private static func count(along length: Double) -> Int {
        length > 0 ? max(Int((length / preferredCellSize).rounded()), 1) : 0
    }
}
