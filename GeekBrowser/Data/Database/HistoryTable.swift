//
//  HistoryTable.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 21/2/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation
import SQLite

class HistoryRow {
    var id: Int?
    var title: String?
    var url: String?
    var urlWithoutProtocol: String?
    var siteUrl: String?
    var timestamp: Date?
}

class HistoryTable: SQLiteTable {
    let queryLimit = 100
    private let ID = Expression<Int?>("id")
    private let TITLE = Expression<String?>("title")
    private let URL = Expression<String?>("url")
    private let URL_WITHOUT_PROTOCOL = Expression<String?>("url_without_protocol")
    private let SITE_URL = Expression<String?>("siteurl")
    private let TIMESTAMP = Expression<Date?>("timestamp")
    private let FAVICON = Expression<Blob?>("favicon")

    init(connection: Connection) {
        super.init(connection: connection, tableName: "history")
    }
    
    func insert(item: HistoryRow) -> Int {
        let insert = self.table.insert(TITLE <- item.title, URL <- item.url, SITE_URL <- item.siteUrl, URL_WITHOUT_PROTOCOL <- item.urlWithoutProtocol, TIMESTAMP <- Date())
        return self.run(insert)!
    }
    
    func delete(id: Int) {
        let delete = self.table.filter(ID == id).delete()
        self.run(delete)
    }
    
    func deleteAll() {
        let delete = self.table.delete()
        self.run(delete)
    }
    
    func deleteTodayHistory(url: String) {
        let calendar = Calendar.current
        let start = calendar.date(bySettingHour: 0, minute: 0, second: 0, of: Date())!
        let end = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: Date())!
        let delete = self.table.filter(start...end ~= TIMESTAMP).filter(url == URL).delete()
        self.run(delete)
    }
    
    func exist(id: Int) -> Bool {
        let rows = internalList(query: self.table.filter(ID == id).limit(queryLimit))
        return (rows.count > 0)
    }
    
    func find(searchUrl: String) -> [HistoryRow] {
        let rows = internalList(query: self.table.filter(URL_WITHOUT_PROTOCOL.like(searchUrl + "%")).limit(5))
        return rows
    }
    
    func find(url: String) -> [HistoryRow] {
        let rows = internalList(query: self.table.select(ID, URL, TITLE, SITE_URL, TIMESTAMP, URL_WITHOUT_PROTOCOL).filter(URL_WITHOUT_PROTOCOL.like(url + "%")).order(ID.desc).limit(3))
        
        return rows
    }
    
    func find(title: String) -> [HistoryRow] {
        let rows = internalList(query: self.table.select(ID, URL, TITLE, SITE_URL, TIMESTAMP, URL_WITHOUT_PROTOCOL).filter(TITLE.like(title + "%")).order(ID.desc).limit(3))
        
        return rows
    }
    
    func list() -> [HistoryRow] {
        return internalList(query: self.table.order(ID.desc).limit(queryLimit))
    }
    
    func listToday() -> [HistoryRow] {
        let calendar = Calendar.current
        let start = calendar.date(bySettingHour: 0, minute: 0, second: 0, of: Date())!
        let end = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: Date())!
        
        return internalList(query: self.table.filter(start...end ~= TIMESTAMP).order(ID.desc).limit(queryLimit))
    }
    
    private func internalList(query : QueryType) -> [HistoryRow] {
        var items = [HistoryRow]()
        let rows = self.select(query)
        
        for row in rows! {
            let item = HistoryRow()
            item.id = row[ID]
            item.url = row[URL]
            item.title = row[TITLE]
            item.siteUrl = row[SITE_URL]
            item.timestamp = row[TIMESTAMP]
            item.urlWithoutProtocol = row[URL_WITHOUT_PROTOCOL]

            items.append(item)
        }
        
        return items
    }
    
    func getTitle(id: Int) -> String? {
        let rows = self.select(self.table.filter(ID == id).select(TITLE).limit(1))
        
        var title:String? = nil
        for row in rows! {
            if (row[TITLE] != nil) {
                title = row[TITLE]
            }
            break
        }
        
        return title
    }
}
