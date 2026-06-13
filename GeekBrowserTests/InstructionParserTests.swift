import XCTest
@testable import GeekBrowser

final class InstructionParserTests: XCTestCase {
    private let parser = InstructionParser.shared

    func testRecognizesURL() {
        let i = parser.parse(str: "https://apple.com")
        XCTAssertEqual(i?.type, .url)
        XCTAssertEqual(i?.url, "https://apple.com")
    }

    func testBareDomainGetsHTTPPrefix() {
        let i = parser.parse(str: "apple.com")
        XCTAssertEqual(i?.type, .url)
        XCTAssertEqual(i?.url, "http://apple.com")
    }

    func testWebSearchFallback() {
        let i = parser.parse(str: "hello world")
        XCTAssertEqual(i?.type, .webSearch)
        XCTAssertEqual(i?.searchString, "hello world")
    }

    func testTextSearchWithSlash() {
        let i = parser.parse(str: "/needle")
        XCTAssertEqual(i?.type, .textSearch)
        XCTAssertEqual(i?.searchString, "needle")
    }

    func testCommandParsing() {
        let i = parser.parse(str: ":set adblock=true")
        XCTAssertEqual(i?.type, .command)
        XCTAssertEqual(i?.command, .set)
        XCTAssertEqual(i?.commandString, "set")
        XCTAssertEqual(i?.arguments.first?.key, "adblock")
        XCTAssertEqual(i?.arguments.first?.value, "true")
    }

    func testNumericCommandIsOpenIndex() {
        let i = parser.parse(str: ":3")
        XCTAssertEqual(i?.command, .openIndex)
    }

    func testUnknownCommand() {
        let i = parser.parse(str: ":bogus")
        XCTAssertEqual(i?.command, .unknown)
    }
}
