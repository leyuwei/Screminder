import SwiftUI

enum Language: String, CaseIterable, Identifiable {
    case english = "en", simplifiedChinese = "zh-Hans", traditionalChinese = "zh-Hant"
    case japanese = "ja", korean = "ko", spanish = "es", portuguese = "pt-BR"
    var id: String { rawValue }
    var name: String {
        switch self {
        case .english: return "English"
        case .simplifiedChinese: return "简体中文"
        case .traditionalChinese: return "繁體中文"
        case .japanese: return "日本語"
        case .korean: return "한국어"
        case .spanish: return "Español"
        case .portuguese: return "Português (Brasil)"
        }
    }
    var badge: String {
        switch self {
        case .english: return "EN"
        case .simplifiedChinese: return "简"
        case .traditionalChinese: return "繁"
        case .japanese: return "日"
        case .korean: return "한"
        case .spanish: return "ES"
        case .portuguese: return "PT"
        }
    }
    static func preferred(_ identifiers: [String]) -> Language {
        for code in identifiers {
            if code.hasPrefix("zh") {
                return code.contains("Hant") || code.contains("TW") || code.contains("HK") || code.contains("MO")
                    ? .traditionalChinese : .simplifiedChinese
            }
            if let match = allCases.first(where: { code.hasPrefix($0.rawValue.components(separatedBy: "-")[0]) }) { return match }
        }
        return .english
    }
}

final class Texts: ObservableObject {
    static let shared = Texts()
    static let changed = Notification.Name("ScreminderLanguageChanged")
    @Published var language: Language {
        didSet {
            guard language != oldValue else { return }
            UserDefaults.standard.set(language.rawValue, forKey: "language")
            NotificationCenter.default.post(name: Self.changed, object: nil)
        }
    }
    let catalog: [String: [String: String]]
    init() {
        language = UserDefaults.standard.string(forKey: "language").flatMap(Language.init(rawValue:))
            ?? Language.preferred(Locale.preferredLanguages)
        #if TESTING
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appending(path: "Resources/Localizations.json")
        #else
        let url = Bundle.main.url(forResource: "Localizations", withExtension: "json")!
        #endif
        catalog = try! JSONDecoder().decode([String: [String: String]].self, from: Data(contentsOf: url))
    }
    func text(_ key: String, in language: Language? = nil) -> String {
        catalog[(language ?? self.language).rawValue]?[key] ?? key
    }
}

func L(_ key: String) -> String { Texts.shared.text(key) }
