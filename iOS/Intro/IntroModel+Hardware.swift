#if os(iOS)
import SwiftUI

extension IntroModel {
    /// - Parameters:
    ///   - pixels: Resolution of the display in portrait
    ///   - ppi: Pixel density of the display
    init(_ hardware: IntroHardware, pixels: CGSize, ppi: CGFloat, hasLightning: Bool, hasMagSafe: Bool, hasWirelessCharging: Bool) {
        let unit = 1 / hardware.width
        let millimetersPerPixel = 25.4 / ppi
        
        // Displays with more than 400 pixels per inch have three pixels in a point
        let pixelsPerPoint: CGFloat = ppi > 400 ? 3 : 2
        
        let size = CGSize(width: 1, height: hardware.height * unit)
        
        let screenSize = CGSize(
            width: pixels.width * millimetersPerPixel * unit,
            height: pixels.height * millimetersPerPixel * unit
        )
        
        let screen = CGRect(
            x: (size.width - screenSize.width) / 2,
            y: (size.height - screenSize.height) / 2,
            width: screenSize.width,
            height: screenSize.height
        )
        
        let displayCorner = hardware.displayCorner * pixelsPerPoint * millimetersPerPixel * unit
        let bodyCorner = hardware.bodyCorner.map { $0 * unit } ?? displayCorner + screen.minX
        let body = IntroShape.rounded(CGRect(origin: .zero, size: size), corner: bodyCorner)
        
        // Thinner devices would look like a sheet of paper
        let depthScale = max(hardware.depth * unit / (8.75 / 78), 0.32)
        let camera = IntroCamera(hardware.camera, width: hardware.width, scale: unit, depthScale: depthScale)
        
        var housing = IntroHousing(
            body: body,
            cavity: Self.cavity(CGRect(origin: .zero, size: size), corners: .init(bodyCorner), inset: 2.7 * unit),
            camera: camera
        )
        
        if case .iPhone17Pro = hardware.camera {
            housing.details = [
                IntroShape.rounded(7 * unit, 53 * unit, size.width - 14 * unit, size.height - 60 * unit, corner: 7 * unit)
            ]
        }
        
        if hasMagSafe {
            let cameraBottom = camera.base?.boundingRect.maxY ?? 0
            let center = max(size.height * 0.524, cameraBottom + (IntroMagSafe.radius + 3) * unit)
            housing.magSafe = IntroMagSafe(center: CGPoint(x: size.width / 2, y: center), scale: unit)
        } else if hasWirelessCharging {
            housing.coil = [24, 21, 18, 15].map {
                IntroShape.circle(CGPoint(x: size.width / 2, y: size.height * 0.5), $0 * unit)
            }
        }
        
        if hardware.keyboard == .back {
            housing.contacts = [-5, 0, 5].map {
                IntroShape.circle(CGPoint(x: size.width / 2 + $0 * unit, y: size.height - 12 * unit), 2 * unit)
            }
        }
        
        let internals: IntroInternals = switch hardware.internals {
        case .phone: .phone(height: size.height)
        case .padCenter: .padCenter(height: size.height)
        case .padSide: .padSide(height: size.height)
        case .padMini: .padMini(height: size.height)
        }
        
        self.size = size
        self.body = body
        self.screen = screen
        screenCorners = .init(displayCorner)
        
        self.depthScale = depthScale
        
        let cutout = Self.cutout(hardware.front, screen: screen)
        
        self.cutout = cutout
        frontCamera = hardware.frontCamera(size: size, screen: screen, cutout: cutout?.boundingRect)
        frontDetails = hardware.front == .homeButton ? Self.homeButton(size: size, screen: screen, unit: unit) : []
        buttons = hardware.buttons.buttons(size: size, screenHeight: pixels.height / pixelsPerPoint)
        
        let portScale = IntroPort.Scale(unit: unit, depth: hardware.depth)
        ports = [IntroPort(isLightning: hasLightning, edge: .bottom, center: size.width / 2, scale: portScale)]
            + (hardware.keyboard == .edge ? [IntroPort(smartConnectorAt: size.height / 2, scale: portScale)] : [])
        
        leaves = [IntroLeaf(side: .whole, body: body, screen: screenShape(screen, displayCorner), internals: internals, housing: housing)]
        anchors = Self.anchors(leaves: leaves, screen: screen)
        hasFlexibleLabels = hardware.internals != .phone
        
        func screenShape(_ rect: CGRect, _ corner: CGFloat) -> Path {
            IntroShape.rounded(rect, corners: .init(corner))
        }
    }
    
