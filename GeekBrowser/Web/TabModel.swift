import Foundation
import WebKit
import Combine

/// A single browser tab. Replaces the UIKit `Tab` (1,409 lines) god object with
/// an `ObservableObject` that owns a `WKWebView` and publishes its navigation
/// state for SwiftUI. The web view is created lazily and lives for the tab's
/// lifetime so it survives SwiftUI view re-creation.
final class TabModel: NSObject, ObservableObject, Identifiable {
    /// Database row id (from `TabTable`). Stable identity for SwiftUI lists.
    let id: Int
    let workspace: Workspace

    @Published var urlString: String = ""
    @Published var title: String = ""
    @Published var isLoading: Bool = false
    @Published var estimatedProgress: Double = 0
    @Published var canGoBack: Bool = false
    @Published var canGoForward: Bool = false

    /// Captured JavaScript console output for the developer console panel.
    @Published var consoleEntries: [ConsoleEntry] = []

    /// Keyboard-browsing mode (drives which key commands are active).
    @Published var mode: BrowserMode = .view

    /// Desktop user-agent toggle (full wiring of UA string deferred).
    @Published var desktopMode: Bool = false

    private var observations: [NSKeyValueObservation] = []

    private let history = BrowseHistoryManager()

    /// JS injected at document start: forward console.* calls to the native
    /// console panel (the signature "Geek Browser" developer feature).
    private static let consoleCaptureJS = """
    (function() {
      function send(level, args) {
        try {
          var text = Array.prototype.map.call(args, function(a) {
            try { return (typeof a === 'object') ? JSON.stringify(a) : String(a); }
            catch (e) { return String(a); }
          }).join(' ');
          window.webkit.messageHandlers.console.postMessage({ level: level, text: text });
        } catch (e) {}
      }
      ['log','info','warn','error','debug'].forEach(function(level) {
        var original = console[level];
        console[level] = function() { send(level, arguments); if (original) original.apply(console, arguments); };
      });
      window.addEventListener('error', function(e) { send('error', [e.message]); });
    })();
    """

    lazy var webView: WKWebView = {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true

        let script = WKUserScript(source: Self.consoleCaptureJS,
                                  injectionTime: .atDocumentStart,
                                  forMainFrameOnly: false)
        config.userContentController.addUserScript(script)
        if let linkHints = LinkHintScripts.userScript() {
            config.userContentController.addUserScript(linkHints)
        }
        // Track focus of editable elements so keyboard browsing yields to typing.
        let focusJS = """
        (function() {
          function editable(el) {
            if (!el) return false;
            if (el.isContentEditable) return true;
            var t = (el.tagName || '').toLowerCase();
            return t === 'input' || t === 'textarea' || t === 'select';
          }
          document.addEventListener('focusin', function(e) {
            if (editable(e.target)) window.webkit.messageHandlers.focusState.postMessage(true);
          }, true);
          document.addEventListener('focusout', function() {
            window.webkit.messageHandlers.focusState.postMessage(false);
          }, true);
        })();
        """
        config.userContentController.addUserScript(
            WKUserScript(source: focusJS, injectionTime: .atDocumentStart, forMainFrameOnly: false))

        let proxy = WeakScriptMessageProxy(delegate: self)
        config.userContentController.add(proxy, name: "console")
        config.userContentController.add(proxy, name: "focusState")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        webView.isFindInteractionEnabled = true  // native find bar (Cmd-F)
        webView.navigationDelegate = self
        observe(webView)
        return webView
    }()

    func clearConsole() { consoleEntries.removeAll() }

    /// Add or remove the ad-blocking content rule list based on the current
    /// Settings.adblock value. Safe to call repeatedly (e.g. when the toggle
    /// changes); only affects content rule lists, not user scripts/handlers.
    func applyContentBlocking() {
        let ucc = webView.configuration.userContentController
        if Settings.shared.adblock {
            ContentBlocker.shared.ruleList { list in
                guard let list else { return }
                ucc.add(list)
            }
        } else {
            ucc.removeAllContentRuleLists()
        }
    }

    init(id: Int, workspace: Workspace = .normal, urlString: String = "") {
        self.id = id
        self.workspace = workspace
        self.urlString = urlString
        super.init()
    }

    // MARK: - Navigation

    /// Load a user-entered string, normalising via the shared parser so bare
    /// domains and search terms behave the same as in the original browser.
    func load(_ input: String) {
        guard let instruction = InstructionParser.shared.parse(str: input) else { return }

        // "/foo" searches within the current page rather than navigating.
        if instruction.type == .textSearch, let term = instruction.searchString, !term.isEmpty {
            findInPage(term)
            return
        }

        let url: URL?
        switch instruction.type {
        case .url:
            url = instruction.url.flatMap { URL(string: $0) }
        case .webSearch:
            url = SearchURLBuilder.url(for: instruction.searchString ?? input)
        default:
            url = instruction.url.flatMap { URL(string: $0) } ?? SearchURLBuilder.url(for: input)
        }
        guard let url else { return }
        urlString = url.absoluteString
        webView.load(URLRequest(url: url))
    }

    // MARK: - Keyboard link hints

    /// Enter link-hint mode: overlay hint labels on links. Typing the hint
    /// characters (typeLinkHint) filters and follows a link.
    func enterLinkHints(newTab: Bool = false, hintCharacters: String = LinkHintScripts.defaultHintCharacters) {
        mode = .link
        let openInNewTab = newTab ? "true" : "false"
        webView.evaluateJavaScript("""
        settings.linkHintCharacters='\(hintCharacters)';
        activateLinkHintsMode(\(openInNewTab), false);
        selectNextMaker();
        """, completionHandler: nil)
    }

