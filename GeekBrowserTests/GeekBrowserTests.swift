import XCTest
@testable import GeekBrowser

final class GeekBrowserTests: XCTestCase {
    /// The view model opens or restores a tab on launch, so the address field
    /// should reflect a selected tab rather than being empty.
    func testViewModelOpensInitialTab() throws {
        let vm = BrowserViewModel()
        XCTAssertNotNil(vm.tabManager.selectedTab)
        XCTAssertFalse(vm.addressText.isEmpty)
    }
}
