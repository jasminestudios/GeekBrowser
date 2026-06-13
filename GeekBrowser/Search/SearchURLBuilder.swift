import Foundation

/// Builds a search-results URL for a free-text query using the engine selected
/// in Settings. A lean replacement for the full SearchEngine/Suggester protocol
/// hierarchy (whose JS-injection features aren't needed for plain navigation).
enum SearchURLBuilder {
    static func url(for query: String,
                    engine: Settings.SearchEngineMode = Settings.shared.searchEngine) -> URL? {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let q = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
        else { return nil }

        switch engine {
        case .duckduckgo:
            return URL(string: "https://duckduckgo.com/?q=\(q)")
        case .google:
            return URL(string: "https://www.google.com/search?q=\(q)")
        }
    }
}
