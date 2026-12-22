import RealityKit
import SwiftUI

struct VisionIntroRealityView: View {
    @Environment(VisionIntroVM.self) private var vm
    
    @State private var subscription: EventSubscription?
    
    var body: some View {
        RealityView { content in
            guard let scene = try? VisionIntroScene(vm: vm) else {
                return
            }
            
            content.add(scene.root)
            
            subscription = content.subscribe(to: SceneEvents.Update.self) { event in
                let delta = event.deltaTime
                
                // The event can arrive while SwiftUI updates its views, which would miss a change of the model
                Task {
                    vm.advance(by: delta)
                    scene.update()
                }
            }
        }
        // Without a depth of its own the origin stays on the window, and the title and button are not pushed forward
        .frame(depth: 0)
    }
}
