import SwiftUI

@main
struct K_Tech_Input_GuardApp: App {
    @StateObject private var settings = AppSettings.shared
    @StateObject private var lock = InputLockService.shared

    var body: some Scene {
        MenuBarExtra {
            MenuBarRoot(settings: settings, lock: lock)
        } label: {
            MenuBarLabel(isLocked: lock.isLocked)
        }
        .menuBarExtraStyle(.menu)

        Window(L10n.t("help.window_title"), id: "help") {
            HelpView()
                .environmentObject(settings)
        }
        .defaultSize(width: 440, height: 320)

        Window(L10n.t("about.window_title"), id: "about") {
            AboutView()
                .environmentObject(settings)
        }
        .defaultSize(width: 360, height: 260)
    }
}

private struct MenuBarLabel: View {
    let isLocked: Bool

    var body: some View {
        Image(systemName: isLocked ? "lock.fill" : "keyboard")
            .accessibilityLabel(L10n.t("accessibility.menu_label"))
    }
}

private struct MenuBarRoot: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var lock: InputLockService
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Group {
            if lock.isLocked {
                Button(L10n.t("menu.unlock")) {
                    Task { @MainActor in
                        _ = lock.setLocked(false)
                    }
                }
            } else {
                Button(L10n.t("menu.lock")) {
                    Task { @MainActor in
                        if !lock.setLocked(true) {
                            lock.requestAccessibilityPrompt()
                        }
                    }
                }
            }

            Divider()

            Button(L10n.t("menu.help")) {
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: "help")
            }

            Picker(L10n.t("menu.language"), selection: $settings.language) {
                Text("日本語").tag("ja")
                Text("English").tag("en")
            }

            Toggle(L10n.t("menu.login_item"), isOn: $settings.launchAtLogin)

            Button(L10n.t("menu.check_updates")) {
                Task { await checkUpdates() }
            }

            Button(L10n.t("menu.about")) {
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: "about")
            }

            Divider()

            Button(L10n.t("menu.quit")) {
                if lock.isLocked {
                    let alert = NSAlert()
                    alert.messageText = L10n.t("menu.quit_locked")
                    alert.runModal()
                    return
                }
                NSApplication.shared.terminate(nil)
            }
        }
        .id(settings.language)
        .onAppear {
            if settings.launchAtLogin != LoginItemService.isEnabled() {
                try? LoginItemService.setEnabled(settings.launchAtLogin)
            }
        }
    }

    @MainActor
    private func checkUpdates() async {
        let alert = NSAlert()
        switch await UpdateChecker.check() {
        case .updateAvailable(let result):
            alert.messageText = L10n.t("update.title")
            alert.informativeText = L10n.t("update.message", result.latestTag)
            alert.addButton(withTitle: L10n.t("update.open"))
            alert.addButton(withTitle: L10n.t("update.cancel"))
            if alert.runModal() == .alertFirstButtonReturn {
                NSWorkspace.shared.open(result.url)
            }
        case .upToDate:
            alert.messageText = L10n.t("update.none")
            alert.informativeText = ""
            alert.runModal()
        case .failed:
            alert.messageText = L10n.t("update.fail")
            alert.informativeText = ""
            alert.runModal()
        }
    }
}