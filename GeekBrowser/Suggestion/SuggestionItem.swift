import Foundation

/// A single autocomplete row shown under the address bar. Replaces the UIKit
/// `SuggestionItem` + per-source suggester cells with one value type the
/// SwiftUI list renders directly.
struct SuggestionItem: Identifiable, Hashable {
    enum Kind: Hashable {
        case bookmark
        case history
        case tab
        case command
        case search

        var systemImage: String {
            switch self {
            case .bookmark: return "bookmark.fill"
            case .history:  return "clock.arrow.circlepath"
            case .tab:      return "square.on.square"
            case .command:  return "terminal"
            case .search:   return "magnifyingglass"
            }
        }
    }

    let id = UUID()
    let kind: Kind
    let title: String
    let subtitle: String
    /// The text to feed back into the address bar / parser when chosen.
    let action: String
    /// For `.tab`, the id of the tab to switch to instead of loading a URL.
    var tabID: Int? = nil
}
