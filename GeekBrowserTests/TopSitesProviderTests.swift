import XCTest
@testable import GeekBrowser

final class TopSitesProviderTests: DatabaseTestCase {
    func testAggregatesAndRanksByVisits() {
        let history = BrowseHistoryManager()
        let token = UUID().uuidString.prefix(8).lowercased()
        let hostA = "a-\(token).example"   // visited more
        let hostB = "b-\(token).example"   // visited once

        history.add(url: "https://\(hostA)/", title: "Site A")
        history.add(url: "https://\(hostA)/page2", title: "Site A")
        history.add(url: "https://\(hostA)/page3", title: "Site A")
        history.add(url: "https://\(hostB)/", title: "Site B")

        let sites = TopSitesProvider().topSites(limit: 100)
        let a = sites.first { $0.host == hostA }
        let b = sites.first { $0.host == hostB }

        XCTAssertNotNil(a)
        XCTAssertNotNil(b)
        XCTAssertGreaterThanOrEqual(a!.visits, b!.visits)
        XCTAssertGreaterThanOrEqual(a!.visits, 3)

        // cleanup
        for item in history.find(String(token)) {
            if let id = item.id { history.delete(id: id) }
        }
    }
}
