//
//  URLShare.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 14/3/2021.
//  Copyright © 2021 Minwoo Lee. All rights reserved.
//

import Foundation

enum URLShareType {
    case openGeekBrowserUrl
    case openGeekBrowserSearch
    case openHttps
}

class URLShare {
    var type: URLShareType
    var url: String?
    var text: String?
    
    init(type: URLShareType, url: String?, text:String?) {
        self.type = type
        self.url = url
        self.text = text   // (original dropped this — open-text deep links carried no text)
    }
    
    static func parseUrl(url: URL) -> URLShare? {
        let openUrlPrefix = "geekbrowser://open-url?url="
        let openTextPrefix = "geekbrowser://open-text?text="
        let httpPrefix = "http://"
        let httpsPrefix = "https://"
        
        let strUrl = url.absoluteString
        
        if strUrl.starts(with: openUrlPrefix) {
            let encodedUrl = String(strUrl.dropFirst(openUrlPrefix.count))
            if let url = encodedUrl.unescape() {
                return URLShare(type: .openGeekBrowserUrl, url: url, text: nil)
            }
        } else if strUrl.starts(with: openTextPrefix) {
            let encodedText = String(strUrl.dropFirst(openTextPrefix.count))
            if let text = encodedText.unescape() {
                return URLShare(type: .openGeekBrowserSearch, url: nil, text: text)
            }
        } else if strUrl.starts(with: httpPrefix) || strUrl.starts(with: httpsPrefix) {
            return URLShare(type: .openHttps, url: strUrl, text: nil)
        }
    
        return nil
    }
}
