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
            guard language == "ja" || language == "en" else {
                language = oldValue
                return
            }
            UserDefaults.standard.set(language, forKey: Keys.language)
            L10n.language = language
            LockOverlayController.shared.refreshIfVisible()
        }
    }

    private enum Keys {
        static let launchAtLogin = "launchAtLogin"
        static let language = "language"
    }

    private init() {
        let defaults = UserDefaults.standard
        launchAtLogin = defaults.object(forKey: Keys.launchAtLogin) as? Bool ?? true
        if let saved = defaults.string(forKey: Keys.language), saved == "ja" || saved == "en" {
            language = saved
        } else {
            let prefersJa = Locale.preferredLanguages.first?.hasPrefix("ja") == true
            language = prefersJa ? "ja" : "en"
        }
        L10n.language = language
    }
}