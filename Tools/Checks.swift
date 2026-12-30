import AppKit
import IOKit.pwr_mgt

@main
struct Checks {
    @MainActor static func main() {
        let app = NSApplication.shared
        var sample = Reminder()
        sample.layout = Widgets(calendar: true, clock: true, calendarPercent: 85, clockPercent: 135)
        sample.layout.clockPosition = .bottomRight
        sample.layout.clockClear = true
        sample.layout.calendarClear = true
        UserDefaults.standard.register(defaults: ["reminder": try! JSONEncoder().encode(sample)])
        let controller = Application()
        app.delegate = controller
        _ = app.setActivationPolicy(.accessory)
        controller.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
        if CommandLine.arguments.contains("--preview") {
            RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.4))
            let view = controller.editor.contentView!
            let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
            view.cacheDisplay(in: view.bounds, to: rep)
            let path = ".build/Editor-" + Texts.shared.language.rawValue + ".png"
            try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
            return
        }
        checkUpdates()
        if CommandLine.arguments.contains("--updates-only") { return }
        checkLocalizationsAndPhrases()
        checkWidgets(sample)
        checkPrivacy(controller.privacy)
        checkMenu(controller)
        let original = Reminder()
        precondition((try? JSONDecoder().decode(Reminder.self, from: JSONEncoder().encode(original))) == original)
        for value in Reminder.colors { precondition(NSColor(rgb: value).rgb == value) }
        for style in Backdrop.allCases {
            var reminder = Reminder(background: style)
            reminder.message = "Take a break\n喝水 💧"
            reminder.ink = style.ink
            let bitmap = reminder.image(size: CGSize(width: 720, height: 480)).bitmap(scale: 1)
            precondition(bitmap.colorAt(x: 0, y: 0)!.alphaComponent == 1)
        }
        checkWallpaper()
        checkPowerWhileInactive()
        let view = controller.editor.contentView!
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.35))
        let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
        view.cacheDisplay(in: view.bounds, to: rep)
        try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: ".build/Editor.png"))
        controller.start(Reminder(message: "   "), photo: nil)
        precondition(controller.curtains.isEmpty)
        controller.start(sample, photo: nil)
        let panel = controller.curtains.first!
        let hint = panel.hint
        precondition(hint.subviews.first!.frame.midY == hint.bounds.midY)
        precondition(hint.subviews.first!.frame.midX == hint.bounds.midX)
        precondition(hint.frame.midX == panel.contentView!.bounds.midX)
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.2))
        let full = panel.contentView!
        let shot = full.bitmapImageRepForCachingDisplay(in: full.bounds)!
        full.cacheDisplay(in: full.bounds, to: shot)
        try! shot.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: ".build/Full.png"))
        checkScreens(controller)
        checkAssertions(active: true)
        verifyPowerRecovery()
        controller.applicationDidChangeScreenParameters(Notification(name: NSApplication.didChangeScreenParametersNotification))
        checkScreens(controller)
        for name in [NSWorkspace.didWakeNotification, NSWorkspace.screensDidWakeNotification,
                     NSWorkspace.sessionDidBecomeActiveNotification, NSWorkspace.activeSpaceDidChangeNotification] {
            let previous = controller.curtains.first
            NSWorkspace.shared.notificationCenter.post(name: name, object: NSWorkspace.shared)
            precondition(previous !== controller.curtains.first)
            checkScreens(controller)
        }
        let escape = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0,
            windowNumber: controller.curtains[0].windowNumber, context: nil, characters: "\u{1B}",
            charactersIgnoringModifiers: "\u{1B}", isARepeat: false, keyCode: 53)!
        controller.curtains[0].sendEvent(escape)
        precondition(controller.curtains.isEmpty && controller.editor.isVisible)
        checkAssertions(active: false)
        controller.start(Reminder(keepAwake: false), photo: nil)
        checkAssertions(active: false)
        for count in 1...2 {
            let click = NSEvent.mouseEvent(with: .leftMouseDown, location: .zero, modifierFlags: [], timestamp: 0,
                windowNumber: controller.curtains[0].windowNumber, context: nil, eventNumber: count, clickCount: count, pressure: 1)!
            controller.curtains[0].sendEvent(click)
        }
        precondition(controller.curtains.isEmpty && controller.editor.isVisible)
        print("PASS — rendering, settings, display coverage and refresh, system and display assertions across simulated session changes, Esc and double-click.")
    }

    @MainActor static func checkUpdates() {
        let suite = "Screminder-update-" + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        precondition(PrivacyMessage.load(from: defaults) == .last)
        precondition(PrivacyMessage.last.text(editor: "draft", last: nil) == "draft")
        precondition(PrivacyMessage.last.text(editor: "draft", last: "shown") == "shown")
        precondition(PrivacyMessage.editor.text(editor: "draft", last: "shown") == "draft")
        precondition(PrivacyMessage.fixed(.builtin("In a meeting")).text(editor: "", last: nil) == L("In a meeting"))
        let body = "## Highlights\n\n- **Privacy screen** can reuse your last reminder.\n- Choose a fixed message from your presets.\n\n### Updates\n\n1. Check automatically.\n2. Skip a version or [view releases](https://github.com/leyuwei/Screminder/releases).\n\n**Full Changelog**: https://github.com/leyuwei/Screminder/releases"
        func make(_ tag: String, draft: Bool = false, prerelease: Bool = false) -> Release {
            let data = try! JSONSerialization.data(withJSONObject: ["tag_name": tag, "body": body,
                                                                    "draft": draft, "prerelease": prerelease])
            return try! JSONDecoder().decode(Release.self, from: data)
        }
        let release = make("v1.10.0")
        precondition(release.isNewer(than: "1.9.9", ignoring: nil))
        precondition(!release.isNewer(than: "1.10", ignoring: nil))
        precondition(!release.isNewer(than: "2", ignoring: nil))
        precondition(!release.isNewer(than: "1.9.9", ignoring: "1.10.0"))
        precondition(!make("v2", draft: true).isNewer(than: "1", ignoring: nil))
        precondition(!make("v2", prerelease: true).isNewer(than: "1", ignoring: nil))
        precondition(Release.components("v1.5.0-beta") == nil)
        precondition(release.page.absoluteString == "https://github.com/leyuwei/Screminder/releases/tag/v1.10.0")
        let blocks = NoteBlock.parse(body)
        precondition(blocks.first?.heading == 2 && blocks[1].marker == "•")
        precondition(blocks.contains { $0.marker == "2." })
        precondition(blocks.last!.text.runs.contains { $0.link != nil })
        let updater = Updates(defaults: defaults)
        updater.canPresent = { false }
        updater.finish(release)
        precondition(updater.window == nil)
        updater.canPresent = { true }
        updater.presentIfReady()
        let window = updater.window!
        precondition(window.isVisible)
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.2))
        let view = window.contentView!
        let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
        view.cacheDisplay(in: view.bounds, to: rep)
        try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: ".build/Update.png"))
        updater.skip(release)
        let next = Updates(defaults: defaults)
        next.finish(release)
        precondition(next.window == nil)
        next.finish(make("v1.10.1"))
        precondition(next.window?.isVisible == true)
        next.window?.close()
        print("PASS — privacy message selection, version ordering, Markdown, delayed prompt and persistent version skip.")
    }

    @MainActor static func checkMenu(_ app: Application) {
        for _ in 0..<3 { app.privacy.receive(",state,bytes_out,\n") }
        let menu = app.statusItem.menu!
        func verify(_ mode: DisplayMode) {
            app.menuNeedsUpdate(menu)
            precondition(app.displayMode == mode && app.statusItem.button?.image != nil)
            precondition(app.statusItem.button?.toolTip?.contains(mode.title) == true)
            precondition(menu.items.first!.title.contains(mode.title))
        }
        func select(_ title: String) {
            let index = menu.indexOfItem(withTitle: title)
            precondition(index >= 0 && menu.items[index].isEnabled)
            menu.performActionForItem(at: index)
        }
        precondition(Set(DisplayMode.allCases.map(\.symbol)).count == 3)
        verify(.idle)
        let defaults = UserDefaults(suiteName: "Screminder-quick-" + UUID().uuidString)!
        let initial = QuickReminder.load(from: defaults)
        precondition(initial.count == 5 && initial == QuickReminder.initial)
        var edited = initial
        edited[1] = .custom("自定义消息 🌱\nMore text")
        edited.swapAt(1, 4)
        QuickReminder.save(edited, to: defaults)
        precondition(QuickReminder.load(from: defaults) == edited)
        defaults.removeObject(forKey: "quickReminders")
        let rest = QuickReminder.more(excluding: edited, phrases: [Phrase(text: "Unique"), Phrase(text: edited[4].text)])
        precondition(rest.first == "Unique" && !rest.contains(edited[4].text))
        let pinned = menu.items.filter { $0.representedObject is String }
        precondition(pinned.count == 5)
        let saved = Reminder.load()
        menu.performActionForItem(at: menu.index(of: pinned[2]))
        precondition(app.active?.message == pinned[2].representedObject as? String)
        precondition(app.privacy.lastMessage == app.active?.text)
        precondition(Privacy().lastMessage == app.active?.text)
        precondition(app.active?.layout == saved.layout && Reminder.load() == saved)
        app.stop()
        verify(.idle)
        let more = menu.item(withTitle: L("More reminders"))!.submenu!
        precondition(more.items.count >= 11)
        more.performActionForItem(at: 0)
        precondition(app.active?.message == more.items[0].representedObject as? String && Reminder.load() == saved)
        app.stop()
        verify(.idle)
        print("PASS — five editable shortcuts, persistence, submenu launch and draft preservation.")
        app.editor.performClose(nil)
        precondition(!app.applicationShouldTerminateAfterLastWindowClosed(NSApp))
        select(L("Open editor"))
        precondition(app.editor.isVisible)
        select(L("Start reminder"))
        verify(.reminder)
        select(L("Stop reminder"))
        verify(.idle)
        select(L("Cover now"))
        verify(.privacy)
        let original = app.privacy.panels
        precondition(app.privacy.presented?.text == app.privacy.lastMessage)
        app.privacy.setKeepAwake(false)
        checkAssertions(active: false)
        app.privacy.setKeepAwake(true)
        checkAssertions(active: true)
        for visible in [false, true] {
            _ = app.applicationShouldHandleReopen(NSApp, hasVisibleWindows: visible)
            select(L("Open editor"))
            precondition(app.editor.isVisible && app.privacy.panels == original && !app.privacy.dismissed)
            precondition(original.allSatisfy { $0.isVisible && $0.level == .screenSaver })
        }
        select(L("Exit privacy screen"))
        verify(.idle)
        app.privacy.receive("", host: .init(name: "RustDesk", session: 1234))
        // A manual dismissal is reset after a disconnect.
        for _ in 0..<3 { app.privacy.receive(",state,bytes_out,\n") }
        app.privacy.receive("", host: .init(name: "RustDesk", session: 5678))
        verify(.privacy)
        _ = app.applicationShouldHandleReopen(NSApp, hasVisibleWindows: true)
        app.privacy.receive("", host: .init(name: "RustDesk", session: 5678))
        precondition(!app.privacy.dismissed && app.privacy.panels.count == NSScreen.screens.count)
        select(L("Exit privacy screen"))
        verify(.idle)
        print("PASS — menu actions and status icons, last window close, manual and remote cover survive reopen.")
    }

    static func checkWidgets(_ sample: Reminder) {
        precondition((try! JSONDecoder().decode(Reminder.self, from: JSONEncoder().encode(sample))) == sample)
        precondition(!Reminder().layout.visible)
        let old = try! JSONDecoder().decode(Widgets.self, from: Data(#"{"calendar":true,"clock":true,"calendarPosition":"Top left","clockPosition":"Top right"}"#.utf8))
        precondition(!old.calendarClear && !old.clockClear)
        let size = CGSize(width: 1300, height: 900)
        let image = NSImage(size: size, flipped: false) { rect in
            NSColor.white.setFill()
            rect.fill()
            NSColor.black.setFill()
            CGRect(x: 0, y: 0, width: rect.width, height: rect.height / 2).fill()
            return true
        }
        let layer = WidgetLayer(settings: sample.layout, language: .english, image: image)
        precondition(layer.calendarInk.dark && !layer.clockInk.dark)
        var paired = sample.layout
        paired.clockPosition = paired.calendarPosition
        paired.clockClear = false
        let pair = WidgetLayer(settings: paired, language: .english, image: image)
        precondition(!pair.calendarFrame.intersects(pair.clockFrame))
        precondition(pair.calendarInk.dark && !pair.clockInk.dark && !pair.clockInk.clear)
        precondition(old.clockSize == 100 && old.calendarSize == 100)
        var custom = old
        custom.clockSize = 50
        custom.calendarSize = 150
        precondition(custom.monthScale == 1.5 && custom.clockScale == 0.5)
        precondition(custom.messageHeight(CGSize(width: 1300, height: 900)) > 200)
        let date = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2024, month: 2, day: 29))!
        for language in Language.allCases {
            let month = Month(date, locale: Locale(identifier: language.rawValue))
            precondition(month.today == 29 && month.count == 29 && month.weekdays.count == 7)
            precondition((0...6).contains(month.offset) && !month.title.isEmpty)
            for place in Placement.allCases {
                precondition(Texts.shared.catalog[language.rawValue]![place.rawValue] != nil)
            }
        }
        print("PASS — widget migration, calendar leap day and localized placement options.")
    }

    @MainActor static func checkPrivacy(_ privacy: Privacy) {
        let empty = ",state,bytes_out,\n"
        let inbound = empty + "screensharingd.1,,45,\ntcp6 ::1.5900<->::1.52123,Established,45,"
        let idle = empty + "UURemoteServer.1,,500,\nudp4 127.0.0.1:52345<->*:*,,500,"
        let live: [String: Any] = ["Process Name": "UURemoteServer", "AssertLevel": 255,
                                   "AssertType": "PreventUserIdleDisplaySleep", "GlobalUniqueID": 321]
        precondition(RemoteTools().signal(in: [live])?.session == 321)
        for change in [["Process Name": "UURemote"], ["AssertType": "PreventUserIdleSystemSleep"],
                       ["AssertType": "UserIsActive"]] {
            precondition(RemoteTools().signal(in: [live.merging(change) { _, new in new }]) == nil)
        }
        let savedMessage = UserDefaults.standard.data(forKey: "privacyMessage")
        defer { UserDefaults.standard.set(savedMessage, forKey: "privacyMessage") }
        privacy.message = .fixed(.custom("Private display"))
        precondition(Privacy().message == .fixed(.custom("Private display")))
        let savedKeep = UserDefaults.standard.object(forKey: "keepAfterDisconnect")
        defer { UserDefaults.standard.set(savedKeep, forKey: "keepAfterDisconnect") }
        privacy.keepAfterDisconnect = true
        privacy.receive("", host: .init(name: "UURemoteServer", session: 321))
        precondition(privacy.active && privacy.connected && privacy.detectedHost?.session == 321)
        precondition(privacy.presented?.text == "Private display")
        privacy.message = .last
        for panel in privacy.panels {
            precondition(!panel.hint.isHidden && !panel.canBecomeKey && panel.ignoresMouseEvents)
            precondition((panel.contentView as? NSImageView)?.image != nil)
            precondition((panel.hint.subviews.first as? NSTextField)?.stringValue == L("Press ⌃⇧⌘P to close"))
        }
        privacy.stop()
        privacy.receive("", host: .init(name: "UURemoteServer", session: 321))
        precondition(!privacy.active)
        privacy.receive("", host: .init(name: "UURemoteServer", session: 322))
        let existing = privacy.panels
        precondition(!existing.isEmpty)
        // A UU session loses the display assertion first, then the last input expires.
        privacy.receive("", host: .init(name: "UURemoteServer", session: nil))
        for _ in 0..<15 {
            privacy.receive(empty)
            privacy.rebuild()
            precondition(privacy.active && privacy.panels == existing && existing.allSatisfy { $0.isVisible })
        }
        precondition(!privacy.connected && !privacy.dismissed)
        checkAssertions(active: Reminder.load().keepAwake)
        if Reminder.load().keepAwake { verifyPowerRecovery() }
        privacy.receive("", host: .init(name: "UURemoteServer", session: 323))
        precondition(privacy.connected && privacy.panels == existing)
        for _ in 0..<3 { privacy.receive(empty) }
        precondition(!privacy.connected && privacy.active)
        privacy.stop()
        privacy.receive(empty)
        precondition(!privacy.active)
        checkAssertions(active: false)
        print("PASS — disconnect retains the same windows and power assertions until explicit exit, including reconnect.")
        let now = Date()
        let tools = RemoteTools()
        let input: [String: Any] = ["Process Name": "WindowServer", "AssertType": "UserIsActive",
                                    "AssertTimeoutUpdateTime": now, "AssertName": "service:IOHIDSystem pid:451 process:RustDesk"]
        precondition(tools.signal(in: [input], now: now)?.name == "RustDesk")
        precondition(tools.signal(in: [input], now: now.addingTimeInterval(31)) == nil)
        let custom = RemoteTools(paths: [Bundle.main.executableURL!.deletingLastPathComponent().path])
        precondition(custom.matches("CustomHost", pid: ProcessInfo.processInfo.processIdentifier))
        precondition(!tools.matches("CustomHost", pid: ProcessInfo.processInfo.processIdentifier))
        for owner in ["RustDesk", "AnyDesk", "TeamViewer_Service", "SunloginClient", "ToDesk_Service",
                      "screensharingd", "remoting_host", "Splashtop", "RayLink"] {
            var row = live
            row["Process Name"] = owner
            precondition(tools.signal(in: [row])?.name == owner)
            var relay = RemoteSessions()
            let first = idle.replacingOccurrences(of: "UURemoteServer", with: owner)
            relay.update(first)
            precondition(!relay.connected)
            relay.update(first.replacingOccurrences(of: "500,", with: "80000,"))
            precondition(relay.connected)
        }
        var rdp = RemoteSessions()
        rdp.update(inbound.replacingOccurrences(of: ".5900", with: ".3389"))
        precondition(rdp.connected)
        print("PASS — simulated remote hosts, attributed input freshness, custom process path and RDP.")
        var state = RemoteSessions()
        state.update(inbound.replacingOccurrences(of: "Established", with: "Listen"))
        state.update(inbound.replacingOccurrences(of: "::1.5900<->::1.52123", with: "::1.52123<->::1.5900"))
        state.update(idle)
        state.update(idle.replacingOccurrences(of: "500,", with: "5500,"))
        precondition(!state.connected)
        state.update(idle.replacingOccurrences(of: "500,", with: "10500,"), softwareInput: true)
        precondition(state.connected)
        state.update("")
        precondition(state.connected)
        for _ in 0..<3 { state.update(empty) }
        precondition(!state.connected)
        state.update(idle)
        state.update(idle.replacingOccurrences(of: "500,", with: "65536,"))
        precondition(state.connected)
        let report = Privacy.report()
        precondition(RemoteSessions.validReport(report) && report.contains("<->"), "No socket rows from nettop")
        privacy.keepAfterDisconnect = false
        precondition(!Privacy().keepAfterDisconnect)
        privacy.receive(inbound)
        precondition(privacy.active && privacy.panels.count == NSScreen.screens.count)
        for (panel, screen) in zip(privacy.panels, NSScreen.screens) {
            precondition(panel.frame == screen.frame && panel.ignoresMouseEvents && !panel.isKeyWindow)
        }
        privacy.stop()
        privacy.receive(inbound)
        precondition(!privacy.active)
        for _ in 0..<3 { privacy.receive(empty) }
        privacy.receive(inbound)
        precondition(privacy.active)
        for _ in 0..<2 { privacy.receive(empty) }
        precondition(privacy.active)
        privacy.receive(empty)
        precondition(!privacy.active)
        privacy.show(manually: true)
        privacy.receive(empty)
        precondition(privacy.active)
        privacy.stop()
        privacy.keepAfterDisconnect = true
        print("PASS — privacy panels, simulated connections, input hint, dismissal, disconnect and manual override.")
    }

    static func checkLocalizationsAndPhrases() {
        let texts = Texts.shared
        let keys = Set(texts.catalog["en"]!.keys)
        for language in Language.allCases {
            precondition(Set(texts.catalog[language.rawValue]!.keys) == keys)
            for key in Reminder.messages + Face.allCases.map(\.rawValue) + Backdrop.allCases.map(\.rawValue) {
                precondition(texts.catalog[language.rawValue]![key]?.isEmpty == false)
            }
            let sample = Reminder(message: texts.text(Reminder.messages[0], in: language))
            let bitmap = sample.image(size: CGSize(width: 1470, height: 956)).bitmap(scale: 0.5)
            precondition(bitmap.colorAt(x: 0, y: 0)!.alphaComponent == 1)
            let hint = NSTextField(labelWithString: texts.text("Esc or double-click to stop", in: language))
            hint.font = .systemFont(ofSize: 14, weight: .medium)
            hint.sizeToFit()
            precondition(hint.frame.width < 720)
            for style in Backdrop.allCases {
                precondition(texts.catalog[language.rawValue]![style.rawValue] != nil)
            }
        }
        precondition(Language.preferred(["zh-TW"]) == .traditionalChinese)
        precondition(Language.preferred(["zh-HK"]) == .traditionalChinese)
        precondition(Language.preferred(["zh-CN"]) == .simplifiedChinese)
        precondition(Language.preferred(["pt-PT"]) == .portuguese)
        precondition(Language.preferred(["xx", "ja-JP"]) == .japanese)
        let suite = "ScreminderTests-" + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let phrases = Phrases(defaults: defaults)
        precondition(!phrases.save("   "))
        precondition(phrases.save("  自分の文句\nMy phrase  "))
        precondition(phrases.items[0].text == "自分の文句\nMy phrase")
        let id = phrases.items[0].id
        precondition(!phrases.save(phrases.items[0].text))
        precondition(phrases.save("测试 🌻", id: id))
        precondition(Phrases(defaults: defaults).items == phrases.items)
        precondition(phrases.save("Be right back"))
        var reminder = Reminder()
        reminder.useCustom("Be right back")
        reminder.changeLanguage(from: .english, to: .korean)
        precondition(reminder.message == "Be right back")
        reminder.builtinPreset = Reminder.messages[0]
        reminder.changeLanguage(from: .english, to: .korean)
        precondition(reminder.message == texts.text(Reminder.messages[0], in: .korean))
        let oldSettings = try! JSONEncoder().encode(Reminder())
        var json = try! JSONSerialization.jsonObject(with: oldSettings) as! [String: Any]
        json.removeValue(forKey: "builtinPreset")
        precondition((try! JSONDecoder().decode(Reminder.self, from: JSONSerialization.data(withJSONObject: json))).builtinPreset == nil)
        phrases.remove(id)
        precondition(Phrases(defaults: defaults).items.count == 1)
        print("PASS — localization coverage, language matching, custom phrase add/edit/delete/persistence and settings migration.")
    }

    @MainActor static func checkScreens(_ app: Application) {
        precondition(!app.curtains.isEmpty && NSScreen.screens.count == app.curtains.count)
        for (window, screen) in zip(app.curtains, NSScreen.screens) {
            precondition(window.frame == screen.frame && window.isVisible && window.level == .screenSaver)
        }
    }

    @MainActor static func checkWallpaper() {
        let desktop = TestDesktop()
        let wallpaper = Wallpaper(workspace: desktop)
        let previous = desktop.url
        let image = Reminder().image(size: CGSize(width: 720, height: 480))
        let screen = NSScreen.screens[0]
        try! wallpaper.apply(image, to: screen)
        let generated = desktop.url
        precondition(generated != previous && NSImage(contentsOf: generated) != nil)
        try! wallpaper.apply(image, to: screen)
        precondition(desktop.url == generated)
        precondition(wallpaper.restore().isEmpty && desktop.url.standardizedFileURL == previous.standardizedFileURL)
        precondition(desktop.options[.allowClipping] as? Bool == true)
        precondition(!FileManager.default.fileExists(atPath: generated.path))
        try! wallpaper.apply(image, to: screen)
        desktop.url = URL(fileURLWithPath: "ChosenByUser.png")
        precondition(wallpaper.restore().isEmpty && desktop.url.lastPathComponent == "ChosenByUser.png")
    }

    static func checkPowerWhileInactive() {
        let power = Awake()
        precondition(power.start())
        checkAssertions(active: true)
        for name in [NSWorkspace.sessionDidResignActiveNotification, NSWorkspace.screensDidSleepNotification] {
            NSWorkspace.shared.notificationCenter.post(name: name, object: NSWorkspace.shared)
            checkAssertions(active: true)
        }
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 5.5))
        checkAssertions(active: true)
        power.stop()
        NSWorkspace.shared.notificationCenter.post(name: NSWorkspace.screensDidSleepNotification, object: NSWorkspace.shared)
        checkAssertions(active: false)
    }

    static func verifyPowerRecovery() {
        // Deliberately release only this test process's display assertion.
        var result: Unmanaged<CFDictionary>?
        precondition(IOPMCopyAssertionsByProcess(&result) == kIOReturnSuccess)
        let rows = result!.takeRetainedValue() as! [NSNumber: [[String: Any]]]
        let own = rows[NSNumber(value: ProcessInfo.processInfo.processIdentifier)]!
        let record = own.first { $0["AssertType"] as? String == "PreventUserIdleDisplaySleep" &&
            $0["AssertName"] as? String == "Screminder full-screen reminder" }!
        let id = (record["AssertionId"] as! NSNumber).uint32Value
        precondition(IOPMAssertionRelease(id) == kIOReturnSuccess)
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 4.5))
        checkAssertions(active: true)
        print("PASS — pmset confirms recovery after loss of the display sleep assertion.")
    }

    static func checkAssertions(active: Bool) {
        let process = Process(), pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        process.arguments = ["-g", "assertions"]
        process.standardOutput = pipe
        try! process.run()
        let report = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        let own = report.components(separatedBy: "\n").filter {
            $0.contains("pid \(ProcessInfo.processInfo.processIdentifier)(") && $0.contains("Screminder full-screen reminder")
        }
        for type in ["PreventUserIdleSystemSleep", "PreventUserIdleDisplaySleep", "UserIsActive"] {
            precondition(own.contains { $0.contains(type) } == active, "Unexpected \(type) state: \(own)")
        }
    }
}

private final class TestDesktop: DesktopPictures {
    var url = URL(fileURLWithPath: ".build/AppIcon.iconset/icon_128x128.png")
    var options: [NSWorkspace.DesktopImageOptionKey: Any] = [.allowClipping: true]
    func desktopImageURL(for screen: NSScreen) -> URL? { url }
    func desktopImageOptions(for screen: NSScreen) -> [NSWorkspace.DesktopImageOptionKey: Any]? { options }
    func setDesktopImageURL(_ url: URL, for screen: NSScreen, options: [NSWorkspace.DesktopImageOptionKey: Any]) {
        self.url = url
        self.options = options
    }
}
