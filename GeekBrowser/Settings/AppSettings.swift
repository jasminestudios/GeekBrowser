import SwiftUI
import Combine

/// SwiftUI-facing wrapper over the UserDefaults-backed `Settings` singleton.
/// Publishes the subset of preferences the UI binds to and writes changes
/// straight through to `Settings.shared` (which the rest of the app — e.g.
/// `SearchURLBuilder` — reads). `didSet` does not fire during `init`, so the
/// initial reads below don't loop back into the store.
final class AppSettings: ObservableObject {
    @Published var theme: Settings.Theme { didSet { Settings.shared.theme = theme } }
    @Published var searchEngine: Settings.SearchEngineMode { didSet { Settings.shared.searchEngine = searchEngine } }
    @Published var desktopMode: Bool { didSet { Settings.shared.desktopMode = desktopMode } }
    @Published var adblock: Bool { didSet { Settings.shared.adblock = adblock } }

    init() {
        theme = Settings.shared.theme
        searchEngine = Settings.shared.searchEngine
        desktopMode = Settings.shared.desktopMode
        adblock = Settings.shared.adblock
    }

    /// Maps the persisted theme to a SwiftUI color scheme (`nil` follows system).
    var colorScheme: ColorScheme? {
        switch theme {
        case .dark:  return .dark
        case .light: return .light
        case .auto:  return nil
        }
    }
}
