import Combine
import Foundation

final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @Published var launchAtLogin: Bool {
        didSet {
            UserDefaults.standard.set(launchAtLogin, forKey: Keys.launchAtLogin)
            try? LoginItemService.setEnabled(launchAtLogin)
        }
    }

    @Published var language: String {
        didSet {
            UserDefaults.standard.set(language, forKey: Keys.language)
            L10n.language = language
        }
    }

    private enum Keys {
        static let launchAtLogin = "launchAtLogin"
        static let language = "language"
    }

    private init() {
        let defaults = UserDefaults.standard
        launchAtLogin = defaults.object(forKey: Keys.launchAtLogin) as? Bool ?? true
        language = defaults.string(forKey: Keys.language) ?? (Locale.preferredLanguages.first?.hasPrefix("ja") == true ? "ja" : "en")
        L10n.language = language
    }
}