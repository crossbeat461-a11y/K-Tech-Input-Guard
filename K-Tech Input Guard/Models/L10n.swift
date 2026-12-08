import Foundation

enum L10n {
    static var language = "ja"

    private static var bundle: Bundle {
        guard let path = Bundle.main.path(forResource: language, ofType: "lproj"),
              let localized = Bundle(path: path) else {
            return .main
        }
        return localized
    }

    static func t(_ key: String, _ args: CVarArg...) -> String {
        let format = bundle.localizedString(forKey: key, value: key, table: nil)
        if args.isEmpty { return format }
        return String(format: format, locale: Locale(identifier: language == "ja" ? "ja_JP" : "en_US"), arguments: args)
    }
}