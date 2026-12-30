import SwiftUI
import Carbon.HIToolbox

// A local service port distinguishes inbound sessions from viewing a different Mac.
// Relay-based tools keep idle sockets open. Look for an upload burst on a host
// process, then track that socket even when the shared desktop becomes static.
struct RemoteSessions {
    private var previous: [String: UInt64] = [:]
    private var streaming = Set<String>()
    private var missed = 0
    private(set) var connected = false

    // Only elapsed times, no event taps, key codes, pointer coordinates or recordings.
    static func recentSoftwareInput() -> Bool {
        [CGEventType.mouseMoved, .leftMouseDown, .scrollWheel, .keyDown].contains { type in
            let session = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: type)
            let hardware = CGEventSource.secondsSinceLastEventType(.hidSystemState, eventType: type)
            return session < 2.5 && hardware > session + 0.5
        }
    }

    static func validReport(_ report: String) -> Bool {
        guard let first = report.split(separator: "\n").first else { return false }
        return first.contains(",state,") && first.contains(",bytes_out,")
    }

    mutating func update(_ report: String, softwareInput: Bool = false, hostActive: Bool = false, tools: RemoteTools = RemoteTools()) {
        if hostActive {
            connected = true
            missed = 0
            // Do not latch a persistent relay socket after disconnect.
            previous.removeAll()
            streaming.removeAll()
            return
        }
        guard Self.validReport(report) else { return }
        let columns = report.prefix(while: { $0 != "\n" }).split(separator: ",", omittingEmptySubsequences: false)
        guard let state = columns.firstIndex(of: "state"), let tx = columns.firstIndex(of: "bytes_out") else { return }
        var current: [String: UInt64] = [:]
        var inbound = false
        var owner: String?
        // nettop emits a process summary followed by its individual sockets.
        for line in report.split(separator: "\n").dropFirst() {
            let fields = line.split(separator: ",", omittingEmptySubsequences: false)
            guard fields.count > max(state, tx) else { continue }
            let address = fields[0]
            guard let arrow = address.range(of: "<->") else {
                owner = nil
                if let dot = address.lastIndex(of: "."),
                   let pid = Int32(address[address.index(after: dot)...]),
                   tools.matches(String(address[..<dot]), pid: pid) {
                    owner = String(address)
                }
                continue
            }
            if address.hasPrefix("tcp") {
                guard fields[state].lowercased() == "established" else { continue }
                let local = address[..<arrow.lowerBound]
                // nettop uses a colon on IPv4 and a dot on IPv6.
                if [":5900", ".5900", ":3389", ".3389"].contains(where: { local.hasSuffix($0) }) {
                    inbound = true
                }
            } else if !address.hasPrefix("udp") { continue }
            guard let owner, let bytes = UInt64(fields[tx]) else { continue }
            let socket = "\(owner)/\(address)"
            current[socket] = bytes
            if let old = previous[socket], bytes >= old, bytes - old >= (softwareInput ? 4096 : 32768) {
                streaming.insert(socket)
            }
        }
        previous = current
        streaming.formIntersection(current.keys)
        if inbound || !streaming.isEmpty {
            missed = 0
            connected = true
        } else {
            missed += 1
            if missed >= 3 { connected = false }
        }
    }
}

enum PrivacyMessage: Codable, Equatable {
    case last, editor, fixed(QuickReminder)

    static func load(from defaults: UserDefaults = .standard) -> Self {
        guard let data = defaults.data(forKey: "privacyMessage"),
              let selection = try? JSONDecoder().decode(Self.self, from: data) else { return .last }
        return selection
    }

    func save(to defaults: UserDefaults = .standard) {
        defaults.set(try? JSONEncoder().encode(self), forKey: "privacyMessage")
    }

    func text(editor: String, last: String?) -> String {
        let message: String
        switch self {
        case .last: message = last ?? editor
        case .editor: message = editor
        case .fixed(let item): message = item.text
        }
        return message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? L("Working remotely") : message
    }

