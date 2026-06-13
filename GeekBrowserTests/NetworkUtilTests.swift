import XCTest
@testable import GeekBrowser

final class NetworkUtilTests: XCTestCase {
    func testValidURLs() {
        XCTAssertTrue(NetworkUtil.isValidUrl(url: "https://www.apple.com"))
        XCTAssertTrue(NetworkUtil.isValidUrl(url: "http://example.com/path?q=1"))
    }

    func testInvalidURLs() {
        XCTAssertFalse(NetworkUtil.isValidUrl(url: "hello world"))
        XCTAssertFalse(NetworkUtil.isValidUrl(url: "just text"))
    }

    func testIPv4Validation() {
        XCTAssertTrue(NetworkUtil.validateIPv4("192.168.0.1"))
        XCTAssertFalse(NetworkUtil.validateIPv4("999.1.1.1"))
    }

    func testIPv6Validation() {
        XCTAssertTrue(NetworkUtil.validateIPv6("::1"))
        XCTAssertFalse(NetworkUtil.validateIPv6("not-an-ip"))
    }

    func testStringIsNumeric() {
        XCTAssertTrue("42".isNumeric)
        XCTAssertFalse("4a2".isNumeric)
        XCTAssertFalse("".isNumeric)
    }
}
