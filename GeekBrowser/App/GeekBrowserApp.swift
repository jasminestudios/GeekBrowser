import SwiftUI

@main
struct GeekBrowserApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

/// Wraps the browser UI in a first-responder hosting controller that supplies
/// the keyboard-browsing key commands at the root of the responder chain.
private struct RootView: View {
    @StateObject private var keyboardRouter = KeyboardRouter()

    var body: some View {
        KeyboardHost(router: keyboardRouter) {
            BrowserView(keyboardRouter: keyboardRouter)
        }
        .ignoresSafeArea()
    }
}
