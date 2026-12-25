import AppKit

@main
struct Checks {
    @MainActor static func main() {
        let app = NSApplication.shared
        let controller = Application()
        app.delegate = controller
        _ = app.setActivationPolicy(.accessory)
        controller.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
        checkLocalizationsAndPhrases()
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
        controller.start(original, photo: nil)
        checkScreens(controller)
        checkAssertions(active: true)
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.25))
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
