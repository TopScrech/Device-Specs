#if os(iOS)
extension IntroHardware {
    /// Every iPhone that runs iOS 17 or later, the iPhone Duo has its own models
    static func iPhone(_ identifier: String) -> IntroHardware? {
        switch identifier {
        case "iPhone11,2":
            IntroHardware(70.9, 143.6, 7.7, displayCorner: 39, front: .wideNotch, camera: .iPhoneXS, buttons: .xs)
            
        case "iPhone11,4", "iPhone11,6":
            IntroHardware(77.4, 157.5, 7.7, displayCorner: 39, front: .wideNotch, camera: .iPhoneXS, buttons: .xs)
            
        case "iPhone11,8":
            IntroHardware(75.7, 150.9, 8.3, displayCorner: 41.5, front: .wideNotch, camera: .iPhoneXR, buttons: .xr)
            
        case "iPhone12,1":
            IntroHardware(75.7, 150.9, 8.3, displayCorner: 41.5, front: .wideNotch, camera: .iPhone11, buttons: .xr)
            
        case "iPhone12,3":
            IntroHardware(71.4, 144, 8.1, displayCorner: 39, front: .wideNotch, camera: .iPhonePro(side: 30, lens: 6.1, hasLidar: false), buttons: .xs)
            
        case "iPhone12,5":
            IntroHardware(77.8, 158, 8.1, displayCorner: 39, front: .wideNotch, camera: .iPhonePro(side: 30, lens: 6.1, hasLidar: false), buttons: .xs)
            
        case "iPhone12,8", "iPhone14,6":
            IntroHardware(67.3, 138.4, 7.3, displayCorner: 0, bodyCorner: 10, front: .homeButton, camera: .iPhoneSE, buttons: .homeButton)
            
        case "iPhone13,1":
            IntroHardware(64.2, 131.5, 7.4, displayCorner: 44, front: .wideNotch, camera: .iPhone12, buttons: .mini)
            
        case "iPhone13,2":
            IntroHardware(71.5, 146.7, 7.4, displayCorner: 47, front: .wideNotch, camera: .iPhone12, buttons: .flat)
            
        case "iPhone13,3":
            IntroHardware(71.5, 146.7, 7.4, displayCorner: 47, front: .wideNotch, camera: .iPhonePro(side: 30.5, lens: 6.1, hasLidar: true), buttons: .flat)
            
        case "iPhone13,4":
            IntroHardware(78.1, 160.8, 7.4, displayCorner: 53, front: .wideNotch, camera: .iPhonePro(side: 33.5, lens: 6.8, hasLidar: true), buttons: .flatMax)
            
        case "iPhone14,4":
            IntroHardware(64.2, 131.5, 7.65, displayCorner: 44, front: .notch, camera: .iPhone13, buttons: .mini)
            
        case "iPhone14,5", "iPhone14,7":
            IntroHardware(71.5, 146.7, 7.65, displayCorner: 47.33, front: .notch, camera: .iPhone13, buttons: .flat)
            
        case "iPhone14,2":
            IntroHardware(71.5, 146.7, 7.65, displayCorner: 47.33, front: .notch, camera: .iPhonePro(side: 35.5, lens: 7.7, hasLidar: true), buttons: .flat)
            
        case "iPhone14,3":
            IntroHardware(78.1, 160.8, 7.65, displayCorner: 53.33, front: .notch, camera: .iPhonePro(side: 35.5, lens: 7.7, hasLidar: true), buttons: .flatMax)
            
        case "iPhone14,8":
            IntroHardware(78.1, 160.8, 7.8, displayCorner: 53.33, front: .notch, camera: .iPhone13, buttons: .flatMax)
            
        case "iPhone15,2":
            IntroHardware(71.5, 147.5, 7.85, displayCorner: 55, front: .island, camera: .iPhonePro(side: 37, lens: 8, hasLidar: true), buttons: .island)
            
        case "iPhone15,3":
            IntroHardware(77.6, 160.7, 7.85, displayCorner: 55, front: .island, camera: .iPhonePro(side: 38, lens: 8.2, hasLidar: true), buttons: .islandMax)
            
        case "iPhone15,4":
            IntroHardware(71.6, 147.6, 7.8, displayCorner: 55, front: .island, camera: .iPhone13, buttons: .island)
            
        case "iPhone15,5":
            IntroHardware(77.8, 160.9, 7.8, displayCorner: 55, front: .island, camera: .iPhone13, buttons: .islandMax)
            
        case "iPhone16,1":
            IntroHardware(70.6, 146.6, 8.25, displayCorner: 55, front: .island, camera: .iPhonePro(side: 37, lens: 8, hasLidar: true), buttons: .action)
            
        case "iPhone16,2":
            IntroHardware(76.7, 159.9, 8.25, displayCorner: 55, front: .island, camera: .iPhonePro(side: 38, lens: 8.2, hasLidar: true), buttons: .actionMax)
            
        case "iPhone17,3":
            IntroHardware(71.6, 147.6, 7.8, displayCorner: 55, front: .island, camera: .iPhone16, buttons: .action.withCameraControl)
            
        case "iPhone17,4":
            IntroHardware(77.8, 160.9, 7.8, displayCorner: 55, front: .island, camera: .iPhone16, buttons: .actionMax.withCameraControl)
            
        case "iPhone17,1":
            IntroHardware(71.5, 149.6, 8.25, displayCorner: 62, front: .island, camera: .iPhonePro(side: 38.5, lens: 8.3, hasLidar: true), buttons: .action.withCameraControl)
            
        case "iPhone17,2":
            IntroHardware(77.6, 163, 8.25, displayCorner: 62, front: .island, camera: .iPhonePro(side: 38.5, lens: 8.3, hasLidar: true), buttons: .tallMax.withCameraControl)
            
        case "iPhone17,5", "iPhone18,5":
            IntroHardware(71.5, 146.7, 7.8, displayCorner: 47.33, front: .notch, camera: .iPhone16e, buttons: .flatAction)
            
        case "iPhone18,3":
            IntroHardware(71.5, 149.6, 7.95, displayCorner: 62, front: .island, camera: .iPhone16, buttons: .action.withCameraControl)
            
        case "iPhone18,4":
            IntroHardware(74.7, 156.2, 5.64, displayCorner: 62, front: .island, camera: .iPhoneAir, buttons: .tallMax.withCameraControl)
            
        case "iPhone18,1":
            IntroHardware(71.9, 150, 8.75, displayCorner: 62, front: .island, camera: .iPhone17Pro, buttons: .action.withCameraControl)
            
        case "iPhone18,2":
            IntroHardware(78, 163.4, 8.75, displayCorner: 62, front: .island, camera: .iPhone17Pro, buttons: .tallMax.withCameraControl)
            
        case "iPhone19,2":
            IntroHardware(71.9, 150, 8.75, displayCorner: 62, front: .smallIsland, camera: .iPhone17Pro, buttons: .action.withCameraControl)
            
        case "iPhone19,3", "iPhone19,7":
            .iPhone18ProMax
            
        default:
            nil
        }
    }
    
    static let iPhone18ProMax = IntroHardware(
        78, 163.4, 8.75,
        displayCorner: 62,
        front: .smallIsland,
        camera: .iPhone17Pro,
        buttons: .tallMax.withCameraControl
    )
}
#endif
