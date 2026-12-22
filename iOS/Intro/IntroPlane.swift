#if os(iOS)
/// One layer of one part of the device
struct IntroPlane {
    /// 0 is the display, 1 the internals, 2 the back housing
    let layer: Int
    let leaf: IntroLeafSide
}
#endif
