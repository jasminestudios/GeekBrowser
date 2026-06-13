//
//  CurrentTabTable.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 24/5/2020.
//  Copyright © 2020 Minwoo Lee. All rights reserved.
//

import Foundation
import SQLite

class CurrentTabTable: SQLiteTable {
    let queryLimit = 1
    private let CURRENT_INDEX = Expression<Int?>("current_index")
    private let WORKSPACE = Expression<Int?>("workspace")
    private let SESSION = Expression<String?>("session")

    init(connection: Connection) {
        super.init(connection: connection, tableName: "current_tab")
    }
    
    public func set(sceneSessionId: String, workspace: Workspace, currentTabIndex: Int) {
        let update = self.table.filter(sceneSessionId == SESSION && workspace.rawValue == WORKSPACE).update(CURRENT_INDEX <- currentTabIndex)
        let result = self.run(update)
        
        if result != nil && result! < 1 {
            let _ = self.insert(sceneSessionId: sceneSessionId, workspace: workspace, currentTabIndex: currentTabIndex)
        }
    }
    
    public func get(sceneSessionId: String, workspace: Workspace) -> Int {
        let value = internalGet(query: self.table.filter(SESSION == sceneSessionId && WORKSPACE == workspace.rawValue))
        return value ?? -1
    }
    
    private func internalGet(query : QueryType) -> Int? {
        let rows = self.select(query.limit(queryLimit))
        
        for row in rows! {
            let value = row[CURRENT_INDEX]
            return value
        }
        
        return nil
    }
    
    private func insert(sceneSessionId: String, workspace: Workspace, currentTabIndex: Int) -> Int {
        let insert = self.table.insert(WORKSPACE <- workspace.rawValue, SESSION <- sceneSessionId, CURRENT_INDEX <- currentTabIndex)
        return self.run(insert) ?? -1
    }
}
