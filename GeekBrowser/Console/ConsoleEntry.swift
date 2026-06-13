import SwiftUI
import WebKit

/// One captured JavaScript console message.
struct ConsoleEntry: Identifiable, Hashable {
    enum Level: String {
        case log, info, warn, error, debug

        var color: Color {
            switch self {
            case .error: return .red
            case .warn:  return .orange
            case .info:  return .blue
            case .debug: return .secondary
            case .log:   return .primary
            }
        }
    }

    let id = UUID()
    let level: Level
    let text: String
}

/// Weak forwarder so a `WKWebView` configuration can hold a script-message
/// handler without creating a retain cycle back to the `TabModel` that owns the
/// web view (`addScriptMessageHandler` retains its handler strongly).
final class WeakScriptMessageProxy: NSObject, WKScriptMessageHandler {
    weak var delegate: WKScriptMessageHandler?
    init(delegate: WKScriptMessageHandler) { self.delegate = delegate }
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        delegate?.userContentController(controller, didReceive: message)
    }
}
