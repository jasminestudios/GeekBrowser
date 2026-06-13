import XCTest
@testable import GeekBrowser

final class GeekBrowserTests: XCTestCase {
    /// P0 sanity check that the test target builds and runs against the app module.
    func testSkeletonBuilds() throws {
        let vm = BrowserViewModel()
        XCTAssertEqual(vm.addressText, "")
    }
}
