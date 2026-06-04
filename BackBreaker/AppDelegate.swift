import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    static weak var shared: AppDelegate?

    func applicationDidFinishLaunching(_ notification: Notification) {
        Self.shared = self
        configureMainWindow()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        configureMainWindow()
    }

    func showMainWindow() {
        guard let window = NSApp.windows.first(where: { !($0 is ReminderWindow) }) else {
            return
        }

        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func hideMainWindow() {
        NSApp.windows
            .filter { !($0 is ReminderWindow) }
            .forEach { $0.orderOut(nil) }
    }

    private func configureMainWindow() {
        guard let window = NSApp.windows.first(where: { !($0 is ReminderWindow) }) else {
            return
        }

        window.delegate = self
        window.setContentSize(NSSize(width: 400, height: 500))
        window.minSize = NSSize(width: 400, height: 500)
        window.maxSize = NSSize(width: 400, height: 500)
        window.styleMask.remove(.resizable)
        window.title = "BackBreaker"
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        sender.orderOut(nil)
        return false
    }
}
