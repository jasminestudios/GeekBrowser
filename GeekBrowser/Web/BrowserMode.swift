import Foundation

/// Keyboard-browsing mode for a tab (mirrors the original `BrowserMode`).
/// - `view`: normal browsing; navigation/scroll key commands are active.
/// - `link`: link-hint mode; typed characters filter/follow hinted links.
/// - `edit`: a page text field or the address bar has focus; keys go to it.
enum BrowserMode {
    case view
    case link
    case edit
}
