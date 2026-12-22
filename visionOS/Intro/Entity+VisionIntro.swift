import RealityKit

extension Entity {
    /// Drops the component at full opacity, so solid parts are drawn without transparency sorting
    func setIntroOpacity(_ opacity: Double) {
        isEnabled = opacity > 0.001
        
        if opacity >= 0.999 {
            components.remove(OpacityComponent.self)
        } else {
            components.set(OpacityComponent(opacity: Float(opacity)))
        }
    }
}
