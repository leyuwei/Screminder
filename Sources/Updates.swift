import SwiftUI

struct Release: Decodable, Equatable {
    let tag: String
    let notes: String
    let draft: Bool
    let prerelease: Bool

    enum CodingKeys: String, CodingKey {
        case tag = "tag_name", notes = "body", draft, prerelease
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        tag = try values.decode(String.self, forKey: .tag)
        notes = try values.decodeIfPresent(String.self, forKey: .notes) ?? ""
        draft = try values.decode(Bool.self, forKey: .draft)
        prerelease = try values.decode(Bool.self, forKey: .prerelease)
    }

    static let endpoint = URL(string: "https://api.github.com/repos/leyuwei/Screminder/releases/latest")!
    var page: URL {
        URL(string: "https://github.com/leyuwei/Screminder/releases/tag/")!.appendingPathComponent(tag)
    }

    static func components(_ tag: String) -> [Int]? {
        let version = tag.hasPrefix("v") || tag.hasPrefix("V") ? tag.dropFirst() : tag[...]
        let fields = version.split(separator: ".", omittingEmptySubsequences: false)
        guard (1...4).contains(fields.count) else { return nil }
        var result: [Int] = []
        for field in fields {
            guard field.allSatisfy({ $0.isASCII && $0.isNumber }), let value = Int(field) else { return nil }
            result.append(value)
        }
        while result.count < 4 { result.append(0) }
        return result
    }

    func isNewer(than current: String, ignoring skipped: String?) -> Bool {
        guard !draft, !prerelease, let latest = Self.components(tag),
              let installed = Self.components(current), latest != skipped.flatMap(Self.components) else { return false }
        return installed.lexicographicallyPrecedes(latest)
    }

    static func fetch() async throws -> Release {
        var request = URLRequest(url: endpoint, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("Screminder", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200,
              http.url?.host == endpoint.host else { throw URLError(.badServerResponse) }
        let release = try JSONDecoder().decode(Release.self, from: data)
        guard components(release.tag) != nil, !release.draft, !release.prerelease else {
            throw URLError(.cannotParseResponse)
        }
        return release
    }
}

// Foundation parses the Markdown. Keep inline emphasis and links while rendering
// block structure explicitly, since SwiftUI Text alone drops headings and bullets.
struct NoteBlock {
    var text: AttributedString
    var heading = 0
    var marker = ""
    var code = false

    static func parse(_ source: String) -> [NoteBlock] {
        guard let markdown = try? AttributedString(markdown: source) else {
            return [NoteBlock(text: AttributedString(source))]
        }
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        var blocks: [NoteBlock] = []
        for (intent, range) in markdown.runs[\.presentationIntent] {
            var block = NoteBlock(text: AttributedString(markdown[range]))
            let components = intent?.components ?? []
            var ordinal: Int?
            for component in components {
                switch component.kind {
                case .header(let level): block.heading = level
                case .listItem(let index): ordinal = index
                case .orderedList: block.marker = "\(ordinal ?? 1)."
                case .unorderedList: block.marker = "•"
                case .blockQuote: block.marker = "▏"
                case .codeBlock: block.code = true
                default: break
                }
            }
            block.text.presentationIntent = nil
            let plain = String(block.text.characters)
            if !block.code, let detector {
                for match in detector.matches(in: plain, range: NSRange(plain.startIndex..., in: plain)) {
                    if let url = match.url, url.scheme == "https", let span = Range(match.range, in: block.text),
                       block.text[span].link == nil {
                        block.text[span].link = url
                    }
                }
            }
            blocks.append(block)
        }
        return blocks.isEmpty ? [NoteBlock(text: AttributedString(source))] : blocks
    }
}

struct UpdatePrompt: View {
    let release: Release
    let current: String
    let skip: () -> Void
    let close: () -> Void
    @ObservedObject private var texts = Texts.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 56, height: 56)
                VStack(alignment: .leading, spacing: 4) {
                    Text(L("Update available")).font(.title2.bold())
                    Text("Screminder  \(current)  →  \(release.tag)").foregroundStyle(.secondary)
                }
            }
            Divider()
            Text(L("Release notes")).font(.headline)
            ScrollView {
                VStack(alignment: .leading, spacing: 9) {
                    let notes = release.notes.trimmingCharacters(in: .whitespacesAndNewlines)
                    let blocks = NoteBlock.parse(notes.isEmpty ? L("No release notes provided.") : notes)
                    ForEach(blocks.indices, id: \.self) { index in
                        let block = blocks[index]
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            if !block.marker.isEmpty { Text(block.marker).foregroundStyle(.secondary) }
                            Text(block.text)
                                .font(block.code ? .system(.body, design: .monospaced) :
                                      block.heading > 0 ? .system(size: block.heading == 1 ? 18 : 15, weight: .bold) : .body)
                                .lineSpacing(3).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).padding(.trailing, 10).textSelection(.enabled)
            }.frame(height: 260)
            .environment(\.openURL, OpenURLAction { url in
                url.scheme == "https" ? .systemAction : .discarded
            })
            Divider()
            HStack {
                Button(L("Skip this version"), action: skip)
                Spacer()
                Button(L("Later"), action: close).keyboardShortcut(.cancelAction)
                Button(L("View release")) {
                    if NSWorkspace.shared.open(release.page) { close() }
                }.keyboardShortcut(.defaultAction).buttonStyle(.borderedProminent)
            }
        }.padding(24).frame(width: 560)
    }
}

