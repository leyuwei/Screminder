import SwiftUI

enum QuickReminder: Codable, Equatable {
    case builtin(String)
    case custom(String)

    var text: String {
        switch self {
        case .builtin(let key): return L(key)
        case .custom(let value): return value
        }
    }

    static let initial = Reminder.messages.prefix(5).map(Self.builtin)

    static func load(from defaults: UserDefaults = .standard) -> [Self] {
        guard let data = defaults.data(forKey: "quickReminders"),
              let items = try? JSONDecoder().decode([Self].self, from: data),
              items.count == initial.count, items.allSatisfy({ !$0.text.isEmpty }) else { return initial }
        return items
    }

    static func save(_ items: [Self], to defaults: UserDefaults = .standard) {
        guard items.count == initial.count, items.allSatisfy({ !$0.text.isEmpty }) else { return }
        defaults.set(try? JSONEncoder().encode(items), forKey: "quickReminders")
    }

    static func more(excluding pinned: [Self], phrases: [Phrase]) -> [String] {
        var seen = Set(pinned.map(\.text))
        return (phrases.map(\.text) + Reminder.messages.map { L($0) }).filter { seen.insert($0).inserted }
    }
}

struct QuickReminderEditor: View {
    let current: String
    @State private var slots = QuickReminder.load()
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var phrases = Phrases.shared

    private var cleaned: [QuickReminder] {
        slots.map { item in
            if case .custom(let value) = item { return .custom(value.trimmingCharacters(in: .whitespacesAndNewlines)) }
            return item
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(L("Menu bar reminders"), systemImage: "menubar.rectangle").font(.title2.bold())
            Text(L("Type a message or choose a preset for each of the five shortcuts."))
                .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            ForEach(slots.indices, id: \.self) { index in
                HStack(spacing: 10) {
                    Image(systemName: "\(index + 1).circle.fill").font(.title2).foregroundStyle(Color.accentColor)
                    TextField(L("Reminder text"), text: Binding(get: { slots[index].text },
                        set: { slots[index] = .custom($0) }))
                        .textFieldStyle(.roundedBorder).controlSize(.large)
                    Menu {
                        Button(L("Use current message")) { slots[index] = .custom(current) }.disabled(current.isEmpty)
                        if !phrases.items.isEmpty {
                            Section(L("My phrases")) {
                                ForEach(phrases.items) { phrase in
                                    Button(phrase.text) { slots[index] = .custom(phrase.text) }
                                }
                            }
                        }
                        Section(L("Built-in phrases")) {
                            ForEach(Reminder.messages, id: \.self) { key in
                                Button(L(key)) { slots[index] = .builtin(key) }
                            }
                        }
                    } label: { Image(systemName: "text.badge.plus") }
                    .menuStyle(.borderlessButton).fixedSize().help(L("Presets")).accessibilityLabel(L("Presets"))
                    Button { slots.swapAt(index, index - 1) } label: { Image(systemName: "arrow.up") }
                        .disabled(index == 0).accessibilityLabel(L("Move up")).help(L("Move up"))
                    Button { slots.swapAt(index, index + 1) } label: { Image(systemName: "arrow.down") }
                        .disabled(index == slots.count - 1).accessibilityLabel(L("Move down")).help(L("Move down"))
                }
            }
            Divider()
            HStack {
                Button(L("Restore defaults")) { slots = QuickReminder.initial }
                Spacer()
                Button(L("Cancel")) { dismiss() }.keyboardShortcut(.cancelAction)
                Button(L("Save changes")) {
                    QuickReminder.save(cleaned)
                    dismiss()
                }.buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
                    .disabled(cleaned.contains { $0.text.isEmpty })
            }.buttonStyle(.bordered)
        }.padding(24).frame(width: 540)
    }
}
