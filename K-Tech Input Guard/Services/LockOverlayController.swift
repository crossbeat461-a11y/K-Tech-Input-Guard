import AppKit

final class LockOverlayController {
    static let shared = LockOverlayController()

    private var panel: NSPanel?

    private init() {}

    func show() {
        let text = L10n.t("overlay.message")
        if panel == nil {
            let screen = NSScreen.main ?? NSScreen.screens.first!
            let frame = NSRect(
                x: screen.visibleFrame.midX - 220,
                y: screen.visibleFrame.maxY - 88,
                width: 440,
                height: 56
            )
            let p = NSPanel(
                contentRect: frame,
                styleMask: [.nonactivatingPanel, .borderless],
                backing: .buffered,
                defer: false
            )
            p.level = .floating
            p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
            p.isOpaque = false
            p.backgroundColor = .clear
            p.hasShadow = true
            let label = NSTextField(labelWithString: text)
            label.font = .systemFont(ofSize: 13, weight: .semibold)
            label.textColor = NSColor(calibratedRed: 0.9, green: 0.93, blue: 0.96, alpha: 1)
            label.alignment = .center
            label.frame = NSRect(x: 12, y: 10, width: frame.width - 24, height: 36)
            label.lineBreakMode = .byWordWrapping
            label.maximumNumberOfLines = 2

            let box = NSVisualEffectView(frame: NSRect(origin: .zero, size: frame.size))
            box.material = .hudWindow
            box.state = .active
            box.wantsLayer = true
            box.layer?.cornerRadius = 10
            box.addSubview(label)
            p.contentView = box
            panel = p
        } else if let label = panel?.contentView?.subviews.first as? NSTextField {
            label.stringValue = text
        }
        panel?.orderFrontRegardless()
    }

    func hide() {
        panel?.orderOut(nil)
    }
}