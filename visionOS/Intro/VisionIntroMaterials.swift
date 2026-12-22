import RealityKit
import SwiftUI

/// Unlit materials, so the drawing looks the same in every room
enum VisionIntroMaterials {
    private static let faceTexture = gradient(size: (4, 256)) { _, y in
        let gray = 0.34 - 0.2 * y
        return (gray, 1)
    }
    
    /// Fades along the length of a line, used to draw it with an opacity threshold
    private static let drawTexture = gradient(size: (1024, 4)) { x, _ in
        (1, 1 - x)
    }
    
    static func face(brightness: Double) -> UnlitMaterial {
        solid(Color(white: brightness), texture: faceTexture)
    }
    
    static func line(brightness: Double) -> UnlitMaterial {
        solid(Color(white: brightness))
    }
    
    static func fill(_ color: Color) -> UnlitMaterial {
        solid(color)
    }
    
    /// White line visible up to `progress` of its length
    static func drawnLine(progress: Double) -> UnlitMaterial {
        var material = solid(Color(white: 0.82), texture: drawTexture)
        material.blending = .transparent(opacity: 1.0)
        material.opacityThreshold = Float(max(1 - progress, 0.004))
        
        return material
    }
    
    private static func solid(_ color: Color, texture: TextureResource? = nil) -> UnlitMaterial {
        var material = UnlitMaterial(applyPostProcessToneMap: false)
        material.color = .init(tint: UIColor(color), texture: texture.map { .init($0) })
        material.faceCulling = .none
        
        return material
    }
    
    /// `value` receives coordinates from 0 to 1, starting at the top left, and returns gray and alpha
    private static func gradient(
        size: (width: Int, height: Int),
        value: (Double, Double) -> (gray: Double, alpha: Double)
    ) -> TextureResource? {
        var pixels: [UInt8] = []
        
        for y in 0..<size.height {
            for x in 0..<size.width {
                let (gray, alpha) = value(Double(x) / Double(size.width - 1), Double(y) / Double(size.height - 1))
                let level = UInt8(gray * alpha * 255)
                
                pixels += [level, level, level, UInt8(alpha * 255)]
            }
        }
        
        guard
            let provider = CGDataProvider(data: Data(pixels) as CFData),
            let space = CGColorSpace(name: CGColorSpace.sRGB),
            let image = CGImage(
                width: size.width,
                height: size.height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: size.width * 4,
                space: space,
                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                provider: provider,
                decode: nil,
                shouldInterpolate: true,
                intent: .defaultIntent
            )
        else {
            return nil
        }
        
        return try? TextureResource(image: image, options: .init(semantic: .color, mipmapsMode: .none))
    }
}
