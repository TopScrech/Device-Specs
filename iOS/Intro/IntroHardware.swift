#if os(iOS)
import CoreGraphics

/// Measurements of a device in millimeters
struct IntroHardware {
    let width: CGFloat
    let height: CGFloat
    let depth: CGFloat
    
    /// Corner of the display in points
    let displayCorner: CGFloat
    
    /// Corner of the body, follows the display when missing
    var bodyCorner: CGFloat?
    let front: IntroFront
    let camera: IntroCameraLayout
    let buttons: IntroButtonSet
    var internals = IntroInternalsLayout.phone
    
    /// Smart Connector of an iPad
    var keyboard: IntroKeyboardConnector?
    
    init(
        _ width: CGFloat,
        _ height: CGFloat,
        _ depth: CGFloat,
        displayCorner: CGFloat,
        bodyCorner: CGFloat? = nil,
        front: IntroFront,
        camera: IntroCameraLayout,
        buttons: IntroButtonSet,
        internals: IntroInternalsLayout = .phone,
        keyboard: IntroKeyboardConnector? = nil
    ) {
        self.width = width
        self.height = height
        self.depth = depth
        self.displayCorner = displayCorner
        self.bodyCorner = bodyCorner
        self.front = front
        self.camera = camera
        self.buttons = buttons
        self.internals = internals
        self.keyboard = keyboard
    }
    
    /// Keeps the bezels and changes the display
    func resized(toScreen pixels: CGSize, ppi: CGFloat) -> IntroHardware {
        let bezel: CGFloat = front == .clean || front == .cleanLandscape ? 18 : 5
        
        return IntroHardware(
            pixels.width / ppi * 25.4 + bezel,
            pixels.height / ppi * 25.4 + bezel,
            depth,
            displayCorner: displayCorner,
            bodyCorner: bodyCorner,
            front: front,
            camera: camera,
            buttons: buttons,
            internals: internals,
            keyboard: keyboard
        )
    }
}
#endif
