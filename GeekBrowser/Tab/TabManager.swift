import Foundation
import Combine

/// Owns the set of tabs for one workspace and the current selection. Replaces
/// the UIKit `TabManager` (NSObject + closures + screenshots) with an
/// `ObservableObject`. Persistence is delegated to the ported `TabTable` /
/// `CurrentTabTable`.
///
/// Multi-window scene sessions land in P6; for now a single default session id
/// is used so persistence is real but window-scoped state is simplified.
final class TabManager: ObservableObject {
    @Published private(set) var tabs: [TabModel] = []
    @Published var selectedTabID: Int?

    let workspace: Workspace
    private let sceneSessionId: String

    private let tabTable = TabTable(connection: try! BrowserDatabase.shared().connection())
    private let currentTabTable = CurrentTabTable(connection: try! BrowserDatabase.shared().connection())

    init(workspace: Workspace = .normal, sceneSessionId: String = "default") {
        self.workspace = workspace
        self.sceneSessionId = sceneSessionId
    }

    var selectedTab: TabModel? {
        guard let id = selectedTabID else { return nil }
        return tabs.first { $0.id == id }
    }

    // MARK: - Lifecycle

    @discardableResult
    func newTab(urlString: String = "") -> TabModel {
        let id = tabTable.new()
        let tab = TabModel(id: id, workspace: workspace, urlString: urlString)
        tabs.append(tab)
        selectedTabID = id
        persist(tab)
        if !urlString.isEmpty { tab.load(urlString) }
        return tab
    }

    func select(_ tab: TabModel) {
        selectedTabID = tab.id
        currentTabTable.set(sceneSessionId: sceneSessionId,
                            workspace: workspace,
                            currentTabIndex: index(of: tab) ?? -1)
    }

    func closeTab(_ tab: TabModel) {
        guard let idx = tabs.firstIndex(where: { $0.id == tab.id }) else { return }
        tabs.remove(at: idx)
        tabTable.delete(id: tab.id)
        if selectedTabID == tab.id {
            let newIndex = min(idx, tabs.count - 1)
            selectedTabID = tabs.indices.contains(newIndex) ? tabs[newIndex].id : nil
        }
    }

    // MARK: - Persistence

    /// Write a tab's current state back to the database. Call after navigation.
    func persist(_ tab: TabModel) {
        let row = TabRow()
        row.id = tab.id
        row.workspace = workspace.rawValue
        row.index = index(of: tab)
        row.title = tab.title
        row.url = tab.urlString
        row.desktopMode = tab.desktopMode ? 1 : 0
        row.darkMode = 0
        row.sceneSessionId = sceneSessionId
        tabTable.update(item: row)
    }

    /// Recreate tabs persisted for this session/workspace. Returns the tab that
    /// should be selected, if any.
    @discardableResult
    func restoreTabs() -> TabModel? {
        let rows = tabTable.list(sceneSessionId: sceneSessionId, workspace: workspace)
            .sorted { ($0.index ?? 0) < ($1.index ?? 0) }
        tabs = rows.compactMap { row in
            guard let id = row.id else { return nil }
            return TabModel(id: id, workspace: workspace, urlString: row.url ?? "")
        }
        let savedIndex = currentTabTable.get(sceneSessionId: sceneSessionId, workspace: workspace)
        if tabs.indices.contains(savedIndex) {
            selectedTabID = tabs[savedIndex].id
        } else {
            selectedTabID = tabs.first?.id
        }
        return selectedTab
    }

    private func index(of tab: TabModel) -> Int? {
        tabs.firstIndex { $0.id == tab.id }
    }
}
