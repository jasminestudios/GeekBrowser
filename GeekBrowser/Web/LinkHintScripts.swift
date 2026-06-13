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
        guard let settings = load("settings", "js"),
              let injected = load("injected", "js"),
              let hints = load("link-hints", "js") else { return nil }
        let css = load("injected", "css") ?? ""
        let source = """
        var sbConsole = { log: function(){}, error: function(){} };
        \(settings)
        \(injected)
        \(hints)
        \(cssInjection(css))
        """
        return WKUserScript(source: source, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
    }

    /// Inject the Vimium hint-marker stylesheet as a <style> tag so hint labels
    /// are actually visible (the engine only sets class names + positions).
    private static func cssInjection(_ css: String) -> String {
        let escaped = css
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "'", with: "\\'")
        return """
        (function(){ var s=document.createElement('style'); s.innerHTML='\(escaped)';
          (document.head||document.documentElement).appendChild(s); })();
        """
    }

    private static func load(_ name: String, _ ext: String) -> String? {
        guard let path = Bundle.main.path(forResource: name, ofType: ext) else { return nil }
        return try? String(contentsOfFile: path, encoding: .utf8)
    }
}
