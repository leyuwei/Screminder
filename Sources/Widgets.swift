import SwiftUI

enum Placement: String, Codable, CaseIterable {
    case topLeft = "Top left", top = "Top center", topRight = "Top right"
    case bottomLeft = "Bottom left", bottom = "Bottom center", bottomRight = "Bottom right"

    var lower: Bool { self == .bottomLeft || self == .bottom || self == .bottomRight }
    var column: Int {
        switch self {
        case .topLeft, .bottomLeft: return 0
        case .top, .bottom: return 1
        default: return 2
        }
    }
}

struct Widgets: Codable, Equatable {
    var calendar = false
    var clock = false
    var calendarPosition = Placement.topLeft
    var clockPosition = Placement.topRight

    // Missing percentages in 1.1.0 settings mean original size.
    var calendarPercent: Int?
    var clockPercent: Int?
    var transparentCalendar: Bool?
    var transparentClock: Bool?
    var calendarClear: Bool {
        get { transparentCalendar ?? false }
        set { transparentCalendar = newValue }
    }
    var clockClear: Bool {
        get { transparentClock ?? false }
        set { transparentClock = newValue }
    }
    var calendarSize: Int {
        get { min(150, max(50, calendarPercent ?? 100)) }
        set { calendarPercent = newValue }
    }
    var clockSize: Int {
        get { min(150, max(50, clockPercent ?? 100)) }
        set { clockPercent = newValue }
    }
    var monthScale: CGFloat { CGFloat(calendarSize) / 100 }
    var clockScale: CGFloat { CGFloat(clockSize) / 100 }

    var visible: Bool { calendar || clock }

    func scale(_ size: CGSize) -> CGFloat { min(size.width / 1300, size.height / 900) }

    // Use display coordinates for both the preview and the full-screen windows.
    func frame(forCalendar month: Bool, in size: CGSize) -> CGRect {
        let place = month ? calendarPosition : clockPosition
        let paired = calendar && clock && calendarPosition == clockPosition
        let factor = scale(size)
        let width = (month ? 216 * monthScale : 176 * clockScale) * factor
        let height = (month ? 198 * monthScale : 78 * clockScale) * factor
        let total = paired ? (216 * monthScale + 10 + 176 * clockScale) * factor : width
        let left = place.column == 0 ? 24 * factor : place.column == 1 ? (size.width - total) / 2
            : size.width - total - 24 * factor
        let x = left + (paired && !month ? total - width : 0)
        let margin = max(place.lower ? 48 : 32, 32 * factor)
        return CGRect(x: x, y: place.lower ? size.height - margin - height : margin, width: width, height: height)
    }

    func messageHeight(_ size: CGSize) -> CGFloat {
        guard visible else { return size.height }
        let edge = (34 + max(calendar ? 198 * monthScale : 0, clock ? 78 * clockScale : 0)) * scale(size)
        return size.height - 2 * edge
    }
}

struct Month {
    let title: String
    let weekdays: [String]
    let offset: Int
    let count: Int
    let today: Int

    init(_ date: Date, locale: Locale) {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = locale
        cal.timeZone = .autoupdatingCurrent
        let start = cal.dateInterval(of: .month, for: date)!.start
        offset = (cal.component(.weekday, from: start) - cal.firstWeekday + 7) % 7
        count = cal.range(of: .day, in: .month, for: date)!.count
        today = cal.component(.day, from: date)
        weekdays = (0..<7).map { cal.veryShortStandaloneWeekdaySymbols[(cal.firstWeekday - 1 + $0) % 7] }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = cal
        formatter.setLocalizedDateFormatFromTemplate("yMMMM")
        title = formatter.string(from: date)
    }
}

// Sample the rendered crop once, outside the minute timeline. An opposite-color
// halo keeps glyph edges visible when a photo has both dark and bright details.
struct WidgetInk {
    let dark: Bool
    let clear: Bool
    var foreground: Color { dark ? .black : .white }
    var inverse: Color { dark ? .white : .black }
    var panel: Color { clear ? .clear : .black.opacity(0.62) }

