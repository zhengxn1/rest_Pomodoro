import Foundation

struct AppSettings: Equatable {
    var focusDurationSeconds: Int
    var reminderMinutes: Int
    var soundEnabled: Bool

    static let defaultValue = AppSettings(
        focusDurationSeconds: 25 * 60,
        reminderMinutes: 3,
        soundEnabled: true
    )
}

final class SettingsStore {
    private enum Key {
        static let focusDurationSeconds = "focusDurationSeconds"
        static let focusMinutes = "focusMinutes"
        static let reminderMinutes = "reminderMinutes"
        static let soundEnabled = "soundEnabled"
    }

    private let defaults: UserDefaults
    private let focusOptions = [30, 15 * 60, 25 * 60, 30 * 60, 45 * 60, 60 * 60]
    private let legacyFocusMinuteOptions = [15, 25, 30, 45, 60]
    private let reminderOptions = [1, 3, 5]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> AppSettings {
        let savedReminder = defaults.integer(forKey: Key.reminderMinutes)
        let hasSoundValue = defaults.object(forKey: Key.soundEnabled) != nil

        return AppSettings(
            focusDurationSeconds: loadFocusDurationSeconds(),
            reminderMinutes: reminderOptions.contains(savedReminder) ? savedReminder : AppSettings.defaultValue.reminderMinutes,
            soundEnabled: hasSoundValue ? defaults.bool(forKey: Key.soundEnabled) : AppSettings.defaultValue.soundEnabled
        )
    }

    func save(_ settings: AppSettings) {
        defaults.set(settings.focusDurationSeconds, forKey: Key.focusDurationSeconds)
        defaults.set(settings.reminderMinutes, forKey: Key.reminderMinutes)
        defaults.set(settings.soundEnabled, forKey: Key.soundEnabled)
    }

    private func loadFocusDurationSeconds() -> Int {
        let savedDuration = defaults.integer(forKey: Key.focusDurationSeconds)
        if focusOptions.contains(savedDuration) {
            return savedDuration
        }

        let legacyMinutes = defaults.integer(forKey: Key.focusMinutes)
        if legacyFocusMinuteOptions.contains(legacyMinutes) {
            return legacyMinutes * 60
        }

        return AppSettings.defaultValue.focusDurationSeconds
    }
}
