import Foundation
import WebKit

/// Compiles the bundled `blockerList.json` into a `WKContentRuleList` (once) and
/// applies it to web views when ad blocking is enabled. SwiftUI-era port of the
/// UIKit ContentBlocker (no longer tied to the `Tab` class).
final class ContentBlocker {
    static let shared = ContentBlocker()

    private let ruleId = "adBlocker"
    private var cachedList: WKContentRuleList?

    /// Returns the compiled rule list (compiling/looking it up on first use).
    func ruleList(_ completion: @escaping (WKContentRuleList?) -> Void) {
        if let cachedList {
            completion(cachedList)
            return
        }
        WKContentRuleListStore.default().lookUpContentRuleList(forIdentifier: ruleId) { [weak self] list, _ in
            if let list {
                self?.cachedList = list
                completion(list)
            } else {
                self?.compile(completion)
            }
        }
    }

    private func compile(_ completion: @escaping (WKContentRuleList?) -> Void) {
        guard let path = Bundle.main.path(forResource: "blockerList", ofType: "json"),
              let json = try? String(contentsOfFile: path, encoding: .utf8) else {
            Logger.shared.error("ContentBlocker: blockerList.json missing")
            completion(nil)
            return
        }
        WKContentRuleListStore.default().compileContentRuleList(forIdentifier: ruleId,
                                                                encodedContentRuleList: json) { [weak self] list, error in
            if let error { Logger.shared.error("ContentBlocker compile failed — \(error)") }
            self?.cachedList = list
            completion(list)
        }
    }
}
