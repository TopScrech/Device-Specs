#if os(iOS)
import CoreGraphics

/// Button positions as seen from the front, in points of the device bezels that come with the Simulator
struct IntroButtonSet {
    typealias Item = (start: CGFloat, length: CGFloat)
    
    /// Bezel around the screen at the top and the bottom
    let border: CGFloat
    var left: [Item] = []
    var right: [Item] = []
    
    /// Counted from the left corner
    var topLeading: [Item] = []
    
    /// Counted from the right corner
    var topTrailing: [Item] = []
    var hasCameraControl = false
    
    // MARK: - iPhone
    
    static let homeButton = IntroButtonSet(border: 111, left: [(114, 36), (188, 68), (269, 68)], right: [(188, 68)])
    static let xs = IntroButtonSet(border: 29, left: [(147, 35), (217, 69), (306, 69)], right: [(240, 113)])
    static let xr = IntroButtonSet(border: 29, left: [(131, 35), (194, 64), (275, 64)], right: [(216, 105)])
    static let mini = IntroButtonSet(border: 22, left: [(138, 32), (206, 72), (297, 72)], right: [(229, 117)])
    static let flat = IntroButtonSet(border: 22, left: [(143, 32), (207, 72), (291, 72)], right: [(230, 117)])
    static let flatMax = IntroButtonSet(border: 22, left: [(186, 32), (249, 66), (333, 66)], right: [(272, 105)])
    static let flatAction = IntroButtonSet(border: 22, left: [(160, 32), (221, 72), (300, 72)], right: [(262, 117)])
    static let island = IntroButtonSet(border: 21, left: [(174, 35), (239, 68), (324, 68)], right: [(284, 108)])
    static let islandMax = IntroButtonSet(border: 20, left: [(173, 35), (237, 69), (322, 69)], right: [(282, 109)])
    static let action = IntroButtonSet(border: 18, left: [(160, 34), (221, 64), (300, 64)], right: [(262, 101)])
    static let actionMax = IntroButtonSet(border: 18, left: [(175, 34), (255, 64), (345, 64)], right: [(270, 101)])
    static let tallMax = IntroButtonSet(border: 18, left: [(180, 34), (268, 64), (354, 64)], right: [(293, 101)])
    
    var withCameraControl: IntroButtonSet {
        var set = self
        set.hasCameraControl = true
        return set
    }
    
    // MARK: - iPad
    
    static let homePad = IntroButtonSet(border: 83, right: [(84, 52), (147, 52)], topTrailing: [(65, 52)])
    static let flatPad = IntroButtonSet(border: 46, right: [(113, 52), (167, 52)], topTrailing: [(84, 65)])
    static let colorPad = IntroButtonSet(border: 59, right: [(120, 52), (182, 52)], topTrailing: [(84, 65)])
    static let thinPad = IntroButtonSet(border: 46, right: [(100, 52), (163, 52)], topTrailing: [(74, 65)])
    
    /// The volume buttons of an iPad mini are on the top edge
    static let miniPad = IntroButtonSet(border: 60, topLeading: [(82, 65), (158, 65)], topTrailing: [(82, 65)])
    static let roundMiniPad = IntroButtonSet(border: 45, topLeading: [(90, 65), (165, 65)], topTrailing: [(90, 65)])
    
    /// Places the buttons on the edges of the back housing, mirrored as they are seen from behind
    func buttons(size: CGSize, screenHeight: CGFloat) -> [IntroButton] {
        let unit = size.height / (screenHeight + border * 2)
        
        var buttons = left.map {
            IntroButton(edge: .right, start: $0.start * unit, length: $0.length * unit)
        }
        
        buttons += right.map {
            IntroButton(edge: .left, start: $0.start * unit, length: $0.length * unit)
        }
        
        buttons += topLeading.map {
            IntroButton(edge: .top, start: size.width - ($0.start + $0.length) * unit, length: $0.length * unit)
        }
        
        buttons += topTrailing.map {
            IntroButton(edge: .top, start: $0.start * unit, length: $0.length * unit)
        }
        
        if hasCameraControl {
            buttons.append(IntroButton(edge: .left, start: size.height * 0.602, length: size.height * 0.1, isCameraControl: true))
        }
        
        return buttons
    }
}
#endif
