import XCTest

/// UI tests that exercise the interactive flows which can't be reached from unit
/// tests (they require real taps): incognito toggle, settings sheet, console
/// panel. This is the reproducible replacement for manual tapping.
final class BrowserUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launch()
        return app
    }

    func testIncognitoToggleShowsPrivateBanner() {
        let app = launch()
        let incognito = app.buttons["incognitoButton"]
        XCTAssertTrue(incognito.waitForExistence(timeout: 10))

        // Query by visible text — container accessibilityIdentifiers don't
        // reliably surface as queryable elements in SwiftUI XCUITest.
        let banner = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Private Browsing'")).firstMatch
        XCTAssertFalse(banner.exists)
        incognito.tap()
        XCTAssertTrue(banner.waitForExistence(timeout: 5),
                      "private banner should appear in incognito mode")

        incognito.tap()
        XCTAssertFalse(banner.exists,
                       "private banner should disappear when leaving incognito")
    }

    func testAddressFieldIsTypable() {
        let app = launch()
        let field = app.textFields["addressField"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText("example.com")
        XCTAssertEqual(field.value as? String, "example.com",
                       "the address field must accept typed input")
    }

    func testSettingsSheetOpens() {
        let app = launch()
        let settings = app.buttons["settingsButton"]
        XCTAssertTrue(settings.waitForExistence(timeout: 10))
        settings.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5),
                      "settings sheet should present")
    }

    func testConsolePanelToggles() {
        let app = launch()
        let console = app.buttons["consoleButton"]
        XCTAssertTrue(console.waitForExistence(timeout: 10))
        console.tap()
        // The panel header shows a "Console" label.
        XCTAssertTrue(app.staticTexts["Console"].waitForExistence(timeout: 5),
                      "console panel should appear")
    }
}
