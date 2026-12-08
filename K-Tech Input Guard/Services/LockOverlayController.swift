import AppKit

/// ロック中は解除キーを画面中央に出す。解除後は確認を出し、OK で閉じる。
final class LockOverlayController: NSObject {
    static let shared = LockOverlayController()

    private enum Mode {
        case locked
        case unlocked
    }

    private var panels: [NSPanel] = []
    private var mode: Mode?

    private override init() {
        super.init()
    }

    func showLocked() {
        mode = .locked
        present()
    }

    func showUnlocked() {
        mode = .unlocked
        present()
    }

    func hide() {
        mode = nil
        closePanels()
    }

    func refreshIfVisible() {
        guard mode != nil else { return }
        present()
    }

    @objc private func dismissUnlocked() {
        hide()
    }

    private func closePanels() {
        for panel in panels {
            panel.orderOut(nil)
        }
        panels.removeAll()
    }

    private func present() {
        guard let mode else { return }
        closePanels()

        let screens = NSScreen.screens
        let targets = screens.isEmpty ? [NSScreen.main].compactMap { $0 } : screens
        for screen in targets {
            let panel = makePanel(mode: mode, screen: screen)
            panels.append(panel)
            if mode == .locked {
                panel.orderFrontRegardless()
            }
        }

        if mode == .unlocked {
            NSApp.activate(ignoringOtherApps: true)
            panels.first?.makeKeyAndOrderFront(nil)
            for panel in panels.dropFirst() {
                panel.orderFrontRegardless()
            }
        }
    }

    private func makePanel(mode: Mode, screen: NSScreen) -> NSPanel {
        let size = NSSize(width: 520, height: mode == .unlocked ? 176 : 128)
        let frame = NSRect(
            x: screen.visibleFrame.midX - size.width / 2,
            y: screen.visibleFrame.midY - size.height / 2,
            width: size.width,
            height: size.height
        )
        let style: NSWindow.StyleMask = mode == .unlocked
            ? [.titled, .fullSizeContentView]
            : [.borderless, .nonactivatingPanel]
        let panel = NSPanel(
            contentRect: frame,
            styleMask: style,
            backing: .buffered,
            defer: false
        )
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true

        let box = NSVisualEffectView(frame: NSRect(origin: .zero, size: size))
        box.material = .hudWindow
        box.state = .active
        box.wantsLayer = true
        box.layer?.cornerRadius = 14

        let message = mode == .locked ? L10n.t("overlay.message") : L10n.t("overlay.unlocked")
        let label = NSTextField(wrappingLabelWithString: message)
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = NSColor(calibratedRed: 0.93, green: 0.95, blue: 0.97, alpha: 1)
        label.alignment = .center
        label.maximumNumberOfLines = 3
        let labelHeight: CGFloat = mode == .unlocked ? 78 : 96
        let labelY: CGFloat = mode == .unlocked ? 78 : 16
        label.frame = NSRect(x: 28, y: labelY, width: size.width - 56, height: labelHeight)
        box.addSubview(label)

        if mode == .unlocked {
            let button = NSButton(title: L10n.t("overlay.ok"), target: self, action: #selector(dismissUnlocked))
            button.bezelStyle = .rounded
            button.keyEquivalent = "\r"
            button.frame = NSRect(x: (size.width - 96) / 2, y: 28, width: 96, height: 32)
            box.addSubview(button)
            panel.initialFirstResponder = button
            if let cell = button.cell as? NSButtonCell {
                panel.defaultButtonCell = cell
            }
        }

        panel.contentView = box
        return panel
    }
}
