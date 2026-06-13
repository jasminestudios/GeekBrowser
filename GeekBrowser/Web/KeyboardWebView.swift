import WebKit
import UIKit

/// `WKWebView` subclass that hosts the keyboard-browsing key commands directly
/// on the web view (as the original `TabWebView` did). The web view's content
/// view is the first responder while a page is shown, so key commands declared
/// here sit just above it on the responder chain and are reliably discovered —
/// unlike commands on a sibling/parent that may never be in the chain.
final class KeyboardWebView: WKWebView {
    weak var tabModel: TabModel?
    var actions = KeyboardActions()

    override var canBecomeFirstResponder: Bool { true }

    /// Re-acquire keyboard focus whenever the web view (re)enters the hierarchy
    /// — e.g. after a SwiftUI tab switch — unless a text field is being edited.
    /// Without this, switching tabs left keyboard browsing dead.
    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil, tabModel?.mode != .edit {
            DispatchQueue.main.async { [weak self] in self?.becomeFirstResponder() }
        }
    }

    override var keyCommands: [UIKeyCommand]? {
        let esc = UIKeyCommand(input: UIKeyCommand.inputEscape, modifierFlags: [], action: #selector(escape))
        switch tabModel?.mode {
        case .edit:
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

    private func key(_ input: String, _ flags: UIKeyModifierFlags, _ sel: Selector) -> UIKeyCommand {
        let c = UIKeyCommand(input: input, modifierFlags: flags, action: sel)
        if #available(iOS 15.0, *) { c.wantsPriorityOverSystemBehavior = true }
        return c
    }

    private func viewModeCommands() -> [UIKeyCommand] {
        [
            key("f", [], #selector(hint)),
            key("F", [.shift], #selector(hintNewTab)),
            key("j", [], #selector(scrollDown)),
            key("k", [], #selector(scrollUp)),
            key("h", [], #selector(scrollLeft)),
            key("l", [], #selector(scrollRight)),
            key("d", [], #selector(halfPageDown)),
            key("u", [], #selector(halfPageUp)),
            key("G", [.shift], #selector(scrollToBottom)),
            key("r", [], #selector(doReload)),
            key("t", [], #selector(newTab)),
            key("w", [], #selector(nextTab)),
            key("q", [], #selector(prevTab)),
            key("x", [], #selector(closeTab)),
            key("H", [.shift], #selector(doGoBack)),
            key("L", [.shift], #selector(doGoForward)),
            key("l", [.command], #selector(openLocation)),
        ]
    }

    private func hintLetterCommands() -> [UIKeyCommand] {
        "abcdefghijklmnopqrstuvwxyz0123456789".map {
            UIKeyCommand(input: String($0), modifierFlags: [], action: #selector(hintKey(_:)))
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

    @objc private func doReload() { actions.reload() }
    @objc private func newTab() { actions.newTab() }
    @objc private func closeTab() { actions.closeTab() }
    @objc private func nextTab() { actions.nextTab() }
    @objc private func prevTab() { actions.prevTab() }
    @objc private func doGoBack() { actions.goBack() }
    @objc private func doGoForward() { actions.goForward() }
    @objc private func openLocation() { actions.focusAddress() }

    @objc private func scrollDown() { scrollBy(dy: 0.8) }
    @objc private func scrollUp() { scrollBy(dy: -0.8) }
    @objc private func scrollLeft() { scrollBy(dx: -0.8) }
    @objc private func scrollRight() { scrollBy(dx: 0.8) }
    @objc private func halfPageDown() { scrollBy(dy: 0.5) }
    @objc private func halfPageUp() { scrollBy(dy: -0.5) }
    @objc private func scrollToBottom() {
        scrollView.setContentOffset(CGPoint(x: 0, y: max(0, scrollView.contentSize.height - scrollView.bounds.height)), animated: true)
    }

    private func scrollBy(dx: CGFloat = 0, dy: CGFloat = 0) {
        let target = CGPoint(x: scrollView.contentOffset.x + dx * scrollView.bounds.width,
                             y: scrollView.contentOffset.y + dy * scrollView.bounds.height)
        scrollView.setContentOffset(target, animated: true)
    }
}
