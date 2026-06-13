//
//  AddressValidator.swift
//  SwiftBrowser
//
//  Created by Minwoo Lee on 3/3/2019.
//  Copyright © 2019 Minwoo Lee. All rights reserved.
//

import Foundation

class NetworkUtil: NSObject {
    static func getIp(_ hostname: String) -> String? {
        let host = CFHostCreateWithName(nil,hostname as CFString).takeRetainedValue()
        CFHostStartInfoResolution(host, .addresses, nil)
        var success: DarwinBoolean = false
        if let addresses = CFHostGetAddressing(host, &success)?.takeUnretainedValue() as NSArray?,
            let theAddress = addresses.firstObject as? NSData {
            var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            if getnameinfo(theAddress.bytes.assumingMemoryBound(to: sockaddr.self), socklen_t(theAddress.length),
                           &hostname, socklen_t(hostname.count), nil, 0, NI_NUMERICHOST) == 0 {
                let numAddress = String(cString: hostname)
                Logger.shared.info(numAddress)
                
                return numAddress
            }
        }
        
        return nil
    }
    
    static func validateIp(_ ip: String) -> Bool {
        
        var sin = sockaddr_in()
        var sin6 = sockaddr_in6()
        
        if ip.withCString({ cstring in inet_pton(AF_INET6, cstring, &sin6.sin6_addr) }) == 1 {
            // IPv6 peer.
            return true
        }
        else if ip.withCString({ cstring in inet_pton(AF_INET, cstring, &sin.sin_addr) }) == 1 {
            // IPv4 peer.
            return true
        }
        
        return false;
    }
    
    static func validateIPv6(_ ip: String) -> Bool {
        
        var sin6 = sockaddr_in6()
        
        if ip.withCString({ cstring in inet_pton(AF_INET6, cstring, &sin6.sin6_addr) }) == 1 {
            // IPv6 peer.
            return true
        }
        
        return false;
    }
    
    static func validateIPv4(_ ip: String) -> Bool {
        
        var sin = sockaddr_in()
        
        if ip.withCString({ cstring in inet_pton(AF_INET, cstring, &sin.sin_addr) }) == 1 {
            // IPv4 peer.
            return true
        }
        
        return false;
    }
    
    static func isValidUrl(url: String) -> Bool {
        let urlRegEx = "^(https://|http://)(www\\.)?[a-z0-9]+([\\-\\.]{1}[a-z0-9]+)*\\.[a-z0-9]+(:[0-9]{1,5})?(\\/.*)?$"
        
        let urlTest = NSPredicate(format:"SELF MATCHES %@", urlRegEx)
        let result = urlTest.evaluate(with: url)
        return result
    }
}
