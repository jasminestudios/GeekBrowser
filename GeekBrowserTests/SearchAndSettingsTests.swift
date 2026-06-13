import XCTest
import SwiftUI
@testable import GeekBrowser

final class SearchURLBuilderTests: XCTestCase {
    func testGoogle() {
        let url = SearchURLBuilder.url(for: "hello world", engine: .google)
        XCTAssertEqual(url?.absoluteString, "https://www.google.com/search?q=hello%20world")
    }

    func testDuckDuckGo() {
        let url = SearchURLBuilder.url(for: "swift", engine: .duckduckgo)
        XCTAssertEqual(url?.absoluteString, "https://duckduckgo.com/?q=swift")
    }

    func testEmptyQueryIsNil() {
        XCTAssertNil(SearchURLBuilder.url(for: "   ", engine: .google))
    }
}

final class AppSettingsTests: XCTestCase {
    func testThemeWritesThroughAndMapsColorScheme() {
        let original = Settings.shared.theme
        defer { Settings.shared.theme = original }

        let settings = AppSettings()
        settings.theme = .dark
        XCTAssertEqual(Settings.shared.theme, .dark)
        XCTAssertEqual(settings.colorScheme, .dark)

        settings.theme = .auto
        XCTAssertNil(settings.colorScheme, "auto should follow the system (nil)")
    }

    func testSearchEngineWritesThrough() {
        let original = Settings.shared.searchEngine
        defer { Settings.shared.searchEngine = original }

        let settings = AppSettings()
        settings.searchEngine = .duckduckgo
        XCTAssertEqual(Settings.shared.searchEngine, .duckduckgo)
    }
}
