//
//  OfflineItemData.swift
//  Vav
//
//  Created by Minwoo Lee on 23/12/2018.
//  Copyright © 2018 Minwoo Lee. All rights reserved.
//

import Foundation
import SQLite

class CommandHistoryRow {
    var id: Int?
    var command: String?
    var timestamp: Date?
}

class CommandHistoryTable: SQLiteTable {
    private let queryLimit = 1
    private let ID = Expression<Int?>("id")
    private let COMMAND = Expression<String?>("command")
    private let TIMESTAMP = Expression<Date?>("timestamp")
    
    init(connection: Connection) {
        super.init(connection: connection, tableName: "command_history")
    }
    
    func insert(item: CommandHistoryRow) {
        let insert = self.table.insert(COMMAND <- item.command, TIMESTAMP <- Date())
        let _ = self.run(insert)
    }
    
    func last() -> CommandHistoryRow? {
        let items = internalList(query: self.table.order(ID.desc))
        
        if (items.count > 0) {
            return items[0]
        } else {
            return nil
        }
    }
    
    func prev(id: Int) -> CommandHistoryRow? {
        let items = internalList(query: self.table.filter(ID < id).order(ID.desc))
        
        if (items.count > 0) {
            return items[0]
        } else {
            return nil
        }
    }
    
    func next(id: Int) -> CommandHistoryRow? {
        let items = internalList(query: self.table.filter(ID > id).order(ID.asc))
        
        if (items.count > 0) {
            return items[0]
        } else {
            return nil
        }
    }
    
    func list() -> [CommandHistoryRow] {
        return internalList(query: self.table.order(ID.desc))
    }
    
    private func internalList(query : QueryType) -> [CommandHistoryRow] {
        var items = [CommandHistoryRow]()
        let rows = self.select(query.limit(queryLimit))
        
        if (rows != nil) {
            for row in rows! {
                let item = CommandHistoryRow()
                item.id = row[ID]
                item.command = row[COMMAND]
                item.timestamp = row[TIMESTAMP]
                
                items.append(item)
            }
        }
        
        return items
    }
}
