#if os(iOS)
/// What interrupts the front of the device
enum IntroFront {
    case island, smallIsland, wideNotch, notch, homeButton, clean
    
    /// Tablets with the camera in the middle of the long edge
    case cleanLandscape
}
#endif
