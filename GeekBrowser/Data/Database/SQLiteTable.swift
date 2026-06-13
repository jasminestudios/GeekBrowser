//
//  SQLiteTable.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 8/2/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation
import SQLite
import os

class SQLiteTable: NSObject {
    private let _table: Table
    private let _connection: Connection
    
    var table: Table {
        get {
            return self._table
        }
    }
    
    var connection: Connection {
        get {
            return _connection
        }
    }
    
    init(connection: Connection, tableName: String) {
        self._table = Table(tableName)
        self._connection = connection
    }
    
    func count() -> Int? {
        do {
            return try connection.scalar(self._table.count)
        } catch {
            os_log(.error, "%s", error.localizedDescription)
            return nil
        }
    }
    
    func run(_ query: Insert) -> Int? {
        do {
            return Int(try connection.run(query))
        } catch {
            os_log(.error, "%s", error.localizedDescription)
            return nil
        }
    }
    
    func run(_ query: Update) -> Int? {
        do {
            return Int(try connection.run(query))
        } catch {
            os_log(.error, "%s", error.localizedDescription)
            return nil
        }
    }
    
    func run(_ query: Delete) {
        do {
            try connection.run(query)
        } catch {
            os_log(.error, "%s", error.localizedDescription)
        }
    }
    
    func select(_ query: QueryType) -> AnySequence<Row>? {
        do {
            return try connection.prepare(query)
        } catch {
            os_log(.error, "%s", error.localizedDescription)
            return nil
        }
    }
}
