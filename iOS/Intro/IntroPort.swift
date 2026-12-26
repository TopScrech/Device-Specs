#if os(iOS)
import SwiftUI

/// Connector on an edge of the device
struct IntroPort {
    /// Converts millimeters to the units of an edge
    struct Scale {
        /// Thickness of a device in units of elevation, used for the size of its connectors
        static let bodyElevation: CGFloat = 0.105
        
        let unit: CGFloat
        
        /// Units of elevation, thin devices are drawn thicker than they are
        let elevation: CGFloat
        
        init(unit: CGFloat, depth: CGFloat) {
            self.unit = unit
            elevation = Self.bodyElevation / depth
        }
    }
    
    /// Leaves some space around the connectors on the thinnest devices
    private static let maxHeight: CGFloat = 0.036
    
    let edge: IntroEdge
    let leaf: IntroLeafSide
    
    /// Outline on the edge: x goes along the edge, y is the elevation
    let opening: Path?
    
    /// Metal parts inside of the opening or flush with the edge
    let contacts: [Path]
    
    /// Charging port, USB-C is wider and has a tongue in the middle, Lightning has pins on one side
    init(
        isLightning: Bool,
        edge: IntroEdge,
        leaf: IntroLeafSide = .whole,
        center: CGFloat,
        elevation: CGFloat = -IntroHousing.depth / 2,
        scale: Scale
    ) {
        let size = isLightning ? CGSize(width: 7.7, height: 2.7) : CGSize(width: 8.6, height: 3.24)
        
        let width = size.width * scale.unit
        let height = min(size.height * scale.elevation, Self.maxHeight)
        let bounds = CGRect(x: center - width / 2, y: elevation - height / 2, width: width, height: height)
        
        self.edge = edge
        self.leaf = leaf
        opening = Self.rounded(bounds, corner: isLightning ? 0.3 : 0.5, scale: scale)
        
        guard isLightning else {
            contacts = [Self.rounded(bounds.insetBy(dx: width * 0.15, dy: height * 0.38), corner: 0.3, scale: scale)]
            return
        }
        
        let pins = bounds.insetBy(dx: width * 0.14, dy: 0)
        let pinWidth = pins.width / 8
        
        contacts = (0..<8).map { index in
            Path(CGRect(
                x: pins.minX + (CGFloat(index) + 0.2) * pinWidth,
                y: bounds.minY + height * 0.16,
                width: pinWidth * 0.6,
                height: height * 0.3
            ))
        }
    }
    
    /// Smart Connector next to the display, three round pins
    init(smartConnectorAt center: CGFloat, scale: Scale) {
        edge = .right
        leaf = .whole
        opening = nil
        
        let width = 3.1 * scale.unit
        let height = min(3.1 * scale.elevation, Self.maxHeight)
        
        contacts = [-4.2, 0, 4.2].map {
            Path(ellipseIn: CGRect(
                x: center + $0 * scale.unit - width / 2,
                y: -(IntroHousing.depth + height) / 2,
                width: width,
                height: height
            ))
        }
    }
    
    /// The corner is a part of the height, it is stretched like the edge itself
    private static func rounded(_ bounds: CGRect, corner: CGFloat, scale: Scale) -> Path {
        let radius = bounds.height * corner
        
        return Path(roundedRect: bounds, cornerSize: CGSize(width: radius / scale.elevation * scale.unit, height: radius))
    }
}
#endif
