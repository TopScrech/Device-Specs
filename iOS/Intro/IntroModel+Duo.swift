#if os(iOS)
import SwiftUI

extension IntroModel {
    /// Measurements of the iPhone Duo in millimeters
    private enum Duo {
        static let half: CGFloat = 84.1
        static let open: CGFloat = 164.6
        static let height: CGFloat = 117.8
        static let unit = 1 / half
        
        /// Thickness compared to the proportions of an iPhone 18 Pro Max
        static let openDepth: CGFloat = 0.55
        static let closedDepth: CGFloat = 1.2
        
        /// Distance from the left edge of the open device to the outer display
        static let coverOffset = open - half
        
        static let coverScreen = CGRect(x: 3.7, y: 2.75, width: 77.2, height: 112.3)
        
        static let coverCorners = RectangleCornerRadii(
            topLeading: 1.3,
            bottomLeading: 1.3,
            bottomTrailing: 9.77,
            topTrailing: 9.77
        )
        
        /// Distance from the outer edge of the half with the outer display to the middle of the charging port
        static let portOffset: CGFloat = 41.4
        
        /// Center of the camera under the inner display
        static let innerCamera = CGPoint(x: 115.8, y: 10.55)
        
        static let magSafeCenter = CGPoint(x: 41, y: 61)
        
        static func scaled(_ rect: CGRect) -> CGRect {
            rect.applying(CGAffineTransform(scaleX: unit, y: unit))
        }
    }
    
    /// Unfolded, held with the volume buttons at the top
    static let duoOpen: IntroModel = {
        let unit = Duo.unit
        let size = CGSize(width: Duo.open * unit, height: Duo.height * unit)
        let middle = size.width / 2
        let bounds = CGRect(origin: .zero, size: size)
        let corners = RectangleCornerRadii(12.6 * unit)
        let body = IntroShape.rounded(bounds, corners: corners)
        let screen = Duo.scaled(CGRect(x: (Duo.open - 157.5) / 2, y: (Duo.height - 110.8) / 2, width: 157.5, height: 110.8))
        let screenCorners = RectangleCornerRadii(9.1 * unit)
        let screenShape = IntroShape.rounded(screen, corners: screenCorners)
        
        let leftHalf = CGRect(x: 0, y: 0, width: middle, height: size.height)
        let rightHalf = CGRect(x: middle, y: 0, width: middle, height: size.height)
        let inset = 2.7 * unit
        
        let half = { (path: Path, rect: CGRect) in
            path.intersection(Path(rect))
        }
        
        let cavity = { (rect: CGRect) in
            half(Self.cavity(bounds, corners: corners, inset: inset), rect.insetBy(dx: inset / 2, dy: 0))
        }
        
        // The half with the cameras is on the right from the front and on the left from behind
        let camera = IntroHousing(
            body: half(body, leftHalf),
            cavity: cavity(leftHalf),
            camera: IntroCamera(.iPhoneDuo, width: Duo.half, scale: unit, depthScale: Duo.openDepth),
            magSafe: IntroMagSafe(center: CGPoint(x: Duo.magSafeCenter.x * unit, y: Duo.magSafeCenter.y * unit), scale: unit)
        )
        
        let coverScreen = Duo.scaled(Duo.coverScreen.offsetBy(dx: Duo.coverOffset, dy: 0))
        
        let cover = IntroHousing(
            body: half(body, rightHalf),
            cavity: cavity(rightHalf),
            details: [IntroShape.circle(CGPoint(x: (Duo.coverOffset + 74) * unit, y: 10 * unit), 2.2 * unit)],
            coverScreen: IntroShape.rounded(coverScreen, corners: Duo.coverCorners.scaled(by: unit))
        )
        
        let leaves = [
            IntroLeaf(
                side: .left,
                body: half(body, leftHalf),
                screen: half(screenShape, leftHalf),
                internals: .duoSecondary(height: size.height),
                housing: cover
            ),
            IntroLeaf(
                side: .right,
                body: half(body, rightHalf),
                screen: half(screenShape, rightHalf),
                internals: .duoMain(x: middle, height: size.height),
                housing: camera
            )
        ]
        
        return IntroModel(
            size: size,
            depthScale: Duo.openDepth,
            body: body,
            screen: screen,
            screenCorners: screenCorners,
            bodyCorner: 12.6 * unit,
            cutout: nil,
            underDisplayCamera: IntroLens(
                center: CGPoint(x: Duo.innerCamera.x * unit, y: Duo.innerCamera.y * unit),
                radius: 2.16 * unit
            ),
            
            // Belongs to the outer display, which is not visible from the front
            frontCamera: IntroLens(center: CGPoint(x: (Duo.coverOffset + 74) * unit, y: 10 * unit), radius: 1.5 * unit),
            leaves: leaves,
            buttons: Self.duoButtons(leaf: .right),
            ports: [IntroPort(
                isLightning: false,
                edge: .bottom,
                leaf: .left,
                center: (Duo.open - Duo.portOffset) * unit,
                scale: IntroPort.Scale(unit: unit, depth: 5.48)
            )],
            anchors: Self.anchors(leaves: leaves, screen: screen),
            hasFlexibleLabels: true
        )
    }()
    
