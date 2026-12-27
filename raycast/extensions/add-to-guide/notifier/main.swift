// Shows Add to Guide's notifications and questions with its own icon.
//
// notify <title> <subtitle> <body>               Sends a notification. Exits 0 if it was sent, 1 if not.
// ask <seconds> <guide> <source> <type> <question> <option>...
//                                                Asks a question and prints the chosen option.
//                                                Unless <guide> is empty, the header says the source is being
//                                                added to it, and a button prints "Choose a different guide".
//                                                Unless <type> is empty, it labels an extra button that opens
//                                                a text box. The typed text is printed as "Typed: <text>".
//                                                Exits 0 if answered, 1 if it failed, 2 if time ran out.
// (no arguments)                                 macOS opened the app because a notification was clicked,
//                                                so show the full message.

import AppKit
import UserNotifications

struct Question {
    static let changeGuide = "Choose a different guide"

    let guide: String
    let source: String
    let text: String

    var header: String { guide.isEmpty ? "Add to Guide" : "Adding to \(guide)" }
    var detail: String { guide.isEmpty ? text : source }
}

final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()
    private var openDialogs = 0

    func applicationWillFinishLaunching(_ notification: Notification) {
        // Must be set before launch finishes, or the click that opened the app is missed.
        center.delegate = self
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let args = CommandLine.arguments
        if args.count == 5, args[1] == "notify" {
            send(title: args[2], subtitle: args[3], body: args[4])
        } else if args.count >= 8, args[1] == "ask", let seconds = Double(args[2]) {
            let question = Question(guide: args[3], source: args[4], text: args[6])
            onMain { self.ask(question, options: Array(args[7...]), typeLabel: args[5], seconds: seconds) }
        } else if args.count > 1 {
            fail("usage: notifier notify <title> <subtitle> <body> | ask <seconds> <guide> <source> <type> <question> <option>...")
        } else {
            // Opened by hand, so there's no click to wait for.
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                if self.openDialogs == 0 { NSApp.terminate(nil) }
            }
        }
    }

    /// Unlike DispatchQueue.main, this still runs while another dialog is open.
    private func onMain(_ action: @escaping () -> Void) {
        RunLoop.main.perform(inModes: [.common], block: action)
        CFRunLoopWakeUp(CFRunLoopGetMain())
    }

    private func send(title: String, subtitle: String, body: String) {
        // The first run waits for the user to allow notifications. Don't hold up the guide skill forever.
        DispatchQueue.main.asyncAfter(deadline: .now() + 30) {
            self.fail("Timed out waiting for permission to send notifications.")
        }
        center.requestAuthorization(options: [.alert]) { granted, error in
            guard granted else {
                self.fail(error?.localizedDescription ?? "Notifications are turned off for Add to Guide Notifications.")
            }
            let content = UNMutableNotificationContent()
            content.title = title
            content.subtitle = subtitle
            content.body = body
            let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
            self.center.add(request) { error in
                if let error { self.fail(error.localizedDescription) }
                // Stay open briefly so macOS can ask willPresent below.
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) { exit(0) }
            }
        }
    }

    private func ask(_ question: Question, options: [String], typeLabel: String, seconds: Double) {
        openDialogs += 1
        let timer = Timer(timeInterval: seconds, repeats: false) { _ in exit(2) }
        RunLoop.main.add(timer, forMode: .common)

        while true {
            let choice = choose(options, typeLabel: typeLabel, for: question)
            if options.indices.contains(choice) {
                print(options[choice])
                exit(0)
            }
            if choice == Self.changeGuideTag {
                print(Question.changeGuide)
                exit(0)
            }
            guard choice == Self.typeTag else { fail("The dialog closed without an answer.") }
            if let text = askForText(question) {
                print("Typed: \(text)")
                exit(0)
            }
        }
    }

    private static let typeTag = 1000
    private static let changeGuideTag = 1001

    /// Returns the index of the chosen option, or one of the tags above.
    /// This is a custom window because NSAlert moves buttons around and widens itself when there are many.
    private func choose(_ options: [String], typeLabel: String, for question: Question) -> Int {
        let header = label(question.header, bold: true)
        let detail = label(question.detail)
        var views: [NSView] = [header, detail]
        var gaps: [(NSView, CGFloat)] = [(header, 12), (detail, 14)]
        if !question.guide.isEmpty {
            let changeGuide = choiceButton(Question.changeGuide, tag: Self.changeGuideTag)
            changeGuide.image = NSImage(systemSymbolName: "chevron.left", accessibilityDescription: nil)
            changeGuide.imagePosition = .imageLeading
            changeGuide.imageHugsTitle = true
            views += [changeGuide, label(question.text, bold: true)]
            gaps.append((changeGuide, 18))
        }
        views += options.enumerated().map { choiceButton($1, tag: $0) }
        if !typeLabel.isEmpty {
            gaps.append((views[views.count - 1], 18))
            views.append(choiceButton(typeLabel, tag: Self.typeTag))
        }

        // As wide as the longest button or the header, but a very long header wraps.
        let buttonWidth = views.compactMap { ($0 as? NSButton)?.fittingSize.width }.max() ?? 0
        let width = ceil(max(230, buttonWidth, min(header.fittingSize.width, 300)))
        for view in views {
            (view as? NSTextField)?.preferredMaxLayoutWidth = width
            view.widthAnchor.constraint(equalToConstant: width).isActive = true
        }
        let column = NSStackView(views: views)
        column.orientation = .vertical
        column.spacing = 6
        gaps.forEach { column.setCustomSpacing($1, after: $0) }

        let icon = NSImageView(image: NSApp.applicationIconImage)
        let background = NSVisualEffectView()
        background.material = .popover
        background.state = .active
        for view in [icon, column] {
            view.translatesAutoresizingMaskIntoConstraints = false
            background.addSubview(view)
        }
        let margin: CGFloat = 20
        // macOS icons have empty space around them. Shift it out so the visible edge lines up with the text.
        let iconPadding: CGFloat = 6
        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 64),
            icon.heightAnchor.constraint(equalToConstant: 64),
            icon.topAnchor.constraint(equalTo: background.topAnchor, constant: margin - iconPadding),
            icon.leadingAnchor.constraint(equalTo: background.leadingAnchor, constant: margin - iconPadding),
            column.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 12),
            column.leadingAnchor.constraint(equalTo: background.leadingAnchor, constant: margin),
            column.trailingAnchor.constraint(equalTo: background.trailingAnchor, constant: -margin),
            column.bottomAnchor.constraint(equalTo: background.bottomAnchor, constant: -margin),
        ])

        // No close button, so the only way out is to answer.
        let panel = NSPanel(contentRect: .zero, styleMask: [.titled, .fullSizeContentView], backing: .buffered, defer: false)
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.hidesOnDeactivate = false
        panel.contentView = background
        panel.setContentSize(background.fittingSize)
        panel.center()
        keepOnTop(panel)

        NSApp.activate(ignoringOtherApps: true)
        let choice = NSApp.runModal(for: panel).rawValue
        panel.orderOut(nil)
        return choice
    }

    private func label(_ text: String, bold: Bool = false) -> NSTextField {
        let label = NSTextField(wrappingLabelWithString: text)
        label.isSelectable = false
        if bold { label.font = .boldSystemFont(ofSize: NSFont.systemFontSize) }
        return label
    }

    private func choiceButton(_ title: String, tag: Int) -> NSButton {
        let button = NSButton(title: title, target: self, action: #selector(pick(_:)))
        button.controlSize = .large
        button.tag = tag
        return button
    }

    @objc private func pick(_ button: NSButton) {
        NSApp.stopModal(withCode: NSApplication.ModalResponse(rawValue: button.tag))
    }

    /// Stay visible over other windows and full-screen apps until it's answered.
    private func keepOnTop(_ window: NSWindow) {
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    }

    /// Returns nil if the user goes back or leaves it empty.
    private func askForText(_ question: Question) -> String? {
        addEditMenu()
        let alert = NSAlert()
        alert.messageText = question.header
        alert.informativeText = question.detail
        keepOnTop(alert.window)
        if !question.guide.isEmpty { alert.informativeText += "\n\n\(question.text)" }
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 230, height: 24))
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        alert.addButton(withTitle: "Use This")
        alert.addButton(withTitle: "Back").keyEquivalent = "\u{1b}"
        NSApp.activate(ignoringOtherApps: true)
        guard alert.runModal() == .alertFirstButtonReturn else { return nil }
        let text = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? nil : text
    }

    /// Copy and paste shortcuts only work in a text box if the app has these menu items.
    private func addEditMenu() {
        let edit = NSMenu(title: "Edit")
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        let item = NSMenuItem()
        item.submenu = edit
        let menu = NSMenu()
        menu.addItem(item)
        NSApp.mainMenu = menu
    }

    private func fail(_ message: String) -> Never {
        FileHandle.standardError.write(Data((message + "\n").utf8))
        exit(1)
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let content = response.notification.request.content
        completionHandler()
        onMain { self.showDialog(content) }
    }

    private func showDialog(_ content: UNNotificationContent) {
        openDialogs += 1
        let alert = NSAlert()
        alert.messageText = content.title
        alert.informativeText = "\(content.subtitle)\n\n\(content.body)"
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
        openDialogs -= 1
        if openDialogs == 0 { NSApp.terminate(nil) }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
