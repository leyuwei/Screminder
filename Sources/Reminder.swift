import AppKit

extension NSColor {
    convenience init(rgb: Int) {
        self.init(srgbRed: CGFloat(rgb >> 16 & 255) / 255, green: CGFloat(rgb >> 8 & 255) / 255,
                  blue: CGFloat(rgb & 255) / 255, alpha: 1)
    }

    var rgb: Int {
        let c = usingColorSpace(.sRGB) ?? .black
        func byte(_ value: CGFloat) -> Int { Int((min(1, max(0, value)) * 255).rounded()) }
        return byte(c.redComponent) << 16 | byte(c.greenComponent) << 8 | byte(c.blueComponent)
    }
}

enum Face: String, CaseIterable, Codable {
    case rounded = "Rounded", system = "Modern", serif = "Classic", geometric = "Geometric"
    case mono = "Mono", heavy = "Heavy"

    func font(_ size: CGFloat) -> NSFont {
        let base = NSFont.systemFont(ofSize: size, weight: .bold)
        switch self {
        case .rounded: return NSFont(descriptor: base.fontDescriptor.withDesign(.rounded)!, size: size) ?? base
        case .system: return base
        case .serif: return NSFont(name: "Georgia-Bold", size: size) ?? base
        case .geometric: return NSFont(name: "Futura-Medium", size: size) ?? base
        case .mono: return .monospacedSystemFont(ofSize: size, weight: .semibold)
        case .heavy: return .systemFont(ofSize: size, weight: .black)
        }
    }
}

enum Backdrop: String, CaseIterable, Codable {
    case sunrise = "Daybreak", lake = "Glacier", night = "Midnight", desert = "Canyon"
    case ocean = "Pacific", forest = "Evergreen", lilac = "Iris", ember = "Mango"
    case indigo = "Aurora", cream = "Paper", charcoal = "Graphite", black = "Black"
    case color = "Custom color", photo = "Photo"

    var ink: Int {
        switch self {
        case .night, .indigo, .charcoal, .black, .forest: return 0xffffff
        default: return Reminder.colors[0]
        }
    }
}

struct Reminder: Codable, Equatable {
    static let messages = [
        "Be right back", "Back in 5 minutes", "Out for lunch", "In a meeting", "Do not disturb",
        "Recording in progress", "Please leave this Mac on", "Working remotely", "Experiment running",
        "Please do not unplug", "Take a break", "Drink some water", "Time to stretch", "Welcome!",
        "Closed for the day", "Thank you for waiting"
    ]
    static let colors = [0x18223c, 0xffffff, 0x000000, 0xffd368, 0xff645c, 0xa2f5d7, 0x6760e9]
    var message = L(messages[0])
    // Optional for compatibility with settings saved before built-in phrase tracking.
    var builtinPreset: String? = messages[0]
    var face = Face.rounded
    var size = 136
    var ink = colors[0]
    var background = Backdrop.sunrise
    var fill = 0xcee5fa
    var keepAwake = true
    var wallpaper = false
    var widgets: Widgets?
    var layout: Widgets {
        get { widgets ?? Widgets() }
        set { widgets = newValue }
    }

    mutating func useBuiltin(_ key: String) {
        builtinPreset = key
        message = L(key)
    }

    mutating func useCustom(_ text: String) {
        builtinPreset = nil
        message = text
    }

    mutating func changeLanguage(from old: Language, to new: Language) {
        guard let key = builtinPreset, message == Texts.shared.text(key, in: old) else { return }
        message = Texts.shared.text(key, in: new)
    }

    var text: String { message.trimmingCharacters(in: .whitespacesAndNewlines) }
    static let folder = URL.applicationSupportDirectory.appending(path: "Screminder")
    static let photoURL = folder.appending(path: "Background.jpg")

    static func load() -> Reminder {
        let data = UserDefaults.standard.data(forKey: "reminder") ?? Data()
        var value = (try? JSONDecoder().decode(Self.self, from: data)) ?? Self()
        value.size = min(320, max(12, value.size))
        return value
    }

    func save() {
        UserDefaults.standard.set(try? JSONEncoder().encode(self), forKey: "reminder")
    }
}
