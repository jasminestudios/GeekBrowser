import SwiftUI

/// Root SwiftUI view of the browser. Replaces the UIKit `BrowserViewController`
/// shell. For P0 this is a placeholder; the address bar, tab bar, web content,
/// console and suggestions are added in later phases.
struct BrowserView: View {
    @StateObject private var viewModel = BrowserViewModel()

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "globe")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
            Text("Geek Browser")
                .font(.largeTitle.bold())
            Text("SwiftUI migration — P0 skeleton")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

#Preview {
    BrowserView()
}
