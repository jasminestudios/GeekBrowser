//
//  BrowseHistoryManager.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 21/2/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation

class BrowseHistoryItem {
    var title: String?
    var url: String?
    var urlWithoutProtocol: String?
    var id: Int?
    var datetime: Date?
}

class BrowseHistoryManager: NSObject {
    public static let shared = BrowseHistoryManager()
    var historyTable: HistoryTable
    
    override init() {
        historyTable = HistoryTable(connection: try! BrowserDatabase.shared().connection())
    }
    
    func add(url: String, title: String) {
        let urlWithoutHttps = deletingPrefix(str: url, prefix: "https://")
        let urlWithoutPrefix = deletingPrefix(str: urlWithoutHttps, prefix: "http://")

        let row = HistoryRow()
        
        row.url = url
        row.urlWithoutProtocol = urlWithoutPrefix
        row.title = title
        row.siteUrl = siteUrl(url: urlWithoutPrefix)
        
        historyTable.deleteTodayHistory(url: row.url!)
        let _ = historyTable.insert(item: row)
    }
    
    func list() -> [BrowseHistoryItem] {
        var items = [BrowseHistoryItem]()
        let rows = self.historyTable.list()
        
        for row in rows {
            let item = BrowseHistoryItem()
            item.title = row.title
            item.url = row.url
            item.id = row.id
            item.datetime = row.timestamp
            item.urlWithoutProtocol = row.urlWithoutProtocol
            
            items.append(item)
        }
        
        return items
    }
    
    public func find(_ text: String) -> [BrowseHistoryItem] {
        var items = [BrowseHistoryItem]()

        var rows = self.historyTable.find(title: text)
        let rowsUrl = self.historyTable.find(url: text)
        rows.append(contentsOf: rowsUrl)
        
        if (text.starts(with: "www.") == false) {
            let rowsWWWUrl = self.historyTable.find(url: "www." + text)
            rows.append(contentsOf: rowsWWWUrl)
        }
        
        for row in rows {
            let item = BrowseHistoryItem()
            item.title = row.title
            item.url = row.url
            item.id = row.id
            item.datetime = row.timestamp
            item.urlWithoutProtocol = row.urlWithoutProtocol
            
            items.append(item)
        }
        
        return items
    }
    
    func delete(id: Int) {
        self.historyTable.delete(id: id)
    }
    
    func deleteAll() {
        self.historyTable.deleteAll()
    }
    
    func suggest(url: String) -> String? {
        let urlWithoutHttps = deletingPrefix(str: url, prefix: "https://")
        let urlWithoutPrefix = deletingPrefix(str: urlWithoutHttps, prefix: "http://")
        
        var result = internalSuggest(url: "www." + urlWithoutPrefix)
        if (result == nil) {
            result = internalSuggest(url: urlWithoutPrefix)
        }

        return result
    }
    
    func internalSuggest(url: String) -> String? {
        let rows = historyTable.find(searchUrl: url)
        if (rows.count > 0) {
            var result = ""
            if (url.firstIndex(of: "/") != nil) {
                result = rows[0].urlWithoutProtocol!
            } else {
                result = rows[0].siteUrl!
            }
            
            result = deletingPrefix(str: result, prefix: url)
            return result
        } else {
            return nil
        }
    }
    
    func siteUrl(url: String) -> String {
        let index = url.firstIndex(of: "/")
        if (index != nil) {
            let site = url.prefix(upTo: index!)
            return String(site)
        } else {
            return url
        }
    }
    
    func deletingPrefix(str: String, prefix: String) -> String {
        guard str.hasPrefix(prefix.lowercased()) else { return str }
        return String(str.dropFirst(prefix.count))
    }
}
