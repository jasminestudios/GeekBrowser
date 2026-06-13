import SwiftUI
import WebKit

/// Actions the keyboard layer invokes (wired to the view model / current tab).
struct KeyboardActions {
    var newTab: () -> Void = {}
    var closeTab: () -> Void = {}
    var nextTab: () -> Void = {}
    var prevTab: () -> Void = {}
    var focusAddress: () -> Void = {}
    var reload: () -> Void = {}
    var goBack: () -> Void = {}
    var goForward: () -> Void = {}
}

/// SwiftUI bridge to a tab's `KeyboardWebView`. The web view (owned by the
/// `TabModel`) carries the keyboard-browsing key commands directly, and becomes
/// first responder in view/link mode so those commands are active even when no
/// page element is focused — yielding in edit mode so text fields type.
struct WebView: UIViewRepresentable {
    @ObservedObject var tab: TabModel
    var actions: KeyboardActions = KeyboardActions()

    func makeUIView(context: Context) -> KeyboardWebView {
        let webView = tab.webView
        webView.actions = actions
        tab.applyContentBlocking()
        tab.loadIfNeeded()
        return webView
    }

    func updateUIView(_ webView: KeyboardWebView, context: Context) {
        webView.actions = actions
        if tab.mode == .edit {
            // let the focused page field / address bar keep keys
        } else if !webView.isFirstResponder {
            DispatchQueue.main.async { webView.becomeFirstResponder() }
        }
    }
}
