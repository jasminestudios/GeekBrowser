import SwiftUI
import Combine

/// Root SwiftUI view of the browser. Replaces the UIKit `BrowserViewController`
/// shell, composing the extracted bar components (AddressBar / TitleBar /
/// TabBar) around the web content.
struct BrowserView: View {
    let keyboardRouter: KeyboardRouter
    @StateObject private var viewModel = BrowserViewModel()
    @StateObject private var settings = AppSettings()
    @State private var showingSettings = false
    @State private var showingConsole = false

    var body: some View {
        VStack(spacing: 0) {
            if let tab = viewModel.tabManager.selectedTab {
                AddressBarView(tab: tab,
                               text: $viewModel.addressText,
                               isEditing: $viewModel.isEditing,
                               onSubmit: viewModel.submitAddress,
                               onSettings: { showingSettings = true },
                               onConsole: { showingConsole.toggle() })
                progressBar(for: tab)
                if viewModel.isIncognito { privateBanner }

                ZStack(alignment: .top) {
                    VStack(spacing: 0) {
                        if tab.urlString.isEmpty {
                            NewTabView { viewModel.openInCurrentTab($0) }
                        } else {
                            TitleBarView(tab: tab)
                            Divider()
                            WebView(tab: tab)
                                .id(tab.id)
                        }
                    }
                    if viewModel.isEditing && !viewModel.suggestions.isEmpty {
                        SuggestionsView(items: viewModel.suggestions, onSelect: viewModel.choose)
                    }
                    if showingConsole {
                        VStack { Spacer(); ConsoleView(tab: tab, onClose: { showingConsole = false }) }
                    }
                }
            } else {
                emptyState
            }

            TabBarView(tabManager: viewModel.tabManager,
                       isIncognito: viewModel.isIncognito,
                       onNewTab: viewModel.newTab,
                       onToggleIncognito: viewModel.toggleWorkspace)
        }
        .tint(viewModel.isIncognito ? .purple : .accentColor)
        .background(keyboardCommands)
        .onAppear { wireKeyboardRouter() }
        .onChange(of: viewModel.isEditing) { editing in
            // Address-bar editing → edit mode so the root key layer yields keys
            // to the field (and restores view mode when done).
            guard let tab = viewModel.tabManager.selectedTab, tab.mode != .link else { return }
            tab.mode = editing ? .edit : .view
        }
        .onReceive(selectedModePublisher) { keyboardRouter.mode = $0 }
        .preferredColorScheme(settings.colorScheme)
        .sheet(isPresented: $showingSettings) {
            SettingsSheet(settings: settings)
        }
        .onOpenURL { url in viewModel.handleOpenURL(url) }
        .onReceive(viewModel.tabManager.$selectedTabID) { _ in
            viewModel.syncAddressFromSelection()
        }
        .onChange(of: viewModel.addressText) { _ in viewModel.updateSuggestions() }
        .onChange(of: viewModel.isEditing) { _ in viewModel.updateSuggestions() }
        .onChange(of: settings.desktopMode) { _ in
            viewModel.tabManager.selectedTab?.reload()  // apply desktop/mobile preference
        }
        .onChange(of: settings.adblock) { _ in
            viewModel.tabManager.tabs.forEach { $0.applyContentBlocking() }
            viewModel.tabManager.selectedTab?.reload()
        }
    }

    /// Invisible buttons that register hardware-keyboard shortcuts (iPad/Mac).
    /// Cmd-F is handled natively by the web view's find interaction.
    private var keyboardCommands: some View {
        Group {
            Button("New Tab", action: viewModel.newTab).keyboardShortcut("t", modifiers: .command)
            Button("Close Tab", action: viewModel.closeCurrentTab).keyboardShortcut("w", modifiers: .command)
            Button("Reload", action: viewModel.reloadCurrentTab).keyboardShortcut("r", modifiers: .command)
            Button("Open Location", action: viewModel.focusAddressBar).keyboardShortcut("l", modifiers: .command)
        }
        .opacity(0)
        .frame(width: 0, height: 0)
        .accessibilityHidden(true)
    }

    /// Publisher of the selected tab's keyboard mode (re-subscribes on tab switch).
    private var selectedModePublisher: AnyPublisher<BrowserMode, Never> {
        viewModel.tabManager.selectedTab?.$mode.eraseToAnyPublisher()
            ?? Just(.view).eraseToAnyPublisher()
    }

    /// Point the root key-command router at the current tab / view model. The
    /// closures look the selected tab up at call time, so they don't need
    /// re-wiring when the tab changes.
    private func wireKeyboardRouter() {
        let vm = viewModel
        let r = keyboardRouter
        func tab() -> TabModel? { vm.tabManager.selectedTab }
        r.hint = { tab()?.enterLinkHints(newTab: false) }
        r.hintNewTab = { tab()?.enterLinkHints(newTab: true) }
        r.escape = { if tab()?.mode == .link { tab()?.exitLinkHints() } }
        r.openHint = { tab()?.openSelectedHint() }
        r.deleteHint = { tab()?.deleteLinkHint() }
        r.typeHint = { tab()?.typeLinkHint($0) }
        r.reload = { tab()?.reload() }
        r.newTab = vm.newTab
        r.closeTab = vm.closeCurrentTab
        r.nextTab = vm.nextTab
        r.prevTab = vm.prevTab
        r.back = { tab()?.goBack() }
        r.forward = { tab()?.goForward() }
        r.openLocation = vm.focusAddressBar
        r.scrollToBottom = { tab()?.scrollToPageBottom() }
        r.scroll = { dx, dy in tab()?.scrollBy(dx: dx, dy: dy) }
    }

    private var privateBanner: some View {
        HStack(spacing: 6) {
            Image(systemName: "eyeglasses")
            Text("Private Browsing — history isn't saved")
                .font(.caption)
            Spacer()
        }
        .foregroundStyle(.purple)
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .background(Color.purple.opacity(0.12))
        .accessibilityIdentifier("privateBanner")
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
    BrowserView(keyboardRouter: KeyboardRouter())
}
