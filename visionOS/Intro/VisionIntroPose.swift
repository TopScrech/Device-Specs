/// State of the drawing at one moment
struct VisionIntroPose {
    /// Outline drawn so far
    var draw = 1.0
    var solid = 1.0
    var frameOpacity = 1.0
    
    /// 0 is assembled, 1 fully apart
    var gap = 0.0
    
    /// Turn around the vertical axis in degrees, 0 faces the user and -180 is ready to put on
    var yaw = 0.0
    var pitch = 0.0
    
    /// Width of the headset in metres, for the default window size
    var width = 0.0
    
    /// 0 is centred in the window, 1 is placed for the exploded view
    var offset = 0.0
    
    /// Content seen through the lenses
    var screenOn = 0.0
    
    /// 0...1 while the headset passes the user
    var zoom = 0.0
    
    /// Fades the headset and the backdrop out at the very end
    var presence = 1.0
    var accessories = 0.0
    var calloutOpacity = 1.0
}
