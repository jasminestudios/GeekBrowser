//
//  SQLiteDatabase.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 20/1/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation
import SQLite

class SQLiteDatabase: NSObject {
    var name: String?
    
    public init(name: String) {
        self.name = name
    }
    
    func initialize() {
        let f = FileManager.init()
        
        if (f.fileExists(atPath: dbPath()) == false) {
            try! f.copyItem(atPath: sourcePath(), toPath: dbPath())
        }
    }
    
    func clean() {
        let f = FileManager.init()
        if (f.fileExists(atPath: dbPath()) == true) {
            try! f.removeItem(atPath: dbPath())
        }
        try! f.copyItem(atPath: sourcePath(), toPath: dbPath())
    }
    
    func updateIfNeeded() {
        do {
            let f = FileManager.init()
            if (f.fileExists(atPath: dbPath()) == true) {
                let templateMeta = MetadataTable(connection: try Connection(sourcePath()))
                let targetMeta = MetadataTable(connection: try Connection(dbPath()))
                
                let v1 = templateMeta.getVersion()
                let v2 = targetMeta.getVersion()
                
                if (v1 != nil) {
                    if (v2 == nil || v1!.compare(v2!, options: .numeric) == .orderedDescending) {
                        clean()
                        Logger.shared.info("clean(): override browser database")
                    }
                }
            } else {
                clean()
            }
        } catch {
            Logger.shared.error("error updating database")
        }
    }
    
    func connection() throws -> Connection {
        let db = try Connection(dbPath());
        return db;
    }
    
    private func sourcePath() -> String {
        return Bundle.main.path(forResource: self.name, ofType: "db")!
    }
    
    private func dbPath() -> String {
        return try! FileManager().url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true).appendingPathComponent("\(self.name!).db").path
    }
}
