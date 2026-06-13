//
//  BookmarkManager.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 29/3/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation

class BookmarkItem {
    enum ItemType: String {
        case folder = "folder"
        case bookmark = "bookmark"
    }
    
    var title: String?
    var type: ItemType?
    var url: String?
    var urlWithoutProtocol: String?
    var siteUrl: String?
    var id: Int?
    var datetime: Date?
    var index: Int?
    
    init(url: String, title: String) {
        self.url = url
        self.title = title
    }
    
    init() {
    }
}

class BookmarkManager: NSObject {
    public static let shared = BookmarkManager()
    var bookmarkTable: BookmarkTable
    
    override init() {
        bookmarkTable = BookmarkTable(connection: try! BrowserDatabase.shared().connection())
    }
    
    public func addBookmark(url: String, title: String, parentId: Int? = nil) -> Int? {
        let urlWithoutHttps = deletingPrefix(str: url, prefix: "https://")
        let urlWithoutPrefix = deletingPrefix(str: urlWithoutHttps, prefix: "http://")
        
        if (exist(url: url, parentId: parentId) == false) {
            var items = list(parentId)
            let newItem = BookmarkItem()
            
            newItem.id = bookmarkTable.new()
            newItem.title = title
            newItem.url = url
            newItem.type = .bookmark
            newItem.urlWithoutProtocol = urlWithoutPrefix
            newItem.siteUrl = siteUrl(url: url)
            newItem.index = -1
            
            items.insert(newItem, at: 0)
            
            updateBookmarks(items: items)
            
            return newItem.id
        }
        
        return nil
    }
    
    public func arrangeBookmark(parentId: Int? = nil, from: Int, to: Int) {
        var items = list(parentId)

        if (from < 0 || to < 0 || from >= items.count || to >= items.count) {
            return
        }
        
        let fromItem = items[from]
        items.remove(at: from)
        items.insert(fromItem, at: to)
        
        updateBookmarks(items: items)
    }
    
    private func updateBookmarks(items: [BookmarkItem]) {
        for i in 0...items.count - 1 {
            update(index: i, item: items[i])
        }
    }
    
    private func update(index: Int, item: BookmarkItem) {
        let row = BookmarkRow()

        row.id = item.id
        row.url = item.url
        row.urlWithoutProtocol = item.urlWithoutProtocol
        row.title = item.title
        row.siteUrl = item.siteUrl
        row.parentId = nil
        row.type = BookmarkItem.ItemType.bookmark.rawValue
        row.index = index
        
        self.bookmarkTable.update(item: row)
    }
    
    public func list(_ parentId: Int?) -> [BookmarkItem] {
        var items = [BookmarkItem]()
        let rows = self.bookmarkTable.list(parentId)
        
        for row in rows {
            let item = BookmarkItem()
            item.title = row.title
            item.url = row.url
            item.id = row.id
            item.datetime = row.timestamp
            item.siteUrl = row.siteUrl
            item.urlWithoutProtocol = row.urlWithoutProtocol
            
            items.append(item)
        }
        
        return items
    }
    
    public func delete(id: Int) {
        self.bookmarkTable.delete(id: id)
    }
    
    public func find(_ text: String) -> [BookmarkItem] {
        var items = [BookmarkItem]()
        let rows = self.bookmarkTable.find(text)
        
        for row in rows {
            let item = BookmarkItem()
            item.title = row.title
            item.url = row.url
            item.id = row.id
            item.datetime = row.timestamp
            item.siteUrl = row.siteUrl
            item.urlWithoutProtocol = row.urlWithoutProtocol
            
            items.append(item)
        }
        
        return items
    }
    
    private func exist(url: String, parentId: Int?) -> Bool {
        let rows = self.list(parentId)
        return rows.contains(where: {$0.url == url})
    }
    
    private func siteUrl(url: String) -> String {
        let index = url.firstIndex(of: "/")
        if (index != nil) {
            let site = url.prefix(upTo: index!)
            return String(site)
        } else {
            return url
        }
    }
    
    private func deletingPrefix(str: String, prefix: String) -> String {
        guard str.hasPrefix(prefix) else { return str }
        return String(str.dropFirst(prefix.count))
    }
}
