//
//  SessionTable.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 24/5/2020.
//  Copyright © 2020 Minwoo Lee. All rights reserved.
//

import Foundation
import SQLite

class SessionRow {
    var sessionId: String?
    var normalTabIndex: Int?
    var incognitoTabIndex: Int?
    var currentWorkspace: Int?
}

class SessionTable: SQLiteTable {
    let queryLimit = 1
    private let NORMAL_TAB_INDEX = Expression<Int?>("normal_tab_index")
    private let INCOGNITO_TAB_INDEX = Expression<Int?>("incognito_tab_index")
    private let CURRENT_WORKSPACE = Expression<Int?>("current_workspace")
    private let SESSION_ID = Expression<String?>("session_id")
    private let TIMESTAMP = Expression<Date?>("timestamp")

    init(connection: Connection) {
        super.init(connection: connection, tableName: "session")
    }
    
    public func new(sessionId: String) -> Int {
        let insert = self.table.insert(SESSION_ID <- sessionId, TIMESTAMP <- Date())
        return self.run(insert)!
    }
    
    public func update(sessionId: String, normalTabIndex: Int) -> Int {
        let update = self.table.filter(SESSION_ID == sessionId).update(NORMAL_TAB_INDEX <- normalTabIndex, TIMESTAMP <- Date())
        return self.run(update)!
    }
    
    public func update(sessionId: String, incognitoTabIndex: Int) -> Int {
        let update = self.table.filter(SESSION_ID == sessionId).update(INCOGNITO_TAB_INDEX <- incognitoTabIndex, TIMESTAMP <- Date())
        return self.run(update)!
    }
    
    public func update(sessionId: String, currentWorkspace: Int) -> Int {
        let update = self.table.filter(SESSION_ID == sessionId).update(CURRENT_WORKSPACE <- currentWorkspace, TIMESTAMP <- Date())
        return self.run(update)!
    }
    
    func delete(sessionId: String) {
        let delete = self.table.filter(SESSION_ID == sessionId).delete()
        self.run(delete)
    }
    
    func exist(sessionId: String) -> Bool {
        let rows = internalGet(query: self.table.filter(SESSION_ID == sessionId).limit(1))
        return (rows != nil)
    }
    
    func get(sessionId: String) -> SessionRow? {
        return internalGet(query: self.table.filter(SESSION_ID == sessionId).limit(queryLimit))
    }
    
    private func internalGet(query : QueryType) -> SessionRow? {
        let rows = self.select(query)
        
        for row in rows! {
            let item = SessionRow()
            item.sessionId = row[SESSION_ID]
            item.currentWorkspace = row[CURRENT_WORKSPACE]
            item.incognitoTabIndex = row[INCOGNITO_TAB_INDEX]
            item.normalTabIndex = row[NORMAL_TAB_INDEX]
            
            return item
        }
        
        return nil
    }
}
