import Foundation

/// Browsing workspace. Mirrors the original `TabManager.Workspace` but lifted to
/// a standalone type so the data layer (TabTable/CurrentTabTable) no longer
/// depends on the UIKit tab manager.
enum Workspace: Int, CaseIterable {
    case normal = 0
    case incognito = 1

    var isIncognito: Bool { self == .incognito }
}
