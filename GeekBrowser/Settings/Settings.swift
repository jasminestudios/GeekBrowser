//
//  Settings.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 30/3/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import UIKit

class Settings: NSObject {
    private static var _instance: Settings?
    public static var shared: Settings {
        get {
            if (_instance == nil) {
                _instance = Settings()
            }
            return _instance!
        }
    }
    
    // Keyboard-shortcut customization (KeyboardShortcutSettings) and the
    // `linkKeys` accessor are deferred to a later phase and removed here.

    public var darkMode: Bool {
        get {
            return self.getBooleanValue(.darkmode, defaultValue: false)
        }
        set {
            SettingsStorage.shared.setValue(key: .darkmode, value: String(newValue))
        }
    }
    
    public var desktopMode: Bool {
        get {
            var defautValue = true
            if UIDevice.current.userInterfaceIdiom != .pad {
                defautValue = false
            }
            
            return self.getBooleanValue(.desktopmode, defaultValue: defautValue)
        }
        set {
            SettingsStorage.shared.setValue(key: .desktopmode, value: String(newValue))
        }
    }
    
    public var adblock: Bool {
        get {
            return self.getBooleanValue(.adblock, defaultValue: true)
        }
        set {
            SettingsStorage.shared.setValue(key: .adblock, value: String(newValue))
        }
    }
    
    public var statusBar: Bool {
        get {
            return self.getBooleanValue(.statusBar, defaultValue: false)
        }
        set {
            SettingsStorage.shared.setValue(key: .statusBar, value: String(newValue))
        }
    }
    
    public var helpBar: Bool {
        get {
            return self.getBooleanValue(.helpbar, defaultValue: true)
        }
        set {
            SettingsStorage.shared.setValue(key: .helpbar, value: String(newValue))
        }
    }
    
    public var tabs: Bool {
        get {
            return self.getBooleanValue(.tabs, defaultValue: true)
        }
        set {
            SettingsStorage.shared.setValue(key: .tabs, value: String(newValue))
        }
    }
    
    enum ToolbarMode: String {
        case always = "always"
        case autohide = "autohide"
        case hide = "hide"
        static let allValues = [always, autohide, hide]
    }
    
    public var toolbar: ToolbarMode {
        get {
            let value = SettingsStorage.shared.getValue(key: .toolbar)
            
            for mode in ToolbarMode.allValues {
                if (mode.rawValue == value?.stringValue) {
                    return mode
                }
            }
            
            return .autohide
        }
        set {
            SettingsStorage.shared.setValue(key: .toolbar, value: newValue.rawValue)
        }
    }
    
    enum Theme: String {
        case auto = "auto"
        case dark = "dark"
        case light = "light"
        static let allValues = [auto, dark, light]
    }
    
    public var theme: Theme {
        get {
            let value = SettingsStorage.shared.getValue(key: .theme)
            
            for mode in Theme.allValues {
                if (mode.rawValue == value?.stringValue) {
                    return mode
                }
            }
            
            return .auto
        }
        set {
            SettingsStorage.shared.setValue(key: .theme, value: newValue.rawValue)
        }
    }
    
    enum NewTabsOption: String {
        case favorites = "favorites"
        case console = "console"
        case empty = "empty"
        static let allValues = [favorites, console, empty]
    }
    
    public var newTabsOpenWith: NewTabsOption {
        get {
            let value = SettingsStorage.shared.getValue(key: .newTabOpenWith)
            
            for mode in NewTabsOption.allValues {
                if (mode.rawValue == value?.stringValue) {
                    return mode
                }
            }
            
            return .favorites
        }
        set {
            SettingsStorage.shared.setValue(key: .newTabOpenWith, value: newValue.rawValue)
        }
    }
    
    public enum ConsoleFontSize {
        static let allValues = [8, 10, 12, 14, 18, 24, 36]
    }
    
    public var consoleFontSize: Int {
        get {
            let value = SettingsStorage.shared.getValue(key: .consoleFontSize)
            
            for mode in ConsoleFontSize.allValues {
                if (String(mode) == value?.stringValue) {
                    return mode
                }
            }
            
            return 12
        }
        set {
            if (ConsoleFontSize.allValues.contains(newValue)) {
                SettingsStorage.shared.setValue(key: .consoleFontSize, value: String(newValue))
            }
        }
    }
    
    public var keyboardCapsAsCtrl: Bool {
        get {
            return self.getBooleanValue(.keyboardCapsAsCtrl, defaultValue: false)
        }
        set {
            SettingsStorage.shared.setValue(key: .keyboardCapsAsCtrl, value: String(newValue))
        }
    }
    
