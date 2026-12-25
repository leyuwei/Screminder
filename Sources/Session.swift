import AppKit
import IOKit.pwr_mgt

final class Awake {
    private var system: IOPMAssertionID = 0
    private var display: IOPMAssertionID = 0
    private var activity: IOPMAssertionID = 0
    private var timer: Timer?
    private var processActivity: NSObjectProtocol?
    private let reason = "Screminder full-screen reminder"

    func start() -> Bool {
        guard timer == nil else { return true }
        // A lock or remote disconnect can blank the display independently of system sleep.
        guard prevent(kIOPMAssertionTypePreventUserIdleSystemSleep, id: &system),
              prevent(kIOPMAssertionTypePreventUserIdleDisplaySleep, id: &display),
              refresh() else { stop(); return false }

        // Keep the timer responsive when loginwindow obscures every reminder window.
        processActivity = ProcessInfo.processInfo.beginActivity(
            options: .userInitiatedAllowingIdleSystemSleep, reason: reason)
        let update = Timer(timeInterval: 4, repeats: true) { [weak self] _ in self?.refresh() }
        RunLoop.main.add(update, forMode: .common)
        timer = update
        for name in [NSWorkspace.screensDidSleepNotification, NSWorkspace.didWakeNotification,
                     NSWorkspace.sessionDidResignActiveNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(
                self, selector: #selector(powerChanged), name: name, object: nil)
        }
        return true
    }

    private func prevent(_ type: String, id: inout IOPMAssertionID) -> Bool {
        IOPMAssertionCreateWithName(type as CFString, IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                    reason as CFString, &id) == kIOReturnSuccess
    }

    @objc private func powerChanged() {
        guard timer != nil else { return }
        refresh()
    }

    // Also asks for the display to light up. Never sends input to the lock screen.
    @discardableResult private func refresh() -> Bool {
        IOPMAssertionDeclareUserActivity(reason as CFString, kIOPMUserActiveLocal, &activity) == kIOReturnSuccess
    }

    func stop() {
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        timer?.invalidate()
        timer = nil
        if let processActivity { ProcessInfo.processInfo.endActivity(processActivity) }
        processActivity = nil
        for id in [activity, display, system] where id != 0 { IOPMAssertionRelease(id) }
        activity = 0
        display = 0
        system = 0
    }

    deinit { stop() }
}

extension NSScreen {
    var identifierString: String {
        let id = (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
        guard let uuid = CGDisplayCreateUUIDFromDisplayID(id)?.takeRetainedValue() else { return String(id) }
        return CFUUIDCreateString(nil, uuid) as String
    }
}

protocol DesktopPictures {
    func desktopImageURL(for screen: NSScreen) -> URL?
    func desktopImageOptions(for screen: NSScreen) -> [NSWorkspace.DesktopImageOptionKey: Any]?
    func setDesktopImageURL(_ url: URL, for screen: NSScreen, options: [NSWorkspace.DesktopImageOptionKey: Any]) throws
}

extension NSWorkspace: DesktopPictures {}

// Save the old wallpaper before switching, so a later launch can recover after a crash.
struct Wallpaper {
    private struct Backup: Codable {
        let previous: URL
        let options: Data
        let reminder: URL
    }

    private let key = "wallpaperBackups"
    private var records: [String: Backup] {
        get {
            guard let data = UserDefaults.standard.data(forKey: key) else { return [:] }
            return (try? JSONDecoder().decode([String: Backup].self, from: data)) ?? [:]
        }
        nonmutating set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: key) }
    }
    var workspace: DesktopPictures = NSWorkspace.shared

    func apply(_ image: NSImage, to screen: NSScreen) throws {
        let id = screen.identifierString
        guard records[id] == nil else { return }
        guard let old = workspace.desktopImageURL(for: screen),
              FileManager.default.isReadableFile(atPath: old.path) else { throw CocoaError(.fileReadNoSuchFile) }
        let options = workspace.desktopImageOptions(for: screen) ?? [:]
        let data = try NSKeyedArchiver.archivedData(withRootObject: options, requiringSecureCoding: true)
        let file = Reminder.folder.appending(path: "Reminder-\(UUID().uuidString).png")
        try FileManager.default.createDirectory(at: Reminder.folder, withIntermediateDirectories: true)
        guard let png = image.bitmap(scale: screen.backingScaleFactor).representation(using: .png, properties: [:])
        else { throw CocoaError(.fileWriteUnknown) }
        try png.write(to: file, options: .atomic)
        records[id] = Backup(previous: old, options: data, reminder: file)
        try workspace.setDesktopImageURL(file, for: screen, options: [:])
    }

    func restore() -> [String] {
        var failures = [String]()
        for screen in NSScreen.screens {
            let id = screen.identifierString
            guard let saved = records[id], let current = workspace.desktopImageURL(for: screen) else { continue }
            do {
                // A wallpaper chosen manually in the meantime takes precedence.
                if current.standardizedFileURL == saved.reminder.standardizedFileURL {
                    let options = try NSKeyedUnarchiver.unarchivedObject(
                        ofClasses: [NSDictionary.self, NSString.self, NSNumber.self, NSColor.self], from: saved.options
                    ) as? [NSWorkspace.DesktopImageOptionKey: Any]
                    try workspace.setDesktopImageURL(saved.previous, for: screen, options: options ?? [:])
                }
                records[id] = nil
                try? FileManager.default.removeItem(at: saved.reminder)
            } catch { failures.append(screen.localizedName) }
        }
        return failures
    }
}
