//
//  CommandParser.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 12/1/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation

class Instruction {
    var type: InstructionType?
    var absoluteString: String?
    var command: Command?
    var commandString: String?
    var arguments = [Argument]()
    var argumentsString: String?
    var searchString: String?
    var url: String?
}

class Argument {
    var argString: String?
    var key: String?
    var value: String?
}

enum Command {
    case set
    case get
    case javascript
    case naver
    case webSearch
    case cookies
    case version
    case ping
    case source
    case ifconfig
    case tab
    case clear
    case openIndex
    case openUrl
    case headers
    case google
    case unknown
}

enum InstructionType {
    case command
    case url
    case textSearch
    case webSearch
}

class InstructionParser: NSObject {
    public static let shared = InstructionParser()
    
    func parse(str: String) -> Instruction? {
        let instruction = Instruction()
        instruction.type = self.instructionType(text: str)
        instruction.absoluteString = str
        
        if (instruction.type == .url) {
            if (NetworkUtil.isValidUrl(url: instruction.absoluteString!)) {
                instruction.url = instruction.absoluteString
            } else {
                instruction.url = "http://" + instruction.absoluteString!
            }
        } else if (instruction.type == .command) {
            let commandString  = String(str.suffix(str.count - 1)).trimmingCharacters(in: .whitespacesAndNewlines)
            let components = commandString.components(separatedBy: " ")
            instruction.command = self.command(str: components[0])
            instruction.commandString = components[0]

            instruction.argumentsString = ""
            if (components.count > 1) {
                for i in 1...components.count - 1 {
                    if (components[i] != "") {
                        instruction.arguments.append(self.argument(str: components[i]))
                        
                        if (instruction.argumentsString == "") {
                            instruction.argumentsString = components[i]
                        } else {
                            instruction.argumentsString = instruction.argumentsString! + " " + components[i]
                        }
                    }
                }
            }
        } else if (instruction.type == .webSearch) {
            instruction.searchString = str
            instruction.argumentsString = instruction.searchString
        } else if (instruction.type == .textSearch) {
            instruction.searchString = String(str.suffix(str.count - 1)).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        return instruction
    }
    
    func instructionType(text: String) -> InstructionType {
        if (NetworkUtil.isValidUrl(url: text) || NetworkUtil.isValidUrl(url: "http://" + text)) {
            return .url
        } else if (InstructionParser.shared.isCommand(str: text)) {
            return .command
        } else if (self.isSearchCommand(str: text)) {
            return .textSearch
        } else {
            return .webSearch
        }
    }
    
    func command(str: String) -> Command {
        var result: Command
        switch(str) {
        case "set":
            result = .set
        case "get":
            result = .get
        case "javascript":
            result = .javascript
        case "naver":
            result = .naver
        case "cookies":
            result = .cookies
        case "version":
            result = .version
        case "ping":
            result = .ping
        case "source":
            result = .source
        case "ifconfig":
            result = .ifconfig
        case "tab":
            result = .tab
        case "search":
            result = .webSearch
        case "open":
            result = .openUrl
        case "clear":
            result = .clear
        case "headers":
            result = .headers
        case "google":
            result = .google

        default:
            result = .unknown
        }
        
        if str.isNumeric {
            result = .openIndex
        }
        
        return result
    }
    
    private func argument(str: String) -> Argument {
        let argument = Argument()
        
        let components = str.components(separatedBy: "=")
        if (components.count == 2) {
            argument.key = components[0]
            argument.value = components[1]
        }
        
        argument.argString = str
        return argument;
    }
    
    func isCommand(str: String) -> Bool {
        if str.prefix(1) == ":" {
            return true
        } else {
            return false
        }
    }

    func isSearchCommand(str: String) -> Bool {
        if str.prefix(1) == "/" {
            return true
        } else {
            return false
        }
    }
}