    static func cavity(_ rect: CGRect, corners: RectangleCornerRadii, inset: CGFloat) -> Path {
        IntroShape.rounded(rect.insetBy(dx: inset, dy: inset), corners: corners.adding(-inset))
    }
    
    private static func cutout(_ front: IntroFront, screen: CGRect) -> Path? {
        switch front {
        case .island, .smallIsland:
            let width = screen.width * (front == .island ? 0.29 : 0.22)
            let height = screen.width * 0.085
            
            return IntroShape.rounded(screen.midX - width / 2, screen.minY + height * 0.45, width, height, corner: height / 2)
            
        case .wideNotch, .notch:
            let width = screen.width * (front == .notch ? 0.415 : 0.55)
            let height = screen.width * 0.08
            let rect = CGRect(x: screen.midX - width / 2, y: screen.minY, width: width, height: height)
            let corner = height * 0.65
            
            return Path(
                roundedRect: rect,
                cornerRadii: RectangleCornerRadii(bottomLeading: corner, bottomTrailing: corner),
                style: .continuous
            )
            
        case .homeButton, .clean, .cleanLandscape:
            return nil
        }
    }
    
    private static func homeButton(size: CGSize, screen: CGRect, unit: CGFloat) -> [Path] {
        let button = CGPoint(x: size.width / 2, y: (size.height + screen.maxY) / 2)
        let top = screen.minY / 2
        
        // Tablets have a camera there, phones an earpiece
        let detail = unit > 0.01
            ? IntroShape.rounded(size.width / 2 - 5 * unit, top - 0.8 * unit, 10 * unit, 1.6 * unit, corner: 0.8 * unit)
            : IntroShape.circle(CGPoint(x: size.width / 2, y: top), 1.6 * unit)
        
        return [IntroShape.circle(button, 5.5 * unit), IntroShape.circle(button, 4.6 * unit), detail]
    }
    
    static func anchors(leaves: [IntroLeaf], screen: CGRect) -> [IntroStep: [IntroAnchor]] {
        var anchors: [IntroStep: [IntroAnchor]] = [
            .display: [IntroAnchor(
                point: CGPoint(x: screen.minX + screen.width * 0.71, y: screen.minY + screen.height * 0.57),
                elevation: 0,
                leaf: leaves.count > 1 ? .right : .whole
            )]
        ]
        
        for leaf in leaves {
            for part in leaf.internals.parts {
                guard let step = part.step, anchors[step] == nil else {
                    continue
                }
                
                let bounds = part.shape.boundingRect
                
                // The name of the processor is in its middle, so the line starts from a corner
                let points = step == .processor
                    ? Self.corners(of: bounds)
                    : [CGPoint(x: bounds.midX, y: bounds.midY)]
                
                anchors[step] = points.map {
                    IntroAnchor(point: $0, elevation: part.top, leaf: leaf.side)
                }
            }
            
            anchors[.battery, default: []] += leaf.internals.batteries.map { battery in
                let bounds = battery.cell.boundingRect
                
                return IntroAnchor(
                    point: CGPoint(x: bounds.minX + bounds.width * 0.74, y: bounds.minY + bounds.height * 0.75),
                    elevation: IntroBattery.top,
                    leaf: leaf.side
                )
            }
            
            if let camera = leaf.housing.camera, let lens = camera.lenses.first {
                anchors[.camera] = [IntroAnchor(point: lens.center, elevation: camera.lensHeight, leaf: leaf.side)]
            }
        }
        
        return anchors
    }
    
    /// Ends with the one at the bottom left, it is the nearest to the label on a phone
    private static func corners(of rect: CGRect) -> [CGPoint] {
        let rect = rect.insetBy(dx: rect.width * 0.02, dy: rect.height * 0.1)
        
        return [
            CGPoint(x: rect.minX, y: rect.minY),
            CGPoint(x: rect.maxX, y: rect.minY),
            CGPoint(x: rect.maxX, y: rect.maxY),
            CGPoint(x: rect.minX, y: rect.maxY)
        ]
    }
}
#endif