    public var keyboardBackquoteAsEsc: Bool {
        get {
            return self.getBooleanValue(.keyboardBackquoteAsEsc, defaultValue: true)
        }
        set {
            SettingsStorage.shared.setValue(key: .keyboardBackquoteAsEsc, value: String(newValue))
        }
    }
    
    public var keyboardSectionAsEsc: Bool {
        get {
            return self.getBooleanValue(.keyboardSectionAsEsc, defaultValue: true)
        }
        set {
            SettingsStorage.shared.setValue(key: .keyboardSectionAsEsc, value: String(newValue))
        }
    }
    
    public var keyboardCapsAsEsc: Bool {
        get {
            return self.getBooleanValue(.keyboardCapsAsEsc, defaultValue: false)
        }
        set {
            SettingsStorage.shared.setValue(key: .keyboardCapsAsEsc, value: String(newValue))
        }
    }
    
    enum SearchResultMode: String {
        case web = "web"
        case console = "console"
        static let allValues = [web, console]
    }
    
    public var searchResult: SearchResultMode {
        get {
            let value = SettingsStorage.shared.getValue(key: .searchresult)
            
            for mode in SearchResultMode.allValues {
                if (mode.rawValue == value?.stringValue) {
                    return mode
                }
            }
            
            return .web
        }
        set {
            SettingsStorage.shared.setValue(key: .searchresult, value: newValue.rawValue)
        }
    }
    
    enum SearchEngineMode: String {
        case google = "google"
        case duckduckgo = "duckduckgo"
        static let allValues = [google, duckduckgo]
    }
    
    public var searchEngine: SearchEngineMode {
        get {
            let value = SettingsStorage.shared.getValue(key: .searchengine)
            
            for mode in SearchEngineMode.allValues {
                if (mode.rawValue == value?.stringValue) {
                    return mode
                }
            }
            
            return .google
        }
        set {
            SettingsStorage.shared.setValue(key: .searchengine, value: newValue.rawValue)
        }
    }
    
//    public var currentIndex: Int {
//        get {
//            let index = self.getIntValue(._currentIndex, defaultValue: -1)
//            print("get currentIndex: \(index)")
//            return index
//        }
//        set {
//            print("set currentIndex: \(newValue)")
//            SettingsStorage.shared.setValue(key: ._currentIndex, value: String(newValue))
//        }
//    }
    
    public var startPageCompleted: Bool {
        get {
            return self.getBooleanValue(._startPageCompleted, defaultValue: false)
        }
        set {
            SettingsStorage.shared.setValue(key: ._startPageCompleted, value: String(newValue))
        }
    }
    
    public var browseCount: Int {
        get {
            return self.getIntValue(._browseCount, defaultValue: 0)
        }
        set {
            SettingsStorage.shared.setValue(key: ._browseCount, value: String(newValue))
        }
    }
    
    public var lastVersionPromptedForReviewKey: String {
        get {
            return self.getStringValue(._lastVersionPromptedForReviewKey, defaultValue: "0.0.0")
        }
        set {
            SettingsStorage.shared.setValue(key: ._lastVersionPromptedForReviewKey, value: String(newValue))
        }
    }
    
    
    
//    public var incognitoCurrentIndex: Int {
//        get {
//            return self.getIntValue(._incognitoCurrentIndex, defaultValue: -1)
//        }
//        set {
//            SettingsStorage.shared.setValue(key: ._incognitoCurrentIndex, value: String(newValue))
//        }
//    }
    
    enum LinkHint: String {
        case numeric = "numeric"
        case alpha = "alpha"
        static let allValues = [numeric, alpha]
    }
    
    public var linkKeyMode: LinkHint {
        get {
            let value = SettingsStorage.shared.getValue(key: .linkHints)
            
            for mode in LinkHint.allValues {
                if (mode.rawValue == value?.stringValue) {
                    return mode
                }
            }
            
            return .numeric
        }
        set {
            SettingsStorage.shared.setValue(key: .linkHints, value: newValue.rawValue)
        }
    }
    
    private func getIntValue(_ key: SettingKey, defaultValue: Int) -> Int {
        let value = SettingsStorage.shared.getValue(key: key)
        if (value == nil) {
            return defaultValue
        } else {
            return value!.intValue!
        }
    }
    
    private func getStringValue(_ key: SettingKey, defaultValue: String) -> String {
        let value = SettingsStorage.shared.getValue(key: key)
        if (value == nil) {
            return defaultValue
        } else {
            return value!.stringValue!
        }
    }
    
    private func getBooleanValue(_ key: SettingKey, defaultValue: Bool) -> Bool {
        let value = SettingsStorage.shared.getValue(key: key)
        if (value == nil) {
            return defaultValue
        } else {
            if (value?.booleanValue == !defaultValue) {
                return !defaultValue
            } else {
                return defaultValue
            }
        }
    }
}
