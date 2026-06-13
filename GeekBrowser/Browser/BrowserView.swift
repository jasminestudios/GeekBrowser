import SwiftUI

/// Root SwiftUI view of the browser. Replaces the UIKit `BrowserViewController`
/// shell, composing the extracted bar components (AddressBar / TitleBar /
/// TabBar) around the web content.
struct BrowserView: View {
    @StateObject private var viewModel = BrowserViewModel()

    var body: some View {
        VStack(spacing: 0) {
            if let tab = viewModel.tabManager.selectedTab {
                AddressBarView(tab: tab, text: $viewModel.addressText, onSubmit: viewModel.submitAddress)
                progressBar(for: tab)
                TitleBarView(tab: tab)
                Divider()
                WebView(tab: tab)
                    .id(tab.id)
            } else {
                emptyState
            }

            TabBarView(tabManager: viewModel.tabManager, onNewTab: viewModel.newTab)
        }
        .onReceive(viewModel.tabManager.$selectedTabID) { _ in
            viewModel.syncAddressFromSelection()
        }
    }

    private func progressBar(for tab: TabModel) -> some View {
        ProgressView(value: tab.estimatedProgress)
            .progressViewStyle(.linear)
            .frame(height: 2)
            .opacity(tab.isLoading ? 1 : 0)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "globe").font(.system(size: 48)).foregroundStyle(.secondary)
            Text("No Tab").font(.headline)
            Text("Open a new tab to start browsing.").font(.subheadline).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    BrowserView()
}
