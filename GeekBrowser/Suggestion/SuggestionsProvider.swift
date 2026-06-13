import Foundation

/// Builds address-bar suggestions from the ported data layer (bookmarks,
/// history), open tabs and the CLI command set. Replaces the UIKit
/// SuggesterManager + individual suggester classes.
struct SuggestionsProvider {
    private let bookmarks = BookmarkManager()
    private let history = BrowseHistoryManager()

    /// Known CLI commands (from InstructionParser.command(str:)), surfaced when
    /// the query starts with ":".
    private static let commands = [
        "set", "get", "javascript", "naver", "cookies", "version", "ping",
        "source", "ifconfig", "tab", "search", "open", "clear", "headers", "google"
    ]

    func suggestions(for rawQuery: String, openTabs: [TabModel], limit: Int = 8) -> [SuggestionItem] {
        let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return [] }

        // Command palette
        if query.hasPrefix(":") {
            let typed = String(query.dropFirst()).lowercased()
            return Self.commands
                .filter { typed.isEmpty || $0.hasPrefix(typed) }
                .prefix(limit)
                .map { SuggestionItem(kind: .command, title: ":\($0)", subtitle: "command", action: ":\($0)") }
        }

        var items: [SuggestionItem] = []

        // Open tabs matching the query
        for tab in openTabs where matches(query, tab.title) || matches(query, tab.urlString) {
            items.append(SuggestionItem(kind: .tab,
                                        title: tab.title.isEmpty ? tab.urlString : tab.title,
                                        subtitle: tab.urlString,
                                        action: tab.urlString,
                                        tabID: tab.id))
        }

        // Bookmarks
        for b in bookmarks.find(query) {
            guard let url = b.url else { continue }
            items.append(SuggestionItem(kind: .bookmark, title: b.title ?? url, subtitle: url, action: url))
        }

        // History
        for h in history.find(query) {
            guard let url = h.url else { continue }
            items.append(SuggestionItem(kind: .history, title: h.title ?? url, subtitle: url, action: url))
        }

        // De-duplicate by destination URL, keeping first (tab > bookmark > history)
        var seen = Set<String>()
        var deduped = items.filter { seen.insert($0.action).inserted }

        // Always offer a web search as the last resort.
        deduped.append(SuggestionItem(kind: .search,
                                      title: "Search for “\(query)”",
                                      subtitle: "Web search",
                                      action: query))

        return Array(deduped.prefix(limit))
    }

    private func matches(_ query: String, _ text: String) -> Bool {
        !text.isEmpty && text.range(of: query, options: .caseInsensitive) != nil
    }
}
