import SwiftUI

final class Curtain: NSWindow {
    override var canBecomeKey: Bool { true }
    private let stop: () -> Void
    private let hint = NSTextField(labelWithString: "   " + L("Esc or double-click to stop") + "   ")

    init(screen: NSScreen, image: NSImage, stop: @escaping () -> Void) {
        self.stop = stop
        super.init(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
        isReleasedWhenClosed = false
        hasShadow = false
        canHide = false
        level = .screenSaver
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        setFrame(screen.frame, display: false)
        let view = NSImageView(frame: NSRect(origin: .zero, size: screen.frame.size))
        view.image = image
        view.setAccessibilityLabel(L("Full-screen reminder. Press Escape or double-click to stop."))
        view.imageScaling = .scaleAxesIndependently
        contentView = view
        hint.textColor = .white
        hint.font = .systemFont(ofSize: 14, weight: .medium)
        hint.wantsLayer = true
        hint.layer?.backgroundColor = NSColor.black.withAlphaComponent(0.65).cgColor
        hint.layer?.cornerRadius = 13
        hint.alignment = .center
        hint.sizeToFit()
        let hintWidth = min(view.bounds.width - 32, hint.frame.width + 20)
        hint.frame = NSRect(x: view.bounds.midX - hintWidth / 2, y: 30, width: hintWidth, height: 27)
        hint.isHidden = true
        view.addSubview(hint)
    }

    override func sendEvent(_ event: NSEvent) {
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
    private var active: Reminder?
    private var photo: NSImage?
    private let awake = Awake()
    private let wallpaper = Wallpaper()

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildMenu()
        NotificationCenter.default.addObserver(self, selector: #selector(buildMenu), name: Texts.changed, object: nil)
        let root = Editor { [weak self] value, image in self?.start(value, photo: image) }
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
        app.addItem(withTitle: L("Quit Screminder"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let edit = NSMenu(title: L("Edit"))
        menu.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = edit
        for (name, action, key) in [("Undo","undo:","z"), ("Redo","redo:","Z"), ("Cut","cut:","x"),
                                     ("Copy","copy:","c"), ("Paste","paste:","v"), ("Select All","selectAll:","a")] {
            edit.addItem(withTitle: L(name), action: Selector(action), keyEquivalent: key)
        }
        NSApp.mainMenu = menu
    }

    func start(_ reminder: Reminder, photo: NSImage?) {
        guard active == nil, !reminder.text.isEmpty else { return }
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
        curtains.first?.showHint()
    }

    // Display reconfiguration includes virtual displays added or removed by Screen Sharing.
    func applicationDidChangeScreenParameters(_ notification: Notification) {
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
        guard let reminder = active else { return }
        let old = curtains
        curtains = NSScreen.screens.map { screen in
            let picture = reminder.image(size: screen.frame.size, photo: photo)
            let window = Curtain(screen: screen, image: picture) { [weak self] in self?.stop() }
            window.orderFrontRegardless()
            return window
        }
        curtains.first?.makeKey()
        old.forEach { $0.close() }
    }

    func stop() {
        guard active != nil else { return }
        active = nil
        photo = nil
        awake.stop()
        curtains.forEach { $0.close() }
        curtains.removeAll()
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

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { active == nil }
    func applicationWillTerminate(_ notification: Notification) {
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
