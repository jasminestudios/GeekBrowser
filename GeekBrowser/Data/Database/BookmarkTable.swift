//
//  BookmarkTable.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 29/3/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation
import SQLite

class BookmarkRow {
    var id: Int?
    var index: Int?
    var title: String?
    var type: String?
    var url: String?
    var urlWithoutProtocol: String?
    var siteUrl: String?
    var timestamp: Date?
    var parentId: Int?
}

class BookmarkTable: SQLiteTable {
    let queryLimit = 100
    private let ID = Expression<Int?>("id")
    private let INDEX = Expression<Int?>("index")
    private let TITLE = Expression<String?>("title")
    private let URL = Expression<String?>("url")
    private let URL_WITHOUT_PROTOCOL = Expression<String?>("url_without_protocol")
    private let SITE_URL = Expression<String?>("siteurl")
    private let TYPE = Expression<String?>("type")
    private let TIMESTAMP = Expression<Date?>("timestamp")
    private let FAVICON = Expression<Blob?>("favicon")
    private let PARENT = Expression<Int?>("parent")
    
    init(connection: Connection) {
        super.init(connection: connection, tableName: "bookmark")
    }
    
    func new() -> Int {
        let insert = self.table.insert(INDEX <- -1)
        return self.run(insert)!
    }
    
    func insert(item: BookmarkRow) -> Int {
        let insert = self.table.insert(TITLE <- item.title, INDEX <- item.index, URL <- item.url, SITE_URL <- item.siteUrl, TYPE <- item.type, URL_WITHOUT_PROTOCOL <- item.urlWithoutProtocol, PARENT <- item.parentId, TIMESTAMP <- Date())
        return self.run(insert)!
    }
    
    func update(item: BookmarkRow) {
        let update = self.table.filter(ID == item.id).update(TITLE <- item.title, INDEX <- item.index, URL <- item.url, SITE_URL <- item.siteUrl, TYPE <- item.type, URL_WITHOUT_PROTOCOL <- item.urlWithoutProtocol, PARENT <- item.parentId, TIMESTAMP <- Date())
        let _ = self.run(update)
    }

    func delete(id: Int) {
        let delete = self.table.filter(ID == id).delete()
        self.run(delete)
    }
    
    func exist(id: Int) -> Bool {
        let rows = internalList(query: self.table.filter(ID == id).limit(1))
        return (rows.count > 0)
    }
    
    func list(_ parentId: Int?) -> [BookmarkRow] {
        return internalList(query: self.table.filter(PARENT == parentId).order(INDEX.asc).limit(queryLimit))
    }
    
    func find(_ text: String) -> [BookmarkRow] {
        var rows = internalList(query: self.table.filter(URL_WITHOUT_PROTOCOL.like(text + "%")).order(INDEX.asc).limit(3))
        let titleRows = internalList(query: self.table.filter(TITLE.like(text + "%")).order(INDEX.asc).limit(3))
        
        rows.append(contentsOf: titleRows)
        return rows
    }
    
    private func internalList(query : QueryType) -> [BookmarkRow] {
        var items = [BookmarkRow]()
        let rows = self.select(query)
        
        for row in rows! {
            let item = BookmarkRow()
            item.id = row[ID]
            item.index = row[INDEX]
            item.url = row[URL]
            item.title = row[TITLE]
            item.siteUrl = row[SITE_URL]
            item.timestamp = row[TIMESTAMP]
            item.urlWithoutProtocol = row[URL_WITHOUT_PROTOCOL]
            item.parentId = row[PARENT]
            
            items.append(item)
        }
        
        return items
    }
}
