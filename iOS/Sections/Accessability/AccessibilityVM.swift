import SwiftUI

@Observable
final class AccessibilityVM {
    private(set) var groups = AccessibilityVM.currentGroups
    
    var params: [AccessibilityParam] {
        groups.flatMap(\.params)
    }
    
    var enabledCount: Int {
        params.count(where: \.isEnabled)
    }
    
    func refresh() {
        groups = Self.currentGroups
    }
    
    private static var currentGroups: [AccessibilityGroup] {
        [
            .init("Speech", params: [
                .init("VoiceOver", icon: "voiceover", isEnabled: UIAccessibility.isVoiceOverRunning),
                .init("Speak Screen", icon: "speaker.wave.2.bubble", isEnabled: UIAccessibility.isSpeakScreenEnabled),
                .init("Speak Selection", icon: "text.bubble", isEnabled: UIAccessibility.isSpeakSelectionEnabled)
            ]),
            .init("Display and text", params: [
                .init("Bold Text", icon: "bold", isEnabled: UIAccessibility.isBoldTextEnabled),
                .init("Button Shapes", icon: "button.horizontal", isEnabled: isButtonShapesEnabled),
                .init("On/Off Switch Labels", icon: "switch.2", isEnabled: UIAccessibility.isOnOffSwitchLabelsEnabled),
                .init("Reduce Transparency", icon: "square.on.square", isEnabled: UIAccessibility.isReduceTransparencyEnabled),
                .init("Darker System Colors", icon: "circle.lefthalf.filled", isEnabled: UIAccessibility.isDarkerSystemColorsEnabled),
                .init("Should Differentiate Without Color", icon: "triangle.circle", isEnabled: UIAccessibility.shouldDifferentiateWithoutColor),
                .init("Invert Colors", icon: "circle.righthalf.filled", isEnabled: UIAccessibility.isInvertColorsEnabled),
                .init("Grayscale", icon: "paintpalette", isEnabled: UIAccessibility.isGrayscaleEnabled)
            ]),
            .init("Motion", params: [
                .init("Reduce Motion", icon: "figure.walk.motion", isEnabled: UIAccessibility.isReduceMotionEnabled),
                .init("Prefers Cross Fade Transitions", icon: "square.on.square.intersection.dashed", isEnabled: UIAccessibility.prefersCrossFadeTransitions),
                .init("Video Autoplay", icon: "play.rectangle", isEnabled: UIAccessibility.isVideoAutoplayEnabled)
            ]),
            .init("Touch and control", params: [
                .init("Assistive Touch", icon: "dot.circle.and.hand.point.up.left.fill", isEnabled: UIAccessibility.isAssistiveTouchRunning),
                .init("Switch Control", icon: "square.grid.3x3.middle.filled", isEnabled: UIAccessibility.isSwitchControlRunning),
                .init("Shake to Undo", icon: "iphone.gen3.radiowaves.left.and.right", isEnabled: UIAccessibility.isShakeToUndoEnabled),
                .init("Guided Access", icon: "lock", isEnabled: UIAccessibility.isGuidedAccessEnabled)
            ]),
            .init("Hearing", params: [
                .init("Closed Captioning", icon: "captions.bubble", isEnabled: UIAccessibility.isClosedCaptioningEnabled),
                .init("Mono Audio", icon: "ear", isEnabled: UIAccessibility.isMonoAudioEnabled)
            ])
        ]
    }
    
    private static var isButtonShapesEnabled: Bool {
#if os(visionOS)
        AccessibilitySettings.showBordersEnabled
#else
        UIAccessibility.buttonShapesEnabled
#endif
    }
}
