// Shows Add to Guide's notifications and questions with its own icon.
//
// notify <title> <subtitle> <body>               Sends a notification. Exits 0 if it was sent, 1 if not.
// ask <seconds> <type> <question> <option>...    Asks a question and prints the chosen option.
//                                                Unless <type> is empty, it labels an extra button that opens
//                                                a text box. The typed text is printed as "Typed: <text>".
//                                                Exits 0 if answered, 1 if it failed, 2 if time ran out.
// (no arguments)                                 macOS opened the app because a notification was clicked,
//                                                so show the full message.

import AppKit
import UserNotifications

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
        } else if args.count >= 6, args[1] == "ask", let seconds = Double(args[2]) {
            onMain { self.ask(args[4], options: Array(args[5...]), typeLabel: args[3], seconds: seconds) }
        } else if args.count > 1 {
            fail("usage: notifier notify <title> <subtitle> <body> | ask <seconds> <type> <question> <option>...")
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

    private func ask(_ question: String, options: [String], typeLabel: String, seconds: Double) {
        openDialogs += 1
        let timer = Timer(timeInterval: seconds, repeats: false) { _ in exit(2) }
        RunLoop.main.add(timer, forMode: .common)

        while true {
            let alert = questionAlert(question)
            for option in options + (typeLabel.isEmpty ? [] : [typeLabel]) {
                // No keyboard shortcut, so pressing Return while typing elsewhere can't pick an answer.
                alert.addButton(withTitle: option).keyEquivalent = ""
            }
            let choice = show(alert)
            if options.indices.contains(choice) {
                print(options[choice])
                exit(0)
            }
            guard choice == options.count, !typeLabel.isEmpty else { fail("The dialog closed without an answer.") }
            if let text = askForText(question) {
                print("Typed: \(text)")
                exit(0)
            }
        }
    }

    /// Returns nil if the user goes back or leaves it empty.
    private func askForText(_ question: String) -> String? {
        addEditMenu()
        let alert = questionAlert(question)
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 230, height: 24))
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        alert.addButton(withTitle: "Use This")
        alert.addButton(withTitle: "Back").keyEquivalent = "\u{1b}"
        guard show(alert) == 0 else { return nil }
        let text = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? nil : text
    }

    private func questionAlert(_ question: String) -> NSAlert {
        let alert = NSAlert()
        alert.messageText = "Add to Guide"
        alert.informativeText = question
        // Stay visible over other windows and full-screen apps until it's answered.
        alert.window.level = .floating
        alert.window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        return alert
    }

    /// Returns the index of the clicked button.
    private func show(_ alert: NSAlert) -> Int {
        NSApp.activate(ignoringOtherApps: true)
        return alert.runModal().rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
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
