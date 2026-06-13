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
    /// Bundled template to seed the writable copy from (defaults to `name`).
    private let templateName: String
    /// Directory for the writable copy (defaults to Application Support).
    private let directory: URL?

    public init(name: String, templateName: String? = nil, directory: URL? = nil) {
        self.name = name
        self.templateName = templateName ?? name
        self.directory = directory
    }

    func initialize() {
        guard let source = sourcePath(), let target = dbPath() else { return }
        let f = FileManager()
        if f.fileExists(atPath: target) == false {
            do {
                try f.copyItem(atPath: source, toPath: target)
            } catch {
                Logger.shared.error("initialize(): failed to seed database — \(error)")
            }
        }
    }

    func clean() {
        guard let source = sourcePath(), let target = dbPath() else { return }
        let f = FileManager()
        do {
            if f.fileExists(atPath: target) {
                try f.removeItem(atPath: target)
            }
            try f.copyItem(atPath: source, toPath: target)
        } catch {
            Logger.shared.error("clean(): failed to reset database — \(error)")
        }
    }

    func updateIfNeeded() {
        guard let source = sourcePath(), let target = dbPath() else {
            Logger.shared.error("updateIfNeeded(): missing database paths")
            return
        }
        do {
            let f = FileManager()
            if f.fileExists(atPath: target) {
                let templateMeta = MetadataTable(connection: try Connection(source))
                let targetMeta = MetadataTable(connection: try Connection(target))

                let v1 = templateMeta.getVersion()
                let v2 = targetMeta.getVersion()

                if let v1 {
                    if (v2 == nil || v1.compare(v2!, options: .numeric) == .orderedDescending) {
                        clean()
                        Logger.shared.info("clean(): override browser database")
                    }
                }
            } else {
                clean()
            }
        } catch {
            Logger.shared.error("error updating database — \(error)")
        }
    }

    func connection() throws -> Connection {
        guard let target = dbPath() else {
            throw NSError(domain: "SQLiteDatabase", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "Could not resolve database path"])
        }
        return try Connection(target)
    }

    /// Path to the bundled read-only template database (ships in the app bundle).
    private func sourcePath() -> String? {
        guard let path = Bundle.main.path(forResource: templateName, ofType: "db") else {
            Logger.shared.error("sourcePath(): bundled \(templateName).db is missing")
            return nil
        }
        return path
    }

    /// Path to the writable database copy (Application Support, or an injected
    /// directory for tests).
    private func dbPath() -> String? {
        guard let name else { return nil }
        do {
            let dir = try directory ?? FileManager().url(for: .applicationSupportDirectory,
                                                         in: .userDomainMask,
                                                         appropriateFor: nil,
                                                         create: true)
            return dir.appendingPathComponent("\(name).db").path
        } catch {
            Logger.shared.error("dbPath(): could not resolve database directory — \(error)")
            return nil
        }
    }
}
