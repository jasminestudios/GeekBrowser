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

    init() {
        // Restore persisted tabs; open a starter tab on a clean install.
        if normalTabManager.restoreTabs() == nil {
            normalTabManager.newTab(urlString: "https://duckduckgo.com")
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
