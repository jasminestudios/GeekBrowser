import XCTest
@testable import GeekBrowser

final class URLShareTests: XCTestCase {
    func testOpenURLDeepLink() {
        let encoded = "https://apple.com".addingPercentEncoding(withAllowedCharacters: .alphanumerics)!
        let url = URL(string: "geekbrowser://open-url?url=\(encoded)")!
        let share = URLShare.parseUrl(url: url)
        XCTAssertEqual(share?.type, .openGeekBrowserUrl)
        XCTAssertEqual(share?.url, "https://apple.com")
    }

    func testOpenTextDeepLink() {
        let encoded = "hello world".addingPercentEncoding(withAllowedCharacters: .alphanumerics)!
        let url = URL(string: "geekbrowser://open-text?text=\(encoded)")!
        let share = URLShare.parseUrl(url: url)
        XCTAssertEqual(share?.type, .openGeekBrowserSearch)
        XCTAssertEqual(share?.text, "hello world")
    }

    func testPlainHTTPS() {
        let share = URLShare.parseUrl(url: URL(string: "https://swift.org")!)
        XCTAssertEqual(share?.type, .openHttps)
        XCTAssertEqual(share?.url, "https://swift.org")
    }

    func testUnknownSchemeIsNil() {
        XCTAssertNil(URLShare.parseUrl(url: URL(string: "mailto:foo@bar.com")!))
    }
}
