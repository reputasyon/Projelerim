import Cocoa

// ProjectDock ikonu — cam (glass) tarzı: mor→indigo degrade, üst gloss,
// beyaz 2x2 grid motifi. Harici asset yok, tamamen kodla çizilir.
// Kullanım: swift makeicon.swift <çıktı-klasörü>
//   -> <klasör>/AppIcon.icns, menubar.png, menubar@2x.png

func drawIcon(_ size: CGFloat, fill: Bool) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size),
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: size, height: size)

    NSGraphicsContext.saveGraphicsState()
    let gctx = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = gctx
    let cg = gctx.cgContext
    let cs = CGColorSpaceCreateDeviceRGB()
    let S = size

    let inset: CGFloat = fill ? S * 0.045 : S * 0.085
    let rect = CGRect(x: inset, y: inset, width: S - 2*inset, height: S - 2*inset)
    let radius = rect.width * 0.2237
    let body = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)

    // soft drop shadow (app icon görünümü için)
    if !fill {
        cg.saveGState()
        cg.setShadow(offset: CGSize(width: 0, height: -S*0.012),
                     blur: S*0.045,
                     color: CGColor(srgbRed: 0.2, green: 0.12, blue: 0.5, alpha: 0.45))
        cg.addPath(body); cg.setFillColor(CGColor(srgbRed: 0.4, green: 0.3, blue: 0.95, alpha: 1)); cg.fillPath()
        cg.restoreGState()
    }

    // gövde degradesi
    cg.saveGState()
    cg.addPath(body); cg.clip()
    let bg = CGGradient(colorsSpace: cs, colors: [
        CGColor(srgbRed: 0.64, green: 0.51, blue: 1.00, alpha: 1.0),  // açık mor (üst-sol)
        CGColor(srgbRed: 0.45, green: 0.33, blue: 0.97, alpha: 1.0),
        CGColor(srgbRed: 0.33, green: 0.22, blue: 0.90, alpha: 1.0)   // indigo (alt-sağ)
    ] as CFArray, locations: [0, 0.55, 1])!
    cg.drawLinearGradient(bg,
        start: CGPoint(x: rect.minX, y: rect.maxY),
        end: CGPoint(x: rect.maxX, y: rect.minY), options: [])

    // üst cam parlaması (gloss)
    let gloss = CGGradient(colorsSpace: cs, colors: [
        CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.50),
        CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.06),
        CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.0)
    ] as CFArray, locations: [0, 0.5, 1])!
    cg.drawLinearGradient(gloss,
        start: CGPoint(x: rect.minX, y: rect.maxY),
        end: CGPoint(x: rect.minX, y: rect.midY - rect.height*0.06), options: [])

    // hafif alt iç ışık (cam derinliği)
    let underColors = [
        CGColor(srgbRed: 0.7, green: 0.55, blue: 1, alpha: 0.0),
        CGColor(srgbRed: 0.85, green: 0.78, blue: 1, alpha: 0.18)
    ] as CFArray
    let under = CGGradient(colorsSpace: cs, colors: underColors, locations: [0,1])!
    cg.drawLinearGradient(under,
        start: CGPoint(x: rect.minX, y: rect.midY),
        end: CGPoint(x: rect.minX, y: rect.minY), options: [])
    cg.restoreGState()

    // 2x2 grid motifi (cam paneller)
    let g = rect.insetBy(dx: rect.width*0.265, dy: rect.height*0.265)
    let gap = g.width * 0.16
    let cell = (g.width - gap) / 2
    let cellR = cell * 0.30
    for i in 0..<2 {
        for j in 0..<2 {
            let x = g.minX + CGFloat(i)*(cell+gap)
            let y = g.minY + CGFloat(j)*(cell+gap)
            let r = CGRect(x: x, y: y, width: cell, height: cell)
            let p = CGPath(roundedRect: r, cornerWidth: cellR, cornerHeight: cellR, transform: nil)
            cg.saveGState()
            cg.setShadow(offset: .zero, blur: S*0.01,
                         color: CGColor(srgbRed: 0.2, green: 0.1, blue: 0.5, alpha: 0.35))
            cg.addPath(p)
            cg.setFillColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.97))
            cg.fillPath()
            cg.restoreGState()
        }
    }

    // cam kenar (rim)
    cg.addPath(body)
    cg.setStrokeColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.30))
    cg.setLineWidth(max(1, S*0.010))
    cg.strokePath()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

// --- main ---
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "."
let fm = FileManager.default
let outURL = URL(fileURLWithPath: out)
try? fm.createDirectory(at: outURL, withIntermediateDirectories: true)

// Menü bar ikonu (cam, renkli)
try! drawIcon(18, fill: true).write(to: outURL.appendingPathComponent("menubar.png"))
try! drawIcon(36, fill: true).write(to: outURL.appendingPathComponent("menubar@2x.png"))

// App ikonu -> .iconset -> .icns
let iconset = outURL.appendingPathComponent("ProjectDock.iconset")
try? fm.removeItem(at: iconset)
try! fm.createDirectory(at: iconset, withIntermediateDirectories: true)
let specs: [(String, CGFloat)] = [
    ("icon_16x16", 16), ("icon_16x16@2x", 32),
    ("icon_32x32", 32), ("icon_32x32@2x", 64),
    ("icon_128x128", 128), ("icon_128x128@2x", 256),
    ("icon_256x256", 256), ("icon_256x256@2x", 512),
    ("icon_512x512", 512), ("icon_512x512@2x", 1024),
]
for (name, px) in specs {
    try! drawIcon(px, fill: false).write(to: iconset.appendingPathComponent("\(name).png"))
}
let icns = outURL.appendingPathComponent("AppIcon.icns")
let p = Process()
p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
p.arguments = ["-c", "icns", iconset.path, "-o", icns.path]
try! p.run(); p.waitUntilExit()
try? fm.removeItem(at: iconset)
print("✓ ikonlar üretildi: \(out)")
