import XCTest
import WebKit
@testable import GeekBrowser

final class LinkHintsTests: XCTestCase {
    /// Verifies the injected Vimium link-hint engine loads and builds hint
    /// markers over a page's links when activated.
    func testActivatingLinkHintsBuildsMarkers() {
        let tab = TabModel(id: -100)
        // The hint engine only marks *visible* links, which needs real layout —
        // give the (offscreen) web view a viewport size.
        tab.webView.frame = CGRect(x: 0, y: 0, width: 390, height: 800)
        let loaded = expectation(description: "page loaded")

        // Load a page with a few links, then poll until the DOM is ready.
        let html = """
        <html><body>
          <a href="https://a.example/1">one</a>
          <a href="https://b.example/2">two</a>
          <a href="https://c.example/3">three</a>
        </body></html>
        """
        let url = URL(string: "data:text/html;base64,\(Data(html.utf8).base64EncodedString())")!
        tab.webView.load(URLRequest(url: url))

        // Wait for the document to be interactive before activating hints.
        func waitForBody(_ attempt: Int) {
            tab.webView.evaluateJavaScript("document.querySelectorAll('a').length") { value, _ in
                if (value as? Int ?? 0) >= 3 { loaded.fulfill() }
                else if attempt < 40 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { waitForBody(attempt + 1) }
                } else { loaded.fulfill() }
            }
        }
        waitForBody(0)
        wait(for: [loaded], timeout: 15)

        let counted = expectation(description: "hint markers built")
        tab.webView.evaluateJavaScript(
            "settings.linkHintCharacters='abcde'; activateLinkHintsMode(false,false); hintMarkers.length"
        ) { value, error in
            XCTAssertNil(error, "link-hint JS should run without error")
            XCTAssertEqual(value as? Int, 3, "a hint marker should be built for each link")
            counted.fulfill()
        }
        wait(for: [counted], timeout: 5)
    }
}
