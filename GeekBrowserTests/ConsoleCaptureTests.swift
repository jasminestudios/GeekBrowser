import XCTest
import Combine
@testable import GeekBrowser

final class ConsoleCaptureTests: XCTestCase {
    private var bag = Set<AnyCancellable>()

    func testCapturesConsoleLogFromPage() {
        let tab = TabModel(id: -12345)
        let expectation = expectation(description: "console.log captured")

        tab.$consoleEntries
            .sink { entries in
                if entries.contains(where: { $0.text.contains("hello-from-test") && $0.level == .error }) {
                    expectation.fulfill()
                }
            }
            .store(in: &bag)

        let html = "<html><body><script>console.error('hello-from-test');</script></body></html>"
        let dataURL = URL(string: "data:text/html;base64,\(Data(html.utf8).base64EncodedString())")!
        tab.loadURL(dataURL)

        wait(for: [expectation], timeout: 10)
    }
}
