import UIKit
import Social
import UniformTypeIdentifiers

/// Share-sheet extension that hands a URL or selected text to Geek Browser via
/// its `geekbrowser://` scheme. SwiftUI rewrite note: share extensions still use
/// UIKit/Social; the host app is opened through the responder-chain `openURL:`
/// workaround (the only route available to a share extension).
class ShareViewController: SLComposeServiceViewController {

    override func isContentValid() -> Bool { true }

    override func didSelectPost() {
        guard let item = extensionContext?.inputItems.first as? NSExtensionItem,
              let attachments = item.attachments else {
            finish()
            return
        }

        let urlType = UTType.url.identifier
        let textType = UTType.plainText.identifier

        if let urlAttachment = attachments.first(where: { $0.hasItemConformingToTypeIdentifier(urlType) }) {
            urlAttachment.loadItem(forTypeIdentifier: urlType, options: nil) { [weak self] data, _ in
                let url = (data as? URL)?.absoluteString
                self?.route(deepLink: self?.deepLink(openURL: url))
            }
        } else if let textAttachment = attachments.first(where: { $0.hasItemConformingToTypeIdentifier(textType) }) {
            textAttachment.loadItem(forTypeIdentifier: textType, options: nil) { [weak self] data, _ in
                let text = data as? String
                self?.route(deepLink: self?.deepLink(openText: text))
            }
        } else {
            finish()
        }
    }

    override func configurationItems() -> [Any]! { [] }

    // MARK: - Helpers

    private func deepLink(openURL urlString: String?) -> URL? {
        guard let encoded = urlString?.addingPercentEncoding(withAllowedCharacters: .alphanumerics) else { return nil }
        return URL(string: "geekbrowser://open-url?url=\(encoded)")
    }

    private func deepLink(openText text: String?) -> URL? {
        guard let encoded = text?.addingPercentEncoding(withAllowedCharacters: .alphanumerics) else { return nil }
        return URL(string: "geekbrowser://open-text?text=\(encoded)")
    }

    private func route(deepLink: URL?) {
        if let deepLink { open(url: deepLink) }
        finish()
    }

    /// Open a URL from within an extension by walking the responder chain to a
    /// responder that implements `openURL:`.
    private func open(url: URL) {
        var responder: UIResponder? = self
        let selector = sel_registerName("openURL:")
        while let current = responder {
            if current.responds(to: selector) {
                current.perform(selector, with: url)
                break
            }
            responder = current.next
        }
    }

    private func finish() {
        extensionContext?.completeRequest(returningItems: [], completionHandler: nil)
    }
}
