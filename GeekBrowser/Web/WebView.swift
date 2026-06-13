import SwiftUI
import WebKit

/// Actions the keyboard layer invokes (wired to the view model / current tab).
struct KeyboardActions {
    var newTab: () -> Void = {}
    var closeTab: () -> Void = {}
    var nextTab: () -> Void = {}
    var prevTab: () -> Void = {}
    var focusAddress: () -> Void = {}
    var reload: () -> Void = {}
    var goBack: () -> Void = {}
    var goForward: () -> Void = {}
}

/// SwiftUI bridge to a tab's `WKWebView`, hosted inside a `UIViewController` so
/// that `keyCommands` can sit on the responder chain *above* the web view.
///
/// This is the key to keyboard browsing: UIKeyCommand discovery walks UP the
/// responder chain from the first responder (the web view), so our commands
/// fire even while the page holds first responder — without us stealing it
/// (stealing it broke text input). When a page text field focuses, the tab
/// switches to `.edit` mode and the nav commands stand down so typing works.
struct WebView: UIViewControllerRepresentable {
    @ObservedObject var tab: TabModel
    var actions: KeyboardActions = KeyboardActions()

    func makeUIViewController(context: Context) -> WebKeyViewController {
        let controller = WebKeyViewController()
        controller.tabModel = tab
        controller.actions = actions
        tab.applyContentBlocking()
        tab.loadIfNeeded()
        return controller
    }

    func updateUIViewController(_ controller: WebKeyViewController, context: Context) {
        controller.tabModel = tab
        controller.actions = actions
    }
}

/// Hosts a tab's web view and provides the keyboard-browsing key commands.
final class WebKeyViewController: UIViewController {
    weak var tabModel: TabModel? { didSet { attachWebViewIfNeeded() } }
    var actions = KeyboardActions()

    private func attachWebViewIfNeeded() {
        guard let webView = tabModel?.webView, webView.superview !== view else { return }
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }

    override var canBecomeFirstResponder: Bool { true }

    override var keyCommands: [UIKeyCommand]? {
        let esc = UIKeyCommand(input: UIKeyCommand.inputEscape, modifierFlags: [], action: #selector(escape))
        switch tabModel?.mode {
        case .edit:
            // A page text field has focus — let it type; only Esc to bail out.
            return [esc]
        case .link:
            return [
                esc,
                UIKeyCommand(input: "\r", modifierFlags: [], action: #selector(openHint)),
                UIKeyCommand(input: "\u{8}", modifierFlags: [], action: #selector(deleteHint)),
            ] + hintLetterCommands()
        default:
            return viewModeCommands() + [esc]
        }
    }

    private func cmd(_ input: String, _ flags: UIKeyModifierFlags, _ sel: Selector) -> UIKeyCommand {
        let c = UIKeyCommand(input: input, modifierFlags: flags, action: sel)
        if #available(iOS 15.0, *) { c.wantsPriorityOverSystemBehavior = true }
        return c
    }

    private func viewModeCommands() -> [UIKeyCommand] {
        [
            cmd("f", [], #selector(hint)),
            cmd("F", [.shift], #selector(hintNewTab)),
            cmd("j", [], #selector(scrollDown)),
            cmd("k", [], #selector(scrollUp)),
            cmd("h", [], #selector(scrollLeft)),
            cmd("l", [], #selector(scrollRight)),
            cmd("d", [], #selector(halfPageDown)),
            cmd("u", [], #selector(halfPageUp)),
            cmd("G", [.shift], #selector(scrollToBottom)),
            cmd("r", [], #selector(reload)),
            cmd("t", [], #selector(newTab)),
            cmd("w", [], #selector(nextTab)),
            cmd("q", [], #selector(prevTab)),
            cmd("x", [], #selector(closeTab)),
            cmd("H", [.shift], #selector(goBack)),
            cmd("L", [.shift], #selector(goForward)),
            cmd("l", [.command], #selector(openLocation)),
        ]
    }

    /// In link mode, register each hint character so typing it is intercepted
    /// (and not delivered to the page) and forwarded to the hint matcher.
    private func hintLetterCommands() -> [UIKeyCommand] {
        let chars = "abcdefghijklmnopqrstuvwxyz0123456789"
        return chars.map { ch in
            UIKeyCommand(input: String(ch), modifierFlags: [], action: #selector(hintKey(_:)))
        }
    }

    // MARK: actions

    @objc private func hint() { tabModel?.enterLinkHints(newTab: false) }
    @objc private func hintNewTab() { tabModel?.enterLinkHints(newTab: true) }
    @objc private func escape() { if tabModel?.mode == .link { tabModel?.exitLinkHints() } }
    @objc private func openHint() { tabModel?.openSelectedHint() }
    @objc private func deleteHint() { tabModel?.deleteLinkHint() }
    @objc private func hintKey(_ sender: UIKeyCommand) {
        if let input = sender.input { tabModel?.typeLinkHint(input) }
    }

    @objc private func reload() { actions.reload() }
    @objc private func newTab() { actions.newTab() }
    @objc private func closeTab() { actions.closeTab() }
    @objc private func nextTab() { actions.nextTab() }
    @objc private func prevTab() { actions.prevTab() }
    @objc private func goBack() { actions.goBack() }
    @objc private func goForward() { actions.goForward() }
    @objc private func openLocation() { actions.focusAddress() }

    @objc private func scrollDown() { scroll(dy: 0.8) }
    @objc private func scrollUp() { scroll(dy: -0.8) }
    @objc private func scrollLeft() { scroll(dx: -0.8) }
    @objc private func scrollRight() { scroll(dx: 0.8) }
    @objc private func halfPageDown() { scroll(dy: 0.5) }
    @objc private func halfPageUp() { scroll(dy: -0.5) }
    @objc private func scrollToBottom() {
        guard let sv = tabModel?.webView.scrollView else { return }
        sv.setContentOffset(CGPoint(x: 0, y: max(0, sv.contentSize.height - sv.bounds.height)), animated: true)
    }

    private func scroll(dx: CGFloat = 0, dy: CGFloat = 0) {
        guard let sv = tabModel?.webView.scrollView else { return }
        let target = CGPoint(x: sv.contentOffset.x + dx * sv.bounds.width,
                             y: sv.contentOffset.y + dy * sv.bounds.height)
        sv.setContentOffset(target, animated: true)
    }
}
