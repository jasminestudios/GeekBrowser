import SwiftUI
import WebKit

/// SwiftUI bridge to a tab's `WKWebView` (owned by the `TabModel`). Keyboard
/// browsing is handled by the root `KeyboardHostingController`, so this view
/// just displays the web content.
struct WebView: UIViewRepresentable {
    @ObservedObject var tab: TabModel

    func makeUIView(context: Context) -> WKWebView {
        let webView = tab.webView
        tab.applyContentBlocking()
        tab.loadIfNeeded()
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}
}
