import AppKit
import SwiftUI

final class ReminderWindow: NonClosableWindow {
    init(viewModel: TimerViewModel) {
        let screenFrame = NSScreen.main?.frame ?? .zero
        let hostingController = NSHostingController(rootView: ReminderView(viewModel: viewModel))

        super.init(
            contentRect: screenFrame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        contentViewController = hostingController
        level = .screenSaver
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        isReleasedWhenClosed = false
        isMovable = false
        isOpaque = true
        backgroundColor = .black
    }

    func showReminderWindow() {
        setFrame(NSScreen.main?.frame ?? frame, display: true)
        makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func closeReminderWindow() {
        orderOut(nil)
        close()
    }
}

class NonClosableWindow: NSWindow {
    override var canBecomeKey: Bool {
        true
    }

    override var canBecomeMain: Bool {
        true
    }

    override func close() {
        if isUserDrivenClose {
            return
        }
        super.close()
    }

    override func keyDown(with event: NSEvent) {
        let isEscape = event.keyCode == 53
        let isCommandW = event.modifierFlags.contains(.command) && event.charactersIgnoringModifiers?.lowercased() == "w"

        if isEscape || isCommandW {
            return
        }

        super.keyDown(with: event)
    }

    override func mouseDown(with event: NSEvent) {
        // 背景点击不触发关闭，按钮点击由 SwiftUI 自己处理。
        super.mouseDown(with: event)
    }

    private var isUserDrivenClose: Bool {
        let currentEvent = NSApp.currentEvent
        let isKeyboardClose = currentEvent?.type == .keyDown
        let isMouseClose = currentEvent?.type == .leftMouseDown
        return isKeyboardClose || isMouseClose
    }
}
