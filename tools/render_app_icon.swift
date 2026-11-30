// Renders the app icon (1024 px, opaque PNG) from the Musicless icon's vector: the note in paper on
// ink, as in musicless.ieasybooks.com/assets/musicless-icon.svg. iOS applies its own corner mask, so
// the background fills the square.
//
//   swift tools/render_app_icon.swift App/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// The note, in the icon's 100 × 100 space before `noteTransform`.
let note = """
M52.37 43.18 47.51 46.82 45.64 40.04 41.02 42.84 50.11 11.15 60.68 14.18 60.68 14.19C61.33 17.65 63.78 20.98 \
66.45 24.62C70.58 30.23 75.25 36.58 74.66 45.24C74.1 54.44 69.29 60.35 63.58 63.91C61.95 64.9 60.3 63.39 61.37 \
61.82C64.65 56.93 66.49 51.22 64.42 46.47C62.51 42.28 58.87 38.63 54.48 35.81ZM18.24 82.37C15.65 75.97 20.61 \
67.93 29.32 64.41C32.77 63.02 36.29 62.54 39.44 62.88V54.96L43.11 51L46.78 57L50.44 52.16V72.91C50.45 73.1 50.45 \
73.3 50.44 73.49V74.7H50.34C49.6 79.81 45.19 84.96 38.68 87.59C29.98 91.11 20.82 88.77 18.24 82.37Z
"""
let noteTransform = CGAffineTransform(a: 0.9222, b: 0, c: 0, d: 0.9222, tx: 7.46, ty: 3.72)

/// Parses the absolute commands the note uses: M, L, H, V, C and Z.
func parse(_ data: String) -> CGPath {
    let path = CGMutablePath()
    let scanner = Scanner(string: data)
    var command: Character = "M"
    func number() -> CGFloat { CGFloat(scanner.scanDouble()!) }
    func point() -> CGPoint { CGPoint(x: number(), y: number()) }
    while !scanner.isAtEnd {
        if let next = scanner.scanCharacters(from: CharacterSet(charactersIn: "MLHVCZ")) {
            // "ZM": a close directly followed by the next command.
            for letter in next.dropLast() where letter == "Z" { path.closeSubpath() }
            command = next.last!
        }
        switch command {
        case "M":
            path.move(to: point())
            command = "L"  // more pairs after a move are lines
        case "L": path.addLine(to: point())
        case "H": path.addLine(to: CGPoint(x: number(), y: path.currentPoint.y))
        case "V": path.addLine(to: CGPoint(x: path.currentPoint.x, y: number()))
        case "C":
            let (first, second, end) = (point(), point(), point())
            path.addCurve(to: end, control1: first, control2: second)
        default: path.closeSubpath()
        }
    }
    return path
}

let size = 1024
guard CommandLine.arguments.count == 2 else {
    FileHandle.standardError.write(Data("usage: render_app_icon.swift <out.png>\n".utf8))
    exit(2)
}

let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
context.setFillColor(CGColor(srgbRed: 0x1F / 255, green: 0x1D / 255, blue: 0x1A / 255, alpha: 1))
context.fill(CGRect(x: 0, y: 0, width: size, height: size))

// SVG's y axis points down.
context.translateBy(x: 0, y: CGFloat(size))
context.scaleBy(x: CGFloat(size) / 100, y: -CGFloat(size) / 100)
context.concatenate(noteTransform)
context.addPath(parse(note))
context.setFillColor(CGColor(srgbRed: 0xF4 / 255, green: 0xED / 255, blue: 0xE0 / 255, alpha: 1))
context.fillPath()

let url = URL(fileURLWithPath: CommandLine.arguments[1])
let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
guard CGImageDestinationFinalize(destination) else { exit(1) }
print("wrote \(url.path)")
