#if os(iOS)
extension IntroHardware {
    /// Every iPad that runs iPadOS 17 or later
    static func iPad(_ identifier: String) -> IntroHardware? {
        switch identifier {
        case "iPad7,5", "iPad7,6":
            IntroHardware(169.5, 240, 7.5, displayCorner: 0, bodyCorner: 11, front: .homeButton, camera: .pad(hasFlash: false), buttons: .homePad, internals: .padSide)
            
        case "iPad7,11", "iPad7,12", "iPad11,6", "iPad11,7", "iPad12,1", "iPad12,2":
            IntroHardware(174.1, 250.6, 7.5, displayCorner: 0, bodyCorner: 11, front: .homeButton, camera: .pad(hasFlash: false), buttons: .homePad, internals: .padSide, keyboard: .edge)
            
        case "iPad11,3", "iPad11,4":
            IntroHardware(174.1, 250.6, 6.1, displayCorner: 0, bodyCorner: 11, front: .homeButton, camera: .pad(hasFlash: false), buttons: .homePad, internals: .padSide, keyboard: .edge)
            
        case "iPad7,3", "iPad7,4":
            IntroHardware(174.1, 250.6, 6.1, displayCorner: 0, bodyCorner: 11, front: .homeButton, camera: .pad(hasFlash: true), buttons: .homePad, internals: .padSide, keyboard: .edge)
            
        case "iPad7,1", "iPad7,2":
            IntroHardware(220.6, 305.7, 6.9, displayCorner: 0, bodyCorner: 13, front: .homeButton, camera: .pad(hasFlash: true), buttons: .homePad, internals: .padSide, keyboard: .edge)
            
        case "iPad11,1", "iPad11,2":
            IntroHardware(134.8, 203.2, 6.1, displayCorner: 0, bodyCorner: 11, front: .homeButton, camera: .pad(hasFlash: false), buttons: .homePad, internals: .padMini)
            
        case "iPad14,1", "iPad14,2", "iPad16,1", "iPad16,2":
            IntroHardware(134.8, 195.4, 6.3, displayCorner: 21.5, front: .clean, camera: .pad(hasFlash: true), buttons: .miniPad, internals: .padMini)
            
        case "iPad19,1", "iPad19,2":
            IntroHardware(132.6, 195.3, 5.4, displayCorner: 47, front: .clean, camera: .padMini, buttons: .roundMiniPad, internals: .padMini)
            
        case "iPad13,18", "iPad13,19", "iPad15,7", "iPad15,8":
            IntroHardware(179.5, 248.6, 7, displayCorner: 25, front: .cleanLandscape, camera: .pad(hasFlash: false), buttons: .colorPad, internals: .padSide, keyboard: .edge)
            
        case "iPad13,1", "iPad13,2", "iPad13,16", "iPad13,17":
            IntroHardware(178.5, 247.6, 6.1, displayCorner: 18, front: .clean, camera: .pad(hasFlash: false), buttons: .flatPad, internals: .padSide, keyboard: .back)
            
        case "iPad14,8", "iPad14,9", "iPad15,3", "iPad15,4", "iPad16,8", "iPad16,9":
            IntroHardware(178.5, 247.6, 6.1, displayCorner: 18, front: .cleanLandscape, camera: .pad(hasFlash: false), buttons: .colorPad, internals: .padSide, keyboard: .back)
            
        case "iPad14,10", "iPad14,11", "iPad15,5", "iPad15,6", "iPad16,10", "iPad16,11":
            IntroHardware(214.9, 280.6, 6.1, displayCorner: 18, front: .cleanLandscape, camera: .pad(hasFlash: false), buttons: .colorPad, internals: .padSide, keyboard: .back)
            
        case "iPad8,1", "iPad8,2", "iPad8,3", "iPad8,4":
            IntroHardware(178.5, 247.6, 5.9, displayCorner: 18, front: .clean, camera: .padPro2018, buttons: .flatPad, internals: .padCenter, keyboard: .back)
            
        case "iPad8,5", "iPad8,6", "iPad8,7", "iPad8,8":
            IntroHardware(214.9, 280.6, 5.9, displayCorner: 18, front: .clean, camera: .padPro2018, buttons: .flatPad, internals: .padCenter, keyboard: .back)
            
        case "iPad8,9", "iPad8,10", "iPad13,4", "iPad13,5", "iPad13,6", "iPad13,7", "iPad14,3", "iPad14,4":
            IntroHardware(178.5, 247.6, 5.9, displayCorner: 18, front: .clean, camera: .padPro2020, buttons: .flatPad, internals: .padCenter, keyboard: .back)
            
        case "iPad8,11", "iPad8,12":
            IntroHardware(214.9, 280.6, 5.9, displayCorner: 18, front: .clean, camera: .padPro2020, buttons: .flatPad, internals: .padCenter, keyboard: .back)
            
        case "iPad13,8", "iPad13,9", "iPad13,10", "iPad13,11", "iPad14,5", "iPad14,6":
            IntroHardware(214.9, 280.6, 6.4, displayCorner: 18, front: .clean, camera: .padPro2020, buttons: .flatPad, internals: .padCenter, keyboard: .back)
            
        case "iPad16,3", "iPad16,4", "iPad17,1", "iPad17,2":
            IntroHardware(177.5, 249.7, 5.3, displayCorner: 30, front: .cleanLandscape, camera: .padPro2024, buttons: .thinPad, internals: .padCenter, keyboard: .back)
            
        case "iPad16,5", "iPad16,6", "iPad17,3", "iPad17,4":
            .iPadPro13
            
        default:
            nil
        }
    }
    
    static let iPadPro13 = IntroHardware(
        215.5, 281.6, 5.1,
        displayCorner: 30,
        front: .cleanLandscape,
        camera: .padPro2024,
        buttons: .thinPad,
        internals: .padCenter,
        keyboard: .back
    )
}
#endif