    var title: String {
        switch self {
        case .last: return L("Last full-screen reminder")
        case .editor: return L("Current editor message")
        case .fixed(let item): return item.text
        }
    }
}

final class Privacy: ObservableObject {
    @Published var message = PrivacyMessage.load() {
        didSet { message.save() }
    }
    @Published private(set) var lastMessage = UserDefaults.standard.string(forKey: "lastFullScreenMessage")
    @Published private(set) var powerFailed = false

    init() {
        awake.powerChangedHandler = { [weak self] healthy in self?.powerFailed = !healthy }
    }

    func remember(_ reminder: Reminder) {
        lastMessage = reminder.text
        UserDefaults.standard.set(reminder.text, forKey: "lastFullScreenMessage")
    }

    func setKeepAwake(_ enabled: Bool) {
        guard active else { return }
        if enabled {
            powerFailed = !awake.start(retryOnFailure: true)
        } else {
            awake.stop()
            powerFailed = false
        }
    }

    @Published var additionalApps = UserDefaults.standard.stringArray(forKey: "remoteApplications") ?? [] {
        didSet {
            UserDefaults.standard.set(additionalApps, forKey: "remoteApplications")
            if automatic { monitor() }
        }
    }
    @Published var automatic = UserDefaults.standard.bool(forKey: "autoPrivacy") {
        didSet {
            UserDefaults.standard.set(automatic, forKey: "autoPrivacy")
            monitor()
        }
    }
    @Published var keepAfterDisconnect = UserDefaults.standard.object(forKey: "keepAfterDisconnect") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(keepAfterDisconnect, forKey: "keepAfterDisconnect")
            if !keepAfterDisconnect && !connected && !manual && active { stop() }
        }
    }
    @Published var excluded = Set(UserDefaults.standard.stringArray(forKey: "privacyExcluded") ?? []) {
        didSet {
            UserDefaults.standard.set(Array(excluded), forKey: "privacyExcluded")
            if active {
                if displays.isEmpty { stop() } else { rebuild() }
            }
        }
    }
    @Published private(set) var unavailable = false
    var onVisibilityChange: () -> Void = {}
    @Published private(set) var panels: [Curtain] = [] {
        didSet { if panels.isEmpty != oldValue.isEmpty { onVisibilityChange() } }
    }
    private var sessions = RemoteSessions()
    @Published private(set) var dismissed = false
    @Published private(set) var detectedHost: RemoteTools.Signal?
    @Published private(set) var connected = false
    private var lastHost: RemoteTools.Signal?
    private var activity: NSObjectProtocol?
    private var manual = false
    private let awake = Awake()
    private(set) var presented: Reminder?
    private var photo: NSImage?
    var didStopManual: () -> Void = {}
    private var timer: Timer?
    private var generation = 0
    private var hotKey: EventHotKeyRef?
    private var handler: EventHandlerRef?
    private var busy = false
    var canStart: () -> Bool = { true }
    var hideEditor: () -> Void = {}

    var displays: [NSScreen] { NSScreen.screens.filter { !excluded.contains($0.identifierString) } }
    var active: Bool { presented != nil }

    func monitor() {
        timer?.invalidate()
        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        activity = nil
        lastHost = nil
        detectedHost = nil
        connected = false
        generation += 1
        sessions = RemoteSessions()
        dismissed = false
        unavailable = false
        guard automatic else {
            if !manual { stop() }
            return
        }
        activity = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep,
                                                        reason: "Screminder remote session monitoring")
        let poll = Timer(timeInterval: 2, repeats: true) { [weak self] _ in self?.sample() }
        RunLoop.main.add(poll, forMode: .common)
        timer = poll
        sample()
    }

    private func sample() {
        guard !busy else { return }
        busy = true
        let id = generation
        let tools = RemoteTools(paths: additionalApps)
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let host = tools.activeHost()
            let report = host == nil ? Privacy.report() : ""
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.busy = false
                if id == self.generation { self.receive(report, host: host, tools: tools) }
            }
        }
    }

    static func report() -> String {
        let process = Process(), pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/nettop")
        process.arguments = ["-L", "1", "-n", "-J", "bytes_out,state"]
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        do { try process.run() } catch { return "" }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return process.terminationStatus == 0 ? String(decoding: data, as: UTF8.self) : ""
    }

    func receive(_ report: String, host: RemoteTools.Signal? = nil, tools: RemoteTools = RemoteTools()) {
        if let host {
            if let lastHost, host.name == lastHost.name, let old = lastHost.session,
               let new = host.session, old != new { dismissed = false }
            if host.session != nil { lastHost = host }
        }
        if host != detectedHost { detectedHost = host }
        let failed = host == nil && !RemoteSessions.validReport(report)
        if unavailable != failed && !dismissed { unavailable = failed }
        sessions.update(report, softwareInput: host == nil && RemoteSessions.recentSoftwareInput(),
                        hostActive: host != nil, tools: tools)
        if connected != sessions.connected { connected = sessions.connected }
        if !sessions.connected {
            if dismissed { dismissed = false }
            lastHost = nil
            // Losing a remote signal should not discard the message on the local display.
            if !manual && active && !keepAfterDisconnect { stop() }
        } else if !dismissed && !active && canStart() {
            show(manually: false)
        }
    }

    func show(manually: Bool) {
        guard !displays.isEmpty, !active else { return }
        var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, context in
            guard let context else { return OSStatus(eventNotHandledErr) }
            Unmanaged<Privacy>.fromOpaque(context).takeUnretainedValue().stop()
            return noErr
        }, 1, &type, Unmanaged.passUnretained(self).toOpaque(), &handler)
        let id = EventHotKeyID(signature: 0x5343524D, id: 1)
        let status = RegisterEventHotKey(UInt32(kVK_ANSI_P), UInt32(controlKey | shiftKey | cmdKey),
                                         id, GetApplicationEventTarget(), 0, &hotKey)
        guard status == noErr, handler != nil else {
            stop()
            unavailable = true
            dismissed = true
            return
        }
        var reminder = Reminder.load()
        reminder.useCustom(message.text(editor: reminder.text, last: lastMessage))
        presented = reminder
        photo = reminder.background == .photo ? NSImage(contentsOf: Reminder.photoURL) : nil
        manual = manually
        setKeepAwake(reminder.keepAwake)
        hideEditor()
        rebuild()
    }

    func rebuild() {
        guard let reminder = presented else { return }
        let targets = displays
        // A virtual display can vanish before the local displays are ready.
        // Keep the session and its shortcut alive across this gap.
        guard !targets.isEmpty else { return }
        var unused = panels
        let next = targets.map { screen -> Curtain in
            if let index = unused.firstIndex(where: {
                $0.displayIdentifier == screen.identifierString && $0.frame == screen.frame
                    && $0.contentView?.bounds.size == screen.frame.size
                    && ($0.contentView as? NSImageView)?.image?.size == screen.frame.size
            }) {
                let existing = unused.remove(at: index)
                existing.orderFrontRegardless()
                return existing
            }
            let image = reminder.image(size: screen.frame.size, photo: photo)
            let panel = Curtain(screen: screen, image: image, widgets: reminder.layout,
                                privacyMode: true) { [weak self] in self?.stop() }
            panel.orderFrontRegardless()
            return panel
        }
        if panels != next { panels = next }
        unused.forEach { $0.close() }
    }

    func stop() {
        if sessions.connected || manual { dismissed = true }
        let restore = manual
        manual = false
        presented = nil
        photo = nil
        awake.stop()
        powerFailed = false
        if let hotKey { UnregisterEventHotKey(hotKey) }
        if let handler { RemoveEventHandler(handler) }
        hotKey = nil
        handler = nil
        panels.forEach { $0.close() }
        panels.removeAll()
        if restore { didStopManual() }
    }
}
