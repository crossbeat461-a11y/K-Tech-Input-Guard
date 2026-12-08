import AppKit
import ApplicationServices
import Combine

/// 掃除用にキーボードとトラックパッド入力を止める。解除は左 Control + 右 Command を0.5秒。
final class InputLockService: ObservableObject {
    static let shared = InputLockService()

    private static let leftControlKeyCode: CGKeyCode = 59
    private static let rightCommandKeyCode: CGKeyCode = 54
    private static let deviceLeftControlMask: UInt64 = 0x0000_0001
    private static let deviceRightCommandMask: UInt64 = 0x0000_0010
    private static let unlockHold: TimeInterval = 0.5

    @Published private(set) var isLocked = false
    @Published private(set) var tapActive = false

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var leftControlDown = false
    private var rightCommandDown = false
    private var unlockHoldStart: Date?
    private var unlockTimer: Timer?

    private init() {}

    deinit {
        tearDownTap()
    }

    func requestAccessibilityPrompt() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let opts = [key: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(opts)
    }

    var isAccessibilityTrusted: Bool {
        AXIsProcessTrusted()
    }

    @MainActor
    func setLocked(_ locked: Bool) -> Bool {
        if locked {
            if !isAccessibilityTrusted {
                requestAccessibilityPrompt()
                return false
            }
            guard installTap() else { return false }
            isLocked = true
            resetUnlockState()
            LockOverlayController.shared.showLocked()
            return true
        }
        isLocked = false
        resetUnlockState()
        tearDownTap()
        LockOverlayController.shared.showUnlocked()
        return true
    }

    @MainActor
    private func unlockFromHotkey() {
        isLocked = false
        resetUnlockState()
        tearDownTap()
        LockOverlayController.shared.showUnlocked()
    }

    private func resetUnlockState() {
        leftControlDown = false
        rightCommandDown = false
        unlockHoldStart = nil
        unlockTimer?.invalidate()
        unlockTimer = nil
    }

    private func installTap() -> Bool {
        if eventTap != nil {
            tapActive = true
            return true
        }

        let mask: CGEventMask =
            (1 << CGEventType.keyDown.rawValue)
            | (1 << CGEventType.keyUp.rawValue)
            | (1 << CGEventType.flagsChanged.rawValue)
            | (1 << CGEventType.leftMouseDown.rawValue)
            | (1 << CGEventType.leftMouseUp.rawValue)
            | (1 << CGEventType.rightMouseDown.rawValue)
            | (1 << CGEventType.rightMouseUp.rawValue)
            | (1 << CGEventType.otherMouseDown.rawValue)
            | (1 << CGEventType.otherMouseUp.rawValue)
            | (1 << CGEventType.scrollWheel.rawValue)
            | (1 << CGEventType.mouseMoved.rawValue)
            | (1 << CGEventType.leftMouseDragged.rawValue)
            | (1 << CGEventType.rightMouseDragged.rawValue)
            | (1 << CGEventType.otherMouseDragged.rawValue)
            | (1 << CGEventType.tabletPointer.rawValue)
            | (1 << CGEventType.tabletProximity.rawValue)

        let refcon = Unmanaged.passUnretained(self).toOpaque()
        guard let tap = CGEvent.tapCreate(
            tap: .cghidEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: InputLockService.eventCallback,
            userInfo: refcon
        ) else {
            tapActive = false
            return false
        }

        eventTap = tap
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        if let source = runLoopSource {
            CFRunLoopAddSource(CFRunLoopGetCurrent(), source, .commonModes)
        }
        CGEvent.tapEnable(tap: tap, enable: true)
        tapActive = true
        return true
    }

    private func tearDownTap() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes)
        }
        runLoopSource = nil
        eventTap = nil
        tapActive = false
    }

    private static let eventCallback: CGEventTapCallBack = { _, type, event, userInfo in
        guard let userInfo else { return Unmanaged.passUnretained(event) }
        let service = Unmanaged<InputLockService>.fromOpaque(userInfo).takeUnretainedValue()
        return service.handleEvent(type: type, event: event)
    }

    private func handleEvent(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return Unmanaged.passUnretained(event)
        }

        guard isLocked else {
            return Unmanaged.passUnretained(event)
        }

        if type == .keyDown || type == .keyUp || type == .flagsChanged {
            let code = CGKeyCode(event.getIntegerValueField(.keyboardEventKeycode))
            if type == .flagsChanged {
                updateModifierState(event: event)
                evaluateUnlockChord()
            }
            if isUnlockKeyCode(code) {
                return Unmanaged.passUnretained(event)
            }
            return nil
        }

        return nil
    }

    private func isUnlockKeyCode(_ code: CGKeyCode) -> Bool {
        code == Self.leftControlKeyCode || code == Self.rightCommandKeyCode
    }

    /// 修飾キーは keyDown / keyUp ではなく flagsChanged で届く。左右の区別はデバイス依存フラグで行う。
    private func updateModifierState(event: CGEvent) {
        let flags = event.flags.rawValue
        leftControlDown = flags & Self.deviceLeftControlMask != 0
        rightCommandDown = flags & Self.deviceRightCommandMask != 0
    }

    private func evaluateUnlockChord() {
        if leftControlDown && rightCommandDown {
            if unlockHoldStart == nil {
                unlockHoldStart = Date()
                unlockTimer?.invalidate()
                let timer = Timer(timeInterval: Self.unlockHold, repeats: false) { [weak self] _ in
                    guard let self else { return }
                    Task { @MainActor in
                        if self.isLocked, self.leftControlDown, self.rightCommandDown {
                            self.unlockFromHotkey()
                        }
                    }
                }
                RunLoop.main.add(timer, forMode: .common)
                unlockTimer = timer
            }
        } else {
            unlockHoldStart = nil
            unlockTimer?.invalidate()
            unlockTimer = nil
        }
    }
}