final class Updates {
    let current = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
    private let defaults: UserDefaults
    private var timer: Timer?
    private(set) var window: NSWindow?
    private var pending: Release?
    private var checking = false
    private var manual = false
    var canPresent: () -> Bool = { true }

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    var automatic: Bool {
        get { defaults.object(forKey: "automaticUpdates") as? Bool ?? true }
        set {
            defaults.set(newValue, forKey: "automaticUpdates")
            if newValue { checkIfDue() } else { pending = nil }
        }
    }

    func schedule() {
        checkIfDue()
        timer = Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in self?.checkIfDue() }
    }

    private func checkIfDue() {
        guard automatic, window?.isVisible != true else { return }
        let last = defaults.object(forKey: "lastUpdateCheck") as? Date ?? .distantPast
        if Date().timeIntervalSince(last) >= 86400 || last > Date() { check(manually: false) }
    }

    func check(manually: Bool) {
        if manually, let window, window.isVisible { window.makeKeyAndOrderFront(nil); return }
        manual = manual || manually
        guard !checking else { return }
        checking = true
        Task { @MainActor [weak self] in
            let release = try? await Release.fetch()
            self?.finish(release)
        }
    }

    func finish(_ release: Release?) {
        checking = false
        let requested = manual
        manual = false
        guard automatic || requested else { return }
        if let release {
            defaults.set(Date(), forKey: "lastUpdateCheck")
            let ignored = requested ? nil : defaults.string(forKey: "skippedRelease")
            if release.isNewer(than: current, ignoring: ignored) {
                pending = release
                presentIfReady()
                return
            }
        }
        guard requested, canPresent() else { return }
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = release == nil ? L("Couldn’t check for updates") : L("Screminder is up to date")
        alert.informativeText = release == nil ? L("Check your connection and try again.") : "Screminder \(current)"
        alert.addButton(withTitle: L("OK"))
        alert.runModal()
    }

    func skip(_ release: Release) {
        defaults.set(release.tag, forKey: "skippedRelease")
        pending = nil
        window?.close()
    }

    func presentIfReady() {
        guard let release = pending, canPresent(), window?.isVisible != true else { return }
        pending = nil
        let panel = NSWindow(contentRect: .zero, styleMask: [.titled, .closable], backing: .buffered, defer: false)
        panel.isReleasedWhenClosed = false
        panel.title = "Screminder"
        panel.contentViewController = NSHostingController(rootView: UpdatePrompt(release: release, current: current,
            skip: { [weak self] in self?.skip(release) }, close: { [weak panel] in panel?.close() }))
        if let view = panel.contentView { panel.setContentSize(view.fittingSize) }
        panel.center()
        window = panel
        panel.makeKeyAndOrderFront(nil)
        NSApp.requestUserAttention(.informationalRequest)
    }

    deinit { timer?.invalidate() }
}
