import Foundation

struct Phrase: Identifiable, Codable, Equatable {
    var id = UUID()
    var text: String
}

final class Phrases: ObservableObject {
    static let shared = Phrases()
    private let defaults: UserDefaults
    @Published private(set) var items: [Phrase] {
        didSet { defaults.set(try? JSONEncoder().encode(items), forKey: "customPhrases") }
    }
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        items = (try? JSONDecoder().decode([Phrase].self, from: defaults.data(forKey: "customPhrases") ?? Data())) ?? []
    }
    func contains(_ text: String, except id: UUID? = nil) -> Bool {
        items.contains { $0.id != id && $0.text == text.trimmingCharacters(in: .whitespacesAndNewlines) }
    }
    @discardableResult func save(_ text: String, id: UUID? = nil) -> Bool {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty, !contains(value, except: id) else { return false }
        if let id {
            guard let index = items.firstIndex(where: { $0.id == id }) else { return false }
            items[index].text = value
        } else { items.append(Phrase(text: value)) }
        return true
    }
    func remove(_ id: UUID) { items.removeAll { $0.id == id } }
}
