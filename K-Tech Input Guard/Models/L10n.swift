import Foundation

enum L10n {
    static var language = "ja"

    static func t(_ key: String, _ args: CVarArg...) -> String {
        let table = language == "en" ? stringsEN : stringsJA
        let format = table[key] ?? key
        if args.isEmpty { return format }
        return String(format: format, arguments: args)
    }

    private static let stringsJA: [String: String] = [
        "menu.lock": "キーボードとトラックパッドをロック（掃除用）",
        "menu.unlock": "ロック解除",
        "menu.help": "ヘルプ",
        "menu.login_item": "ログイン時に起動",
        "menu.check_updates": "更新を確認…",
        "menu.about": "このアプリについて",
        "menu.quit": "終了",
        "menu.quit_locked": "ロック中は先に解除してください",
        "menu.ax_needed": "システム設定でアクセシビリティを許可してください",
        "overlay.message": "掃除モード — 左 Control ＋ 右 Command を0.5秒で解除",
        "help.window_title": "ヘルプ",
        "help.body": "メニューバーの Input Guard から「ロック」を選ぶと、キーボードとトラックパッドの入力を止めます。拭き掃除中に誤入力しにくくします。\n\n解除: 左 Control と 右 Command を同時に約0.5秒押し続ける。メニューからの解除もできます。\n\nアクセシビリティの許可が必要です。すべての入力を保証するものではありません。外部キーボードや一部のショートカットは止まらない場合があります。",
        "about.window_title": "K-Tech Input Guard",
        "about.version": "バージョン %@",
        "about.releases": "更新情報（GitHub Releases）",
        "about.home": "K-Tech Lab",
        "about.issues": "不具合・要望（GitHub Issues）",
        "update.title": "更新があります",
        "update.message": "%@ が公開されています。GitHub Releases を開きますか？",
        "update.none": "お使いのバージョンは最新です。",
        "update.fail": "更新情報を取得できませんでした。",
    ]

    private static let stringsEN: [String: String] = [
        "menu.lock": "Lock keyboard & trackpad (cleaning)",
        "menu.unlock": "Unlock",
        "menu.help": "Help",
        "menu.login_item": "Open at login",
        "menu.check_updates": "Check for updates…",
        "menu.about": "About Input Guard",
        "menu.quit": "Quit",
        "menu.quit_locked": "Unlock before quitting",
        "menu.ax_needed": "Allow Accessibility in System Settings",
        "overlay.message": "Cleaning mode — hold Left Control + Right Command for 0.5s to unlock",
        "help.window_title": "Help",
        "help.body": "Choose Lock from the menu bar to pause keyboard and trackpad input while you clean.\n\nUnlock: hold Left Control and Right Command together for about half a second, or use the menu.\n\nAccessibility permission is required. This does not guarantee blocking every input path.",
        "about.window_title": "K-Tech Input Guard",
        "about.version": "Version %@",
        "about.releases": "Updates on GitHub Releases",
        "about.home": "K-Tech Lab",
        "about.issues": "Issues on GitHub",
        "update.title": "Update available",
        "update.message": "%@ is available. Open GitHub Releases?",
        "update.none": "You are on the latest version.",
        "update.fail": "Could not check for updates.",
    ]
}