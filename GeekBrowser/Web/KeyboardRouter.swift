import SwiftUI

/// Shared sink for keyboard-browsing actions. The root hosting controller reads
/// `mode` to pick its key commands and calls these closures; `BrowserView` wires
/// the closures to the current tab / view model and keeps `mode` in sync.
final class KeyboardRouter: ObservableObject {
    /// Drives which key commands are active. `onModeChanged` lets the hosting
    /// controller update first-responder state (yield while editing).
    var mode: BrowserMode = .view { didSet { if mode != oldValue { onModeChanged?() } } }
    var onModeChanged: (() -> Void)?

    var hint: () -> Void = {}
    var hintNewTab: () -> Void = {}
    var escape: () -> Void = {}
    var openHint: () -> Void = {}
    var deleteHint: () -> Void = {}
    var typeHint: (String) -> Void = { _ in }

    var reload: () -> Void = {}
    var newTab: () -> Void = {}
    var closeTab: () -> Void = {}
    var nextTab: () -> Void = {}
    var prevTab: () -> Void = {}
    var back: () -> Void = {}
    var forward: () -> Void = {}
    var openLocation: () -> Void = {}

    /// Scroll by a fraction of the viewport (dx, dy).
    var scroll: (CGFloat, CGFloat) -> Void = { _, _ in }
    var scrollToBottom: () -> Void = {}
}
