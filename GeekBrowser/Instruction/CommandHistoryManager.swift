//
//  CommandHistoryManager.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 20/1/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation

class CommandHistoryManager: NSObject {
    public static let shared = CommandHistoryManager()
    var commandTable: CommandHistoryTable
    var current: CommandHistoryRow?
    
    override init() {
        commandTable = CommandHistoryTable(connection: try! BrowserDatabase.shared().connection())
    }
    
    func reset() {
        self.current = nil
    }
    
    func last() -> String? {
        let item = commandTable.last()
        
        if (item == nil) {
            return nil
        } else {
            self.current = item
            return item?.command
        }
    }
    
    func prev() -> String? {
        if (current == nil) {
            return last()
        } else {
            let item = commandTable.prev(id: current!.id!)
            
            if (item == nil) {
                return nil
            } else {
                self.current = item
                return item?.command
            }
        }
    }
    
    func next() -> String? {
        if (current == nil) {
            return nil
        } else {
            let item = commandTable.next(id: current!.id!)
            
            if (item == nil) {
                return nil
            } else {
                self.current = item
                return item?.command
            }
        }
    }
    
    func add(command: String) {
        let last = commandTable.last()
        
        if (last == nil || last?.command != command) {
            let item = CommandHistoryRow()
            item.command = command
            
            commandTable.insert(item: item)
        }
    }
}