    func exitLinkHints() {
        mode = .view
        webView.evaluateJavaScript("deactivateLinkHintsMode();", completionHandler: nil)
    }

    /// Feed a typed character to the hint matcher; it may follow a link, after
    /// which the page returns to view mode.
    func typeLinkHint(_ key: String) {
        let escaped = key.replacingOccurrences(of: "'", with: "\\'")
        webView.evaluateJavaScript("typeLinkHint('\(escaped)');") { [weak self] result, _ in
            if let resultMode = result as? String, resultMode != "link" {
                self?.mode = (resultMode == "edit") ? .edit : .view
            }
        }
    }

    // MARK: - Keyboard scrolling

    func scrollBy(dx: CGFloat, dy: CGFloat) {
        let sv = webView.scrollView
        let target = CGPoint(x: sv.contentOffset.x + dx * sv.bounds.width,
                             y: sv.contentOffset.y + dy * sv.bounds.height)
        sv.setContentOffset(target, animated: true)
    }

    func scrollToPageBottom() {
        let sv = webView.scrollView
        sv.setContentOffset(CGPoint(x: 0, y: max(0, sv.contentSize.height - sv.bounds.height)), animated: true)
    }

    func deleteLinkHint() { webView.evaluateJavaScript("deleteLinkHint();", completionHandler: nil) }
    func selectNextHint() { webView.evaluateJavaScript("selectNextMaker();", completionHandler: nil) }
    func selectPrevHint() { webView.evaluateJavaScript("selectPrevMaker();", completionHandler: nil) }

    /// Open the currently selected hinted link; returns to view mode.
    func openSelectedHint() {
        webView.evaluateJavaScript("openSelectedMarker();") { [weak self] _, _ in
            self?.mode = .view
        }
    }

    /// Find text in the current page and scroll to/select the first match
    /// (window.find). The native find bar is also available via
    /// findInteractionEnabled (e.g. Cmd-F on iPad).
    func findInPage(_ text: String) {
        let escaped = text
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "'", with: "\\'")
        webView.evaluateJavaScript(
            "window.getSelection().removeAllRanges(); window.find('\(escaped)');",
            completionHandler: nil)
    }

    func loadURL(_ url: URL) { webView.load(URLRequest(url: url)) }

    /// Load the tab's saved URL the first time it becomes visible. Restored tabs
    /// carry a `urlString` but defer the actual network load until displayed, so
    /// background tabs don't all fetch at launch.
    func loadIfNeeded() {
        guard webView.url == nil, !isLoading, !urlString.isEmpty else { return }
        load(urlString)
    }
    func goBack()    { webView.goBack() }
    func goForward() { webView.goForward() }
    func reload()    { webView.reload() }
    func stop()      { webView.stopLoading() }

    // MARK: - KVO bridge → @Published

    private func observe(_ webView: WKWebView) {
        observations = [
            webView.observe(\.url, options: [.initial, .new]) { [weak self] wv, _ in
                if let url = wv.url?.absoluteString { self?.urlString = url }
            },
            webView.observe(\.title, options: [.initial, .new]) { [weak self] wv, _ in
                self?.title = wv.title ?? ""
            },
            webView.observe(\.isLoading, options: [.initial, .new]) { [weak self] wv, _ in
                self?.isLoading = wv.isLoading
            },
            webView.observe(\.estimatedProgress, options: [.initial, .new]) { [weak self] wv, _ in
                self?.estimatedProgress = wv.estimatedProgress
            },
            webView.observe(\.canGoBack, options: [.initial, .new]) { [weak self] wv, _ in
                self?.canGoBack = wv.canGoBack
            },
            webView.observe(\.canGoForward, options: [.initial, .new]) { [weak self] wv, _ in
                self?.canGoForward = wv.canGoForward
            },
        ]
    }

    deinit { observations.forEach { $0.invalidate() } }
}

// MARK: - WKNavigationDelegate

extension TabModel: WKNavigationDelegate {
    /// Honor the desktop-site preference per navigation.
    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction,
                 preferences: WKWebpagePreferences,
                 decisionHandler: @escaping (WKNavigationActionPolicy, WKWebpagePreferences) -> Void) {
        preferences.preferredContentMode = Settings.shared.desktopMode ? .desktop : .mobile
        decisionHandler(.allow, preferences)
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        consoleEntries.removeAll()  // fresh console per page load
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // Record browse history for normal tabs only (never incognito).
        guard workspace != .incognito,
              let url = webView.url?.absoluteString,
              !url.isEmpty, url != "about:blank" else { return }
        history.add(url: url, title: webView.title ?? "")
    }
}

// MARK: - WKScriptMessageHandler (console capture)

extension TabModel: WKScriptMessageHandler {
    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "focusState" {
            // A page text field gained/lost focus → switch edit mode so keyboard
            // browsing keys yield to typing (never override link mode).
            if mode != .link {
                mode = (message.body as? Bool == true) ? .edit : .view
            }
            return
        }
        guard message.name == "console",
              let body = message.body as? [String: Any] else { return }
        let level = ConsoleEntry.Level(rawValue: body["level"] as? String ?? "log") ?? .log
        let text = body["text"] as? String ?? ""
        consoleEntries.append(ConsoleEntry(level: level, text: text))
        if consoleEntries.count > 500 { consoleEntries.removeFirst(consoleEntries.count - 500) }
    }
}
