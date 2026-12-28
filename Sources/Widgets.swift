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

struct WidgetLayer: View {
    let settings: Widgets
    let language: Language
    var reserveHint = false

    var body: some View {
        if settings.visible {
            TimelineView(.everyMinute) { context in
                GeometryReader { geo in
                    let scale = settings.scale(geo.size)
                    let locale = Locale(identifier: language.rawValue)
                    ForEach(Placement.allCases, id: \.self) { place in
                        let month = settings.calendar && place == settings.calendarPosition
                        let clock = settings.clock && place == settings.clockPosition
                        if month || clock {
                            let m: CGFloat = month ? settings.monthScale : 0
                            let c: CGFloat = clock ? settings.clockScale : 0
                            let width: CGFloat = 216 * m + 176 * c + (month && clock ? 10 : 0)
                            let height: CGFloat = max(198 * m, 78 * c)
                            let x = (width / 2 + 24) * scale
                            let y = height / 2 * scale + max(reserveHint ? (place.lower ? 48 : 32) : 0, 32 * scale)
                            HStack(alignment: place.lower ? .bottom : .top, spacing: 10) {
                                if month {
                                    calendar(Month(context.date, locale: locale))
                                        .scaleEffect(m).frame(width: 216 * m, height: 198 * m)
                                }
                                if clock {
                                    Text(context.date.formatted(.dateTime.hour().minute().locale(locale)))
                                        .font(.system(size: 39, weight: .semibold, design: .rounded))
                                        .monospacedDigit().lineLimit(1).minimumScaleFactor(0.55)
                                        .padding(.horizontal, 10).frame(width: 176, height: 78)
                                        .background(.black.opacity(0.62), in: .rect(cornerRadius: 18))
                                        .scaleEffect(c).frame(width: 176 * c, height: 78 * c)
                                }
                            }
                            .foregroundStyle(.white)
                            .scaleEffect(scale)
                            .position(x: place.column == 0 ? x : place.column == 1 ? geo.size.width / 2 : geo.size.width - x,
                                      y: place.lower ? geo.size.height - y : y)
                        }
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
                    Text(month.weekdays[i]).foregroundStyle(.white.opacity(0.75)).frame(width: 27, height: 21)
                }
            }
            ForEach(0..<6, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { col in
                        let day = row * 7 + col - month.offset + 1
                        Text((1...month.count).contains(day) ? String(day) : "")
                            .foregroundStyle(day == month.today ? Color.black : .white)
                            .frame(width: 27, height: 22)
                            .background { if day == month.today { Circle().fill(.white) } }
                    }
                }
            }
        }
        .font(.system(size: 13, weight: .medium, design: .rounded))
        .frame(width: 216, height: 198)
        .background(.black.opacity(0.62), in: .rect(cornerRadius: 18))
    }
}
