//
//  TabTable.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 8/2/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import UIKit
import SQLite

class TabRow {
    var id: Int?
    var workspace: Int?
    var index: Int?
    var title: String?
    var url: String?
    var desktopMode: Int?
    var darkMode: Int?
    var sceneSessionId: String?
}

class TabTable: SQLiteTable {
    let queryLimit = 1000
    private let ID = Expression<Int?>("id")
    private let TITLE = Expression<String?>("title")
    private let URL = Expression<String?>("url")
    private let INDEX = Expression<Int?>("index")
    private let IMAGE = Expression<Blob?>("image")
    private let WORKSPACE = Expression<Int?>("workspace")
    private let DESKTOPMODE = Expression<Int?>("desktopmode")
    private let DARKMODE = Expression<Int?>("darkmode")
    private let SESSION = Expression<String?>("session")

    init(connection: Connection) {
        super.init(connection: connection, tableName: "tab")
    }
    
    func insert(item: TabRow) -> Int {
        let insert = self.table.insert(WORKSPACE <- item.workspace, INDEX <- item.index, TITLE <- item.title, URL <- item.url, DESKTOPMODE <- item.desktopMode, DARKMODE <- item.darkMode, SESSION <- item.sceneSessionId)
        return self.run(insert)!
    }
    
    func new() -> Int {
        let insert = self.table.insert(INDEX <- -1)
        return self.run(insert)!
    }
    
    func update(item: TabRow) {
        let update = self.table.filter(ID == item.id).update(WORKSPACE <- item.workspace, INDEX <- item.index, TITLE <- item.title, URL <- item.url, DESKTOPMODE <- item.desktopMode, DARKMODE <- item.darkMode, SESSION <- item.sceneSessionId)
        let _ = self.run(update)
    }
    
    func updateImage(id: Int, image: UIImage) {
        let datatypeValue = image.jpegData(compressionQuality: 0.25)!.datatypeValue
//        let datatypeValue = image.pngData()!.datatypeValue
        
        let update = self.table.filter(ID == id).update(IMAGE <- datatypeValue)
        let _ = self.run(update)
    }
    
    func getImage(id: Int) -> UIImage? {
        let rows = self.select(self.table.filter(ID == id).select(IMAGE).limit(1))
        
        var image:UIImage? = nil
        for row in rows! {
            if (row[IMAGE] != nil) {
                image = UIImage(data: Data.fromDatatypeValue(row[IMAGE]!))!
            }
            break
        }
        
        return image
    }
    
    func delete(id: Int) {
        let delete = self.table.filter(ID == id).delete()
        self.run(delete)
    }
    
    func deleteAll() {
        let delete = self.table.delete()
        self.run(delete)
    }
    
    func exist(id: Int) -> Bool {
        let rows = internalList(query: self.table.filter(ID == id))
        return (rows.count > 0)
    }
    
    func list(sceneSessionId: String, workspace: Workspace) -> [TabRow] {
        return internalList(query: self.table.filter(SESSION == sceneSessionId && WORKSPACE == workspace.rawValue).order(ID.desc))
    }
    
    func find(sceneSessionId: String, workspace: Workspace, text: String) -> [TabRow] {
        let rows = internalList(query: self.table.filter(SESSION == sceneSessionId && TITLE.like("%" + text + "%")).limit(5))
        return rows
    }
    
    private func internalList(query : QueryType) -> [TabRow] {
        var items = [TabRow]()
        let rows = self.select(query.limit(queryLimit))
        
        for row in rows! {
            let item = TabRow()
            item.id = row[ID]
            item.index = row[INDEX]
            item.url = row[URL]
            item.title = row[TITLE]
            item.workspace = row[WORKSPACE]
            item.desktopMode = row[DESKTOPMODE]
            item.darkMode = row[DARKMODE]
            item.sceneSessionId = row[SESSION]

            items.append(item)
        }
        
        return items
    }
}
