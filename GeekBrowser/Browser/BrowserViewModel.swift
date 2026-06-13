import Foundation
import Combine

/// Root view model for the browser shell. Owns the workspace tab managers and
/// the active workspace. Incognito and full multi-window support arrive in
/// later phases; P2 wires the normal workspace end-to-end.
final class BrowserViewModel: ObservableObject {
    @Published var workspace: Workspace = .normal
    @Published var addressText: String = ""
    @Published var isEditing: Bool = false
    @Published private(set) var suggestions: [SuggestionItem] = []

    private let suggestionsProvider = SuggestionsProvider()

    let normalTabManager = TabManager(workspace: .normal)
    let incognitoTabManager = TabManager(workspace: .incognito)

    var tabManager: TabManager {
        workspace == .incognito ? incognitoTabManager : normalTabManager
    }

    var isIncognito: Bool { workspace == .incognito }

    /// Switch between the normal and incognito workspaces, ensuring the target
    /// workspace has at least one tab.
    func toggleWorkspace() {
        workspace = isIncognito ? .normal : .incognito
        if tabManager.tabs.isEmpty {
            tabManager.newTab()
        }
        syncAddressFromSelection()
    }

    init() {
        // Restore persisted tabs; open an empty start-page tab on a clean install.
        if normalTabManager.restoreTabs() == nil {
            normalTabManager.newTab()
        }
        syncAddressFromSelection()
    }

    func submitAddress() {
        let text = addressText.trimmingCharacters(in: .whitespacesAndNewlines)
        endEditing()
        guard !text.isEmpty else { return }
        if let tab = tabManager.selectedTab {
            tab.load(text)
        } else {
            tabManager.newTab(urlString: text)
        }
    }

    func newTab() {
        tabManager.newTab()
        addressText = ""
    }

    func closeCurrentTab() {
        guard let tab = tabManager.selectedTab else { return }
        tabManager.closeTab(tab)
        if tabManager.tabs.isEmpty { tabManager.newTab() }
        syncAddressFromSelection()
    }

    func reloadCurrentTab() {
        tabManager.selectedTab?.reload()
    }

    func nextTab() { tabManager.selectAdjacent(offset: 1); syncAddressFromSelection() }
    func prevTab() { tabManager.selectAdjacent(offset: -1); syncAddressFromSelection() }

    /// Focus the address field (Cmd-L). AddressBarView mirrors `isEditing` into
    /// its FocusState, so setting this raises the keyboard / selects the field.
    func focusAddressBar() {
        addressText = tabManager.selectedTab?.urlString ?? ""
        isEditing = true
        updateSuggestions()
    }

    /// Load a URL into the currently selected tab (used by the new-tab start page).
    func openInCurrentTab(_ urlString: String) {
        if let tab = tabManager.selectedTab {
            tab.load(urlString)
        } else {
            tabManager.newTab(urlString: urlString)
        }
        syncAddressFromSelection()
    }

    /// Handle an incoming `geekbrowser://` deep link or http(s) URL (from the
    /// ShareTo extension or another app). Opens the target in a new tab.
    func handleOpenURL(_ url: URL) {
        guard let share = URLShare.parseUrl(url: url) else { return }
        switch share.type {
        case .openGeekBrowserUrl, .openHttps:
            if let target = share.url { tabManager.newTab(urlString: target) }
        case .openGeekBrowserSearch:
            if let text = share.text { tabManager.newTab(urlString: text) }
        }
        syncAddressFromSelection()
    }

    func syncAddressFromSelection() {
        addressText = tabManager.selectedTab?.urlString ?? ""
    }

    // MARK: - Suggestions

    func updateSuggestions() {
        guard isEditing else { suggestions = []; return }
        suggestions = suggestionsProvider.suggestions(for: addressText, openTabs: tabManager.tabs)
    }

    func choose(_ item: SuggestionItem) {
        endEditing()
        if let tabID = item.tabID, let tab = tabManager.tabs.first(where: { $0.id == tabID }) {
            tabManager.select(tab)
            return
        }
        if let tab = tabManager.selectedTab {
            tab.load(item.action)
        } else {
            tabManager.newTab(urlString: item.action)
        }
    }

    func endEditing() {
        isEditing = false
        suggestions = []
    }
}
