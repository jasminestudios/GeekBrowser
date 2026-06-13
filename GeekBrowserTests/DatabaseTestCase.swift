import XCTest
@testable import GeekBrowser

/// Base class for tests that touch the database. Each test gets a fresh,
/// isolated database file in a temp directory (seeded from the bundled
/// `browser` template), so tests neither pollute the real app database nor
/// affect one another — fixing the ordering-dependent flakiness from sharing
/// one global database.
class DatabaseTestCase: XCTestCase {
    private var tempDir: URL!

    override func setUpWithError() throws {
        try super.setUpWithError()
        tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("geekbrowser-tests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        let db = SQLiteDatabase(name: "browser-test", templateName: "browser", directory: tempDir)
        BrowserDatabase.setSharedForTesting(db)
    }

    override func tearDownWithError() throws {
        BrowserDatabase.setSharedForTesting(nil)
        if let tempDir { try? FileManager.default.removeItem(at: tempDir) }
        try super.tearDownWithError()
    }
}
