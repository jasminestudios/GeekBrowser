import XCTest
@testable import GeekBrowser

final class SuggestionsProviderTests: DatabaseTestCase {
    // lazy so it's created during the test (after setUp installs the isolated
    // DB), not at instance construction which precedes setUp.
    private lazy var provider = SuggestionsProvider()

    func testEmptyQueryReturnsNothing() {
        XCTAssertTrue(provider.suggestions(for: "  ", openTabs: []).isEmpty)
    }

    func testCommandPalette() {
        let items = provider.suggestions(for: ":se", openTabs: [])
        let titles = items.map(\.title)
        XCTAssertTrue(titles.contains(":set"))
        XCTAssertTrue(titles.contains(":search"))
        XCTAssertTrue(items.allSatisfy { $0.kind == .command })
    }

    func testWebSearchAlwaysOffered() {
        let items = provider.suggestions(for: "some random query xyz", openTabs: [])
        XCTAssertEqual(items.last?.kind, .search)
        XCTAssertEqual(items.last?.action, "some random query xyz")
    }

    func testOpenTabMatch() {
        let tab = TabModel(id: -999, urlString: "https://swift.org")
        tab.title = "Swift.org"
        let items = provider.suggestions(for: "swift", openTabs: [tab])
        XCTAssertTrue(items.contains { $0.kind == .tab && $0.tabID == -999 })
    }

    func testBookmarkSuggestion() {
        let bm = BookmarkManager()
        let unique = "https://suggest.test/\(UUID().uuidString)"
        let id = bm.addBookmark(url: unique, title: "Suggest Marker")

        let items = provider.suggestions(for: "suggest.test", openTabs: [])
        XCTAssertTrue(items.contains { $0.kind == .bookmark && $0.action == unique })

        if let id { bm.delete(id: id) }
    }
}
