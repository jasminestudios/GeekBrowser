//
//  FaviconTable.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 13/4/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation
import SQLite

class FaviconRow {
    var id: Int?
    var domain: String?
    var faviconUrl: String?
    var timestamp: Date?
}

class FaviconTable: SQLiteTable {
    let queryLimit = 100
    private let ID = Expression<Int?>("id")
    private let DOMAIN = Expression<String?>("domain")
    private let FAVICON_URL = Expression<String?>("favicon_url")
    private let TIMESTAMP = Expression<Date?>("timestamp")

    init(connection: Connection) {
        super.init(connection: connection, tableName: "favicon")
    }
    
    func insert(item: FaviconRow) -> Int {
        let insert = self.table.insert(DOMAIN <- item.domain, FAVICON_URL <- item.faviconUrl, TIMESTAMP <- Date())
        return self.run(insert)!
    }
    
    func delete(id: Int) {
        let delete = self.table.filter(ID == id).delete()
        self.run(delete)
    }
    
    func exist(id: Int) -> Bool {
        let rows = internalList(query: self.table.filter(ID == id))
        return (rows.count > 0)
    }
    
    func search(_ domain: String) -> FaviconRow? {
        let rows = internalList(query: self.table.filter(DOMAIN == domain))
        if (rows.count > 0) {
            return rows[0]
        } else {
            return nil
        }
    }
    
    func list(_ parentId: Int?) -> [FaviconRow] {
        return internalList(query: self.table.order(ID.desc))
    }
    
    private func internalList(query : QueryType) -> [FaviconRow] {
        var items = [FaviconRow]()
        let rows = self.select(query.limit(queryLimit))
        
        for row in rows! {
            let item = FaviconRow()
            item.id = row[ID]
            item.domain = row[DOMAIN]
            item.faviconUrl = row[FAVICON_URL]
            
            items.append(item)
        }
        
        return items
    }
}
