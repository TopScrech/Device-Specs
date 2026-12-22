import Foundation
import Device

/// Specs published by Apple that can't be read on the device, support.apple.com/117810 and support.apple.com/125436
/// Unknown models have no entry, so they never show wrong data
struct VisionIntroModel {
    let chip: String
    let coprocessor: String
    let displayMegapixels: Int
    let refreshRate: Int
    let camera: String
    
    static let current = models[Device.current.identifier]
    
    private static let models = [
        "RealityDevice14,1": VisionIntroModel(
            chip: "M2",
            coprocessor: "R1",
            displayMegapixels: 23,
            refreshRate: 100,
            camera: "6.5 MP"
        ),
        "RealityDevice17,1": VisionIntroModel(
            chip: "M5",
            coprocessor: "R1",
            displayMegapixels: 23,
            refreshRate: 120,
            camera: "6.5 MP"
        )
    ]
}
