import AppKit
import Combine
import Foundation

enum TimerState {
    case idle
    case focusing
    case paused
    case reminding

    var label: String {
        switch self {
        case .idle:
            return "待开始"
        case .focusing:
            return "专注中"
        case .paused:
            return "已暂停"
        case .reminding:
            return "提醒中"
        }
    }
}

@MainActor
final class TimerViewModel: ObservableObject {
    @Published var state: TimerState = .idle
    @Published var remainingFocusSeconds: Int
    @Published var remainingReminderSeconds: Int
    @Published var settings: AppSettings {
        didSet {
            settingsStore.save(settings)
            if state == .idle {
                remainingFocusSeconds = settings.focusDurationSeconds
            }
        }
    }
    @Published var currentTitle = ReminderCopy.randomTitle()
    @Published var currentSubtitle = ReminderCopy.randomSubtitle()

    let focusOptions = [30, 15 * 60, 25 * 60, 30 * 60, 45 * 60, 60 * 60]
    let reminderOptions = [1, 3, 5]

    private let settingsStore: SettingsStore
    private let musicPlayer = ReminderMusicPlayer()
    private var focusTimer: Timer?
    private var reminderTimer: Timer?
    private var reminderWindow: ReminderWindow?

    init(settingsStore: SettingsStore = SettingsStore()) {
        self.settingsStore = settingsStore
        let loadedSettings = settingsStore.load()
        settings = loadedSettings
        remainingFocusSeconds = loadedSettings.focusDurationSeconds
        remainingReminderSeconds = loadedSettings.reminderMinutes * 60
    }

    var formattedFocusTime: String {
        formatClock(remainingFocusSeconds)
    }

    var formattedReminderCountdown: String {
        let minutes = remainingReminderSeconds / 60
        let seconds = remainingReminderSeconds % 60
        return String(format: "%d 分 %02d 秒后自动关闭", minutes, seconds)
    }

    var reminderProgress: Double {
        let totalSeconds = max(settings.reminderMinutes * 60, 1)
        return Double(remainingReminderSeconds) / Double(totalSeconds)
    }

    var settingsDisabled: Bool {
        state == .focusing || state == .reminding
    }

    func startFocus() {
        guard state == .idle else { return }
        remainingFocusSeconds = settings.focusDurationSeconds
        state = .focusing
        startFocusTimer()
    }

    func pauseFocus() {
        guard state == .focusing else { return }
        stopFocusTimer()
        state = .paused
    }

    func resumeFocus() {
        guard state == .paused else { return }
        state = .focusing
        startFocusTimer()
    }

    func reset() {
        stopFocusTimer()
        stopReminderTimer()
        musicPlayer.stop()
        reminderWindow?.closeReminderWindow()
        reminderWindow = nil
        remainingFocusSeconds = settings.focusDurationSeconds
        remainingReminderSeconds = settings.reminderMinutes * 60
        state = .idle
        AppDelegate.shared?.showMainWindow()
    }

    func skipReminder() {
        reset()
    }

    private func startFocusTimer() {
        stopFocusTimer()
        focusTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tickFocus()
            }
        }
        RunLoop.main.add(focusTimer!, forMode: .common)
    }

    private func startReminderTimer() {
        stopReminderTimer()
        reminderTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tickReminder()
            }
        }
        RunLoop.main.add(reminderTimer!, forMode: .common)
    }

    private func tickFocus() {
        guard state == .focusing else { return }

        if remainingFocusSeconds > 1 {
            remainingFocusSeconds -= 1
        } else {
            remainingFocusSeconds = 0
            startReminder()
        }
    }

    private func tickReminder() {
        guard state == .reminding else { return }

        if remainingReminderSeconds > 1 {
            remainingReminderSeconds -= 1
        } else {
            finishReminder()
        }
    }

    private func startReminder() {
        stopFocusTimer()
        state = .reminding
        remainingReminderSeconds = settings.reminderMinutes * 60
        currentTitle = ReminderCopy.randomTitle()
        currentSubtitle = ReminderCopy.randomSubtitle()

        if settings.soundEnabled {
            musicPlayer.play()
        }

        AppDelegate.shared?.hideMainWindow()
        let window = ReminderWindow(viewModel: self)
        reminderWindow = window
        window.showReminderWindow()
        startReminderTimer()
    }

    private func finishReminder() {
        stopReminderTimer()
        musicPlayer.stop()
        reminderWindow?.closeReminderWindow()
        reminderWindow = nil
        remainingFocusSeconds = settings.focusDurationSeconds
        remainingReminderSeconds = settings.reminderMinutes * 60
        state = .idle
        AppDelegate.shared?.showMainWindow()
    }

    private func stopFocusTimer() {
        focusTimer?.invalidate()
        focusTimer = nil
    }

    private func stopReminderTimer() {
        reminderTimer?.invalidate()
        reminderTimer = nil
    }

    private func formatClock(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }

    func focusOptionLabel(_ seconds: Int) -> String {
        if seconds < 60 {
            return "\(seconds)秒"
        }

        return "\(seconds / 60)分"
    }
}