    init(clear: Bool, bitmap: NSBitmapImageRep?, frame: CGRect) {
        self.clear = clear
        guard clear, let bitmap else { dark = false; return }
        func linear(_ value: CGFloat) -> CGFloat {
            value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        var sum: CGFloat = 0
        var count = 0
        for row in 0..<7 {
            for col in 0..<11 {
                let x = frame.minX + frame.width * (CGFloat(col) + 0.5) / 11
                let y = frame.minY + frame.height * (CGFloat(row) + 0.5) / 7
                let px = min(bitmap.pixelsWide - 1, max(0, Int(x / bitmap.size.width * CGFloat(bitmap.pixelsWide))))
                let py = min(bitmap.pixelsHigh - 1, max(0, Int(y / bitmap.size.height * CGFloat(bitmap.pixelsHigh))))
                guard let rgb = bitmap.colorAt(x: px, y: py)?.usingColorSpace(.sRGB) else { continue }
                sum += 0.2126 * linear(rgb.redComponent) + 0.7152 * linear(rgb.greenComponent) + 0.0722 * linear(rgb.blueComponent)
                count += 1
            }
        }
        // Compare the relative-luminance contrast ratios for black and white.
        let luminance = sum / CGFloat(max(count, 1))
        dark = (luminance + 0.05) / 0.05 >= 1.05 / (luminance + 0.05)
    }
}

struct WidgetLayer: View {
    let settings: Widgets
    let language: Language
    let size: CGSize
    let calendarFrame: CGRect
    let clockFrame: CGRect
    let calendarInk: WidgetInk
    let clockInk: WidgetInk

    init(settings: Widgets, language: Language, image: NSImage) {
        self.settings = settings
        self.language = language
        size = image.size
        calendarFrame = settings.frame(forCalendar: true, in: size)
        clockFrame = settings.frame(forCalendar: false, in: size)
        let sample = (settings.calendar && settings.calendarClear) || (settings.clock && settings.clockClear)
        let bitmap = sample ? image.bitmap(scale: min(1, 240 / min(size.width, size.height))) : nil
        calendarInk = WidgetInk(clear: settings.calendarClear, bitmap: bitmap, frame: calendarFrame)
        clockInk = WidgetInk(clear: settings.clockClear, bitmap: bitmap, frame: clockFrame)
    }

    var body: some View {
        if settings.visible {
            TimelineView(.everyMinute) { context in
                GeometryReader { geo in
                    let scale = geo.size.width / size.width
                    let locale = Locale(identifier: language.rawValue)
                    if settings.calendar {
                        calendar(Month(context.date, locale: locale))
                            .widgetStyle(calendarInk, frame: calendarFrame, width: 216, scale: scale)
                    }
                    if settings.clock {
                        Text(context.date.formatted(.dateTime.hour().minute().locale(locale)))
                            .font(.system(size: 39, weight: .semibold, design: .rounded))
                            .monospacedDigit().lineLimit(1).minimumScaleFactor(0.55)
                            .padding(.horizontal, 10).frame(width: 176, height: 78)
                            .widgetStyle(clockInk, frame: clockFrame, width: 176, scale: scale)
                    }
                }
            }
            .allowsHitTesting(false)
        }
    }

    private func calendar(_ month: Month) -> some View {
        VStack(spacing: 0) {
            Text(month.title).font(.system(size: 16, weight: .bold)).frame(height: 29)
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in
                    Text(month.weekdays[i]).opacity(calendarInk.clear ? 1 : 0.75).frame(width: 27, height: 21)
                }
            }
            ForEach(0..<6, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { col in
                        let day = row * 7 + col - month.offset + 1
                        Text((1...month.count).contains(day) ? String(day) : "")
                            .foregroundStyle(day == month.today ? calendarInk.inverse : calendarInk.foreground)
                            .frame(width: 27, height: 22)
                            .background { if day == month.today { Circle().fill(calendarInk.foreground) } }
                    }
                }
            }
        }
        .font(.system(size: 13, weight: .medium, design: .rounded))
        .frame(width: 216, height: 198)
    }
}

private extension View {
    func widgetStyle(_ ink: WidgetInk, frame: CGRect, width: CGFloat, scale: CGFloat) -> some View {
        foregroundStyle(ink.foreground)
            .shadow(color: ink.clear ? ink.inverse.opacity(0.9) : .clear, radius: 1)
            .background(ink.panel, in: .rect(cornerRadius: 18))
            .scaleEffect(scale * frame.width / width)
            .position(x: frame.midX * scale, y: frame.midY * scale)
    }
}
