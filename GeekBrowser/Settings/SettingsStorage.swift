//
//  Settings.swift
//
//  Created by Minwoo Lee on 30/12/2018.
//  Copyright © 2018 Minwoo Lee. All rights reserved.
//

import Foundation

enum SettingKey: String {
    case darkmode = "darkmode"
    case desktopmode = "desktopmode"
    case toolbar = "toolbar"
    case theme = "theme"
    case adblock = "adblock"
    case statusBar = "statusBar"
    case tabs = "tabs"
    case helpbar = "helpbar"
    case searchresult = "searchresult"
    case searchengine = "search.engine"
    case newTabOpenWith = "newTabOpenWith"
    
    case consoleFontSize = "console.fontsize"
    case linkHints = "linkHints"
    
    case keyboardSectionAsEsc = "keyboard.sectionAsEsc"
    case keyboardBackquoteAsEsc = "keyboard.backquoteAsEsc"
    case keyboardCapsAsEsc = "keyboard.capsAsEsc"
    case keyboardCapsAsCtrl = "keyboard.capsAsCtrl"
    
    case _currentIndex = "_currentIndex"
    case _incognitoCurrentIndex = "_incognitoCurrentIndex"
    case _startPageCompleted = "_startPageCompleted"
    case _browseCount = "_browseCount"
    case _lastVersionPromptedForReviewKey = "_lastVersionPromptedForReviewKey"

    static let allValues = [darkmode, desktopmode, toolbar, tabs, helpbar, adblock, searchresult, searchengine, newTabOpenWith, consoleFontSize, keyboardSectionAsEsc, keyboardBackquoteAsEsc, keyboardCapsAsCtrl]
}

class SettingValue {
    var value: Any?
    var stringValue: String?
    var booleanValue: Bool?
    var intValue: Int?
}

class SettingsStorage {
    static let shared = SettingsStorage()
    
    func getValue(key: SettingKey) -> SettingValue? {
        let value = UserDefaults.standard.value(forKey: key.rawValue)
        
        if (value == nil) {
            return nil
        } else {
            let settingValue = SettingValue()
            settingValue.value = value
            settingValue.stringValue = value as? String
            
            if (settingValue.stringValue != nil) {
                settingValue.booleanValue = toBool(str: settingValue.stringValue!)
                settingValue.intValue = Int(settingValue.stringValue!)
            }
            
            return settingValue
        }
    }
    
    func setValue(key: SettingKey, value: String) {
        UserDefaults.standard.setValue(value, forKey: key.rawValue)
    }
    
    func toBool(str: String) -> Bool? {
        switch(str) {
        case "true":
            return true
        case "false":
            return false
        default:
            return nil
        }
    }
}
