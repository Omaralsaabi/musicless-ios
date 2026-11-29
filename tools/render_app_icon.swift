// Renders the placeholder app icon: a white "M" on a plain background (1024 px, opaque PNG).
// iOS applies its own corner mask. Replace AppIcon.png with the final design when there is one.
//
//   swift tools/render_app_icon.swift App/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

let size = 1024
guard CommandLine.arguments.count == 2 else {
    FileHandle.standardError.write(Data("usage: render_app_icon.swift <out.png>\n".utf8))
    exit(2)
}

let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
context.setFillColor(CGColor(srgbRed: 0.20, green: 0.24, blue: 0.33, alpha: 1))
context.fill(CGRect(x: 0, y: 0, width: size, height: size))

let font = CTFontCreateWithName("HelveticaNeue-Bold" as CFString, 640, nil)
let letter = NSAttributedString(string: "M", attributes: [
    NSAttributedString.Key(kCTFontAttributeName as String): font,
    NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1),
])
let line = CTLineCreateWithAttributedString(letter)
// Centre the drawn letter itself, not its line box.
let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
context.textPosition = CGPoint(x: CGFloat(size) / 2 - bounds.midX, y: CGFloat(size) / 2 - bounds.midY)
CTLineDraw(line, context)

let url = URL(fileURLWithPath: CommandLine.arguments[1])
let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
guard CGImageDestinationFinalize(destination) else { exit(1) }
print("wrote \(url.path)")
