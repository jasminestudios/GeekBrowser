import Foundation
import WebKit

/// Builds the injected JavaScript for keyboard link-hints (Vimium-derived
/// `link-hints.js` + the `injected.js` globals it needs). Swift drives it via
/// `evaluateJavaScript` (activate / typeLinkHint / select / open / deactivate).
enum LinkHintScripts {
    /// Default hint alphabet (from the original settings.js); overridable.
    static let defaultHintCharacters = "svbmrtiqwepazxc"

    /// Combined user script: a no-op `sbConsole` shim (the real console capture
    /// is native), the Vimium globals, the link-hint engine, and a default hint
    /// alphabet so `settings.linkHintCharacters` is always defined.
    static func userScript() -> WKUserScript? {
        // Order matters: settings.js defines window.getSettings(), which
        // injected.js calls at load; link-hints.js then uses the populated
        // `settings` object.
        guard let settings = load("settings"),
              let injected = load("injected"),
              let hints = load("link-hints") else { return nil }
        let source = """
        var sbConsole = { log: function(){}, error: function(){} };
        \(settings)
        \(injected)
        \(hints)
        """
        return WKUserScript(source: source, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
    }

    private static func load(_ name: String) -> String? {
        guard let path = Bundle.main.path(forResource: name, ofType: "js") else { return nil }
        return try? String(contentsOfFile: path, encoding: .utf8)
    }
}
