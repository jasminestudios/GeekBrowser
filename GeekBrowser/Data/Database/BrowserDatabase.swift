//
//  BrowserDatabase.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 20/1/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation

class BrowserDatabase: NSObject {
    private static var _shared: SQLiteDatabase?
    public static func shared() -> SQLiteDatabase {
        if (_shared == nil) {
            _shared = SQLiteDatabase(name: "browser")
//            _shared?.clean()
            _shared?.updateIfNeeded()
            _shared?.initialize()
        }

        return _shared!
    }

    /// Test hook: point the shared database at an isolated database (e.g. a temp
    /// copy seeded from the `browser` template) so tests don't pollute the real
    /// app database or interfere with one another. Pass `nil` to restore the
    /// default lookup.
    static func setSharedForTesting(_ database: SQLiteDatabase?) {
        _shared = database
        database?.initialize()
    }
}
