import AppKit

extension Reminder {
    func image(size: CGSize, photo: NSImage? = nil, showText: Bool = true) -> NSImage {
        NSImage(size: size, flipped: false) { bounds in
            let cg = NSGraphicsContext.current!.cgContext
            if background == .photo, let photo, photo.size.width > 0, photo.size.height > 0 {
                let scale = max(bounds.width / photo.size.width, bounds.height / photo.size.height)
                let width = photo.size.width * scale, height = photo.size.height * scale
                photo.draw(in: CGRect(x: bounds.midX-width/2, y: bounds.midY-height/2, width: width, height: height))
            } else if background == .color || background == .photo {
                NSColor(rgb: fill).setFill()
                bounds.fill()
            } else {
                var art = Artwork(cg)
                art.draw(background, in: size)
            }
            if showText { drawMessage(in: bounds.insetBy(dx: 0, dy: (size.height - layout.messageHeight(size)) / 2)) }
            return true
        }
    }

    private func drawMessage(in rect: NSRect) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.lineBreakMode = .byWordWrapping
        let area = rect.insetBy(dx: rect.width*0.06, dy: rect.height*0.1)
        let options: NSString.DrawingOptions = [.usesLineFragmentOrigin, .usesFontLeading]
        var points = CGFloat(size)
        while true {
            let string = NSAttributedString(string: text, attributes: [
                .font: face.font(points), .foregroundColor: NSColor(rgb: ink), .paragraphStyle: paragraph
            ])
            let box = string.boundingRect(with: CGSize(width: area.width, height: .greatestFiniteMagnitude), options: options)
            if (box.height <= area.height && box.width <= area.width) || points <= 1 {
                let y = rect.midY - ceil(box.height)/2
                string.draw(with: NSRect(x: area.minX, y: y, width: area.width, height: ceil(box.height)+1), options: options)
                return
            }
            points = max(1, floor(points * 0.94))
        }
    }
}

extension NSImage {
    func bitmap(scale: CGFloat) -> NSBitmapImageRep {
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width * scale),
                                   pixelsHigh: Int(size.height * scale), bitsPerSample: 8, samplesPerPixel: 4,
                                   hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        rep.size = size
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        draw(in: NSRect(origin: .zero, size: size))
        NSGraphicsContext.restoreGraphicsState()
        return rep
    }
}
