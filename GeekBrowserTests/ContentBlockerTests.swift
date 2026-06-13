import XCTest
import WebKit
@testable import GeekBrowser

final class ContentBlockerTests: XCTestCase {
    /// Proves the bundled blockerList.json is valid and compiles into a
    /// WKContentRuleList (the main failure mode is malformed/unsupported rules).
    func testRuleListCompiles() {
        let expectation = expectation(description: "rule list compiles")
        ContentBlocker.shared.ruleList { list in
            XCTAssertNotNil(list, "blockerList.json should compile into a content rule list")
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 20)
    }
}
