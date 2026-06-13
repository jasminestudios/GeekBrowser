import SwiftUI
import WebKit

/// SwiftUI bridge to a tab's `WKWebView`. The web view instance is owned by the
/// `TabModel` (not recreated here) so navigation state and history persist
/// across SwiftUI view updates.
struct WebView: UIViewRepresentable {
    @ObservedObject var tab: TabModel

    func makeUIView(context: Context) -> WKWebView {
        let webView = tab.webView
        tab.applyContentBlocking()  // apply ad blocking when the tab is shown
        tab.loadIfNeeded()          // lazily load a restored tab's saved URL on first display
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        // Navigation is driven imperatively through TabModel; nothing to sync here.
    }
}
