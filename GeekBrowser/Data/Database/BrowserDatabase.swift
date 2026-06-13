//
//  BrowserDatabase.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 20/1/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation
import SQLite

class BrowserDatabase: NSObject {
    private static var _shared: SQLiteDatabase?
    private static var _connection: Connection?

    public static func shared() -> SQLiteDatabase {
        if (_shared == nil) {
            _shared = SQLiteDatabase(name: "browser")
//            _shared?.clean()
            _shared?.updateIfNeeded()
            _shared?.initialize()
        }

        return _shared!
    }

    /// A single shared connection for all managers/tables. Replaces the
    /// `try! BrowserDatabase.shared().connection()` scattered across managers:
    /// on failure it degrades to an in-memory database (so the app keeps running
    /// instead of crashing) rather than force-unwrapping a thrown error.
    static func connection() -> Connection {
        if let _connection { return _connection }
        let connection = (try? shared().connection()) ?? (try? Connection(.inMemory)) ?? Connection.makeUnsafeFallback()
        _connection = connection
        return connection
    }

    /// Test hook: point the shared database at an isolated database (e.g. a temp
    /// copy seeded from the `browser` template) so tests don't pollute the real
    /// app database or interfere with one another. Pass `nil` to restore the
    /// default lookup.
    static func setSharedForTesting(_ database: SQLiteDatabase?) {
        _shared = database
        _connection = nil   // drop the cached connection so it rebinds to the test DB
        database?.initialize()
    }
}

private extension Connection {
    /// Last-resort connection used only if even an in-memory database can't be
    /// opened (effectively never). Kept isolated so the public API stays
    /// non-throwing.
    static func makeUnsafeFallback() -> Connection {
        // swiftlint:disable:next force_try
        try! Connection(.temporary)
    }
}