    /// Folded, showing the outer display
    static let duoClosed: IntroModel = {
        let unit = Duo.unit
        let size = CGSize(width: 1, height: Duo.height * unit)
        let bounds = CGRect(origin: .zero, size: size)
        let hinge = 3 * unit
        let outer = 12.6 * unit
        
        // The hinge is on the left from the front and on the right from behind
        let front = RectangleCornerRadii(topLeading: hinge, bottomLeading: hinge, bottomTrailing: outer, topTrailing: outer)
        let back = RectangleCornerRadii(topLeading: outer, bottomLeading: outer, bottomTrailing: hinge, topTrailing: hinge)
        let body = IntroShape.rounded(bounds, corners: front)
        let screen = Duo.scaled(Duo.coverScreen)
        let screenCorners = Duo.coverCorners.scaled(by: unit)
        
        let housing = IntroHousing(
            body: IntroShape.rounded(bounds, corners: back),
            cavity: Self.cavity(bounds, corners: back, inset: 2.7 * unit),
            camera: IntroCamera(.iPhoneDuo, width: Duo.half, scale: unit, depthScale: Duo.closedDepth),
            magSafe: IntroMagSafe(center: CGPoint(x: Duo.magSafeCenter.x * unit, y: Duo.magSafeCenter.y * unit), scale: unit)
        )
        
        let leaves = [
            IntroLeaf(
                side: .whole,
                body: body,
                screen: IntroShape.rounded(screen, corners: screenCorners),
                internals: .duoMain(x: 0.02, height: size.height),
                housing: housing
            )
        ]
        
        return IntroModel(
            size: size,
            depthScale: Duo.closedDepth,
            body: body,
            screen: screen,
            screenCorners: screenCorners,
            cutout: IntroShape.circle(CGPoint(x: 74 * unit, y: 10 * unit), 2.2 * unit),
            frontCamera: IntroLens(center: CGPoint(x: 74 * unit, y: 10 * unit), radius: 1.5 * unit),
            leaves: leaves,
            buttons: Self.duoButtons(leaf: .whole),
            
            // Belongs to the half with the outer display, so it is further from the cameras
            ports: [IntroPort(
                isLightning: false,
                edge: .bottom,
                center: Duo.portOffset * unit,
                elevation: -0.05,
                scale: IntroPort.Scale(unit: unit, depth: 11.3)
            )],
            anchors: Self.anchors(leaves: leaves, screen: screen)
        )
    }()
    
    /// Volume on the top edge, the side button and Camera Control on the edge opposite to the hinge
    private static func duoButtons(leaf: IntroLeafSide) -> [IntroButton] {
        let unit = Duo.unit
        
        return [
            IntroButton(edge: .top, leaf: leaf, start: 21.3 * unit, length: 11 * unit),
            IntroButton(edge: .top, leaf: leaf, start: 34.4 * unit, length: 11 * unit),
            IntroButton(edge: .left, leaf: leaf, start: 33.4 * unit, length: 19 * unit),
            IntroButton(edge: .left, leaf: leaf, start: 60 * unit, length: 18 * unit, isCameraControl: true)
        ]
    }
}
#endif
