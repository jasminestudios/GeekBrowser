import XCTest
@testable import GeekBrowser

/// Exercises the ported SQLite data layer end-to-end (BrowserDatabase ->
/// BookmarkTable) against the bundled `browser.db` template, proving the
/// migration of the persistence stack works.
final class BookmarkManagerTests: DatabaseTestCase {
    func testAddFindDeleteRoundTrip() throws {
        let manager = BookmarkManager()
        let unique = "https://geekbrowser.test/\(UUID().uuidString)"

        let id = manager.addBookmark(url: unique, title: "Migration Test")
        XCTAssertNotNil(id, "addBookmark should return a row id")

        let found = manager.find("geekbrowser.test")
        XCTAssertTrue(found.contains { $0.url == unique },
                      "added bookmark should be discoverable via find()")

        if let id { manager.delete(id: id) }

        let afterDelete = manager.find("geekbrowser.test")
        XCTAssertFalse(afterDelete.contains { $0.url == unique },
                       "bookmark should be gone after delete()")
    }
}
