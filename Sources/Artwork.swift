import AppKit

// Draw in a 1000 × 650 coordinate system, with the origin at the top left.
struct Artwork {
    let context: CGContext
    private var seed: UInt32 = 99

    init(_ context: CGContext) { self.context = context }

    private mutating func random() -> CGFloat {
        seed = seed &* 1664525 &+ 1013904223
        return CGFloat(seed) / CGFloat(UInt32.max)
    }

    private func gradient(_ colors: [Int], _ start: CGPoint = .zero, _ end: CGPoint = CGPoint(x: 0, y: 650)) {
        let ramp = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                              colors: colors.map { NSColor(rgb: $0).cgColor } as CFArray, locations: nil)!
        context.drawLinearGradient(ramp, start: start, end: end, options: [.drawsAfterEndLocation, .drawsBeforeStartLocation])
    }

    private func disc(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ color: Int) {
        context.setFillColor(NSColor(rgb: color).cgColor)
        context.fillEllipse(in: CGRect(x: x-r, y: y-r, width: r*2, height: r*2))
    }

    private mutating func ridge(_ heights: [CGFloat], _ color: Int, detail: CGFloat = 1, trees: CGFloat = 0) {
        context.setFillColor(NSColor(rgb: color).cgColor)
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 650))
        var noise: CGFloat = 0
        for x in stride(from: 0, through: 1000, by: 2) {
            let t = CGFloat(x) / 1000 * CGFloat(heights.count - 1)
            let i = min(Int(t), heights.count - 2)
            noise = noise * 0.88 + (random() - 0.5) * 5
            let y = heights[i] + (heights[i+1] - heights[i]) * (t - CGFloat(i))
                + detail * (noise + 3 * sin(CGFloat(x) / 13))
            path.addLine(to: CGPoint(x: CGFloat(x), y: y))
            if trees > 0, random() < 0.55 {
                let height = trees * (0.15 + 0.85 * random())
                for j in 0..<4 {
                    let base = y - height * CGFloat(j) * 0.18 + 3
                    let radius = height * (0.15 - CGFloat(j) * 0.025)
                    context.move(to: CGPoint(x: CGFloat(x) - radius, y: base))
                    context.addLine(to: CGPoint(x: CGFloat(x), y: base - height * 0.49))
                    context.addLine(to: CGPoint(x: CGFloat(x) + radius, y: base))
                    context.closePath()
                }
            }
        }
        path.addLine(to: CGPoint(x: 1000, y: 650))
        context.addPath(path)
        context.fillPath()
    }

    private func birds(_ color: Int) {
        context.setStrokeColor(NSColor(rgb: color).cgColor)
        context.setLineCap(.round)
        for (x,y,s) in [(201.0,166.0,1.0),(230,140,0.74),(255,164,0.55),(173,185,0.55),(270,122,0.4)] {
            context.setLineWidth(2.6*s)
            context.move(to: CGPoint(x: x-13*s, y: y-3*s))
            context.addQuadCurve(to: CGPoint(x: x, y: y+3*s), control: CGPoint(x: x-5*s, y: y-3*s))
            context.addQuadCurve(to: CGPoint(x: x+11*s, y: y-6*s), control: CGPoint(x: x+3*s, y: y-4*s))
            context.strokePath()
        }
    }

    mutating func draw(_ style: Backdrop, in size: CGSize) {
        context.saveGState()
        defer { context.restoreGState() }
        context.translateBy(x: 0, y: size.height)
        context.scaleBy(x: size.width/1000, y: -size.height/650)
        switch style {
        case .lilac, .ember, .indigo:
            let colors = style == .lilac ? [0xaba4ff, 0xecd6fb, 0xffbda8]
                : style == .ember ? [0xff8e6e, 0xffcd78, 0xffedaa] : [0x18374b, 0x393299, 0x904aaf]
            gradient(colors, .init(x: 180, y: 0), .init(x: 800, y: 650))
            return
        case .cream, .charcoal, .black:
            let color = style == .cream ? 0xfff7e6 : (style == .charcoal ? 0x242937 : 0)
            context.setFillColor(NSColor(rgb: color).cgColor)
            context.fill(CGRect(x: 0, y: 0, width: 1000, height: 650))
            return
        case .color, .photo: return
        default: break
        }
        let dark = style == .night || style == .forest
        let sky: [Int], hills: [Int]
        switch style {
        case .night:
            sky = [0x101532,0x303571,0xd287ad]
            hills = [0x6964a5,0x51487e,0x36366b,0x242453,0x101533]
        case .lake:
            sky = [0x71b7dc,0xe2faff,0xffeddc]
            hills = [0xb3d9e5,0x76b0c5,0x4a8dac,0x235577,0x12324d]
        case .forest:
            sky = [0x082634,0x21665f,0xd7d89a]
            hills = [0x6a9982,0x4e8172,0x32695d,0x17504c,0x0b3335]
        case .desert:
            sky = [0xff9575,0xffd398,0xffe2a8]
            hills = [0xf9a660,0xe77a44,0xc75439,0x9d3737,0x5b2134]
        case .ocean:
            sky = [0x918ad6,0xffc2bf,0xffda92]
            hills = [0xca7fa2,0xa56391,0x744579,0x513772,0x2b204f]
        default:
            sky = [0xffa578,0xffda9f,0xffefbd]
            hills = [0xf8ac72,0xda7970,0x975c76,0x544770,0x252748]
        }
        gradient(sky, .zero, CGPoint(x: 0, y: 515))
        if dark {
            for _ in 0..<140 { disc(random()*1000, random()*300, random()*1.25, 0xfffada) }
        } else {
            birds(hills.last!)
        }
        context.saveGState()
        context.translateBy(x: 751, y: 158)
        context.scaleBy(x: min(1, size.height/size.width/0.65), y: min(1, size.width/size.height*0.65))
        context.setShadow(offset: .zero, blur: 55, color: NSColor(rgb: 0xffefd1).cgColor)
        disc(0, 0, dark ? 45 : 71, 0xfff5ce)
        context.restoreGState()

        let rough: CGFloat = style == .desert ? 0.12 : 1
        let pine: CGFloat = [.ocean, .desert].contains(style) ? 0 : 1
        ridge([389,404,381,430,446,421,437,448,410,413,365,401,359], hills[0], detail: rough)
        ridge([404,442,428,464,441,487,456,472,448,431,403,432], hills[1], detail: rough)
        ridge([482,461,487,490,512,495,517,472,478,456,462,415], hills[2], detail: rough)
        if style == .lake || style == .ocean {
            context.saveGState()
            context.clip(to: CGRect(x: 0, y: 499, width: 1000, height: 151))
            gradient([sky[2], hills[1], hills[3]], .init(x: 0, y: 499), .init(x: 0, y: 650))
            context.setFillColor(NSColor.white.withAlphaComponent(0.45).cgColor)
            for _ in 0..<115 {
                context.fill(CGRect(x: random()*1000, y: 500+random()*136, width: random()*65, height: random()*2))
            }
            context.restoreGState()
        }
        ridge([463,499,511,552,546,574,599,605,561,533,529,500], hills[3], detail: rough, trees: pine*12)
        ridge([512,547,582,597,610,643,669,632,600,562,541], hills[4], detail: rough, trees: pine*44)
    }
}
