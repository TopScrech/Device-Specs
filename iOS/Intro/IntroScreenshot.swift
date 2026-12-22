#if os(iOS)
import SwiftUI

/// Home view shown on a drawn display
struct IntroScreenshot {
    let full: Image
    
    /// Drawing an image at less than half of its size drops frames, so small displays use this one
    let half: Image
    
    /// Size of the full image
    let size: CGSize
}

extension IntroScreenshot {
    init(_ image: UIImage) {
        let size = CGSize(width: image.size.width / 2, height: image.size.height / 2)
        
        self.init(
            full: Image(uiImage: image),
            half: Image(uiImage: image.preparingThumbnail(of: size) ?? image),
            size: image.size
        )
    }
    
    /// Sharpest version that is fast to draw at a scale
    func image(scale: CGFloat) -> Image {
        scale < 0.5 ? half : full
    }
}
#endif
