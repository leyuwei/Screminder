import SwiftUI
import UniformTypeIdentifiers

private let accent = Color(nsColor: NSColor(rgb: 0x5947d9))
private let lineColor = Color.black.opacity(0.13)
private let heading = Font.system(size: 14, weight: .semibold)

struct Editor: View {
    @ObservedObject private var texts = Texts.shared
    @ObservedObject private var phrases = Phrases.shared
    @State private var editingShortcuts = false
    @State private var choosingFace = false
    @State private var managingPhrases = false
    @State private var editingID: UUID?
    @State private var phraseDraft = ""
    @State private var reminder = Reminder.load()
    @State private var photo = NSImage(contentsOf: Reminder.photoURL)
    @ObservedObject var privacy: Privacy
    @State private var privacyOptions = false
    @State private var lockOptions = false
    @State private var screen = NSScreen.main?.frame.size ?? CGSize(width: 1440, height: 900)
    var start: (Reminder, NSImage?) -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 15) {
                Text("Screminder").font(.system(size: 17, weight: .bold))
                Spacer()
                Menu {
                    ForEach(Language.allCases) { language in
                        Button {
                            let old = texts.language
                            texts.language = language
                            reminder.changeLanguage(from: old, to: language)
                        } label: {
                            if texts.language == language { Label(language.name, systemImage: "checkmark") }
                            else { Text(language.name) }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "globe")
                        Text(texts.language.badge).font(.system(size: 11, weight: .semibold))
                    }.foregroundStyle(.secondary)
                }
                .menuStyle(.borderlessButton).fixedSize()
                .help(L("Language")).accessibilityLabel(L("Language"))
                Button { reminder.keepAwake.toggle() } label: {
                    Label(L("Keep awake"), systemImage: reminder.keepAwake ? "sun.max.fill" : "sun.max")
                        .foregroundStyle(reminder.keepAwake ? accent : .primary)
                }
                .accessibilityAddTraits(reminder.keepAwake ? .isSelected : [])
                .help(L("Prevent idle sleep and the screen saver. Try to keep the display on while locked."))
                Button { privacyOptions.toggle() } label: {
                    Label(L("Privacy screen"), systemImage: "eye.slash")
                        .foregroundStyle(privacy.automatic ? accent : .primary)
                }
                .popover(isPresented: $privacyOptions, arrowEdge: .bottom) { privacySettings }
                Button { lockOptions.toggle() } label: {
                    Label(L("Lock screen"), systemImage: reminder.wallpaper ? "lock.fill" : "lock")
                        .foregroundStyle(reminder.wallpaper ? accent : .primary)
                }
                .popover(isPresented: $lockOptions, arrowEdge: .bottom) { lockScreen }
                Button {
                    lockOptions = false
                    NSColorPanel.shared.orderOut(nil)
                    start(reminder, photo)
                } label: {
                    Label(L("Start reminder"), systemImage: "arrow.up.left.and.arrow.down.right")
                        .fontWeight(.semibold).foregroundStyle(.white)
                        .padding(.horizontal, 17).frame(height: 35)
                        .background(accent, in: Capsule())
                }
                .fixedSize()
                .disabled(reminder.text.isEmpty || privacy.active)
                .keyboardShortcut(.return, modifiers: .command)
                .help(L("Show on all displays (⌘ Return). Press Esc or double-click to stop."))
            }
            .font(.system(size: 13, weight: .medium))
            .padding(.leading, 96).padding(.trailing, 22).frame(height: 54)
            Divider()
            HStack(spacing: 0) {
                settings.frame(width: 300)
                Divider()
                gallery
            }
        }
        .frame(width: 930, height: 648)
        .buttonStyle(.plain)
        .background(Color.white)
        .tint(accent)
        .preferredColorScheme(.light)
        .environment(\.locale, Locale(identifier: texts.language.rawValue))
        .sheet(isPresented: $editingShortcuts) { QuickReminderEditor(current: reminder.text) }
        .sheet(isPresented: $managingPhrases) { phraseManager }
        .onChange(of: reminder) { reminder.save() }
        .onChange(of: reminder.keepAwake) { privacy.setKeepAwake(reminder.keepAwake) }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)) { _ in
            if let main = NSScreen.main { screen = main.frame.size }
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(L("Message")).font(heading)
                Spacer()
                Menu {
                    Section(L("My phrases")) {
                        Button(L("Save current message")) {
                            phrases.save(reminder.text)
                        }.disabled(reminder.text.isEmpty || phrases.contains(reminder.text))
                        Button(L("Manage phrases…")) {
                            editingID = nil
                            phraseDraft = ""
                            managingPhrases = true
                        }
                        ForEach(phrases.items) { phrase in
                            Button(phrase.text) { reminder.useCustom(phrase.text) }
                        }
                    }
                    Section(L("Built-in phrases")) {
                        ForEach(Reminder.messages, id: \.self) { text in
                            Button(L(text)) { reminder.useBuiltin(text) }
                        }
                    }
                } label: { Label(L("Presets"), systemImage: "text.badge.plus").foregroundStyle(accent) }
                .menuStyle(.borderlessButton).fixedSize()
            }
            TextEditor(text: Binding(get: { reminder.message }, set: { reminder.useCustom($0) }))
                .font(.system(size: 16)).scrollContentBackground(.hidden)
                .padding(.horizontal, 7).padding(.vertical, 10)
                .frame(height: 92).fieldStyle().padding(.top, 11)
                .accessibilityLabel(L("Reminder text"))
            HStack(spacing: 12) {
                Text(L("Typeface")).font(heading).fixedSize()
                Button { choosingFace.toggle() } label: {
                    HStack(spacing: 8) {
                        Text("Aa").font(Font(reminder.face.font(17))).foregroundStyle(accent)
                        Text(L(reminder.face.rawValue)).font(Font(reminder.face.font(14)))
                            .lineLimit(1).minimumScaleFactor(0.8)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.up.chevron.down").font(.caption.bold()).foregroundStyle(accent)
                    }.padding(.horizontal, 10).frame(height: 34).fieldStyle().contentShape(Rectangle())
                }
                .accessibilityLabel(L("Typeface")).accessibilityValue(L(reminder.face.rawValue))
                .popover(isPresented: $choosingFace, arrowEdge: .bottom) {
                    VStack(spacing: 3) {
                        ForEach(Face.allCases, id: \.self) { face in
                            Button {
                                reminder.face = face
                                choosingFace = false
                            } label: {
                                HStack {
                                    Text("Aa").font(Font(face.font(19))).frame(width: 34)
                                    Text(L(face.rawValue)).font(Font(face.font(14)))
                                    Spacer()
                                    if face == reminder.face { Image(systemName: "checkmark") }
                                }
                                .padding(.horizontal, 10).frame(height: 34)
                                .foregroundStyle(face == reminder.face ? accent : .primary)
                                .background(accent.opacity(face == reminder.face ? 0.1 : 0), in: .rect(cornerRadius: 7))
                                .contentShape(Rectangle())
                            }.buttonStyle(.plain)
                        }
                    }.padding(8).frame(width: 210)
                }
            }.padding(.top, 18)

            HStack {
                Text(L("Text size")).font(heading)
                Spacer()
                Text(String(format: L("%d pt"), reminder.size)).monospacedDigit()
                    .frame(width: 62, height: 27).fieldStyle()
                Stepper(L("Text size"), value: $reminder.size, in: 12...320).labelsHidden()
            }.padding(.top, 16)
            Slider(value: Binding(get: { Double(reminder.size) }, set: { reminder.size = Int($0) }),
                   in: 12...320)
                .accessibilityLabel(L("Text size")).padding(.top, 7)
            Text(L("Text color")).font(heading).padding(.top, 15)
            HStack(spacing: 0) {
                ForEach(Reminder.colors, id: \.self) { value in
                    Button { reminder.ink = value } label: {
                        Circle().fill(Color(nsColor: NSColor(rgb: value))).frame(width: 23, height: 23)
                            .overlay(Circle().strokeBorder(lineColor))
                            .overlay(Circle().stroke(accent, lineWidth: reminder.ink == value ? 2 : 0).padding(-3))
                    }
                    .accessibilityLabel(String(format: L("Text color #%06X"), value))
                    Spacer(minLength: 0)
                }
                ColorPicker(L("Custom text color"), selection: colorBinding(\.ink), supportsOpacity: false)
                    .labelsHidden().fixedSize()
            }.padding(.top, 13).padding(.horizontal, 3)
            Divider().padding(.vertical, 12)
            widgetRow(L("Calendar"), "calendar", $reminder.layout.calendar, $reminder.layout.calendarPosition, $reminder.layout.calendarSize,
                      $reminder.layout.calendarClear)
            widgetRow(L("Clock"), "clock", $reminder.layout.clock, $reminder.layout.clockPosition, $reminder.layout.clockSize,
                      $reminder.layout.clockClear)
                .padding(.top, 10)
            Spacer(minLength: 8)
            Divider()
            Button { editingShortcuts = true } label: {
                HStack(spacing: 8) {
                    Image(systemName: "menubar.rectangle").foregroundStyle(accent)
                    Text(L("Menu bar reminders")).font(heading).lineLimit(1).minimumScaleFactor(0.82)
                    Spacer()
                    Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.secondary)
                }.frame(height: 32).contentShape(Rectangle())
            }.padding(.top, 6)
        }.padding(24)
    }

    private func widgetRow(_ title: String, _ icon: String, _ enabled: Binding<Bool>,
                           _ position: Binding<Placement>, _ percent: Binding<Int>,
                           _ clear: Binding<Bool>) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 6) {
                Image(systemName: icon).foregroundStyle(accent).frame(width: 18)
                Text(title).font(heading)
                Spacer(minLength: 0)
                Menu {
                    ForEach(Placement.allCases, id: \.self) { place in
                        Button { position.wrappedValue = place } label: {
                            if position.wrappedValue == place { Label(L(place.rawValue), systemImage: "checkmark") }
                            else { Text(L(place.rawValue)) }
                        }
                    }
                } label: {
                    Text(L(position.wrappedValue.rawValue)).font(.system(size: 12)).lineLimit(1)
                }.menuStyle(.borderlessButton).fixedSize().disabled(!enabled.wrappedValue)
                Toggle(title, isOn: enabled).labelsHidden().toggleStyle(.switch).controlSize(.small)
            }.frame(height: 24)
            if enabled.wrappedValue {
                HStack(spacing: 10) {
                    Slider(value: Binding(get: { Double(percent.wrappedValue) },
                                          set: { percent.wrappedValue = Int($0.rounded()) }),
                           in: 50...150, step: 5)
                        .controlSize(.small).accessibilityLabel(title + " · " + L("Size"))
                    Text("\(percent.wrappedValue)%").font(.system(size: 12).monospacedDigit())
                        .frame(width: 46, height: 20).fieldStyle()
                }.padding(.leading, 24)
                Toggle(L("Transparent background"), isOn: clear)
                    .toggleStyle(.checkbox).controlSize(.small)
                    .accessibilityLabel(title + " · " + L("Transparent background"))
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 24)
            }
        }
    }

    private var gallery: some View {
        VStack(alignment: .leading, spacing: 0) {
            let picture = reminder.image(size: screen, photo: photo)
            Image(nsImage: picture)
                .resizable().aspectRatio(screen, contentMode: .fit)
                .overlay { WidgetLayer(settings: reminder.layout, language: texts.language, image: picture) }
                .clipShape(.rect(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(.black.opacity(0.05)))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel(L("Preview on the main display"))
            .help(L("Full screen on every display. Press Esc or double-click to stop."))
            HStack(spacing: 17) {
                Text(L("Background")).font(heading)
                Spacer()
                ColorPicker(L("Color"), selection: colorBinding(\.fill), supportsOpacity: false)
                    .fixedSize()
                Button(action: choosePhoto) { Label(L("Photo…"), systemImage: "photo") }
            }
            .font(.system(size: 13, weight: .medium)).padding(.top, 21).padding(.bottom, 13)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 6), spacing: 12) {
                ForEach(Backdrop.allCases.dropLast(2), id: \.self) { style in
                    let tile = Reminder(background: style)
                    Button {
                        reminder.background = style
                        reminder.ink = style.ink
                    } label: {
                        let shape = RoundedRectangle(cornerRadius: 8)
                        Image(nsImage: tile.image(size: CGSize(width: 180, height: 108), showText: false))
                            .resizable().frame(height: 49).clipShape(shape)
                            .overlay(shape.strokeBorder(.black.opacity(0.09)))
                            .overlay {
                                if style == reminder.background {
                                    RoundedRectangle(cornerRadius: 11).stroke(accent, lineWidth: 2.5).padding(-3)
                                }
                            }
                    }
                    .accessibilityLabel(L(style.rawValue)).help(L(style.rawValue))
                }
            }
            HStack {
                Spacer()
                Link("© Github@leyuwei", destination: URL(string: "https://github.com/leyuwei")!)
                    .font(.system(size: 11)).foregroundStyle(.secondary)
                    .help(L("Open developer’s GitHub profile"))
            }.padding(.top, 14)
        }.padding(25).background(Color(nsColor: NSColor(rgb: 0xf7f7fa)))
    }

    private func messageOption(_ option: PrivacyMessage) -> some View {
        Button { privacy.message = option } label: {
            if privacy.message == option { Label(option.title, systemImage: "checkmark") }
            else { Text(option.title) }
        }
    }

    private var privacyMessage: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(L("Privacy screen message")).font(heading)
            let pinned = QuickReminder.load()
            Menu {
                messageOption(.last)
                messageOption(.editor)
                Section(L("Menu bar reminders")) {
                    ForEach(pinned.indices, id: \.self) { index in
                        messageOption(.fixed(pinned[index]))
                    }
                }
                if !phrases.items.isEmpty {
                    Section(L("My phrases")) {
                        ForEach(phrases.items) { messageOption(.fixed(.custom($0.text))) }
                    }
                }
                Section(L("Built-in phrases")) {
                    ForEach(Reminder.messages, id: \.self) { messageOption(.fixed(.builtin($0))) }
                }
            } label: {
                Text(privacy.message.title).lineLimit(1)
            }.menuStyle(.borderedButton).accessibilityLabel(L("Privacy screen message"))
            if privacy.message == .last || privacy.message == .editor {
                Text(privacy.message.text(editor: reminder.text, last: privacy.lastMessage))
                    .foregroundStyle(.secondary).lineLimit(2).font(.callout)
            }
        }
    }

    private var privacySettings: some View {
        ViewThatFits(in: .vertical) {
            privacyContent.fixedSize(horizontal: false, vertical: true)
            ScrollView { privacyContent }.frame(height: max(280, min(520, screen.height - 200)))
        }.frame(width: 374)
    }

    private var privacyContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            privacyMessage
            Divider()
            Toggle(L("Auto-hide during remote access"), isOn: $privacy.automatic)
                .toggleStyle(.switch).font(.headline)
            if privacy.automatic {
                Toggle(L("Keep showing the reminder after disconnecting"), isOn: $privacy.keepAfterDisconnect)
                HStack {
                    Circle().fill(privacy.connected ? Color.green : Color.secondary).frame(width: 8, height: 8)
                    Text(privacy.connected ? L("Remote session detected") : L("Waiting for remote access"))
                    if let host = privacy.detectedHost { Text(host.name).foregroundStyle(accent).lineLimit(1) }
                }
                if privacy.dismissed { Text(L("Cover paused for this session")).foregroundStyle(.secondary) }
            }
            Text(L("While open, Screminder checks incoming VNC/RDP connections and traffic from common remote tools. Detection may be inaccurate."))
            Menu {
                Button(L("Add an app…")) {
                    let panel = NSOpenPanel()
                    panel.directoryURL = URL(fileURLWithPath: "/Applications")
                    panel.allowedContentTypes = [.applicationBundle]
                    guard panel.runModal() == .OK, let url = panel.url else { return }
                    let path = url.resolvingSymlinksInPath().path
                    if !privacy.additionalApps.contains(path) { privacy.additionalApps.append(path) }
                }
                if !privacy.additionalApps.isEmpty {
                    Section(L("Remove from detection")) {
                        ForEach(privacy.additionalApps, id: \.self) { path in
                            Button(URL(fileURLWithPath: path).lastPathComponent) {
                                privacy.additionalApps.removeAll { $0 == path }
                            }
                        }
                    }
                }
            } label: {
                Label(L("Additional remote apps"), systemImage: "plus.app")
            }.menuStyle(.borderlessButton).fixedSize()
            Divider()
            Text(L("Displays to cover")).font(heading)
            ForEach(NSScreen.screens, id: \.identifierString) { display in
                Toggle(display.localizedName, isOn: Binding(get: {
                    !privacy.excluded.contains(display.identifierString)
                }, set: { on in
                    if on { privacy.excluded.remove(display.identifierString) }
                    else { privacy.excluded.insert(display.identifierString) }
                }))
            }
            Divider()
            Text(L("Mirrored viewers may see the cover too. Clicks pass through. This does not lock your Mac."))
            Text(L("Press ⌃⇧⌘P to close")).fontWeight(.semibold)
            if privacy.powerFailed { Text(L("Couldn’t keep the display awake")).foregroundStyle(.red) }
            if privacy.unavailable { Text(L("Check detection or shortcut availability.")).foregroundStyle(.red) }
            Button(privacy.active ? L("Exit privacy screen") : L("Cover now")) {
                let closing = privacy.active
                privacyOptions = false
                DispatchQueue.main.async {
                    if closing { privacy.stop() } else { privacy.show(manually: true) }
                }
            }.buttonStyle(.borderedProminent).disabled(privacy.displays.isEmpty)
        }.frame(width: 330, alignment: .leading).fixedSize(horizontal: false, vertical: true).padding(20)
    }

    private var lockScreen: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text(L("Lock screen")).font(.headline)
            Text(L("With Keep awake on, Screminder keeps requesting power for the Mac and display after a remote disconnect. macOS can still dim or turn off a locked display."))
            Toggle(L("Use reminder as wallpaper while active"), isOn: $reminder.wallpaper)
            Text(L("On Macs that show the desktop wallpaper when locked, the reminder appears behind the clock and sign-in controls. Anyone can read it."))
            Text(L("Screminder restores the previous image when you stop. Dynamic wallpapers and slideshows may need to be selected again."))
            Divider()
            Text(L("For a persistent text message, paste your reminder into “Show message when locked” in System Settings."))
            Button(L("Copy message and open Lock Screen settings")) {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(reminder.text, forType: .string)
                NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Lock-Screen-Settings.extension")!)
                lockOptions = false
            }.buttonStyle(.bordered).disabled(reminder.text.isEmpty)
                .fixedSize(horizontal: false, vertical: true)
        }.frame(width: 340, alignment: .leading).fixedSize(horizontal: false, vertical: true).padding(20)
    }

    private var phraseManager: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(L("My phrases")).font(.system(size: 20, weight: .bold))
                Spacer()
                Button(L("Done")) { managingPhrases = false }
                    .keyboardShortcut(.cancelAction).buttonStyle(.bordered)
            }
            Text(L("Save phrases in any language. They stay exactly as you write them."))
                .foregroundStyle(.secondary).font(.system(size: 13))
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    if phrases.items.isEmpty {
                        Text(L("No saved phrases yet. Add your first phrase below."))
                            .foregroundStyle(.secondary).padding(.vertical, 32).frame(maxWidth: .infinity)
                    }
                    ForEach(phrases.items) { phrase in
                        HStack(alignment: .top, spacing: 12) {
                            Button {
                                reminder.useCustom(phrase.text)
                                managingPhrases = false
                            } label: {
                                Text(phrase.text).multilineTextAlignment(.leading).lineLimit(3)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }.help(L("Use phrase"))
                            Button {
                                editingID = phrase.id
                                phraseDraft = phrase.text
                            } label: { Image(systemName: "pencil") }
                                .help(L("Edit phrase")).accessibilityLabel(L("Edit phrase"))
                            Button {
                                phrases.remove(phrase.id)
                                if editingID == phrase.id { editingID = nil; phraseDraft = "" }
                            } label: { Image(systemName: "trash").foregroundStyle(.secondary) }
                                .help(L("Delete phrase")).accessibilityLabel(L("Delete phrase"))
                        }.padding(.vertical, 12)
                        Divider()
                    }
                }
            }.frame(height: 190)
            Text(L(editingID == nil ? "New phrase" : "Edit phrase")).font(heading)
            TextEditor(text: $phraseDraft).font(.system(size: 15))
                .scrollContentBackground(.hidden).padding(8).frame(height: 80).fieldStyle()
                .accessibilityLabel(L("Phrase text"))
            HStack {
                if phrases.contains(phraseDraft, except: editingID) {
                    Text(L("This phrase is already saved.")).font(.system(size: 12)).foregroundStyle(.secondary)
                }
                Spacer()
                if editingID != nil {
                    Button(L("Cancel edit")) { editingID = nil; phraseDraft = "" }.buttonStyle(.bordered)
                }
                Button(L(editingID == nil ? "Add phrase" : "Save changes")) {
                    if phrases.save(phraseDraft, id: editingID) { editingID = nil; phraseDraft = "" }
                }.buttonStyle(.borderedProminent)
                    .disabled(phraseDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                              || phrases.contains(phraseDraft, except: editingID))
                    .keyboardShortcut(.return, modifiers: .command)
            }
        }.padding(24).frame(width: 480)
            .environment(\.locale, Locale(identifier: texts.language.rawValue))
    }

    private func colorBinding(_ path: WritableKeyPath<Reminder, Int>) -> Binding<Color> {
        Binding(get: { Color(nsColor: NSColor(rgb: reminder[keyPath: path])) }, set: { color in
            reminder[keyPath: path] = NSColor(color).rgb
            if path == \Reminder.fill { reminder.background = .color }
        })
    }

    private func choosePhoto() {
        let panel = NSOpenPanel()
        panel.title = L("Choose a background photo")
        panel.prompt = L("Choose")
        panel.allowedContentTypes = [.image]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
                  let thumb = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                    kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: 5120,
                    kCGImageSourceCreateThumbnailWithTransform: true
                  ] as CFDictionary),
                  let data = NSBitmapImageRep(cgImage: thumb).representation(using: .jpeg, properties: [.compressionFactor: 0.94])
            else { throw CocoaError(.fileReadCorruptFile) }
            try FileManager.default.createDirectory(at: Reminder.folder, withIntermediateDirectories: true)
            try data.write(to: Reminder.photoURL, options: .atomic)
            photo = NSImage(data: data)
            reminder.background = .photo
        } catch {
            let alert = NSAlert()
            alert.messageText = L("Couldn’t load the photo")
            alert.informativeText = L("Choose a readable image file and try again.")
            alert.addButton(withTitle: L("OK"))
            alert.runModal()
        }
    }
}

private extension View {
    func fieldStyle() -> some View {
        background(Color(nsColor: NSColor(rgb: 0xfafafc)), in: .rect(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(lineColor).allowsHitTesting(false))
    }
}
