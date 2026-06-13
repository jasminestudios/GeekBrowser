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
}
