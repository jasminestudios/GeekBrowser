import Foundation
import Combine

/// Root view model for the browser shell.
///
/// Will own the tab managers (normal / incognito), the selected tab, and the
/// active workspace. For P0 this is an empty placeholder so the SwiftUI shell
/// builds and runs; state is wired up in later phases (P2+).
final class BrowserViewModel: ObservableObject {
    @Published var addressText: String = ""

    init() {}
}
