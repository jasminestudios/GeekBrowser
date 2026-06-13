import XCTest
@testable import GeekBrowser

final class GeekBrowserTests: DatabaseTestCase {
    /// The view model always has a selected tab on launch (an empty start-page
    /// tab on a clean install, or a restored one). The address field may be
    /// empty for the start page, so it is not asserted here.
    func testViewModelOpensInitialTab() throws {
        let vm = BrowserViewModel()
        XCTAssertNotNil(vm.tabManager.selectedTab)
    }
}
