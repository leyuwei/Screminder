import SwiftUI

final class Curtain: NSWindow {
    override var canBecomeKey: Bool { !privacyMode }
    let displayIdentifier: String
    private let privacyMode: Bool
    private let stop: () -> Void
    let hint = NSView()

    init(screen: NSScreen, image: NSImage, widgets: Widgets, privacyMode: Bool = false, stop: @escaping () -> Void) {
        displayIdentifier = screen.identifierString
        self.privacyMode = privacyMode
        self.stop = stop
        super.init(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
        isReleasedWhenClosed = false
        if privacyMode {
            ignoresMouseEvents = true
            sharingType = .none // Older capture APIs can omit this window.
        }
        hasShadow = false
        canHide = false
        level = .screenSaver
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        setFrame(screen.frame, display: false)
        let view = NSImageView(frame: NSRect(origin: .zero, size: screen.frame.size))
        view.image = image
        let exit = privacyMode ? L("Press ⌃⇧⌘P to close") : L("Esc or double-click to stop")
        view.setAccessibilityLabel(privacyMode ? exit : L("Full-screen reminder. Press Escape or double-click to stop."))
        view.imageScaling = .scaleAxesIndependently
        contentView = view
        if widgets.visible {
            let overlay = NSHostingView(rootView: WidgetLayer(settings: widgets, language: Texts.shared.language, image: image))
            overlay.sizingOptions = []
            overlay.frame = view.bounds
            view.addSubview(overlay)
        }
        let label = NSTextField(labelWithString: exit)
        label.textColor = .white
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.alignment = .center
        label.sizeToFit()
        let width = min(view.bounds.width - 32, ceil(label.frame.width) + 30)
        let height = ceil(label.frame.height) + 12
        let y: CGFloat = widgets.visible ? 9 : 30
        hint.frame = NSRect(x: view.bounds.midX - width / 2, y: y, width: width, height: height)
        hint.wantsLayer = true
        hint.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.65).cgColor
        hint.layer?.cornerRadius = height / 2
        label.frame = hint.bounds.insetBy(dx: 15, dy: 6)
        hint.addSubview(label)
        hint.isHidden = !privacyMode
        view.addSubview(hint)
        // The screen-saver level covers the system menu bar on local displays.
        // Mirror its status glyph without exposing other menu items.
        let mode: DisplayMode = privacyMode ? .privacy : .reminder
        let badge = NSImageView(frame: NSRect(x: view.bounds.width - 36, y: view.bounds.height - 26,
                                             width: 28, height: 22))
        badge.image = mode.image
        badge.contentTintColor = .white
        badge.wantsLayer = true
        badge.layer?.cornerRadius = 8
        badge.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.6).cgColor
        view.addSubview(badge)
    }

    override func sendEvent(_ event: NSEvent) {
        if privacyMode { super.sendEvent(event); return }
        if event.type == .keyDown && event.keyCode == 53 { stop(); return }
        if event.type == .leftMouseDown {
            if event.clickCount >= 2 { stop(); return }
            showHint()
            return
        }
        super.sendEvent(event)
    }

    func showHint() {
        hint.isHidden = false
        NSObject.cancelPreviousPerformRequests(withTarget: self, selector: #selector(hideHint), object: nil)
        perform(#selector(hideHint), with: nil, afterDelay: 3)
    }

    @objc private func hideHint() { hint.isHidden = true }
}

final class Application: NSObject, NSApplicationDelegate {
    private(set) var editor: NSWindow!
    private(set) var curtains: [Curtain] = []
    private(set) var active: Reminder?
    private var photo: NSImage?
    let privacy = Privacy()
    let updates = Updates()
    let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let awake = Awake()
    private let wallpaper = Wallpaper()

    func applicationDidFinishLaunching(_ notification: Notification) {
        installStatusMenu()
        privacy.onVisibilityChange = { [weak self] in self?.updateStatus() }
        buildMenu()
        NotificationCenter.default.addObserver(self, selector: #selector(buildMenu), name: Texts.changed, object: nil)
        let root = Editor(privacy: privacy) { [weak self] value, image in self?.start(value, photo: image) }
        let host = NSHostingController(rootView: root)
        host.safeAreaRegions = []
        let window = NSWindow(contentViewController: host)
        window.styleMask = [.titled, .closable, .miniaturizable, .fullSizeContentView]
        window.title = "Screminder"
        window.toolbarStyle = .unified
        window.toolbar = NSToolbar(identifier: "Header")
        window.toolbar?.showsBaselineSeparator = false
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.titlebarSeparatorStyle = .none
        window.appearance = NSAppearance(named: .aqua)
        window.isReleasedWhenClosed = false
        window.setContentSize(NSSize(width: 930, height: 648))
        window.center()
        editor = window
        privacy.canStart = { [weak self] in self?.active == nil && NSApp.modalWindow == nil }
        privacy.didStopManual = { [weak self] in self?.editor.makeKeyAndOrderFront(nil) }
        privacy.hideEditor = { [weak self] in
            NSColorPanel.shared.orderOut(nil)
            self?.editor.orderOut(nil)
            if NSApp.isActive { NSApp.deactivate() }
        }
        #if !TESTING
        privacy.monitor()
        updates.canPresent = { [weak self] in
            guard let self else { return false }
            return self.active == nil && !self.privacy.active && NSApp.modalWindow == nil
        }
        updates.schedule()
        #endif
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        for name in [NSWorkspace.didWakeNotification, NSWorkspace.screensDidWakeNotification,
                     NSWorkspace.sessionDidBecomeActiveNotification, NSWorkspace.activeSpaceDidChangeNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(refreshScreens), name: name, object: nil)
        }
        reportRestoration()
    }

    @objc private func buildMenu() {
        let menu = NSMenu()
        let app = NSMenu(title: "Screminder")
        menu.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = app
        app.addItem(withTitle: L("Check for updates…"), action: #selector(checkUpdates), keyEquivalent: "").target = self
        app.addItem(.separator())
        app.addItem(withTitle: L("Quit Screminder"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let edit = NSMenu(title: L("Edit"))
        menu.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = edit
        for (name, action, key) in [("Undo","undo:","z"), ("Redo","redo:","Z"), ("Cut","cut:","x"),
                                     ("Copy","copy:","c"), ("Paste","paste:","v"), ("Select All","selectAll:","a")] {
            edit.addItem(withTitle: L(name), action: Selector(action), keyEquivalent: key)
        }
        NSApp.mainMenu = menu
        updateStatus()
    }

    func start(_ reminder: Reminder, photo: NSImage?) {
        guard active == nil, !privacy.active, !reminder.text.isEmpty else { return }
        if reminder.keepAwake && !awake.start() {
            alert("Couldn’t keep the display awake", "Turn off Keep awake to show the reminder without preventing idle sleep.")
            return
        }
        self.photo = photo
        active = reminder
        if reminder.wallpaper {
            do {
                for screen in NSScreen.screens {
                    try wallpaper.apply(reminder.image(size: screen.frame.size, photo: photo), to: screen)
                }
            } catch {
                active = nil
                awake.stop()
                reportRestoration()
                alert("Couldn’t set the lock screen wallpaper",
                      "Choose a static desktop picture or turn off the wallpaper option under Lock screen.")
                return
            }
        }
        editor.orderOut(nil)
        refreshScreens()
        if !curtains.isEmpty { privacy.remember(reminder) }
        curtains.first?.showHint()
    }

    // Display reconfiguration includes virtual displays added or removed by Screen Sharing.
    func applicationDidChangeScreenParameters(_ notification: Notification) {
        if privacy.active { privacy.rebuild(); return }
        guard let reminder = active else { reportRestoration(); return }
        refreshScreens()
        if reminder.wallpaper {
            // A new physical display can appear when a virtual desktop disconnects.
            // Keep the full-screen windows running even if wallpaper is unavailable.
            for screen in NSScreen.screens {
                do {
                    try wallpaper.apply(reminder.image(size: screen.frame.size, photo: photo), to: screen)
                } catch {
                    NSLog("Could not extend wallpaper to %@: %@", screen.localizedName, error.localizedDescription)
                }
            }
        }
    }

    @objc private func refreshScreens() {
        if privacy.active { privacy.rebuild(); return }
        guard let reminder = active else { return }
        let old = curtains
        curtains = NSScreen.screens.map { screen in
            let picture = reminder.image(size: screen.frame.size, photo: photo)
            let window = Curtain(screen: screen, image: picture, widgets: reminder.layout) { [weak self] in self?.stop() }
            window.orderFrontRegardless()
            return window
        }
        curtains.first?.makeKey()
        updateStatus()
        old.forEach { $0.close() }
    }

    func stop() {
        guard active != nil else { return }
        active = nil
        photo = nil
        awake.stop()
        curtains.forEach { $0.close() }
        curtains.removeAll()
        updateStatus()
        editor.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        reportRestoration()
    }

    private func reportRestoration() {
        let failures = wallpaper.restore()
        if !failures.isEmpty {
            alert("Couldn’t restore the wallpaper", String(format: L("Choose a wallpaper in System Settings for %@."), failures.joined(separator: ", ")))
        }
    }

    private func alert(_ title: String, _ detail: String) {
        let alert = NSAlert()
        alert.messageText = L(title)
        alert.informativeText = L(detail)
        alert.addButton(withTitle: L("OK"))
        alert.runModal()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        // Reopening the editor must never end an ongoing remote cover.
        openEditor()
        return false
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
    func applicationWillTerminate(_ notification: Notification) {
        NSStatusBar.system.removeStatusItem(statusItem)
        privacy.onVisibilityChange = {}
        privacy.didStopManual = {}
        privacy.stop()
        awake.stop()
        _ = wallpaper.restore()
    }
}

#if !TESTING
@main
struct Screminder {
    @MainActor static func main() {
        let app = NSApplication.shared
        let delegate = Application()
        app.delegate = delegate
        app.setActivationPolicy(.regular)
        withExtendedLifetime(delegate) { app.run() }
    }
}
#endif
