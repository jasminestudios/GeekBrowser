import XCTest
@testable import GeekBrowser

final class TabModelTests: DatabaseTestCase {
    /// "/foo" should search within the page (no navigation), leaving the URL.
    func testTextSearchDoesNotNavigate() {
        let tab = TabModel(id: -7, urlString: "https://example.com")
        tab.load("/needle")
        XCTAssertEqual(tab.urlString, "https://example.com",
                       "in-page find must not change the tab URL")
    }

    /// A free-text query navigates to a search-results page.
    func testWebSearchNavigates() {
        let tab = TabModel(id: -8, urlString: "https://example.com")
        tab.load("swift concurrency")
        XCTAssertTrue(tab.urlString.contains("q=swift"),
                      "a web search should navigate to a results URL")
    }

    /// A URL input navigates to that URL.
    func testURLNavigates() {
        let tab = TabModel(id: -9)
        tab.load("apple.com")
        XCTAssertTrue(tab.urlString.contains("apple.com"))
    }
}
