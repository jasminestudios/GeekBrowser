//
//  Logger.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 12/5/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation
import os

class Logger: NSObject {
    private static var _shared: Logger?
    public static var shared: Logger {
        get {
            if (_shared == nil) {
                _shared = Logger()
            }
            return _shared!
        }
    }
    
    func info(_ message: String) {
        os_log(.info, "%s", message)
    }
    
    func debug(_ message: String) {
        os_log(.debug, "%s", message)
    }
    
    func error(_ message: String) {
        os_log(.error, "%s", message)
    }
    
    func error(_ error: Error) {
        os_log(.error, "%s", error.localizedDescription)
    }
}
