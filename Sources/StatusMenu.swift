import AppKit

enum DisplayMode: CaseIterable {
    case idle, reminder, privacy

    var symbol: String {
        switch self {
        case .idle: return "bell"
        case .reminder: return "bell.badge.fill"
        case .privacy: return "eye.slash.fill"
        }
    }

    var title: String {
        switch self {
        case .idle: return L("Ready")
        case .reminder: return L("Reminder active")
        case .privacy: return L("Privacy screen active")
        }
    }

    var image: NSImage? {
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
        image?.isTemplate = true
        return image
    }
}

extension Application: NSMenuDelegate {
    var displayMode: DisplayMode {
        if privacy.active { return .privacy }
        return curtains.isEmpty ? .idle : .reminder
    }

    func installStatusMenu() {
        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.delegate = self
        statusItem.menu = menu
        updateStatus()
    }

    func updateStatus() {
        let mode = displayMode
        if mode == .idle {
            DispatchQueue.main.async { [weak self] in self?.updates.presentIfReady() }
        }
        let button = statusItem.button
        button?.image = mode.image
        button?.toolTip = "Screminder · " + mode.title
        button?.setAccessibilityLabel("Screminder · " + mode.title)
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let mode = displayMode
        func add(_ title: String, _ symbol: String, _ action: Selector?, enabled: Bool = true) {
            let item = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
            item.target = self
            item.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
            item.isEnabled = enabled && action != nil
        }
        add("Screminder · " + mode.title, mode.symbol, nil)
        menu.addItem(.separator())
        let pinned = QuickReminder.load()
        for (index, value) in pinned.enumerated() {
            addShortcut(value.text, to: menu, number: index + 1)
        }
        let more = NSMenu()
        more.autoenablesItems = false
        for value in QuickReminder.more(excluding: pinned, phrases: Phrases.shared.items) {
            addShortcut(value, to: more)
        }
        let parent = menu.addItem(withTitle: L("More reminders"), action: nil, keyEquivalent: "")
        parent.image = NSImage(systemSymbolName: "ellipsis.circle", accessibilityDescription: nil)
        parent.submenu = more
        parent.isEnabled = mode == .idle && !more.items.isEmpty
        menu.addItem(.separator())
        add(L("Open editor"), "square.and.pencil", #selector(openEditor), enabled: mode != .reminder)
        if mode == .reminder {
            add(L("Stop reminder"), "stop.circle", #selector(stopReminder))
        } else {
            add(L("Start reminder"), "play.circle", #selector(startSavedReminder),
                enabled: mode == .idle && !Reminder.load().text.isEmpty)
        }
        menu.addItem(.separator())
        if mode == .privacy {
            add(L("Exit privacy screen"), "eye", #selector(togglePrivacy))
        } else {
            add(L("Cover now"), "eye.slash", #selector(togglePrivacy),
                enabled: mode == .idle && !privacy.displays.isEmpty)
        }
        add(L("Auto-hide during remote access"), "display", #selector(toggleMonitoring))
        menu.items.last?.state = privacy.automatic ? .on : .off
        menu.addItem(.separator())
        add(L("Check for updates…"), "arrow.triangle.2.circlepath", #selector(checkUpdates), enabled: mode == .idle)
        add(L("Check automatically"), "clock.arrow.circlepath", #selector(toggleUpdates))
        menu.items.last?.state = updates.automatic ? .on : .off
        menu.addItem(.separator())
        add(L("Quit Screminder"), "power", #selector(quitFromMenu))
    }

    @objc func openEditor() {
        guard displayMode != .reminder else { return }
        if editor.isMiniaturized { editor.deminiaturize(nil) }
        NSApp.activate(ignoringOtherApps: true)
        editor.makeKeyAndOrderFront(nil)
    }

    private func addShortcut(_ message: String, to menu: NSMenu, number: Int? = nil) {
        let line = message.split(whereSeparator: \.isNewline).joined(separator: " ")
        let title = line.count > 40 ? String(line.prefix(39)) + "…" : line
        let item = menu.addItem(withTitle: title, action: #selector(startShortcut(_:)), keyEquivalent: "")
        if let number { item.image = NSImage(systemSymbolName: "\(number).circle", accessibilityDescription: nil) }
        item.representedObject = message
        item.toolTip = message
        item.isEnabled = displayMode == .idle
        item.target = self
    }

    @objc private func startShortcut(_ item: NSMenuItem) {
        guard let text = item.representedObject as? String else { return }
        var value = Reminder.load()
        value.useCustom(text)
        launch(value)
    }

    @objc private func startSavedReminder() { launch(Reminder.load()) }

    private func launch(_ value: Reminder) {
        guard displayMode == .idle else { return }
        NSApp.activate(ignoringOtherApps: true)
        NSColorPanel.shared.orderOut(nil)
        start(value, photo: value.background == .photo ? NSImage(contentsOf: Reminder.photoURL) : nil)
    }

    @objc private func stopReminder() { stop() }
    @objc private func toggleMonitoring() { privacy.automatic.toggle() }
    @objc private func togglePrivacy() {
        if privacy.active { privacy.stop() }
        else if displayMode == .idle { privacy.show(manually: true) }
    }
    @objc func checkUpdates() { updates.check(manually: true) }
    @objc private func toggleUpdates() { updates.automatic.toggle() }
    @objc private func quitFromMenu() { NSApp.terminate(nil) }
}
