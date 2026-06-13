import SwiftUI

/// Root SwiftUI view of the browser. Replaces the UIKit `BrowserViewController`
/// shell. P2 provides a minimal but fully functional chrome (address field,
/// back/forward/reload, a tab strip and the web content) to validate the
/// WKWebView ↔ SwiftUI bridge. P3 replaces this chrome with the real
/// UrlBar / TitleBar / TabBar components.
struct BrowserView: View {
    @StateObject private var viewModel = BrowserViewModel()

    var body: some View {
        VStack(spacing: 0) {
            addressBar
            ProgressView(value: viewModel.tabManager.selectedTab?.estimatedProgress ?? 0)
                .progressViewStyle(.linear)
                .frame(height: 2)
                .opacity((viewModel.tabManager.selectedTab?.isLoading ?? false) ? 1 : 0)

            content

            tabStrip
        }
        .onReceive(viewModel.tabManager.$selectedTabID) { _ in
            viewModel.syncAddressFromSelection()
        }
    }

    // MARK: - Web content

    @ViewBuilder
    private var content: some View {
        if let tab = viewModel.tabManager.selectedTab {
            WebView(tab: tab)
                .id(tab.id)
        } else {
            VStack(spacing: 12) {
                Image(systemName: "globe").font(.system(size: 48)).foregroundStyle(.secondary)
                Text("No Tab").font(.headline)
                Text("Open a new tab to start browsing.").font(.subheadline).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: - Address bar

    private var addressBar: some View {
        let tab = viewModel.tabManager.selectedTab
        return HStack(spacing: 12) {
            Button(action: { tab?.goBack() }) { Image(systemName: "chevron.backward") }
                .disabled(!(tab?.canGoBack ?? false))
            Button(action: { tab?.goForward() }) { Image(systemName: "chevron.forward") }
                .disabled(!(tab?.canGoForward ?? false))

            TextField("Search or enter address", text: $viewModel.addressText)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.webSearch)
                .submitLabel(.go)
                .onSubmit { viewModel.submitAddress() }

            if tab?.isLoading ?? false {
                Button(action: { tab?.stop() }) { Image(systemName: "xmark") }
            } else {
                Button(action: { tab?.reload() }) { Image(systemName: "arrow.clockwise") }
                    .disabled(tab == nil)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    // MARK: - Tab strip

    private var tabStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(viewModel.tabManager.tabs) { tab in
                    TabChip(tab: tab,
                            isSelected: tab.id == viewModel.tabManager.selectedTabID,
                            onSelect: { viewModel.tabManager.select(tab) },
                            onClose: { viewModel.tabManager.closeTab(tab) })
                }
                Button(action: { viewModel.newTab() }) {
                    Image(systemName: "plus")
                        .frame(width: 32, height: 32)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
        }
        .background(.bar)
    }
}

private struct TabChip: View {
    @ObservedObject var tab: TabModel
    let isSelected: Bool
    let onSelect: () -> Void
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Text(tab.title.isEmpty ? (tab.urlString.isEmpty ? "New Tab" : tab.urlString) : tab.title)
                .lineLimit(1)
                .font(.caption)
            Button(action: onClose) { Image(systemName: "xmark").font(.caption2) }
                .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .frame(maxWidth: 160)
        .background(isSelected ? Color.accentColor.opacity(0.2) : Color.secondary.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .contentShape(Rectangle())
        .onTapGesture(perform: onSelect)
    }
}

#Preview {
    BrowserView()
}
