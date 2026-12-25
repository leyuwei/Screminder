import AppKit

for base in [16,32,128,256,512] {
    for scale in 1...2 {
        let w = base * scale
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: w, bitsPerSample: 8,
            samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        let c = NSGraphicsContext.current!.cgContext
        c.scaleBy(x: CGFloat(w)/1024, y: CGFloat(w)/1024)
        let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 190, yRadius: 190)
        c.saveGState()
        c.setShadow(offset: CGSize(width: 0,height: -CGFloat(w)/55), blur: CGFloat(w)/40)
        NSColor.black.setFill()
        tile.fill()
        c.restoreGState()
        tile.addClip()
        NSGradient(starting: NSColor(srgbRed: 0.22, green: 0.12, blue: 0.68, alpha: 1),
                   ending: NSColor(srgbRed: 0.57, green: 0.5, blue: 1, alpha: 1))!.draw(in: tile, angle: 80)
        NSColor.white.setStroke()
        let screen = NSBezierPath(roundedRect: NSRect(x: 219, y: 350, width: 586, height: 398), xRadius: 65, yRadius: 65)
        screen.lineWidth = 49
        screen.stroke()
        let stand = NSBezierPath()
        stand.move(to: NSPoint(x: 400,y: 248))
        stand.line(to: NSPoint(x: 624,y: 248))
        stand.lineCapStyle = .round
        stand.lineWidth = 49
        stand.stroke()
        let bell = NSImage(systemSymbolName: "bell.fill", accessibilityDescription: nil)!
        let config = NSImage.SymbolConfiguration(paletteColors: [.white])
        bell.withSymbolConfiguration(config)?.draw(in: NSRect(x: 392,y: 426,width: 240,height: 246))
        let name = "icon_\(base)x\(base)" + (scale == 2 ? "@2x" : "") + ".png"
        try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: ".build/AppIcon.iconset/"+name))
    }
}
