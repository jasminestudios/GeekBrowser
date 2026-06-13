//
//  MetaTable.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 23/3/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation
import SQLite

class MetadataTable: SQLiteTable {
    let queryLimit = 10
    private let NAME = Expression<String?>("name")
    private let VALUE = Expression<String?>("value")
    
    init(connection: Connection) {
        super.init(connection: connection, tableName: "metadata")
    }
    
    func getVersion() -> String? {
        return get(name: "version")
    }
    
    func get(name: String) -> String? {
        let value = internalGet(query: self.table.filter(NAME == name))
        return value
    }
    
    private func internalGet(query : QueryType) -> String? {
        let rows = self.select(query.limit(queryLimit))
        
        for row in rows! {
            let value = row[VALUE]
            return value
        }
        
        return nil
    }
}
