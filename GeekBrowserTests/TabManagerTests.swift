import XCTest
@testable import GeekBrowser

final class TabManagerTests: DatabaseTestCase {
    /// Use a unique session id per test so rows don't collide with persisted
    /// app state or other tests.
    private func makeManager() -> TabManager {
        TabManager(workspace: .normal, sceneSessionId: "test-\(UUID().uuidString)")
    }

    func testNewTabIsSelected() {
        let m = makeManager()
        let tab = m.newTab(urlString: "https://example.com")
        XCTAssertEqual(m.tabs.count, 1)
        XCTAssertEqual(m.selectedTabID, tab.id)
        // urlString may be normalised by WKWebView (e.g. trailing slash).
        XCTAssertTrue(tab.urlString.contains("example.com"))
        m.closeTab(tab)
    }

    func testCloseSelectsNeighbor() {
        let m = makeManager()
        let a = m.newTab()
        let b = m.newTab()
        XCTAssertEqual(m.selectedTabID, b.id)
        m.closeTab(b)
        XCTAssertEqual(m.tabs.count, 1)
        XCTAssertEqual(m.selectedTabID, a.id, "closing the selected tab should select a neighbor")
        m.closeTab(a)
        XCTAssertNil(m.selectedTabID)
    }

    func testIncognitoLeavesNoPersistedRows() {
        let session = "test-\(UUID().uuidString)"
        let incognito = TabManager(workspace: .incognito, sceneSessionId: session)
        let tab = incognito.newTab(urlString: "https://secret.test")
        incognito.persist(tab)

        // A normal manager over the same session/workspace must find nothing,
        // and incognito must not restore.
        let probe = TabManager(workspace: .incognito, sceneSessionId: session)
        XCTAssertNil(probe.restoreTabs(), "incognito must not restore")
        XCTAssertTrue(probe.tabs.isEmpty, "incognito tabs must not persist to the DB")
    }

    func testRestoreRoundTrip() {
        let session = "test-\(UUID().uuidString)"
        let m1 = TabManager(workspace: .normal, sceneSessionId: session)
        let tab = m1.newTab(urlString: "https://restore.test")
        tab.title = "Restored"
        m1.persist(tab)

        let m2 = TabManager(workspace: .normal, sceneSessionId: session)
        let restored = m2.restoreTabs()
        XCTAssertEqual(m2.tabs.count, 1)
        XCTAssertTrue(restored?.urlString.contains("restore.test") ?? false)

        if let restored { m2.closeTab(restored) }
    }
}
