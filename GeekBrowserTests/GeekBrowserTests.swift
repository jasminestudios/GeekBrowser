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

    func testIncognitoToggle() throws {
        let vm = BrowserViewModel()
        XCTAssertFalse(vm.isIncognito)
        let normalManager = vm.tabManager

        vm.toggleWorkspace()
        XCTAssertTrue(vm.isIncognito)
        XCTAssertTrue(vm.tabManager !== normalManager, "should switch to the incognito manager")
        XCTAssertNotNil(vm.tabManager.selectedTab, "incognito workspace should have a tab")
        XCTAssertEqual(vm.tabManager.workspace, .incognito)

        vm.toggleWorkspace()
        XCTAssertFalse(vm.isIncognito)
        XCTAssertTrue(vm.tabManager === normalManager)
    }
}
