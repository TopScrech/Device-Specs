#if os(iOS)
/// State of the device in a single frame, every value goes from 0 to 1
struct IntroPose {
    /// 0 faces the user, 1 lies on a table
    var tilt = 0.0
    
    /// Separation of the display and the back housing from the internals between them
    var gap = 0.0
    
    /// 0 shows the cameras, 1 the inside of the back housing
    var backFlip = 0.0
    
    /// 1 is the angle of the real hinge, 0 a flat device, only matters for a foldable
    var bend = 1.0
    
    /// 0 is an unfolded device, 1 a folded one showing its outer display, only used by the outro of a foldable
    var fold = 0.0
    
    var innerOpacity = 0.0
    var buttonOpacity = 1.0
    
    /// Opacity of everything around the display
    var frameOpacity = 1.0
    var calloutOpacity = 1.0
    
    /// 0 is the center of the intro layout, 1 the center of the whole screen
    var centering = 0.0
    
    /// Brightness of the Home view on the display
    var screenOn = 0.0
    
    /// Brightness of the Home view on the outer display, only used by the outro of a foldable
    var coverOn = 0.0
    
    /// 1 when the display of the drawn device fills the real one
    var zoom = 0.0
}
#endif
